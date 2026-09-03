import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';
import { WalletObligationsService } from '../src/wallet/wallet-obligations.service';

jest.setTimeout(60_000);

interface SuccessEnvelope<T> {
  success: true;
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

interface TestAccount {
  id: string;
  email: string;
  accessToken: string;
}

interface WalletSummaryData {
  currencyCode: 'JOD';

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

interface WalletTransactionData {
  transactionId: string;
  paymentId: string | null;

  type:
    | 'RENTAL_RECEIVED'
    | 'RENTAL_PAID'
    | 'JAM3ETE_PAYOUT'
    | 'JAM3ETE_CONTRIBUTION';

  status: 'COMPLETED' | 'PENDING' | 'FAILED';

  title: string;

  sourceObjectId: string;
  sourceDisplayName: string;
  canOpenSource: boolean;

  amount: number;
  occurredAt: string;
}

interface WalletTransactionsData {
  transactions: WalletTransactionData[];
}

interface MockCardData {
  card: {
    mockCardId: string;
    status: string;
    last4: string;
    expiryMonth: number;
    expiryYear: number;
    createdAt: string;
  } | null;
}

describe('DARRA Wallet batch 8.1 read foundation (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];

  let prisma: PrismaService;

  let obligationsService: WalletObligationsService;

  let walletUser: TestAccount;
  let otherUser: TestAccount;

  let termsVersion: string;

  let rentalContractId: string;
  let rentalRevisionId: string;

  let associationId: string;

  let rentalScheduleItemOneId: string;
  let rentalScheduleItemTwoId: string;

  let jam3eteShareOneId: string;
  let jam3eteShareTwoId: string;

  let rentalPaymentId: string;
  let jam3eteDuePaymentId: string;
  let jam3etePaidPaymentId: string;

  const password = 'BatchEightOne123';

  const createdEmails = new Set<string>();

  const createdContractIds = new Set<string>();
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

    termsVersion = `batch81-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    obligationsService = app.get(WalletObligationsService);

    walletUser = await createAccount('Batch Eight One Wallet User');

    otherUser = await createAccount('Batch Eight One Other User');

    await seedRentalSource();
    await seedJam3eteSource();
    await seedWalletActivity();
  }, 30_000);

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const users = await prisma.user.findMany({
        where: {
          email: {
            in: Array.from(createdEmails),
          },
        },

        select: {
          id: true,
        },
      });

      const userIds = users.map((user) => user.id);

      const contractIds = Array.from(createdContractIds);

      const associationIds = Array.from(createdAssociationIds);

      const revisions = await prisma.rentalContractRevision.findMany({
        where: {
          contractId: {
            in: contractIds,
          },
        },

        select: {
          id: true,
        },
      });

      const revisionIds = revisions.map((revision) => revision.id);

      const payments = await prisma.payment.findMany({
        where: {
          userId: {
            in: userIds,
          },
        },

        select: {
          id: true,
        },
      });

      const paymentIds = payments.map((payment) => payment.id);

      await prisma.$transaction(async (transaction) => {
        await transaction.walletTransaction.deleteMany({
          where: {
            userId: {
              in: userIds,
            },
          },
        });

        await transaction.paymentTimelineEvent.deleteMany({
          where: {
            paymentId: {
              in: paymentIds,
            },
          },
        });

        await transaction.payment.deleteMany({
          where: {
            id: {
              in: paymentIds,
            },
          },
        });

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

        await transaction.rentalTenantReview.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalScheduleItem.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalPropertySnapshot.deleteMany({
          where: {
            revisionId: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalLinkRequest.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalTerminationRequest.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalContractHistoryEvent.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalContractCode.deleteMany({
          where: {
            contractId: {
              in: contractIds,
            },
          },
        });

        await transaction.rentalContractRevision.deleteMany({
          where: {
            id: {
              in: revisionIds,
            },
          },
        });

        await transaction.rentalContract.deleteMany({
          where: {
            id: {
              in: contractIds,
            },
          },
        });

        await transaction.associationReceivingTurn.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationShare.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationInvitation.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationJoinRequest.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationJoinCode.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.associationMember.deleteMany({
          where: {
            associationId: {
              in: associationIds,
            },
          },
        });

        await transaction.association.deleteMany({
          where: {
            id: {
              in: associationIds,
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
    } finally {
      if (app) {
        await app.close();
      }
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch81-${suffix}@example.test`;

    const username = `batch81_${suffix.slice(0, 18)}`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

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
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function seedRentalSource(): Promise<void> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `RNT-W81-${suffix}`,

        landlordId: otherUser.id,
        tenantId: walletUser.id,

        status: 'ACTIVE',
      },
    });

    rentalContractId = contract.id;

    createdContractIds.add(contract.id);

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,

        revisionNumber: 1,

        createdByUserId: otherUser.id,

        contractName: 'Wallet 8.1 Rental',

        startDate: new Date('2026-09-01T00:00:00.000Z'),

        endDate: new Date('2027-08-31T00:00:00.000Z'),

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 450,

        description: 'Synthetic rental source for Wallet batch 8.1.',

        terms: 'Simulated rental terms only.',

        notes: 'Wallet batch 8.1 source.',

        upfrontReceived: false,
        upfrontAmount: 0,

        upfrontFullMonthsCovered: 0,
        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2026-09-01T00:00:00.000Z'),
      },
    });

    rentalRevisionId = revision.id;

    const firstScheduleItem = await prisma.rentalScheduleItem.create({
      data: {
        revisionId: revision.id,

        sequence: 1,

        periodStart: new Date('2026-09-01T00:00:00.000Z'),

        periodEnd: new Date('2026-09-30T00:00:00.000Z'),

        scheduledDate: new Date('2026-09-01T00:00:00.000Z'),

        amount: 450,

        status: 'DUE',
      },
    });

    rentalScheduleItemOneId = firstScheduleItem.id;

    const secondScheduleItem = await prisma.rentalScheduleItem.create({
      data: {
        revisionId: revision.id,

        sequence: 2,

        periodStart: new Date('2026-10-01T00:00:00.000Z'),

        periodEnd: new Date('2026-10-31T00:00:00.000Z'),

        scheduledDate: new Date('2026-10-01T00:00:00.000Z'),

        amount: 450,

        status: 'SCHEDULED',
      },
    });

    rentalScheduleItemTwoId = secondScheduleItem.id;

    const payment = await prisma.payment.create({
      data: {
        userId: walletUser.id,

        rentalScheduleItemId: secondScheduleItem.id,

        paymentNumber: `W81-R-${randomUUID().replace(/-/g, '').slice(0, 16)}`,

        sourceModule: 'RENTALS',

        sourceObjectId: contract.id,

        sourceDisplayName: 'Wallet 8.1 Rental',

        amount: 450,

        currencyCode: 'JOD',

        status: 'DUE',

        dueDate: new Date('2026-10-01T00:00:00.000Z'),

        rentalPeriodStart: new Date('2026-10-01T00:00:00.000Z'),

        rentalPeriodEnd: new Date('2026-10-31T00:00:00.000Z'),
      },
    });

    rentalPaymentId = payment.id;
  }

  async function seedJam3eteSource(): Promise<void> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase();

    const association = await prisma.association.create({
      data: {
        displayId: `DR-W81-${suffix}`,

        ownerId: walletUser.id,

        name: 'Wallet 8.1 Family Circle',

        visibility: 'PRIVATE',

        status: 'ACTIVE',

        monthlyReceivingAmount: 200,

        monthlyContributionPerShare: 100,

        totalShares: 2,

        startDate: new Date('2026-09-05T00:00:00.000Z'),

        ownerReceivingTurn: 1,

        description: 'Synthetic Jam3ete source for Wallet batch 8.1.',

        conditions: 'Simulated contribution conditions only.',
      },
    });

    associationId = association.id;

    createdAssociationIds.add(association.id);

    const member = await prisma.associationMember.create({
      data: {
        associationId: association.id,

        userId: walletUser.id,

        role: 'OWNER',

        status: 'ACTIVE',
      },
    });

    const shareOne = await prisma.associationShare.create({
      data: {
        associationId: association.id,

        memberId: member.id,

        shareNumber: 1,

        status: 'ACTIVE',
      },
    });

    jam3eteShareOneId = shareOne.id;

    const shareTwo = await prisma.associationShare.create({
      data: {
        associationId: association.id,

        memberId: member.id,

        shareNumber: 2,

        status: 'ACTIVE',
      },
    });

    jam3eteShareTwoId = shareTwo.id;

    await prisma.associationReceivingTurn.create({
      data: {
        associationId: association.id,

        shareId: shareOne.id,

        turnNumber: 1,

        scheduledDate: new Date('2026-09-05T00:00:00.000Z'),

        ownerReserved: true,
      },
    });

    await prisma.associationReceivingTurn.create({
      data: {
        associationId: association.id,

        shareId: shareTwo.id,

        turnNumber: 2,

        scheduledDate: new Date('2026-10-05T00:00:00.000Z'),

        ownerReserved: false,
      },
    });

    const duePayment = await prisma.payment.create({
      data: {
        userId: walletUser.id,

        paymentNumber: `W81-J-D-${randomUUID().replace(/-/g, '').slice(0, 14)}`,

        sourceModule: 'JAM3ETE',

        sourceObjectId: association.id,

        sourceDisplayName: 'Wallet 8.1 Family Circle',

        amount: 100,

        currencyCode: 'JOD',

        status: 'DUE',

        dueDate: new Date('2026-09-05T00:00:00.000Z'),

        jam3eteCycleNumber: 1,
        jam3eteShareNumber: 1,
      },
    });

    jam3eteDuePaymentId = duePayment.id;

    const paidPayment = await prisma.payment.create({
      data: {
        userId: walletUser.id,

        paymentNumber: `W81-J-P-${randomUUID().replace(/-/g, '').slice(0, 14)}`,

        sourceModule: 'JAM3ETE',

        sourceObjectId: association.id,

        sourceDisplayName: 'Wallet 8.1 Family Circle',

        amount: 100,

        currencyCode: 'JOD',

        status: 'PAID',

        dueDate: new Date('2026-09-05T00:00:00.000Z'),

        jam3eteCycleNumber: 1,
        jam3eteShareNumber: 2,

        paidAt: new Date('2026-09-05T12:00:00.000Z'),
      },
    });

    jam3etePaidPaymentId = paidPayment.id;
  }

  async function seedWalletActivity(): Promise<void> {
    const now = new Date();

    const year = now.getUTCFullYear();
    const month = now.getUTCMonth();

    const currentMonthDate = (day: number): Date =>
      new Date(Date.UTC(year, month, day, 12, 0, 0, 0));

    const previousMonthDate = new Date(
      Date.UTC(year, month - 1, 15, 12, 0, 0, 0),
    );

    await prisma.walletTransaction.createMany({
      data: [
        {
          userId: walletUser.id,

          type: 'JAM3ETE_PAYOUT',

          status: 'FAILED',

          title: 'Historical Failed Jam3ete Payout',

          sourceObjectId: randomUUID(),

          sourceDisplayName: 'Unavailable Historical Circle',

          amount: 250,

          currencyCode: 'JOD',

          occurredAt: currentMonthDate(28),
        },

        {
          userId: walletUser.id,

          type: 'RENTAL_RECEIVED',

          status: 'COMPLETED',

          title: 'Rental Received',

          sourceObjectId: rentalContractId,

          sourceDisplayName: 'Wallet 8.1 Rental',

          amount: 1200,

          currencyCode: 'JOD',

          occurredAt: currentMonthDate(27),
        },

        {
          userId: walletUser.id,

          type: 'RENTAL_PAID',

          status: 'COMPLETED',

          title: 'Rental Paid',

          sourceObjectId: rentalContractId,

          sourceDisplayName: 'Wallet 8.1 Rental',

          amount: 450,

          currencyCode: 'JOD',

          occurredAt: currentMonthDate(26),
        },

        {
          userId: walletUser.id,

          type: 'JAM3ETE_PAYOUT',

          status: 'COMPLETED',

          title: 'Jam3ete Payout',

          sourceObjectId: associationId,

          sourceDisplayName: 'Wallet 8.1 Family Circle',

          amount: 1000,

          currencyCode: 'JOD',

          occurredAt: currentMonthDate(25),
        },

        {
          userId: walletUser.id,

          type: 'JAM3ETE_CONTRIBUTION',

          status: 'COMPLETED',

          title: 'Jam3ete Contribution',

          sourceObjectId: associationId,

          sourceDisplayName: 'Wallet 8.1 Family Circle',

          amount: 100,

          currencyCode: 'JOD',

          occurredAt: currentMonthDate(24),
        },

        {
          userId: walletUser.id,

          type: 'RENTAL_RECEIVED',

          status: 'COMPLETED',

          title: 'Previous Month Rental Received',

          sourceObjectId: rentalContractId,

          sourceDisplayName: 'Wallet 8.1 Rental',

          amount: 500,

          currencyCode: 'JOD',

          occurredAt: previousMonthDate,
        },
      ],
    });
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(code);

    expect(Array.isArray(body.errors)).toBe(true);
  }

  it('requires authentication for Wallet summary and transaction reads', async () => {
    const walletResponse = await request(httpServer).get('/api/wallet');

    expectError(walletResponse, 401, 'AUTHENTICATION_REQUIRED');

    const transactionResponse = await request(httpServer).get(
      '/api/transactions?limit=5',
    );

    expectError(transactionResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('returns the authoritative Wallet summary from completed ledger activity only', async () => {
    const response = await request(httpServer)
      .get('/api/wallet')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<WalletSummaryData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('WALLET_SUMMARY_RETRIEVED');

    expect(body.message).toBe('Wallet summary retrieved successfully.');

    const now = new Date();

    expect(body.data).toEqual({
      currencyCode: 'JOD',

      lifetime: {
        totalBalance: 2150,
        totalCredited: 2700,
        totalDeducted: 550,
      },

      currentMonth: {
        year: now.getUTCFullYear(),
        month: now.getUTCMonth() + 1,

        rentalReceived: 1200,
        rentalPaid: 450,

        jam3etePayouts: 1000,
        jam3eteContributions: 100,
      },

      permissions: {
        canManageMockCard: true,
      },
    });
  });

  it('returns the latest five Wallet transactions and preserves current source traceability', async () => {
    const response = await request(httpServer)
      .get('/api/transactions?limit=5')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<WalletTransactionsData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('WALLET_TRANSACTIONS_RETRIEVED');

    expect(body.data.transactions).toHaveLength(5);

    expect(
      body.data.transactions.map((transaction) => transaction.type),
    ).toEqual([
      'JAM3ETE_PAYOUT',
      'RENTAL_RECEIVED',
      'RENTAL_PAID',
      'JAM3ETE_PAYOUT',
      'JAM3ETE_CONTRIBUTION',
    ]);

    expect(body.data.transactions[0]).toMatchObject({
      status: 'FAILED',

      title: 'Historical Failed Jam3ete Payout',

      sourceDisplayName: 'Unavailable Historical Circle',

      canOpenSource: false,

      amount: 250,
    });

    expect(body.data.transactions[1]).toMatchObject({
      type: 'RENTAL_RECEIVED',

      status: 'COMPLETED',

      sourceObjectId: rentalContractId,

      sourceDisplayName: 'Wallet 8.1 Rental',

      canOpenSource: true,

      amount: 1200,
    });

    expect(body.data.transactions[3]).toMatchObject({
      type: 'JAM3ETE_PAYOUT',

      status: 'COMPLETED',

      sourceObjectId: associationId,

      sourceDisplayName: 'Wallet 8.1 Family Circle',

      canOpenSource: true,

      amount: 1000,
    });

    for (let index = 1; index < body.data.transactions.length; index++) {
      const previous = new Date(
        body.data.transactions[index - 1].occurredAt,
      ).getTime();

      const current = new Date(
        body.data.transactions[index].occurredAt,
      ).getTime();

      expect(previous).toBeGreaterThanOrEqual(current);
    }

    const limitedResponse = await request(httpServer)
      .get('/api/transactions?limit=2')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const limitedBody =
      limitedResponse.body as SuccessEnvelope<WalletTransactionsData>;

    expect(limitedBody.data.transactions).toHaveLength(2);
  });

  it('rejects invalid recent-transaction limits using the stable query error', async () => {
    for (const limit of ['0', '-1', 'abc', '1.5', '21']) {
      const response = await request(httpServer)
        .get(`/api/transactions?limit=${encodeURIComponent(limit)}`)
        .set('Authorization', `Bearer ${walletUser.accessToken}`);

      expectError(response, 400, 'INVALID_TRANSACTION_QUERY');
    }
  });

  it('keeps the existing synthetic mock-card boundary independent from Wallet ledger balances', async () => {
    const initialWalletCount = await prisma.walletTransaction.count({
      where: {
        userId: walletUser.id,
      },
    });

    const initialPaymentCount = await prisma.payment.count({
      where: {
        userId: walletUser.id,
      },
    });

    await prisma.mockPaymentCard.delete({
      where: {
        userId: walletUser.id,
      },
    });

    const emptyResponse = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const emptyBody = emptyResponse.body as SuccessEnvelope<MockCardData>;

    expect(emptyBody.data.card).toBeNull();

    const createResponse = await request(httpServer)
      .post('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .send({})
      .expect(201);

    const createBody = createResponse.body as SuccessEnvelope<MockCardData>;

    expect(createBody.code).toBe('MOCK_PAYMENT_CARD_CREATED');

    expect(createBody.data.card).not.toBeNull();

    expect(createBody.data.card?.last4).toMatch(/^\d{4}$/);

    const readResponse = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const readBody = readResponse.body as SuccessEnvelope<MockCardData>;

    expect(readBody.data.card).toEqual(createBody.data.card);

    await request(httpServer)
      .delete('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const afterRemoveResponse = await request(httpServer)
      .get('/api/users/me/mock-payment-card')
      .set('Authorization', `Bearer ${walletUser.accessToken}`)
      .expect(200);

    const afterRemoveBody =
      afterRemoveResponse.body as SuccessEnvelope<MockCardData>;

    expect(afterRemoveBody.data.card).toBeNull();

    expect(
      await prisma.walletTransaction.count({
        where: {
          userId: walletUser.id,
        },
      }),
    ).toBe(initialWalletCount);

    expect(
      await prisma.payment.count({
        where: {
          userId: walletUser.id,
        },
      }),
    ).toBe(initialPaymentCount);
  });

  it('reads authoritative Rental obligations from RentalScheduleItem and preserves an existing Payment reference', async () => {
    const obligations = await obligationsService.getSourceObligations(
      walletUser.id,
    );

    expect(obligations.rental).toHaveLength(2);

    const first = obligations.rental.find((item) => item.sequence === 1);

    const second = obligations.rental.find((item) => item.sequence === 2);

    expect(first).toMatchObject({
      sourceModule: 'RENTALS',

      contractId: rentalContractId,

      sourceDisplayName: 'Wallet 8.1 Rental',

      contractStatus: 'ACTIVE',

      scheduleItemId: rentalScheduleItemOneId,

      sequence: 1,

      amount: 450,

      scheduleStatus: 'DUE',

      payment: null,
    });

    expect(second).toMatchObject({
      sourceModule: 'RENTALS',

      contractId: rentalContractId,

      scheduleItemId: rentalScheduleItemTwoId,

      sequence: 2,

      amount: 450,

      scheduleStatus: 'SCHEDULED',

      payment: {
        paymentId: rentalPaymentId,

        status: 'DUE',

        amount: 450,
      },
    });

    expect(rentalRevisionId).toEqual(expect.any(String));
  });

  it('reads one Jam3ete contribution obligation per share per cycle and excludes a persisted PAID contribution', async () => {
    const obligations = await obligationsService.getSourceObligations(
      walletUser.id,
    );

    expect(obligations.jam3ete).toHaveLength(3);

    const dueContribution = obligations.jam3ete.find(
      (item) => item.shareNumber === 1 && item.cycleNumber === 1,
    );

    expect(dueContribution).toMatchObject({
      sourceModule: 'JAM3ETE',

      associationId,

      sourceDisplayName: 'Wallet 8.1 Family Circle',

      associationStatus: 'ACTIVE',

      shareId: jam3eteShareOneId,

      shareNumber: 1,

      cycleNumber: 1,

      amount: 100,

      payment: {
        paymentId: jam3eteDuePaymentId,

        status: 'DUE',

        amount: 100,
      },
    });

    expect(
      obligations.jam3ete.some(
        (item) =>
          item.shareId === jam3eteShareTwoId &&
          item.shareNumber === 2 &&
          item.cycleNumber === 1,
      ),
    ).toBe(false);

    expect(
      obligations.jam3ete.some(
        (item) =>
          item.shareId === jam3eteShareTwoId &&
          item.shareNumber === 2 &&
          item.cycleNumber === 2 &&
          item.payment === null,
      ),
    ).toBe(true);

    expect(jam3etePaidPaymentId).toEqual(expect.any(String));
  });

  it('does not create Payment, PaymentTimelineEvent, or WalletTransaction records while reading source obligations', async () => {
    const beforePayments = await prisma.payment.findMany({
      where: {
        userId: walletUser.id,
      },

      select: {
        id: true,
      },
    });

    const beforePaymentIds = beforePayments.map((payment) => payment.id);

    const beforeTimelineCount = await prisma.paymentTimelineEvent.count({
      where: {
        paymentId: {
          in: beforePaymentIds,
        },
      },
    });

    const beforeTransactionCount = await prisma.walletTransaction.count({
      where: {
        userId: walletUser.id,
      },
    });

    await obligationsService.getSourceObligations(walletUser.id);

    const afterPayments = await prisma.payment.findMany({
      where: {
        userId: walletUser.id,
      },

      select: {
        id: true,
      },
    });

    const afterPaymentIds = afterPayments.map((payment) => payment.id);

    const afterTimelineCount = await prisma.paymentTimelineEvent.count({
      where: {
        paymentId: {
          in: afterPaymentIds,
        },
      },
    });

    const afterTransactionCount = await prisma.walletTransaction.count({
      where: {
        userId: walletUser.id,
      },
    });

    expect(afterPaymentIds.sort()).toEqual(beforePaymentIds.sort());

    expect(afterTimelineCount).toBe(beforeTimelineCount);

    expect(afterTransactionCount).toBe(beforeTransactionCount);
  });
});
