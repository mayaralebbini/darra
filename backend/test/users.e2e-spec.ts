import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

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

interface AuthData {
  user: {
    id: string;
  };
  tokens: AuthTokens;
}

interface TestAccount {
  id: string;
  email: string;
  accessToken: string;
}

interface SettingsData {
  languageCode: string;
  inAppNotificationsEnabled: boolean;
  permissions: {
    canUpdateNotificationPreference: boolean;
  };
}

interface MockCard {
  mockCardId: string;
  status: string;
  last4: string;
  expiryMonth: number;
  expiryYear: number;
  createdAt: string;
}

interface MockCardData {
  card: MockCard | null;
}

describe('DARRA users batch 5 (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const createdEmails: string[] = [];
  const password = 'BatchFive123';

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

    termsVersion = `batch5-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        await prisma.$transaction(async (transaction) => {
          const users = await transaction.user.findMany({
            where: {
              email: {
                in: createdEmails,
              },
            },
            select: {
              id: true,
            },
          });

          const userIds = users.map((user) => user.id);

          await transaction.mockPaymentCard.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.passwordRecoveryContext.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.auditEvent.deleteMany({
            where: {
              actorUserId: {
                in: userIds,
              },
            },
          });

          await transaction.authSession.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.termsAcceptance.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.userSettings.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.user.deleteMany({
            where: {
              id: {
                in: userIds,
              },
            },
          });
        });

        expect(
          await prisma.user.count({
            where: {
              email: {
                in: createdEmails,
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

  async function createAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch5-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    createdEmails.push(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Batch Five Synthetic User',
        username: `batch5_${suffix.slice(0, 20)}`,
        email,
        mobileNumber,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<AuthData>;

    expect(body.code).toBe('ACCOUNT_CREATED');

    return {
      id: body.data.user.id,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  function bearer(account: TestAccount): string {
    return `Bearer ${account.accessToken}`;
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);
    expect(response.body).toMatchObject({
      success: false,
      code,
      errors: [],
    });
  }

  it('protects every batch 5 endpoint with the session-aware access guard', async () => {
    const calls = [
      request(httpServer).get('/api/users/me/settings'),
      request(httpServer)
        .patch('/api/users/me/settings')
        .send({ inAppNotificationsEnabled: false }),
      request(httpServer).get('/api/users/me/mock-payment-card'),
      request(httpServer).post('/api/users/me/mock-payment-card').send({}),
      request(httpServer).delete('/api/users/me/mock-payment-card'),
    ];

    const responses = await Promise.all(calls);

    for (const response of responses) {
      expectError(response, 401, 'AUTHENTICATION_REQUIRED');
    }
  });

  it('returns the default English settings created during registration', async () => {
    const account = await createAccount();

    const response = await request(httpServer)
      .get('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .expect(200);

    const body = response.body as SuccessEnvelope<SettingsData>;

    expect(body).toEqual({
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
  });

  it('updates and persists the in-app notification preference', async () => {
    const account = await createAccount();

    const update = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .send({
        inAppNotificationsEnabled: false,
      })
      .expect(200);

    expect(update.body).toEqual({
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

    const stored = await prisma.userSettings.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    expect(stored.inAppNotificationsEnabled).toBe(false);

    const read = await request(httpServer)
      .get('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .expect(200);

    expect(
      (read.body as SuccessEnvelope<SettingsData>).data
        .inAppNotificationsEnabled,
    ).toBe(false);

    await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .send({
        inAppNotificationsEnabled: true,
      })
      .expect(200);

    expect(
      (
        await prisma.userSettings.findUniqueOrThrow({
          where: {
            userId: account.id,
          },
        })
      ).inAppNotificationsEnabled,
    ).toBe(true);
  });

  it('rejects invalid and non-whitelisted settings fields without changing stored settings', async () => {
    const account = await createAccount();

    const extraField = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .send({
        inAppNotificationsEnabled: false,
        languageCode: 'ar',
      });

    expect(extraField.status).toBe(400);

    expect((extraField.body as { success: boolean }).success).toBe(false);

    const invalidType = await request(httpServer)
      .patch('/api/users/me/settings')
      .set('Authorization', bearer(account))
      .send({
        inAppNotificationsEnabled: 'false',
      });

    expect(invalidType.status).toBe(422);
    expect((invalidType.body as { success: boolean }).success).toBe(false);
    const stored = await prisma.userSettings.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    expect(stored.inAppNotificationsEnabled).toBe(true);
  });

  it('returns SETTINGS_UNAVAILABLE when the settings record is missing', async () => {
    const account = await createAccount();

    await prisma.userSettings.delete({
      where: {
        userId: account.id,
      },
    });

    const response = await request(httpServer)
      .get('/api/users/me/settings')
      .set('Authorization', bearer(account));

    expectError(response, 503, 'SETTINGS_UNAVAILABLE');
  });

  it('returns the backend-provisioned synthetic mock card after registration', async () => {
    const account = await createAccount();

    const response = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    const body = response.body as SuccessEnvelope<MockCardData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('MOCK_PAYMENT_CARD_RETRIEVED');
    expect(body.message).toBe('Mock payment card retrieved successfully.');
    expect(body.data.card).not.toBeNull();

    const card = body.data.card!;

    expect(card.mockCardId).toEqual(expect.any(String));
    expect(card.status).toBe('ACTIVE');
    expect(card.last4).toMatch(/^[0-9]{4}$/);
    expect(card.expiryMonth).toBeGreaterThanOrEqual(1);
    expect(card.expiryMonth).toBeLessThanOrEqual(12);
    expect(card.expiryYear).toBe(new Date().getUTCFullYear() + 3);
    expect(Date.parse(card.createdAt)).not.toBeNaN();

    const stored = await prisma.mockPaymentCard.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    expect(stored.id).toBe(card.mockCardId);
    expect(stored.status).toBe('ACTIVE');
    expect(stored.last4.trim()).toBe(card.last4);
    expect(stored.expiryMonth).toBe(card.expiryMonth);
    expect(stored.expiryYear).toBe(card.expiryYear);
  });

  it('rejects client-supplied payment card fields without changing the provisioned card', async () => {
    const account = await createAccount();

    const before = await prisma.mockPaymentCard.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    const response = await request(httpServer)
      .post('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .send({
        cardNumber: '4111111111111111',
        cvv: '123',
        last4: '1111',
      });

    expect(response.status).toBe(400);
    expect((response.body as { success: boolean }).success).toBe(false);

    const after = await prisma.mockPaymentCard.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    expect(after.id).toBe(before.id);
    expect(after.last4).toBe(before.last4);
    expect(after.expiryMonth).toBe(before.expiryMonth);
    expect(after.expiryYear).toBe(before.expiryYear);

    expect(
      await prisma.mockPaymentCard.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(1);
  });

  it('creates and retrieves one backend-generated synthetic mock card', async () => {
    const account = await createAccount();

    await prisma.mockPaymentCard.delete({
      where: {
        userId: account.id,
      },
    });

    const response = await request(httpServer)
      .post('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .send({})
      .expect(201);

    const body = response.body as SuccessEnvelope<MockCardData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('MOCK_PAYMENT_CARD_CREATED');
    expect(body.message).toBe('Mock payment card created successfully.');

    expect(body.data.card).not.toBeNull();

    const card = body.data.card!;

    expect(card.mockCardId).toEqual(expect.any(String));
    expect(card.status).toBe('ACTIVE');
    expect(card.last4).toMatch(/^[0-9]{4}$/);
    expect(card.expiryMonth).toBeGreaterThanOrEqual(1);
    expect(card.expiryMonth).toBeLessThanOrEqual(12);
    expect(card.expiryYear).toBe(new Date().getUTCFullYear() + 3);
    expect(Date.parse(card.createdAt)).not.toBeNaN();

    const stored = await prisma.mockPaymentCard.findUniqueOrThrow({
      where: {
        userId: account.id,
      },
    });

    expect(stored.id).toBe(card.mockCardId);
    expect(stored.status).toBe('ACTIVE');
    expect(stored.last4.trim()).toBe(card.last4);
    expect(stored.expiryMonth).toBe(card.expiryMonth);
    expect(stored.expiryYear).toBe(card.expiryYear);

    const read = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    expect(read.body).toEqual({
      success: true,
      code: 'MOCK_PAYMENT_CARD_RETRIEVED',
      message: 'Mock payment card retrieved successfully.',
      data: body.data,
    });
  });

  it('rejects a second mock card creation for the same user', async () => {
    const account = await createAccount();

    const duplicate = await request(httpServer)
      .post('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .send({});

    expectError(duplicate, 409, 'MOCK_PAYMENT_CARD_ALREADY_EXISTS');

    expect(
      await prisma.mockPaymentCard.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(1);
  });

  it('allows only one concurrent mock card creation', async () => {
    const account = await createAccount();

    await prisma.mockPaymentCard.delete({
      where: {
        userId: account.id,
      },
    });

    const create = () =>
      request(httpServer)
        .post('/api/users/me/mock-payment-card')
        .set('Authorization', bearer(account))
        .send({});

    const responses = await Promise.all([create(), create()]);

    expect(responses.map((response) => response.status).sort()).toEqual([
      201, 409,
    ]);

    const loser = responses.find((response) => response.status === 409);

    expect(loser).toBeDefined();
    expectError(loser!, 409, 'MOCK_PAYMENT_CARD_ALREADY_EXISTS');

    expect(
      await prisma.mockPaymentCard.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(1);
  });

  it('removes the mock card without creating a replacement or side effect', async () => {
    const account = await createAccount();

    const current = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    const card = (current.body as SuccessEnvelope<MockCardData>).data.card!;

    expect(card).not.toBeNull();

    const paymentsBefore = await prisma.payment.count({
      where: {
        userId: account.id,
      },
    });

    const walletTransactionsBefore = await prisma.walletTransaction.count({
      where: {
        userId: account.id,
      },
    });

    const removed = await request(httpServer)
      .delete('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    expect(removed.body).toEqual({
      success: true,
      code: 'MOCK_PAYMENT_CARD_REMOVED',
      message: 'Mock payment card removed successfully.',
      data: {
        mockCardId: card.mockCardId,
      },
    });

    expect(
      await prisma.mockPaymentCard.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.payment.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(paymentsBefore);

    expect(
      await prisma.walletTransaction.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(walletTransactionsBefore);

    const read = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    expect((read.body as SuccessEnvelope<MockCardData>).data.card).toBeNull();
  });

  it('rejects removal when the mock card was already removed', async () => {
    const account = await createAccount();

    await request(httpServer)
      .delete('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account))
      .expect(200);

    const second = await request(httpServer)
      .delete('/api/users/me/mock-payment-card')
      .set('Authorization', bearer(account));

    expectError(second, 409, 'MOCK_PAYMENT_CARD_ALREADY_REMOVED');
  });

  it('allows only one concurrent mock card removal', async () => {
    const account = await createAccount();

    const remove = () =>
      request(httpServer)
        .delete('/api/users/me/mock-payment-card')
        .set('Authorization', bearer(account));

    const responses = await Promise.all([remove(), remove()]);

    expect(responses.map((response) => response.status).sort()).toEqual([
      200, 409,
    ]);

    const loser = responses.find((response) => response.status === 409);

    expect(loser).toBeDefined();
    expectError(loser!, 409, 'MOCK_PAYMENT_CARD_ALREADY_REMOVED');

    expect(
      await prisma.mockPaymentCard.count({
        where: {
          userId: account.id,
        },
      }),
    ).toBe(0);
  });
});
