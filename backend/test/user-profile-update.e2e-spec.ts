import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

jest.setTimeout(30_000);

interface SuccessEnvelope<T> {
  success: boolean;
  code: string;
  message: string;
  data: T;
}

interface ErrorEnvelope {
  success: boolean;
  code: string;
  message: string;
  errors: Array<{
    field?: string;
    message?: string;
  }>;
}

interface ProfileIdentityData {
  userId: string;
  fullName: string;
  username: string;
}

interface RegisteredAuthData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
}

interface TestAccount {
  id: string;
  username: string;
  accessToken: string;
}

describe('Authenticated user profile update (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  const termsVersion = `profile-update-${randomUUID().slice(0, 8)}`;
  const createdUserIds: string[] = [];

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = module.createNestApplication();

    const config = app.get(ConfigService);

    config.set('jwt.accessSecret', randomBytes(32).toString('hex'));
    config.set('jwt.refreshSecret', randomBytes(32).toString('hex'));
    config.set('jwt.accessTtlSeconds', 3600);
    config.set('jwt.refreshTtlSeconds', 3600);
    config.set('jwt.rememberMeRefreshTtlSeconds', 7200);
    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma && createdUserIds.length > 0) {
        await prisma.$transaction(async (transaction) => {
          await transaction.auditEvent.deleteMany({
            where: {
              actorUserId: {
                in: createdUserIds,
              },
            },
          });

          await transaction.authSession.deleteMany({
            where: {
              userId: {
                in: createdUserIds,
              },
            },
          });

          await transaction.termsAcceptance.deleteMany({
            where: {
              userId: {
                in: createdUserIds,
              },
            },
          });

          await transaction.userSettings.deleteMany({
            where: {
              userId: {
                in: createdUserIds,
              },
            },
          });

          await transaction.mockPaymentCard.deleteMany({
            where: {
              userId: {
                in: createdUserIds,
              },
            },
          });

          await transaction.user.deleteMany({
            where: {
              id: {
                in: createdUserIds,
              },
            },
          });
        });
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  test('rejects profile update without authentication', async () => {
    const response = await request(httpServer)
      .patch('/api/users/me/profile')
      .send({
        fullName: 'Unauthenticated User',
        username: 'unauthenticated',
      })
      .expect(401);

    expect(response.body).toMatchObject({
      success: false,
      code: 'AUTHENTICATION_REQUIRED',
    });
  });

  test('normalizes, persists, audits, and returns authoritative profile', async () => {
    const account = await registerAccount('success');

    const uniqueUsername = `updated_${randomUUID()
      .replace(/-/g, '')
      .slice(0, 12)}`;

    const response = await request(httpServer)
      .patch('/api/users/me/profile')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        fullName: '  Profile   Updated   User  ',
        username: `  @${uniqueUsername.toUpperCase()}  `,
      })
      .expect(200);

    expect(response.body).toEqual({
      success: true,
      code: 'PROFILE_UPDATED',
      message: 'Profile updated successfully.',
      data: {
        userId: account.id,
        fullName: 'Profile Updated User',
        username: uniqueUsername,
        summary: {
          jam3eteCount: 0,
          rentalContractsCount: 0,
          walletBalance: 0,
          currencyCode: 'JOD',
        },
        permissions: {
          canEditProfile: true,
          canManageMockCard: true,
          canOpenSettings: true,
        },
      },
    });

    const persisted = await prisma.user.findUniqueOrThrow({
      where: {
        id: account.id,
      },
      select: {
        fullName: true,
        username: true,
      },
    });

    expect(persisted).toEqual({
      fullName: 'Profile Updated User',
      username: uniqueUsername,
    });

    const auditsAfterFirstSave = await prisma.auditEvent.findMany({
      where: {
        actorUserId: account.id,
        action: 'USER_PROFILE_UPDATED',
      },
      select: {
        metadata: true,
      },
    });

    expect(auditsAfterFirstSave).toHaveLength(1);
    expect(auditsAfterFirstSave[0].metadata).toEqual({
      changedFields: ['fullName', 'username'],
    });

    // Same normalized request is a no-op and must not duplicate the audit.
    await request(httpServer)
      .patch('/api/users/me/profile')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        fullName: ' Profile   Updated User ',
        username: ` @${uniqueUsername.toUpperCase()} `,
      })
      .expect(200);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: account.id,
          action: 'USER_PROFILE_UPDATED',
        },
      }),
    ).toBe(1);

    const readResponse = await request(httpServer)
      .get('/api/users/me/profile')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .expect(200);

    const readBody = readResponse.body as SuccessEnvelope<ProfileIdentityData>;

    expect(readBody.data).toMatchObject({
      userId: account.id,
      fullName: 'Profile Updated User',
      username: uniqueUsername,
    });
  });

  test('rejects username owned by another account without overwriting identity', async () => {
    const first = await registerAccount('conflict-first');
    const second = await registerAccount('conflict-second');

    const before = await prisma.user.findUniqueOrThrow({
      where: {
        id: first.id,
      },
      select: {
        fullName: true,
        username: true,
      },
    });

    const response = await request(httpServer)
      .patch('/api/users/me/profile')
      .set('Authorization', `Bearer ${first.accessToken}`)
      .send({
        fullName: 'Conflict Attempt User',
        username: second.username,
      })
      .expect(409);

    expect(response.body).toMatchObject({
      success: false,
      code: 'USERNAME_TAKEN',
      message: 'That username is already in use.',
    });

    const after = await prisma.user.findUniqueOrThrow({
      where: {
        id: first.id,
      },
      select: {
        fullName: true,
        username: true,
      },
    });

    expect(after).toEqual(before);
  });

  test('rejects unsupported profile fields', async () => {
    const account = await registerAccount('unsupported');

    const response = await request(httpServer)
      .patch('/api/users/me/profile')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        fullName: 'Unsupported Field User',
        username: account.username,
        email: 'cannot-change@example.test',
      })
      .expect(400);

    expect(response.body).toMatchObject({
      success: false,
      code: 'INVALID_PROFILE_UPDATE',
    });
  });

  test('returns field validation failure for invalid approved values', async () => {
    const account = await registerAccount('validation');

    const response = await request(httpServer)
      .patch('/api/users/me/profile')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        fullName: 'R',
        username: 'bad username!',
      })
      .expect(422);

    const body = response.body as ErrorEnvelope;

    expect(body).toMatchObject({
      success: false,
      code: 'PROFILE_VALIDATION_FAILED',
    });

    expect(body.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          field: 'fullName',
        }),
        expect.objectContaining({
          field: 'username',
        }),
      ]),
    );
  });

  async function registerAccount(label: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `p_${label.replace(/-/g, '_')}_${suffix.slice(0, 8)}`
      .toLowerCase()
      .slice(0, 30);

    const email = `${label}-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: `Profile ${label} User`,
        username,
        mobileNumber: `+999${mobileDigits}`,
        email,
        password: 'ProfilePassword123',
        confirmPassword: 'ProfilePassword123',
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<RegisteredAuthData>;

    const account: TestAccount = {
      id: body.data.user.id,
      username,
      accessToken: body.data.tokens.accessToken,
    };

    createdUserIds.push(account.id);

    return account;
  }
});
