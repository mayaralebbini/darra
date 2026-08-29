import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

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

interface TestAccount {
  id: string;
  email: string;
  accessToken: string;
}

interface TransactionData {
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

interface PagedTransactionsData {
  transactions: TransactionData[];
  hasMore: boolean;
  nextCursor: string | null;
}

interface RecentTransactionsData {
  transactions: TransactionData[];
}

interface FilterOptionsData {
  jam3eteSources: Array<{
    sourceObjectId: string;
    module: 'JAM3ETE';
    displayName: string;
  }>;
  rentalSources: Array<{
    sourceObjectId: string;
    module: 'RENTALS';
    displayName: string;
  }>;
}

interface TransactionDetailData extends TransactionData {
  currencyCode: 'JOD';
}

interface PaymentData {
  paymentId: string;
  paymentNumber: string;
  source: {
    module: 'RENTALS' | 'JAM3ETE';
    objectId: string;
    displayName: string;
    canOpen: boolean;
  };
  amount: number;
  currencyCode: 'JOD';
  status:
    | 'SCHEDULED'
    | 'DUE'
    | 'PROCESSING'
    | 'PAID'
    | 'FAILED'
    | 'RETRYING'
    | 'OVERDUE';
  dueDate: string;
  coverage:
    | {
        periodStart: string;
        periodEnd: string;
      }
    | {
        cycleNumber: number;
        shareNumber: number;
      };
  paidAt: string | null;
  transactionId: string | null;
  timeline: Array<{
    status:
      | 'SCHEDULED'
      | 'DUE'
      | 'PROCESSING'
      | 'PAID'
      | 'FAILED'
      | 'RETRYING'
      | 'OVERDUE';
    occurredAt: string;
  }>;
}

interface SeedRental {
  contractId: string;
  revisionId: string;
  scheduleItemId: string;
}

interface SeedAssociation {
  associationId: string;
}

describe('DARRA Wallet phase 8.3 full ledger/payment read surface (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  let primary: TestAccount;
  let landlord: TestAccount;
  let jamOwner: TestAccount;
  let jamMember: TestAccount;
  let outsider: TestAccount;

  let rental: SeedRental;
  let publicAssociation: SeedAssociation;
  let privateAssociation: SeedAssociation;

  let rentalPaymentId: string;
  let rentalPaymentTransactionId: string;
  let jam3etePaymentId: string;
  let jam3etePaymentTransactionId: string;

  let boundaryStartTransactionId: string;
  let boundaryMidTransactionId: string;
  let boundaryBeforeTransactionId: string;
  let boundaryAfterTransactionId: string;
  let historicalTransactionId: string;
  let historicalSourceId: string;

  const password = 'PhaseEightThree123';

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

    termsVersion = `wallet-8-3-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);
    config.set('DARRA_TIMEZONE', 'Asia/Amman');

    configureApplication(app, config);
    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    primary = await createAccount('Phase 8.3 Primary');
    landlord = await createAccount('Phase 8.3 Landlord');
    jamOwner = await createAccount('Phase 8.3 Jam3ete Owner');
    jamMember = await createAccount('Phase 8.3 Jam3ete Member');
    outsider = await createAccount('Phase 8.3 Outsider');

    rental = await seedRental(landlord.id, primary.id, 'Phase 8.3 Rental');

    publicAssociation = await seedAssociation({
      ownerId: jamOwner.id,
      name: 'Phase 8.3 Public Circle',
      visibility: 'PUBLIC',
    });

    await prisma.associationMember.create({
      data: {
        associationId: publicAssociation.associationId,
        userId: primary.id,
        role: 'MEMBER',
        status: 'ACTIVE',
      },
    });

    privateAssociation = await seedAssociation({
      ownerId: jamOwner.id,
      name: 'Phase 8.3 Private Circle',
      visibility: 'PRIVATE',
    });

    await prisma.associationMember.create({
      data: {
        associationId: privateAssociation.associationId,
        userId: jamMember.id,
        role: 'MEMBER',
        status: 'ACTIVE',
      },
    });

    await seedPrimaryLedger();
    await seedPayments();
  }, 30_000);

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const emails = Array.from(createdEmails);
      const contractIds = Array.from(createdContractIds);
      const associationIds = Array.from(createdAssociationIds);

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

        await transaction.walletTransaction.deleteMany({
          where: {
            OR: [
              {
                userId: {
                  in: userIds,
                },
              },
              {
                sourceObjectId: {
                  in: [...contractIds, ...associationIds],
                },
              },
            ],
          },
        });

        const payments = await transaction.payment.findMany({
          where: {
            OR: [
              {
                userId: {
                  in: userIds,
                },
              },
              {
                sourceObjectId: {
                  in: [...contractIds, ...associationIds],
                },
              },
            ],
          },
          select: {
            id: true,
          },
        });

        const paymentIds = payments.map((payment) => payment.id);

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

        await transaction.rentalTerminationRequest.deleteMany({
          where: {
            contractId: {
              in: contractIds,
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
  }, 30_000);

  it('requires authentication for all phase 8.3 protected read endpoints', async () => {
    const transactionId = await firstPrimaryTransactionId();

    await request(httpServer)
      .get('/api/transactions/filter-options')
      .expect(401);

    await request(httpServer)
      .get('/api/transactions')
      .query({ limit: 5 })
      .expect(401);

    await request(httpServer)
      .get(`/api/transactions/${transactionId}`)
      .expect(401);

    await request(httpServer)
      .get(`/api/payments/${rentalPaymentId}`)
      .expect(401);
  });

  it('returns deduplicated authenticated source filter options from the current user ledger history', async () => {
    const response = await request(httpServer)
      .get('/api/transactions/filter-options')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<FilterOptionsData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('WALLET_TRANSACTION_FILTER_OPTIONS_RETRIEVED');

    expect(body.data.jam3eteSources).toEqual(
      expect.arrayContaining([
        {
          sourceObjectId: publicAssociation.associationId,
          module: 'JAM3ETE',
          displayName: 'Phase 8.3 Public Circle',
        },
      ]),
    );

    expect(body.data.rentalSources).toEqual(
      expect.arrayContaining([
        {
          sourceObjectId: rental.contractId,
          module: 'RENTALS',
          displayName: 'Phase 8.3 Rental',
        },
        {
          sourceObjectId: historicalSourceId,
          module: 'RENTALS',
          displayName: 'Historical Removed Rental',
        },
      ]),
    );

    const rentalSourceIds = body.data.rentalSources.map(
      (source) => source.sourceObjectId,
    );

    expect(
      rentalSourceIds.filter((id) => id === rental.contractId),
    ).toHaveLength(1);
  });

  it('preserves MOB-08 limit=5 behavior with newest-first user-owned records', async () => {
    const expected = await prisma.walletTransaction.findMany({
      where: {
        userId: primary.id,
      },
      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      take: 5,
      select: {
        id: true,
      },
    });

    const response = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({ limit: 5 })
      .expect(200);

    const body = response.body as SuccessEnvelope<RecentTransactionsData>;

    expect(body.code).toBe('WALLET_TRANSACTIONS_RETRIEVED');
    expect(body.data.transactions).toHaveLength(5);
    expect(
      body.data.transactions.map((transaction) => transaction.transactionId),
    ).toEqual(expected.map((transaction) => transaction.id));

    for (const transaction of body.data.transactions) {
      expect(transaction.amount).toBeGreaterThan(0);
      expect(transaction.sourceObjectId).toBeTruthy();
      expect(transaction.sourceDisplayName).toBeTruthy();
      expect(transaction.title).toBeTruthy();
    }
  });

  it('preserves the batch 8.1 flexible recent limit contract and default five-record behavior', async () => {
    const defaultResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const defaultBody =
      defaultResponse.body as SuccessEnvelope<RecentTransactionsData>;

    expect(defaultBody.data.transactions).toHaveLength(5);

    const limitedResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({ limit: 2 })
      .expect(200);

    const limitedBody =
      limitedResponse.body as SuccessEnvelope<RecentTransactionsData>;

    expect(limitedBody.data.transactions).toHaveLength(2);

    const tenResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({ limit: 10 })
      .expect(200);

    const tenBody = tenResponse.body as SuccessEnvelope<RecentTransactionsData>;

    expect(tenBody.data.transactions).toHaveLength(10);
  });

  it('rejects unsupported MOB-08/MOB-09 query combinations with stable validation errors', async () => {
    const cases: Array<Record<string, string | number>> = [
      { limit: 0 },
      { limit: 21 },
      { limit: '1.5' },
      { limit: 5, module: 'RENTALS' },
      { limit: 20, sourceObjectId: rental.contractId },
      { limit: 20, search: 'rent' },
      { limit: 20, from: '2026-08-30', to: '2026-08-29' },
    ];

    for (const query of cases) {
      const response = await request(httpServer)
        .get('/api/transactions')
        .set('Authorization', `Bearer ${primary.accessToken}`)
        .query(query);

      expectError(response, 400, 'INVALID_TRANSACTION_QUERY');
    }
  });

  it('applies module, direction, status, source, and inclusive Asia/Amman date filters exactly', async () => {
    const response = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({
        module: 'RENTALS',
        direction: 'DEBIT',
        status: 'FAILED',
        sourceObjectId: rental.contractId,
        from: '2026-08-29',
        to: '2026-08-29',
        limit: 20,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<PagedTransactionsData>;

    expect(body.data.hasMore).toBe(false);
    expect(body.data.nextCursor).toBeNull();

    const ids = body.data.transactions.map(
      (transaction) => transaction.transactionId,
    );

    expect(ids).toEqual([boundaryMidTransactionId, boundaryStartTransactionId]);

    expect(ids).not.toContain(boundaryBeforeTransactionId);
    expect(ids).not.toContain(boundaryAfterTransactionId);

    for (const transaction of body.data.transactions) {
      expect(transaction.type).toBe('RENTAL_PAID');
      expect(transaction.status).toBe('FAILED');
      expect(transaction.sourceObjectId).toBe(rental.contractId);
    }
  });

  it('paginates the full ledger with an opaque stable cursor and no duplicate records', async () => {
    const expectedCount = await prisma.walletTransaction.count({
      where: {
        userId: primary.id,
      },
    });

    const firstResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({ limit: 20 })
      .expect(200);

    const first = firstResponse.body as SuccessEnvelope<PagedTransactionsData>;

    expect(first.data.transactions).toHaveLength(20);
    expect(first.data.hasMore).toBe(true);
    expect(typeof first.data.nextCursor).toBe('string');

    const cursor = first.data.nextCursor;

    if (cursor === null) {
      throw new Error('Expected a phase 8.3 next cursor.');
    }

    const secondResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({
        limit: 20,
        cursor,
      })
      .expect(200);

    const second =
      secondResponse.body as SuccessEnvelope<PagedTransactionsData>;

    expect(second.data.hasMore).toBe(false);
    expect(second.data.nextCursor).toBeNull();

    const combined = [...first.data.transactions, ...second.data.transactions];

    expect(combined).toHaveLength(expectedCount);

    const ids = combined.map((transaction) => transaction.transactionId);

    expect(new Set(ids).size).toBe(ids.length);

    for (let index = 1; index < combined.length; index += 1) {
      const previous = new Date(combined[index - 1].occurredAt).getTime();
      const current = new Date(combined[index].occurredAt).getTime();

      expect(current).toBeLessThanOrEqual(previous);
    }
  });

  it('binds the opaque cursor to its original filter set and rejects cross-filter reuse', async () => {
    const firstResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({
        module: 'RENTALS',
        limit: 20,
      })
      .expect(200);

    const first = firstResponse.body as SuccessEnvelope<PagedTransactionsData>;

    if (first.data.nextCursor === null) {
      throw new Error(
        'Expected enough Rental transactions to test cursor binding.',
      );
    }

    const changedFilterResponse = await request(httpServer)
      .get('/api/transactions')
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .query({
        module: 'JAM3ETE',
        limit: 20,
        cursor: first.data.nextCursor,
      });

    expectError(changedFilterResponse, 400, 'INVALID_TRANSACTION_QUERY');
  });

  it('keeps historical transaction data readable while source navigation is independently unavailable', async () => {
    const response = await request(httpServer)
      .get(`/api/transactions/${historicalTransactionId}`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<TransactionDetailData>;

    expect(body.data.transactionId).toBe(historicalTransactionId);
    expect(body.data.sourceObjectId).toBe(historicalSourceId);
    expect(body.data.sourceDisplayName).toBe('Historical Removed Rental');
    expect(body.data.canOpenSource).toBe(false);
    expect(body.data.currencyCode).toBe('JOD');
  });

  it('authorizes MOB-10 only for the transaction owner and returns stable invalid/not-found/forbidden errors', async () => {
    const ownedTransactionId = await firstPrimaryTransactionId();

    const owned = await request(httpServer)
      .get(`/api/transactions/${ownedTransactionId}`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const ownedBody = owned.body as SuccessEnvelope<TransactionDetailData>;

    expect(ownedBody.code).toBe('WALLET_TRANSACTION_RETRIEVED');
    expect(ownedBody.data.transactionId).toBe(ownedTransactionId);
    expect(ownedBody.data.currencyCode).toBe('JOD');

    const outsiderRead = await request(httpServer)
      .get(`/api/transactions/${ownedTransactionId}`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(outsiderRead, 403, 'TRANSACTION_FORBIDDEN');

    const missing = await request(httpServer)
      .get(`/api/transactions/${randomUUID()}`)
      .set('Authorization', `Bearer ${primary.accessToken}`);

    expectError(missing, 404, 'TRANSACTION_NOT_FOUND');

    const invalid = await request(httpServer)
      .get('/api/transactions/not-a-uuid')
      .set('Authorization', `Bearer ${primary.accessToken}`);

    expectError(invalid, 400, 'INVALID_TRANSACTION_ID');
  });

  it('allows both Rental payment owner and linked landlord to read MOB-11 but independently protects the payer transaction', async () => {
    const payerResponse = await request(httpServer)
      .get(`/api/payments/${rentalPaymentId}`)
      .set('Authorization', `Bearer ${primary.accessToken}`)
      .expect(200);

    const payer = payerResponse.body as SuccessEnvelope<PaymentData>;

    expect(payer.code).toBe('WALLET_PAYMENT_RETRIEVED');
    expect(payer.data).toMatchObject({
      paymentId: rentalPaymentId,
      paymentNumber: expect.any(String) as unknown,
      source: {
        module: 'RENTALS',
        objectId: rental.contractId,
        displayName: 'Phase 8.3 Rental',
        canOpen: true,
      },
      amount: 450,
      currencyCode: 'JOD',
      status: 'PAID',
      coverage: {
        periodStart: '2026-08-01',
        periodEnd: '2026-08-31',
      },
      transactionId: rentalPaymentTransactionId,
    });

    expect(payer.data.timeline.map((event) => event.status)).toEqual([
      'DUE',
      'PROCESSING',
      'PAID',
    ]);

    const landlordResponse = await request(httpServer)
      .get(`/api/payments/${rentalPaymentId}`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const landlordBody = landlordResponse.body as SuccessEnvelope<PaymentData>;

    expect(landlordBody.data.paymentId).toBe(rentalPaymentId);
    expect(landlordBody.data.transactionId).toBe(rentalPaymentTransactionId);
    expect(landlordBody.data.source.canOpen).toBe(true);

    const independentTransactionRead = await request(httpServer)
      .get(`/api/transactions/${rentalPaymentTransactionId}`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(independentTransactionRead, 403, 'TRANSACTION_FORBIDDEN');

    const outsiderRead = await request(httpServer)
      .get(`/api/payments/${rentalPaymentId}`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(outsiderRead, 403, 'PAYMENT_FORBIDDEN');
  });

  it('allows Jam3ete payment owner and Jam3ete owner while denying unrelated users', async () => {
    const memberResponse = await request(httpServer)
      .get(`/api/payments/${jam3etePaymentId}`)
      .set('Authorization', `Bearer ${jamMember.accessToken}`)
      .expect(200);

    const member = memberResponse.body as SuccessEnvelope<PaymentData>;

    expect(member.data).toMatchObject({
      paymentId: jam3etePaymentId,
      source: {
        module: 'JAM3ETE',
        objectId: privateAssociation.associationId,
        displayName: 'Phase 8.3 Private Circle',
        canOpen: true,
      },
      amount: 100,
      status: 'PAID',
      coverage: {
        cycleNumber: 1,
        shareNumber: 1,
      },
      transactionId: jam3etePaymentTransactionId,
    });

    const ownerResponse = await request(httpServer)
      .get(`/api/payments/${jam3etePaymentId}`)
      .set('Authorization', `Bearer ${jamOwner.accessToken}`)
      .expect(200);

    const owner = ownerResponse.body as SuccessEnvelope<PaymentData>;

    expect(owner.data.paymentId).toBe(jam3etePaymentId);
    expect(owner.data.source.canOpen).toBe(true);

    const outsiderResponse = await request(httpServer)
      .get(`/api/payments/${jam3etePaymentId}`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(outsiderResponse, 403, 'PAYMENT_FORBIDDEN');
  });

  it('returns stable payment validation and not-found errors without exposing protected data', async () => {
    const invalid = await request(httpServer)
      .get('/api/payments/not-a-uuid')
      .set('Authorization', `Bearer ${primary.accessToken}`);

    expectError(invalid, 400, 'INVALID_PAYMENT_ID');

    const missing = await request(httpServer)
      .get(`/api/payments/${randomUUID()}`)
      .set('Authorization', `Bearer ${primary.accessToken}`);

    expectError(missing, 404, 'PAYMENT_NOT_FOUND');
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `phase83-${suffix}@example.test`;
    const username = `p83_${suffix.slice(0, 18)}`;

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

  async function seedRental(
    landlordId: string,
    tenantId: string,
    name: string,
  ): Promise<SeedRental> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `RNT-P83-${suffix}`,
        landlordId,
        tenantId,
        status: 'ACTIVE',
        tenantLinkedAt: new Date('2026-08-01T08:00:00.000Z'),
        approvedAt: new Date('2026-08-01T09:00:00.000Z'),
        activatedAt: new Date('2026-08-01T10:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    createdContractIds.add(contract.id);

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: landlordId,
        contractName: name,
        startDate: new Date('2026-08-01T00:00:00.000Z'),
        endDate: new Date('2027-07-31T00:00:00.000Z'),
        monthlyRent: '450.00',
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: '450.00',
        description: 'Phase 8.3 synthetic Rental.',
        terms: 'Training-only terms.',
        notes: '',
        upfrontReceived: false,
        upfrontAmount: '0.00',
        upfrontFullMonthsCovered: 0,
        upfrontRemainderAmount: '0.00',
        firstDeductionDate: new Date('2026-08-29T00:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    const schedule = await prisma.rentalScheduleItem.create({
      data: {
        revisionId: revision.id,
        sequence: 1,
        periodStart: new Date('2026-08-01T00:00:00.000Z'),
        periodEnd: new Date('2026-08-31T00:00:00.000Z'),
        scheduledDate: new Date('2026-08-29T00:00:00.000Z'),
        amount: '450.00',
        status: 'DUE',
      },
      select: {
        id: true,
      },
    });

    return {
      contractId: contract.id,
      revisionId: revision.id,
      scheduleItemId: schedule.id,
    };
  }

  async function seedAssociation(input: {
    ownerId: string;
    name: string;
    visibility: 'PUBLIC' | 'PRIVATE';
  }): Promise<SeedAssociation> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const association = await prisma.association.create({
      data: {
        displayId: `JAM-P83-${suffix}`,
        ownerId: input.ownerId,
        name: input.name,
        visibility: input.visibility,
        status: 'ACTIVE',
        monthlyReceivingAmount: '200.00',
        monthlyContributionPerShare: '100.00',
        totalShares: 2,
        startDate: new Date('2026-08-01T00:00:00.000Z'),
        ownerReceivingTurn: 1,
        description: 'Phase 8.3 synthetic Jam3ete.',
        conditions: 'Training-only conditions.',
      },
      select: {
        id: true,
      },
    });

    createdAssociationIds.add(association.id);

    return {
      associationId: association.id,
    };
  }

  async function seedPrimaryLedger(): Promise<void> {
    for (let index = 0; index < 23; index += 1) {
      await prisma.walletTransaction.create({
        data: {
          userId: primary.id,
          paymentId: null,
          type: 'RENTAL_RECEIVED',
          status: 'COMPLETED',
          title: `Cursor rental ${index + 1}`,
          sourceObjectId: rental.contractId,
          sourceDisplayName:
            index === 0 ? 'Phase 8.3 Rental Latest Name' : 'Phase 8.3 Rental',
          amount: '25.00',
          currencyCode: 'JOD',
          occurredAt: new Date(
            Date.parse('2026-07-31T18:00:00.000Z') - index * 60_000,
          ),
        },
      });
    }

    await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'JAM3ETE_PAYOUT',
        status: 'COMPLETED',
        title: 'Public Jam3ete payout',
        sourceObjectId: publicAssociation.associationId,
        sourceDisplayName: 'Phase 8.3 Public Circle',
        amount: '200.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-20T10:00:00.000Z'),
      },
    });

    const before = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'RENTAL_PAID',
        status: 'FAILED',
        title: 'Before Amman boundary',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-28T20:59:59.000Z'),
      },
      select: {
        id: true,
      },
    });

    boundaryBeforeTransactionId = before.id;

    const start = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'RENTAL_PAID',
        status: 'FAILED',
        title: 'At Amman day start',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-28T21:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    boundaryStartTransactionId = start.id;

    const mid = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'RENTAL_PAID',
        status: 'FAILED',
        title: 'Inside Amman day',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-29T10:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    boundaryMidTransactionId = mid.id;

    const after = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'RENTAL_PAID',
        status: 'FAILED',
        title: 'At next Amman day start',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-29T21:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    boundaryAfterTransactionId = after.id;

    historicalSourceId = randomUUID();

    const historical = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: null,
        type: 'RENTAL_RECEIVED',
        status: 'COMPLETED',
        title: 'Historical rental credit',
        sourceObjectId: historicalSourceId,
        sourceDisplayName: 'Historical Removed Rental',
        amount: '300.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-15T10:00:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    historicalTransactionId = historical.id;
  }

  async function seedPayments(): Promise<void> {
    const rentalPayment = await prisma.payment.create({
      data: {
        userId: primary.id,
        rentalScheduleItemId: rental.scheduleItemId,
        paymentNumber: `RNT-P83-${randomUUID().slice(0, 8)}`,
        sourceModule: 'RENTALS',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        status: 'PAID',
        dueDate: new Date('2026-08-29T00:00:00.000Z'),
        rentalPeriodStart: new Date('2026-08-01T00:00:00.000Z'),
        rentalPeriodEnd: new Date('2026-08-31T00:00:00.000Z'),
        jam3eteCycleNumber: null,
        jam3eteShareNumber: null,
        paidAt: new Date('2026-08-29T12:05:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    rentalPaymentId = rentalPayment.id;

    await prisma.paymentTimelineEvent.createMany({
      data: [
        {
          paymentId: rentalPayment.id,
          status: 'DUE',
          occurredAt: new Date('2026-08-29T11:55:00.000Z'),
        },
        {
          paymentId: rentalPayment.id,
          status: 'PROCESSING',
          occurredAt: new Date('2026-08-29T12:00:00.000Z'),
        },
        {
          paymentId: rentalPayment.id,
          status: 'PAID',
          occurredAt: new Date('2026-08-29T12:05:00.000Z'),
        },
      ],
    });

    const rentalTransaction = await prisma.walletTransaction.create({
      data: {
        userId: primary.id,
        paymentId: rentalPayment.id,
        type: 'RENTAL_PAID',
        status: 'COMPLETED',
        title: 'Rental payment completed',
        sourceObjectId: rental.contractId,
        sourceDisplayName: 'Phase 8.3 Rental',
        amount: '450.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-29T12:05:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    rentalPaymentTransactionId = rentalTransaction.id;

    const jamPayment = await prisma.payment.create({
      data: {
        userId: jamMember.id,
        rentalScheduleItemId: null,
        paymentNumber: `JAM-P83-${randomUUID().slice(0, 8)}`,
        sourceModule: 'JAM3ETE',
        sourceObjectId: privateAssociation.associationId,
        sourceDisplayName: 'Phase 8.3 Private Circle',
        amount: '100.00',
        currencyCode: 'JOD',
        status: 'PAID',
        dueDate: new Date('2026-08-29T00:00:00.000Z'),
        rentalPeriodStart: null,
        rentalPeriodEnd: null,
        jam3eteCycleNumber: 1,
        jam3eteShareNumber: 1,
        paidAt: new Date('2026-08-29T13:05:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    jam3etePaymentId = jamPayment.id;

    await prisma.paymentTimelineEvent.createMany({
      data: [
        {
          paymentId: jamPayment.id,
          status: 'DUE',
          occurredAt: new Date('2026-08-29T12:55:00.000Z'),
        },
        {
          paymentId: jamPayment.id,
          status: 'PROCESSING',
          occurredAt: new Date('2026-08-29T13:00:00.000Z'),
        },
        {
          paymentId: jamPayment.id,
          status: 'PAID',
          occurredAt: new Date('2026-08-29T13:05:00.000Z'),
        },
      ],
    });

    const jamTransaction = await prisma.walletTransaction.create({
      data: {
        userId: jamMember.id,
        paymentId: jamPayment.id,
        type: 'JAM3ETE_CONTRIBUTION',
        status: 'COMPLETED',
        title: 'Jam3ete contribution completed',
        sourceObjectId: privateAssociation.associationId,
        sourceDisplayName: 'Phase 8.3 Private Circle',
        amount: '100.00',
        currencyCode: 'JOD',
        occurredAt: new Date('2026-08-29T13:05:00.000Z'),
      },
      select: {
        id: true,
      },
    });

    jam3etePaymentTransactionId = jamTransaction.id;
  }

  async function firstPrimaryTransactionId(): Promise<string> {
    const transaction = await prisma.walletTransaction.findFirstOrThrow({
      where: {
        userId: primary.id,
      },
      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      select: {
        id: true,
      },
    });

    return transaction.id;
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
