import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';
import { ADMIN_DASHBOARD_ASSOCIATION_STATUSES } from '../src/admin/admin-dashboard.types';

jest.setTimeout(60_000);

interface SuccessEnvelope<T> {
  success: boolean;
  code: string;
  message: string;
  data: T;
}

interface ErrorEnvelope {
  success: false;
  code: string;
  message: string;
  errors: unknown[];
}

interface RegisterData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
}

interface LoginData {
  user: {
    id: string;
    role: 'USER' | 'ADMIN';
    status: 'ACTIVE' | 'INACTIVE';
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
}

interface TestAccount {
  id: string;
  email: string;
  password: string;
  accessToken: string;
}

interface DashboardData {
  generatedAt: string;
  partial: boolean;
  unavailableSections: string[];

  users: {
    total: number;
    active: number;
    inactive: number;
  } | null;

  associations: {
    total: number;
    statuses: Array<{
      status: string;
      count: number;
    }>;
  } | null;

  transactions: {
    total: number;
    completed: number;
    pending: number;
    failed: number;
  } | null;

  recentActivity: Array<{
    id: string;
    kind: string;
    title: string;
    context: string;
    occurredAt: string;
    target: {
      type: string;
      id: string;
    };
  }> | null;
}

describe('DARRA Administration phase 9.3 dashboard (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  let admin: TestAccount;
  let regularUser: TestAccount;

  const createdEmails = new Set<string>();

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

    termsVersion = `admin-dashboard-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);
    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    admin = await createAccount('Dashboard Synthetic Administrator');
    regularUser = await createAccount('Dashboard Synthetic User');

    await prisma.user.update({
      where: {
        id: admin.id,
      },
      data: {
        role: 'ADMIN',
      },
    });

    admin = await login(admin);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        const emails = Array.from(createdEmails);

        const users = await prisma.user.findMany({
          where: {
            email: {
              in: emails,
            },
          },
          select: {
            id: true,
          },
        });

        const userIds = users.map((user) => user.id);

        await prisma.$transaction(async (transaction) => {
          await transaction.notification.deleteMany({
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

          await transaction.idempotencyRecord.deleteMany({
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

          await transaction.mockPaymentCard.deleteMany({
            where: {
              userId: {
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
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  it('returns backend-authoritative dashboard metrics to an active ADMIN', async () => {
    const response = await request(httpServer)
      .get('/api/admin/dashboard')
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<DashboardData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ADMIN_DASHBOARD_RETRIEVED');
    expect(body.data.partial).toBe(false);
    expect(body.data.unavailableSections).toEqual([]);

    const [totalUsers, activeUsers, inactiveUsers] = await Promise.all([
      prisma.user.count({
        where: {
          role: 'USER',
        },
      }),
      prisma.user.count({
        where: {
          role: 'USER',
          status: 'ACTIVE',
        },
      }),
      prisma.user.count({
        where: {
          role: 'USER',
          status: 'INACTIVE',
        },
      }),
    ]);

    expect(body.data.users).toEqual({
      total: totalUsers,
      active: activeUsers,
      inactive: inactiveUsers,
    });

    const expectedAssociationCounts = await Promise.all(
      ADMIN_DASHBOARD_ASSOCIATION_STATUSES.map((status) =>
        prisma.association.count({
          where: {
            status,
          },
        }),
      ),
    );

    const expectedAssociationTotal = expectedAssociationCounts.reduce(
      (sum, count) => sum + count,
      0,
    );

    expect(body.data.associations?.total).toBe(expectedAssociationTotal);
    expect(body.data.associations?.statuses).toEqual(
      ADMIN_DASHBOARD_ASSOCIATION_STATUSES.map((status, index) => ({
        status,
        count: expectedAssociationCounts[index],
      })),
    );

    const [
      totalTransactions,
      completedTransactions,
      pendingTransactions,
      failedTransactions,
    ] = await Promise.all([
      prisma.walletTransaction.count(),
      prisma.walletTransaction.count({
        where: {
          status: 'COMPLETED',
        },
      }),
      prisma.walletTransaction.count({
        where: {
          status: 'PENDING',
        },
      }),
      prisma.walletTransaction.count({
        where: {
          status: 'FAILED',
        },
      }),
    ]);

    expect(body.data.transactions).toEqual({
      total: totalTransactions,
      completed: completedTransactions,
      pending: pendingTransactions,
      failed: failedTransactions,
    });

    expect(Array.isArray(body.data.recentActivity)).toBe(true);
    expect(body.data.recentActivity!.length).toBeLessThanOrEqual(4);

    for (let index = 1; index < body.data.recentActivity!.length; index += 1) {
      const previous = new Date(
        body.data.recentActivity![index - 1].occurredAt,
      ).getTime();

      const current = new Date(
        body.data.recentActivity![index].occurredAt,
      ).getTime();

      expect(previous).toBeGreaterThanOrEqual(current);
    }

    expect(Number.isFinite(new Date(body.data.generatedAt).getTime())).toBe(
      true,
    );
  });

  it('rejects a normal USER from the administration dashboard', async () => {
    const response = await request(httpServer)
      .get('/api/admin/dashboard')
      .set('Authorization', `Bearer ${regularUser.accessToken}`)
      .expect(403);

    expectError(response, 403, 'ADMIN_ACCESS_FORBIDDEN');
  });

  it('requires authentication for the administration dashboard', async () => {
    const response = await request(httpServer)
      .get('/api/admin/dashboard')
      .expect(401);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(Array.isArray(body.errors)).toBe(true);
  });

  it('blocks an administrator after the account becomes inactive', async () => {
    await prisma.user.update({
      where: {
        id: admin.id,
      },
      data: {
        status: 'INACTIVE',
      },
    });

    try {
      const response = await request(httpServer)
        .get('/api/admin/dashboard')
        .set('Authorization', `Bearer ${admin.accessToken}`)
        .expect(401);

      const body = response.body as ErrorEnvelope;

      expect(body.success).toBe(false);
      expect(body.code).toBe('INVALID_ACCESS_TOKEN');
      expect(Array.isArray(body.errors)).toBe(true);
    } finally {
      await prisma.user.update({
        where: {
          id: admin.id,
        },
        data: {
          status: 'ACTIVE',
        },
      });
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `admin-dashboard-${suffix}@example.test`;
    const username = `admindash_${suffix.slice(0, 18)}`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const password = 'AdminDashboard2026!';

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
        username,
        email,
        mobileNumber: `+999${mobileDigits}`,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<RegisterData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ACCOUNT_CREATED');

    return {
      id: body.data.user.id,
      email,
      password,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function login(account: TestAccount): Promise<TestAccount> {
    const response = await request(httpServer)
      .post('/api/auth/login')
      .send({
        identifier: account.email,
        password: account.password,
        rememberMe: false,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<LoginData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('LOGIN_SUCCESS');
    expect(body.data.user.id).toBe(account.id);
    expect(body.data.user.role).toBe('ADMIN');
    expect(body.data.user.status).toBe('ACTIVE');

    return {
      ...account,
      accessToken: body.data.tokens.accessToken,
    };
  }

  function expectError(
    response: Response,
    expectedStatus: number,
    expectedCode: string,
  ): void {
    expect(response.status).toBe(expectedStatus);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(expectedCode);
    expect(Array.isArray(body.errors)).toBe(true);
  }
});
