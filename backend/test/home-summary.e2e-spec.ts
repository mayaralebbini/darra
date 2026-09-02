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

interface HomeSummaryData {
  displayName: string;
  activeJam3eteCycles: number;
  rentalPaymentsDueSoon: number;
  unreadNotifications: number;
}

describe('Home Summary (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let account: TestAccount;

  const termsVersion = `home-${randomUUID().slice(0, 8)}`;

  const createdUserIds = new Set<string>();
  const createdAssociationIds = new Set<string>();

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

    account = await registerAccount();
  }, 30_000);

  beforeEach(async () => {
    await prisma.notification.deleteMany({
      where: {
        userId: account.id,
      },
    });

    await prisma.payment.deleteMany({
      where: {
        userId: account.id,
      },
    });

    await prisma.rentalScheduleItem.deleteMany({
      where: {
        revision: {
          contract: {
            landlordId: account.id,
          },
        },
      },
    });

    await prisma.rentalContractRevision.deleteMany({
      where: {
        contract: {
          landlordId: account.id,
        },
      },
    });

    await prisma.rentalContract.deleteMany({
      where: {
        landlordId: account.id,
      },
    });

    await prisma.associationMember.deleteMany({
      where: {
        userId: account.id,
      },
    });

    if (createdAssociationIds.size > 0) {
      await prisma.association.deleteMany({
        where: {
          id: {
            in: [...createdAssociationIds],
          },
        },
      });

      createdAssociationIds.clear();
    }
  });

  afterAll(async () => {
    try {
      if (prisma && createdUserIds.size > 0) {
        const userIds = [...createdUserIds];

        await prisma.$transaction(async (transaction) => {
          await transaction.notification.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.paymentTimelineEvent.deleteMany({
            where: {
              payment: {
                userId: {
                  in: userIds,
                },
              },
            },
          });

          await transaction.walletTransaction.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.payment.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.rentalScheduleItem.deleteMany({
            where: {
              revision: {
                contract: {
                  landlordId: {
                    in: userIds,
                  },
                },
              },
            },
          });

          await transaction.rentalContractRevision.deleteMany({
            where: {
              contract: {
                landlordId: {
                  in: userIds,
                },
              },
            },
          });

          await transaction.rentalContract.deleteMany({
            where: {
              landlordId: {
                in: userIds,
              },
            },
          });

          await transaction.associationMember.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          if (createdAssociationIds.size > 0) {
            await transaction.association.deleteMany({
              where: {
                id: {
                  in: [...createdAssociationIds],
                },
              },
            });
          }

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

          await transaction.mockPaymentCard.deleteMany({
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

  test('requires authentication', async () => {
    await request(httpServer)
      .get('/api/home/summary')
      .expect(401)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'AUTHENTICATION_REQUIRED',
        });
      });
  });

  test('returns zero authoritative counts for an empty account', async () => {
    const response = await request(httpServer)
      .get('/api/home/summary')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<HomeSummaryData>;

    expect(body).toMatchObject({
      success: true,
      code: 'HOME_SUMMARY_RETRIEVED',
      data: {
        displayName: 'Home Summary User',
        activeJam3eteCycles: 0,
        rentalPaymentsDueSoon: 0,
        unreadNotifications: 0,
      },
    });
  });

  test('returns active Jam3ete, DUE rental payment, and unread notification counts', async () => {
    await seedAssociation('ACTIVE');
    await seedAssociation('OPEN_FOR_JOINING');

    await seedRentalPayment('DUE', 0, 0);
    await seedRentalPayment('SCHEDULED', 20, 20);
    await seedRentalPayment('OVERDUE', -10, -10);

    await prisma.notification.createMany({
      data: [
        {
          userId: account.id,
          module: 'SYSTEM',
          type: 'SYSTEM_UPDATE',
          title: 'Unread one',
          message: 'Synthetic unread notification one.',
        },
        {
          userId: account.id,
          module: 'SYSTEM',
          type: 'SYSTEM_UPDATE',
          title: 'Unread two',
          message: 'Synthetic unread notification two.',
        },
        {
          userId: account.id,
          module: 'SYSTEM',
          type: 'SYSTEM_UPDATE',
          title: 'Already read',
          message: 'Synthetic read notification.',
          readAt: new Date(),
        },
      ],
    });

    const response = await request(httpServer)
      .get('/api/home/summary')
      .set('Authorization', `Bearer ${account.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<HomeSummaryData>;

    expect(body.data).toEqual({
      displayName: 'Home Summary User',
      activeJam3eteCycles: 1,
      rentalPaymentsDueSoon: 1,
      unreadNotifications: 2,
    });
  });

  async function seedAssociation(
    status: 'ACTIVE' | 'OPEN_FOR_JOINING',
  ): Promise<void> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const association = await prisma.association.create({
      data: {
        displayId: `HOME-${suffix}`,
        ownerId: account.id,
        name: `Home ${status}`,
        visibility: 'PRIVATE',
        status,
        monthlyReceivingAmount: '200.00',
        monthlyContributionPerShare: '100.00',
        totalShares: 2,
        startDate: utcDate(-30),
        ownerReceivingTurn: 1,
        description: 'Synthetic home-summary Jam3ete.',
        conditions: 'Training-only conditions.',
      },
      select: {
        id: true,
      },
    });

    createdAssociationIds.add(association.id);

    await prisma.associationMember.create({
      data: {
        associationId: association.id,
        userId: account.id,
        role: 'OWNER',
        status: 'ACTIVE',
      },
    });
  }

  async function seedRentalPayment(
    status: 'DUE' | 'SCHEDULED' | 'OVERDUE',
    dueOffsetDays: number,
    periodOffsetDays: number,
  ): Promise<void> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `HOME-RNT-${suffix}`,
        landlordId: account.id,
        tenantId: account.id,
        status: 'ACTIVE',
      },
      select: {
        id: true,
      },
    });

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: account.id,
        contractName: `Home Rental ${status}`,
        startDate: utcDate(-30),
        endDate: utcDate(365),
        monthlyRent: '450.00',
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: '450.00',
        description: 'Synthetic rental used for home-summary verification.',
        terms: 'Training-only rental terms.',
        notes: '',
      },
      select: {
        id: true,
      },
    });

    const periodStart = utcDate(periodOffsetDays);
    const periodEnd = utcDate(periodOffsetDays + 29);
    const scheduledDate = utcDate(dueOffsetDays);

    const scheduleItem = await prisma.rentalScheduleItem.create({
      data: {
        revisionId: revision.id,
        sequence: 1,
        periodStart,
        periodEnd,
        scheduledDate,
        amount: '450.00',
        status,
      },
      select: {
        id: true,
      },
    });

    await prisma.payment.create({
      data: {
        userId: account.id,
        rentalScheduleItemId: scheduleItem.id,
        paymentNumber: `HOME-${status}-${randomUUID().replace(/-/g, '').slice(0, 16)}`,
        sourceModule: 'RENTALS',
        sourceObjectId: contract.id,
        sourceDisplayName: `Home Rental ${status}`,
        amount: '450.00',
        currencyCode: 'JOD',
        status,
        dueDate: scheduledDate,
        rentalPeriodStart: periodStart,
        rentalPeriodEnd: periodEnd,
        jam3eteCycleNumber: null,
        jam3eteShareNumber: null,
        paidAt: null,
      },
    });
  }

  async function registerAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Home Summary User',
        username: `home_${suffix.slice(0, 8)}`,
        mobileNumber: `+999${mobileDigits}`,
        email: `home-${suffix}@example.test`,
        password: 'HomeSummaryPassword123',
        confirmPassword: 'HomeSummaryPassword123',
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<RegisteredAuthData>;

    createdUserIds.add(body.data.user.id);

    return {
      id: body.data.user.id,
      accessToken: body.data.tokens.accessToken,
    };
  }

  function utcDate(offsetDays: number): Date {
    const now = new Date();

    return new Date(
      Date.UTC(
        now.getUTCFullYear(),
        now.getUTCMonth(),
        now.getUTCDate() + offsetDays,
      ),
    );
  }
});
