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

interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

interface RegistrationData {
  user: {
    id: string;
    fullName: string;
    username: string;
    mobileNumber: string;
    email: string;
  };
  requiresTermsAcceptance: boolean;
  tokens: AuthTokens;
}

interface MockPaymentCardData {
  card: {
    mockCardId: string;
    status: string;
    last4: string;
    expiryMonth: number;
    expiryYear: number;
    createdAt: string;
  };
}

interface WalletSummaryData {
  currencyCode: string;

  lifetime: {
    totalBalance: number;
    totalCredited: number;
    totalDeducted: number;
  };

  currentMonth: {
    year: number;
    month: number;
    rentalReceived: number;
    rentalPaid: number;
    jam3etePayouts: number;
    jam3eteContributions: number;
  };

  permissions: {
    canManageMockCard: boolean;
  };
}

describe('DARRA registration provisioning (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let createdUserId: string | null = null;

  const termsVersion = `registration-${randomUUID().slice(0, 8)}`;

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
      if (prisma && createdUserId !== null) {
        const userId = createdUserId;

        await prisma.$transaction(async (transaction) => {
          await transaction.auditEvent.deleteMany({
            where: {
              actorUserId: userId,
            },
          });

          await transaction.authSession.deleteMany({
            where: {
              userId,
            },
          });

          await transaction.termsAcceptance.deleteMany({
            where: {
              userId,
            },
          });

          await transaction.userSettings.deleteMany({
            where: {
              userId,
            },
          });

          await transaction.mockPaymentCard.deleteMany({
            where: {
              userId,
            },
          });

          await transaction.user.deleteMany({
            where: {
              id: userId,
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

  it('provisions the complete new-user training foundation during registration', async () => {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `registration-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    const currentYear = new Date().getUTCFullYear();

    const registrationResponse = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Registration Synthetic User',
        username: `registration_${suffix.slice(0, 17)}`,
        mobileNumber,
        email,
        password: 'Registration123',
        confirmPassword: 'Registration123',
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = registrationResponse.body as SuccessEnvelope<RegistrationData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ACCOUNT_CREATED');
    expect(body.data.requiresTermsAcceptance).toBe(false);

    createdUserId = body.data.user.id;

    const userId = body.data.user.id;

    const [user, acceptance, settings, sessions, mockCard] = await Promise.all([
      prisma.user.findUnique({
        where: {
          id: userId,
        },
      }),

      prisma.termsAcceptance.findUnique({
        where: {
          userId_termsVersion: {
            userId,
            termsVersion,
          },
        },
      }),

      prisma.userSettings.findUnique({
        where: {
          userId,
        },
      }),

      prisma.authSession.findMany({
        where: {
          userId,
        },
      }),

      prisma.mockPaymentCard.findUnique({
        where: {
          userId,
        },
      }),
    ]);

    expect(user).not.toBeNull();

    expect(acceptance).not.toBeNull();
    expect(acceptance?.source).toBe('REGISTRATION');

    expect(settings).not.toBeNull();
    expect(settings?.inAppNotificationsEnabled).toBe(true);

    expect(sessions).toHaveLength(1);
    expect(sessions[0].revokedAt).toBeNull();

    expect(mockCard).not.toBeNull();
    expect(mockCard?.status).toBe('ACTIVE');
    expect(mockCard?.last4).toMatch(/^[0-9]{4}$/);

    expect(mockCard?.expiryMonth).toBeGreaterThanOrEqual(1);
    expect(mockCard?.expiryMonth).toBeLessThanOrEqual(12);

    expect(mockCard?.expiryYear).toBeGreaterThanOrEqual(currentYear + 3);
    expect(mockCard?.expiryYear).toBeLessThanOrEqual(currentYear + 4);

    const cardResponse = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${body.data.tokens.accessToken}`)
      .expect(200);

    const cardBody = cardResponse.body as SuccessEnvelope<MockPaymentCardData>;

    expect(cardBody).toEqual({
      success: true,
      code: 'MOCK_PAYMENT_CARD_RETRIEVED',
      message: 'Mock payment card retrieved successfully.',
      data: {
        card: {
          mockCardId: mockCard?.id,
          status: 'ACTIVE',
          last4: mockCard?.last4,
          expiryMonth: mockCard?.expiryMonth,
          expiryYear: mockCard?.expiryYear,
          createdAt: mockCard?.createdAt.toISOString(),
        },
      },
    });

    expect(cardBody.data.card).not.toHaveProperty('cardNumber');
    expect(cardBody.data.card).not.toHaveProperty('cvv');
    expect(cardBody.data.card).not.toHaveProperty('cvc');
    expect(cardBody.data.card).not.toHaveProperty('pin');

    const walletResponse = await request(httpServer)
      .get('/api/wallet')
      .set('Authorization', `Bearer ${body.data.tokens.accessToken}`)
      .expect(200);

    const walletBody =
      walletResponse.body as SuccessEnvelope<WalletSummaryData>;

    expect(walletBody.success).toBe(true);
    expect(walletBody.data.currencyCode).toBe('JOD');

    expect(walletBody.data.lifetime).toEqual({
      totalBalance: 0,
      totalCredited: 0,
      totalDeducted: 0,
    });

    expect(walletBody.data.currentMonth).toMatchObject({
      rentalReceived: 0,
      rentalPaid: 0,
      jam3etePayouts: 0,
      jam3eteContributions: 0,
    });

    expect(walletBody.data.permissions).toEqual({
      canManageMockCard: true,
    });
  }, 30_000);
});
