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

interface RegisteredAuthData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
  };
}

interface TestAccount {
  id: string;
  accessToken: string;
}

interface NotificationListData {
  notifications: Array<{
    notificationId: string;
    module: string;
    type: string;
    title: string;
    message: string;
    createdAt: string;
    readAt: string | null;
    target: Record<string, unknown> | null;
  }>;
  unreadCount: number;
  hasMore: boolean;
  nextCursor: string | null;
}

interface MarkReadData {
  notificationId: string;
  readAt: string;
  unreadCount: number;
}

interface MarkAllData {
  readAt: string;
  unreadCount: number;
}

describe('Notifications (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let primary: TestAccount;
  let secondary: TestAccount;

  const termsVersion = `notifications-${randomUUID().slice(0, 8)}`;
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

    primary = await registerAccount('primary');
    secondary = await registerAccount('secondary');
  }, 30_000);

  beforeEach(async () => {
    await prisma.notification.deleteMany({
      where: {
        userId: {
          in: createdUserIds,
        },
      },
    });
  });

  afterAll(async () => {
    try {
      if (prisma && createdUserIds.length > 0) {
        await prisma.$transaction(async (transaction) => {
          await transaction.notification.deleteMany({
            where: {
              userId: {
                in: createdUserIds,
              },
            },
          });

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

  test('rejects notification reads without authentication', async () => {
    await request(httpServer)
      .get('/api/notifications?limit=20')
      .expect(401)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'AUTHENTICATION_REQUIRED',
        });
      });
  });

  test('returns newest-first cursor pages, global unread count, and target availability', async () => {
    const base = new Date('2026-09-02T10:00:00.000Z');

    const missingPaymentId = randomUUID();

    for (let index = 0; index < 23; index++) {
      const createdAt = new Date(base.getTime() - index * 60_000);

      const readAt =
        index % 5 === 0 ? new Date(createdAt.getTime() + 30_000) : null;

      await prisma.notification.create({
        data: {
          userId: primary.id,
          module:
            index === 0 ? 'SYSTEM' : index % 2 === 0 ? 'RENTALS' : 'JAM3ETE',
          type: index === 0 ? 'SYSTEM_UPDATE' : 'ASSOCIATION_UPDATE',
          title: `Notification ${index}`,
          message: `Synthetic notification ${index}.`,
          createdAt,
          readAt,
          ...(index === 1
            ? {
                target: {
                  create: {
                    type: 'ASSOCIATION_INVITATIONS',
                  },
                },
              }
            : index === 2
              ? {
                  target: {
                    create: {
                      type: 'PAYMENT_DETAILS',
                      paymentId: missingPaymentId,
                    },
                  },
                }
              : {}),
        },
      });
    }

    await prisma.notification.create({
      data: {
        userId: secondary.id,
        module: 'JAM3ETE',
        type: 'ASSOCIATION_UPDATE',
        title: 'Other user notification',
        message: 'This notification must stay private.',
      },
    });

    const firstResponse = await request(httpServer)
      .get('/api/notifications?limit=20')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const firstBody =
      firstResponse.body as SuccessEnvelope<NotificationListData>;

    expect(firstBody.code).toBe('NOTIFICATIONS_RETRIEVED');

    expect(firstBody.data.notifications).toHaveLength(20);

    expect(firstBody.data.hasMore).toBe(true);
    expect(firstBody.data.nextCursor).toEqual(expect.any(String));

    expect(firstBody.data.unreadCount).toBe(18);

    expect(firstBody.data.notifications[0].module).toBe('SYSTEM');

    expect(
      firstBody.data.notifications.some(
        (item) => item.title === 'Other user notification',
      ),
    ).toBe(false);

    const invitationTarget = firstBody.data.notifications.find(
      (item) => item.title === 'Notification 1',
    )?.target;

    expect(invitationTarget).toEqual({
      type: 'ASSOCIATION_INVITATIONS',
      available: true,
    });

    const stalePaymentTarget = firstBody.data.notifications.find(
      (item) => item.title === 'Notification 2',
    )?.target;

    expect(stalePaymentTarget).toEqual({
      type: 'PAYMENT_DETAILS',
      available: false,
      paymentId: missingPaymentId,
    });

    const secondResponse = await request(httpServer)
      .get(
        `/api/notifications?limit=20&cursor=${encodeURIComponent(
          firstBody.data.nextCursor!,
        )}`,
      )
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const secondBody =
      secondResponse.body as SuccessEnvelope<NotificationListData>;

    expect(secondBody.data.notifications).toHaveLength(3);

    expect(secondBody.data.hasMore).toBe(false);
    expect(secondBody.data.nextCursor).toBeNull();

    const ids = [
      ...firstBody.data.notifications,
      ...secondBody.data.notifications,
    ].map((item) => item.notificationId);

    expect(new Set(ids).size).toBe(23);
  });

  test('applies module filter while preserving global unread count', async () => {
    await createNotification(primary.id, 'RENTALS', null);

    await createNotification(primary.id, 'RENTALS', null);

    await createNotification(primary.id, 'SYSTEM', null);

    await createNotification(primary.id, 'JAM3ETE', new Date());

    const response = await request(httpServer)
      .get('/api/notifications?module=RENTALS&limit=20')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<NotificationListData>;

    expect(body.data.notifications).toHaveLength(2);

    expect(
      body.data.notifications.every((item) => item.module === 'RENTALS'),
    ).toBe(true);

    expect(body.data.unreadCount).toBe(3);
  });

  test('returns exact invalid-query contract errors', async () => {
    for (const path of [
      '/api/notifications?limit=19',
      '/api/notifications?module=SYSTEM&limit=20',
      '/api/notifications?limit=20&cursor=invalid',
      '/api/notifications?limit=20&extra=value',
    ]) {
      const response = await request(httpServer)
        .get(path)
        .set('Authorization', `Bearer ${primary.accessToken}`)
        .expect(400);

      expect(response.body).toMatchObject({
        success: false,
        code: 'INVALID_NOTIFICATION_QUERY',
      });
    }
  });

  test('marks one notification read idempotently and enforces ownership', async () => {
    const own = await createNotification(primary.id, 'JAM3ETE', null);

    const other = await createNotification(secondary.id, 'JAM3ETE', null);

    const firstResponse = await request(httpServer)
      .patch(`/api/notifications/${own.id}/read`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const firstBody = firstResponse.body as SuccessEnvelope<MarkReadData>;

    expect(firstBody).toMatchObject({
      success: true,
      code: 'NOTIFICATION_MARKED_READ',
      data: {
        notificationId: own.id,
        unreadCount: 0,
      },
    });

    expect(Date.parse(firstBody.data.readAt)).not.toBeNaN();

    const repeatedResponse = await request(httpServer)
      .patch(`/api/notifications/${own.id}/read`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const repeatedBody = repeatedResponse.body as SuccessEnvelope<MarkReadData>;

    expect(repeatedBody.data.readAt).toBe(firstBody.data.readAt);

    expect(repeatedBody.data.unreadCount).toBe(0);

    await request(httpServer)
      .patch(`/api/notifications/${other.id}/read`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(403)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'NOTIFICATION_READ_FORBIDDEN',
        });
      });

    await request(httpServer)
      .patch(`/api/notifications/${randomUUID()}/read`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(404)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'NOTIFICATION_NOT_FOUND',
        });
      });
  });

  test('marks all current-user notifications read without changing historical read timestamps or another user', async () => {
    const historicalReadAt = new Date('2026-09-02T08:00:00.000Z');

    await createNotification(primary.id, 'JAM3ETE', null);

    await createNotification(primary.id, 'RENTALS', null);

    const historical = await createNotification(
      primary.id,
      'WALLET',
      historicalReadAt,
    );

    await createNotification(secondary.id, 'SYSTEM', null);

    const response = await request(httpServer)
      .patch('/api/notifications/read-all')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<MarkAllData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ALL_NOTIFICATIONS_MARKED_READ',
      data: {
        unreadCount: 0,
      },
    });

    expect(Date.parse(body.data.readAt)).not.toBeNaN();

    expect(
      await prisma.notification.count({
        where: {
          userId: primary.id,
          readAt: null,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.notification.count({
        where: {
          userId: secondary.id,
          readAt: null,
        },
      }),
    ).toBe(1);

    const historicalAfter = await prisma.notification.findUniqueOrThrow({
      where: {
        id: historical.id,
      },
      select: {
        readAt: true,
      },
    });

    expect(historicalAfter.readAt?.toISOString()).toBe(
      historicalReadAt.toISOString(),
    );

    const repeatedResponse = await request(httpServer)
      .patch('/api/notifications/read-all')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const repeatedBody = repeatedResponse.body as SuccessEnvelope<MarkAllData>;

    expect(repeatedBody.data.unreadCount).toBe(0);
  });

  async function createNotification(
    userId: string,
    module: 'JAM3ETE' | 'RENTALS' | 'WALLET' | 'SYSTEM',
    readAt: Date | null,
  ) {
    return prisma.notification.create({
      data: {
        userId,
        module,
        type: module === 'SYSTEM' ? 'SYSTEM_UPDATE' : 'ASSOCIATION_UPDATE',
        title: `${module} notification`,
        message: 'Synthetic notification for E2E verification.',
        readAt,
      },
    });
  }

  async function registerAccount(label: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `notify_${label}_${suffix.slice(0, 6)}`
      .toLowerCase()
      .slice(0, 30);

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: `Notifications ${label} User`,
        username,
        mobileNumber: `+999${mobileDigits}`,
        email: `${label}-${suffix}@example.test`,
        password: 'NotificationsPassword123',
        confirmPassword: 'NotificationsPassword123',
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
