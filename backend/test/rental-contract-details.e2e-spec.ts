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

interface SeededContract {
  contractId: string;
  displayId: string;
}

interface RentalContractDetailsData {
  contractId: string;
  displayId: string;
  contractName: string;

  role: 'LANDLORD' | 'TENANT';

  status: string;

  revisionNumber: number;

  landlord: {
    userId: string;
    fullName: string;
  };

  tenant: {
    userId: string;
    fullName: string;
  } | null;

  property: {
    name: string;
    type: string;
    governorate: string;
    cityArea: string;
    detailedAddress: string;

    buildingNumber: string | null;
    floorNumber: string | null;
    unitNumber: string | null;

    rooms: number;
    bathrooms: number;
    approximateAreaSqM: number;

    furnished: boolean;
    description: string | null;
  };

  startDate: string;
  endDate: string;

  description: string;
  terms: string;
  notes: string | null;

  termination: {
    requestId: string;
    status: string;
    requestedAt: string;
    requestedByRole: string;
  } | null;

  permissions: {
    canEdit: boolean;
    canRequestTermination: boolean;
    canReviewTermination: boolean;
  };

  monthlyRent?: number;
  paymentFrequencyMonths?: number;
  scheduledPaymentAmount?: number;

  upfront?: {
    received: boolean;
    amount: number;
    fullMonthsCovered: number;
    remainderAmount: number;
    firstDeductionDate: string | null;
  };

  schedule?: Array<{
    sequence: number;
    periodStart: string;
    periodEnd: string;
    scheduledDate: string;
    amount: number;
    status: string;
  }>;
}

interface RentalPaymentsData {
  contractId: string;

  payments: Array<{
    paymentId: string;
    paymentNumber: string;
    sequence: number;

    periodStart: string;
    periodEnd: string;
    scheduledDate: string;

    amount: number;
    status: string;

    transactionId: string | null;

    paidAt: string | null;
  }>;
}

interface RentalHistoryData {
  contractId: string;

  items: Array<{
    kind: string;
    title: string;
    description: string;
    revisionNumber: number | null;
    occurredAt: string;
  }>;
}

type SeedContractStatus = 'ACTIVE' | 'WAITING_FOR_TENANT_REVIEW';

describe('DARRA Rentals batch 7F contract details (e2e)', () => {
  let app: INestApplication;

  let httpServer: Parameters<typeof request>[0];

  let prisma: PrismaService;

  let landlord: TestAccount;
  let tenant: TestAccount;
  let outsider: TestAccount;

  let termsVersion: string;

  const password = 'BatchSevenF123';

  const createdEmails = new Set<string>();
  const createdContractIds = new Set<string>();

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

    termsVersion = `batch7f-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven F Landlord');

    tenant = await createAccount('Batch Seven F Tenant');

    outsider = await createAccount('Batch Seven F Outsider');
  });

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const contractIds = Array.from(createdContractIds);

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
          sourceModule: 'RENTALS',

          sourceObjectId: {
            in: contractIds,
          },
        },
        select: {
          id: true,
        },
      });

      const paymentIds = payments.map((payment) => payment.id);

      await prisma.$transaction(async (transaction) => {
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

        await transaction.notification.deleteMany({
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
    } finally {
      if (app) {
        await app.close();
      }
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch7f-${suffix}@example.test`;

    const username = `batch7f_${suffix.slice(0, 18)}`;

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

  async function seedContract(options?: {
    status?: SeedContractStatus;
    createPayments?: boolean;
  }): Promise<SeededContract> {
    const status = options?.status ?? 'ACTIVE';

    const createPayments = options?.createPayments ?? status === 'ACTIVE';

    const suffix = randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase();

    const displayId = `RNT-${suffix}`;

    const contract = await prisma.rentalContract.create({
      data: {
        displayId,

        landlordId: landlord.id,

        tenantId: tenant.id,

        status,

        tenantLinkedAt: new Date('2025-12-18T09:00:00.000Z'),

        approvedAt:
          status === 'ACTIVE' ? new Date('2025-12-20T12:00:00.000Z') : null,

        activatedAt:
          status === 'ACTIVE' ? new Date('2026-01-01T00:00:00.000Z') : null,
      },
    });

    createdContractIds.add(contract.id);

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,

        revisionNumber: 1,

        createdByUserId: landlord.id,

        contractName: 'Apartment 12 Rental',

        startDate: new Date('2026-01-01T00:00:00.000Z'),

        endDate: new Date('2026-12-31T00:00:00.000Z'),

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 450,

        description: 'Synthetic contract for DARRA backend testing.',

        terms: 'Synthetic rental terms only.',

        notes: 'Training-only landlord notes.',

        upfrontReceived: true,

        upfrontAmount: 900,

        upfrontFullMonthsCovered: 2,

        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2026-03-01T00:00:00.000Z'),
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: revision.id,

        name: 'Al Yasmeen Apartment',

        type: 'APARTMENT',

        governorate: 'Amman',

        cityArea: 'Khalda',

        detailedAddress: 'Training address only',

        buildingNumber: '12',

        floorNumber: '3',

        unitNumber: '12',

        rooms: 3,

        bathrooms: 2,

        approximateAreaSqM: 130,

        furnished: false,

        description: 'Synthetic training property.',
      },
    });

    await prisma.rentalTenantReview.create({
      data: {
        revisionId: revision.id,

        tenantId: tenant.id,

        status: status === 'WAITING_FOR_TENANT_REVIEW' ? 'PENDING' : 'APPROVED',

        notes: null,

        decidedAt:
          status === 'WAITING_FOR_TENANT_REVIEW'
            ? null
            : new Date('2025-12-20T12:00:00.000Z'),
      },
    });

    const schedulePeriods = [
      {
        start: '2026-03-01',
        end: '2026-03-31',
      },
      {
        start: '2026-04-01',
        end: '2026-04-30',
      },
      {
        start: '2026-05-01',
        end: '2026-05-31',
      },
      {
        start: '2026-06-01',
        end: '2026-06-30',
      },
      {
        start: '2026-07-01',
        end: '2026-07-31',
      },
      {
        start: '2026-08-01',
        end: '2026-08-31',
      },
      {
        start: '2026-09-01',
        end: '2026-09-30',
      },
    ] as const;

    for (let index = 0; index < schedulePeriods.length; index += 1) {
      const sequence = index + 1;

      const period = schedulePeriods[index];

      const paymentStatus =
        sequence <= 5 ? 'PAID' : sequence === 6 ? 'DUE' : 'SCHEDULED';

      const scheduledDate = new Date(`${period.start}T00:00:00.000Z`);

      const scheduleItem = await prisma.rentalScheduleItem.create({
        data: {
          revisionId: revision.id,

          sequence,

          periodStart: new Date(`${period.start}T00:00:00.000Z`),

          periodEnd: new Date(`${period.end}T00:00:00.000Z`),

          scheduledDate,

          amount: 450,

          status: paymentStatus,
        },
      });

      if (!createPayments) {
        continue;
      }

      await prisma.payment.create({
        data: {
          userId: tenant.id,

          rentalScheduleItemId: scheduleItem.id,

          paymentNumber: `${displayId}-P${String(sequence).padStart(3, '0')}`,

          sourceModule: 'RENTALS',

          sourceObjectId: contract.id,

          sourceDisplayName: 'Apartment 12 Rental',

          amount: 450,

          currencyCode: 'JOD',

          status: paymentStatus,

          dueDate: scheduledDate,

          rentalPeriodStart: new Date(`${period.start}T00:00:00.000Z`),

          rentalPeriodEnd: new Date(`${period.end}T00:00:00.000Z`),

          paidAt:
            paymentStatus === 'PAID'
              ? new Date(`${period.start}T10:30:00.000Z`)
              : null,
        },
      });
    }

    await prisma.rentalContractHistoryEvent.createMany({
      data: [
        {
          contractId: contract.id,

          kind: 'CONTRACT_CREATED',

          title: 'Contract Created',

          description: 'The synthetic rental contract was created.',

          revisionNumber: 1,

          occurredAt: new Date('2025-12-15T10:00:00.000Z'),
        },
        {
          contractId: contract.id,

          kind: 'TENANT_REVIEW',

          title:
            status === 'WAITING_FOR_TENANT_REVIEW'
              ? 'Waiting for Tenant Review'
              : 'Contract Approved',

          description:
            status === 'WAITING_FOR_TENANT_REVIEW'
              ? 'The linked tenant can review the contract.'
              : 'The linked tenant approved the contract.',

          revisionNumber: 1,

          occurredAt:
            status === 'WAITING_FOR_TENANT_REVIEW'
              ? new Date('2025-12-18T09:30:00.000Z')
              : new Date('2025-12-20T12:00:00.000Z'),
        },

        ...(status === 'ACTIVE'
          ? [
              {
                contractId: contract.id,

                kind: 'STATUS_CHANGE' as const,

                title: 'Contract Active',

                description: 'The backend-authoritative contract is active.',

                revisionNumber: 1,

                occurredAt: new Date('2026-01-01T00:00:00.000Z'),
              },
            ]
          : []),
      ],
    });

    return {
      contractId: contract.id,
      displayId,
    };
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);

    expect(body.code).toBe(code);

    expect(Array.isArray(body.errors)).toBe(true);
  }

  it('requires authentication for all three RNT-07 read boundaries', async () => {
    const contractId = randomUUID();

    const detailsResponse = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}`,
    );

    expectError(detailsResponse, 401, 'AUTHENTICATION_REQUIRED');

    const paymentsResponse = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}/payments?limit=6`,
    );

    expectError(paymentsResponse, 401, 'AUTHENTICATION_REQUIRED');

    const historyResponse = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}/history`,
    );

    expectError(historyResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('loads the authoritative ACTIVE contract for both contextual parties', async () => {
    const seeded = await seedContract();

    const landlordResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const landlordBody =
      landlordResponse.body as SuccessEnvelope<RentalContractDetailsData>;

    expect(landlordBody.success).toBe(true);

    expect(landlordBody.code).toBe('RENTAL_CONTRACT_LOADED');

    expect(landlordBody.data).toMatchObject({
      contractId: seeded.contractId,

      displayId: seeded.displayId,

      contractName: 'Apartment 12 Rental',

      role: 'LANDLORD',

      status: 'ACTIVE',

      revisionNumber: 1,

      landlord: {
        userId: landlord.id,
        fullName: 'Batch Seven F Landlord',
      },

      tenant: {
        userId: tenant.id,
        fullName: 'Batch Seven F Tenant',
      },

      property: {
        name: 'Al Yasmeen Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
      },

      startDate: '2026-01-01',

      endDate: '2026-12-31',

      monthlyRent: 450,

      paymentFrequencyMonths: 1,

      scheduledPaymentAmount: 450,

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2026-03-01',
      },

      termination: null,

      permissions: {
        canEdit: false,
        canRequestTermination: true,
        canReviewTermination: false,
      },
    });

    expect(landlordBody.data.schedule).toHaveLength(7);

    const tenantResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const tenantBody =
      tenantResponse.body as SuccessEnvelope<RentalContractDetailsData>;

    expect(tenantBody.data.contractId).toBe(seeded.contractId);

    expect(tenantBody.data.role).toBe('TENANT');

    expect(tenantBody.data.permissions).toEqual({
      canEdit: false,
      canRequestTermination: true,
      canReviewTermination: false,
    });
  });

  it('blocks an unrelated authenticated user from details, payments and history', async () => {
    const seeded = await seedContract();

    const detailsResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(detailsResponse, 403, 'RENTAL_CONTRACT_FORBIDDEN');

    const paymentsResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}/payments?limit=6`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(paymentsResponse, 403, 'RENTAL_CONTRACT_FORBIDDEN');

    const historyResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}/history`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(historyResponse, 403, 'RENTAL_CONTRACT_FORBIDDEN');
  });

  it('returns exactly the newest six persisted payment records and preserves backend payment identity', async () => {
    const seeded = await seedContract();

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}/payments?limit=6`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalPaymentsData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_PAYMENTS_LOADED');

    expect(body.data.contractId).toBe(seeded.contractId);

    expect(body.data.payments).toHaveLength(6);

    expect(body.data.payments.map((payment) => payment.sequence)).toEqual([
      7, 6, 5, 4, 3, 2,
    ]);

    expect(body.data.payments.map((payment) => payment.paymentNumber)).toEqual([
      `${seeded.displayId}-P007`,
      `${seeded.displayId}-P006`,
      `${seeded.displayId}-P005`,
      `${seeded.displayId}-P004`,
      `${seeded.displayId}-P003`,
      `${seeded.displayId}-P002`,
    ]);

    for (const payment of body.data.payments) {
      expect(payment.paymentId.trim()).not.toHaveLength(0);

      expect(payment.paymentNumber.trim()).not.toHaveLength(0);

      expect(payment.paymentId).not.toBe(payment.paymentNumber);

      expect(payment.amount).toBe(450);

      expect(payment.transactionId).toBeNull();
    }

    expect(body.data.payments[0]).toMatchObject({
      sequence: 7,
      scheduledDate: '2026-09-01',
      periodStart: '2026-09-01',
      periodEnd: '2026-09-30',
      status: 'SCHEDULED',
      paidAt: null,
    });

    expect(body.data.payments[1]).toMatchObject({
      sequence: 6,
      scheduledDate: '2026-08-01',
      status: 'DUE',
      paidAt: null,
    });

    expect(body.data.payments[2]).toMatchObject({
      sequence: 5,
      scheduledDate: '2026-07-01',
      status: 'PAID',
      paidAt: '2026-07-01T10:30:00.000Z',
    });

    expect(
      body.data.payments.some(
        (payment) => payment.paymentNumber === `${seeded.displayId}-P001`,
      ),
    ).toBe(false);
  });

  it('does not manufacture payment records for a pre-agreement contract', async () => {
    const seeded = await seedContract({
      status: 'WAITING_FOR_TENANT_REVIEW',
      createPayments: false,
    });

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}/payments?limit=6`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalPaymentsData>;

    expect(body.code).toBe('RENTAL_PAYMENTS_LOADED');

    expect(body.data).toEqual({
      contractId: seeded.contractId,
      payments: [],
    });

    expect(
      await prisma.payment.count({
        where: {
          sourceModule: 'RENTALS',
          sourceObjectId: seeded.contractId,
        },
      }),
    ).toBe(0);
  });

  it('returns user-visible contract history newest first', async () => {
    const seeded = await seedContract();

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${seeded.contractId}/history`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalHistoryData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_CONTRACT_HISTORY_LOADED');

    expect(body.data.contractId).toBe(seeded.contractId);

    expect(body.data.items).toEqual([
      {
        kind: 'STATUS_CHANGE',
        title: 'Contract Active',
        description: 'The backend-authoritative contract is active.',
        revisionNumber: 1,
        occurredAt: '2026-01-01T00:00:00.000Z',
      },
      {
        kind: 'TENANT_REVIEW',
        title: 'Contract Approved',
        description: 'The linked tenant approved the contract.',
        revisionNumber: 1,
        occurredAt: '2025-12-20T12:00:00.000Z',
      },
      {
        kind: 'CONTRACT_CREATED',
        title: 'Contract Created',
        description: 'The synthetic rental contract was created.',
        revisionNumber: 1,
        occurredAt: '2025-12-15T10:00:00.000Z',
      },
    ]);
  });

  it('returns protected not-found responses without leaking contract data', async () => {
    const missingContractId = randomUUID();

    const detailsResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${missingContractId}`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(detailsResponse, 404, 'RENTAL_CONTRACT_NOT_FOUND');

    const paymentsResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${missingContractId}/payments?limit=6`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(paymentsResponse, 404, 'RENTAL_CONTRACT_NOT_FOUND');

    const historyResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${missingContractId}/history`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(historyResponse, 404, 'RENTAL_CONTRACT_NOT_FOUND');
  });
});
