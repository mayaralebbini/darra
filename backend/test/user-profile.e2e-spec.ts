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

interface AuthData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
  requiresTermsAcceptance: boolean;
}

interface ProfileData {
  userId: string;
  fullName: string;
  username: string;

  summary: {
    jam3eteCount: number;
    rentalContractsCount: number;
    walletBalance: number;
    currencyCode: string;
  };

  permissions: {
    canEditProfile: boolean;
    canManageMockCard: boolean;
    canOpenSettings: boolean;
  };
}

describe('Authenticated user profile (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  const termsVersion = `profile-${randomUUID().slice(0, 8)}`;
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

        expect(
          await prisma.user.count({
            where: {
              id: {
                in: createdUserIds,
              },
            },
          }),
        ).toBe(0);
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  it('rejects profile access without authentication', async () => {
    const response = await request(httpServer)
      .get('/api/users/me/profile')
      .expect(401);

    expect(response.body).toMatchObject({
      success: false,
      code: 'AUTHENTICATION_REQUIRED',
    });
  });

  it('returns the authoritative profile projection for the authenticated user', async () => {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `profile-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    const username = `profile_${suffix.slice(0, 16)}`;

    const fullName = 'Profile E2E User';

    const registerResponse = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
        username,
        mobileNumber,
        email,
        password: 'ProfilePassword123',
        confirmPassword: 'ProfilePassword123',
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const authBody = registerResponse.body as SuccessEnvelope<AuthData>;

    expect(authBody.code).toBe('ACCOUNT_CREATED');

    createdUserIds.push(authBody.data.user.id);

    const response = await request(httpServer)
      .get('/api/users/me/profile')
      .set('Authorization', `Bearer ${authBody.data.tokens.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ProfileData>;

    expect(body).toEqual({
      success: true,
      code: 'PROFILE_RETRIEVED',
      message: 'User profile retrieved successfully.',
      data: {
        userId: authBody.data.user.id,
        fullName,
        username,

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

    expect(body.data).not.toHaveProperty('email');
    expect(body.data).not.toHaveProperty('mobileNumber');
    expect(body.data).not.toHaveProperty('role');
    expect(body.data).not.toHaveProperty('status');
  });
});
