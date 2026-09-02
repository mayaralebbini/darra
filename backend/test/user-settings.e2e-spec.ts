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

interface RegisteredAuthData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
  };
}

interface SettingsData {
  languageCode: string;
  inAppNotificationsEnabled: boolean;
  permissions: {
    canUpdateNotificationPreference: boolean;
  };
}

interface TestAccount {
  id: string;
  accessToken: string;
}

describe('Authenticated user settings (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  const termsVersion = `settings-${randomUUID().slice(0, 8)}`;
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

  test('rejects protected settings endpoints without authentication', async () => {
    await request(httpServer)
      .get('/api/users/me/settings')
      .expect(401)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'AUTHENTICATION_REQUIRED',
        });
      });

    await request(httpServer)
      .patch('/api/users/me/settings')
      .send({
        inAppNotificationsEnabled: false,
      })
      .expect(401)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'AUTHENTICATION_REQUIRED',
        });
      });
  });

  test('reads, persists, audits, and idempotently reuses the authoritative preference', async () => {
    const account = await registerAccount('lifecycle');

    const initialResponse = await request(httpServer)
      .get('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .expect(200);

    const initialBody = initialResponse.body as SuccessEnvelope<SettingsData>;

    expect(initialBody).toEqual({
      success: true,
      code: 'SETTINGS_RETRIEVED',
      message: 'Settings retrieved successfully.',
      data: {
        languageCode: 'en',
        inAppNotificationsEnabled: true,
        permissions: {
          canUpdateNotificationPreference: true,
        },
      },
    });

    const updateResponse = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        inAppNotificationsEnabled: false,
      })
      .expect(200);

    const updateBody = updateResponse.body as SuccessEnvelope<SettingsData>;

    expect(updateBody).toEqual({
      success: true,
      code: 'SETTINGS_UPDATED',
      message: 'Settings updated successfully.',
      data: {
        languageCode: 'en',
        inAppNotificationsEnabled: false,
        permissions: {
          canUpdateNotificationPreference: true,
        },
      },
    });

    const persisted = await prisma.userSettings.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
      select: {
        inAppNotificationsEnabled: true,
      },
    });

    expect(persisted.inAppNotificationsEnabled).toBe(false);

    const auditWhere = {
      actorUserId: account.id,
      action: 'USER_SETTINGS_UPDATED',
    };

    const auditsAfterChange = await prisma.auditEvent.findMany({
      where: auditWhere,
      select: {
        metadata: true,
      },
    });

    expect(auditsAfterChange).toHaveLength(1);
    expect(auditsAfterChange[0].metadata).toEqual({
      changedFields: ['inAppNotificationsEnabled'],
    });

    // Repeating the same assignment is idempotent.
    await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        inAppNotificationsEnabled: false,
      })
      .expect(200);

    expect(
      await prisma.auditEvent.count({
        where: auditWhere,
      }),
    ).toBe(1);

    const readAfterUpdate = await request(httpServer)
      .get('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .expect(200);

    const readAfterUpdateBody =
      readAfterUpdate.body as SuccessEnvelope<SettingsData>;

    expect(readAfterUpdateBody.data).toEqual({
      languageCode: 'en',
      inAppNotificationsEnabled: false,
      permissions: {
        canUpdateNotificationPreference: true,
      },
    });
  });

  test('returns exact Settings contract errors for malformed and invalid updates', async () => {
    const account = await registerAccount('validation');

    const unsupportedResponse = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        inAppNotificationsEnabled: true,
        languageCode: 'en',
      })
      .expect(400);

    expect(unsupportedResponse.body).toMatchObject({
      success: false,
      code: 'INVALID_SETTINGS_UPDATE',
    });

    const invalidValueResponse = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .send({
        inAppNotificationsEnabled: 'false',
      })
      .expect(422);

    const invalidValueBody = invalidValueResponse.body as ErrorEnvelope;

    expect(invalidValueBody).toMatchObject({
      success: false,
      code: 'SETTINGS_VALIDATION_FAILED',
    });

    expect(invalidValueBody.errors).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          field: 'inAppNotificationsEnabled',
        }),
      ]),
    );
  });

  async function registerAccount(label: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `settings_${label}_${suffix.slice(0, 6)}`
      .toLowerCase()
      .slice(0, 30);

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: `Settings ${label} User`,
        username,
        mobileNumber: `+999${mobileDigits}`,
        email: `${label}-${suffix}@example.test`,
        password: 'SettingsPassword123',
        confirmPassword: 'SettingsPassword123',
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<RegisteredAuthData>;

    const account: TestAccount = {
      id: body.data.user.id,
      accessToken: body.data.tokens.accessToken,
    };

    createdUserIds.push(account.id);

    return account;
  }
});
