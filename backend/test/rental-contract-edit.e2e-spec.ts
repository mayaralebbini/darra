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

interface RentalEditData {
  contractId: string;
  displayId: string;
  status: 'RETURNED_WITH_NOTES';
  revisionNumber: number;

  contract: {
    contractName: string;
    startDate: string;
    endDate: string;
    monthlyRent: number;
    paymentFrequencyMonths: number;
    description: string;
    terms: string;
    notes: string;

    upfront: {
      received: boolean;
      amount: number;
    };
  };

  property: {
    name: string;
    type: string;
    governorate: string;
    cityArea: string;
    detailedAddress: string;
    buildingNumber: string;
    floorNumber: string;
    unitNumber: string;
    rooms: number;
    bathrooms: number;
    approximateAreaSqM: number;
    furnished: boolean;
    description: string;
  };

  calculatedPreview: {
    scheduledPaymentAmount: number;
    fullMonthsCovered: number;
    remainderAmount: number;
  };

  latestTenantReturn: {
    revisionNumber: number;
    notes: string;
    returnedAt: string;
  };

  permissions: {
    canEdit: boolean;
  };
}

describe('DARRA Rentals batch 7B edit loading (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let landlord: TestAccount;
  let tenant: TestAccount;

  let termsVersion: string;

  const password = 'BatchSevenB123';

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

    termsVersion = `batch7b-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven B Landlord');

    tenant = await createAccount('Batch Seven B Tenant');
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

      await prisma.$transaction(async (transaction) => {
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

    const email = `batch7b-${suffix}@example.test`;

    const username = `batch7b_${suffix.slice(0, 18)}`;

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

  async function seedReturnedContract(options?: {
    status?: 'RETURNED_WITH_NOTES' | 'WAITING_FOR_TENANT_REVIEW';
  }): Promise<string> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `RNT-${suffix}`,
        landlordId: landlord.id,
        tenantId: tenant.id,
        status: options?.status ?? 'RETURNED_WITH_NOTES',
      },
    });

    createdContractIds.add(contract.id);

    const firstRevision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: landlord.id,

        contractName: 'Older Rental Revision',

        startDate: new Date('2026-09-01T00:00:00.000Z'),

        endDate: new Date('2027-08-31T00:00:00.000Z'),

        monthlyRent: 400,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 400,

        description: 'Older training revision.',

        terms: 'Older simulated terms.',

        notes: 'Older landlord notes.',

        upfrontReceived: false,
        upfrontAmount: 0,
        upfrontFullMonthsCovered: 0,
        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2026-09-01T00:00:00.000Z'),
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: firstRevision.id,

        name: 'Older Property',

        type: 'APARTMENT',

        governorate: 'Amman',

        cityArea: 'Training Area',

        detailedAddress: 'Older synthetic address',

        buildingNumber: '1',

        floorNumber: '1',

        unitNumber: '1',

        rooms: 2,

        bathrooms: 1,

        approximateAreaSqM: 90,

        furnished: false,

        description: 'Older property snapshot.',
      },
    });

    const latestRevision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,

        revisionNumber: 2,

        createdByUserId: landlord.id,

        contractName: 'Apartment 12 Rental',

        startDate: new Date('2026-09-01T00:00:00.000Z'),

        endDate: new Date('2027-08-31T00:00:00.000Z'),

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 450,

        description: 'Training rental contract.',

        terms: 'Simulated rental terms.',

        notes: 'Landlord contract notes.',

        upfrontReceived: true,

        upfrontAmount: 900,

        upfrontFullMonthsCovered: 2,

        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2026-11-01T00:00:00.000Z'),
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: latestRevision.id,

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

        description: 'Synthetic property used for the training project.',
      },
    });

    await prisma.rentalTenantReview.create({
      data: {
        revisionId: latestRevision.id,

        tenantId: tenant.id,

        status: 'RETURNED_WITH_NOTES',

        notes: 'Please correct the property floor information.',

        decidedAt: new Date('2026-08-10T12:10:00.000Z'),
      },
    });

    return contract.id;
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);

    expect(body.code).toBe(code);

    expect(Array.isArray(body.errors)).toBe(true);
  }

  it('requires authentication', async () => {
    const contractId = randomUUID();

    const response = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}/edit`,
    );

    expectError(response, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('loads only the latest authoritative Returned With Notes revision for the landlord', async () => {
    const contractId = await seedReturnedContract();

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/edit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalEditData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_CONTRACT_EDIT_LOADED');

    expect(body.data).toMatchObject({
      contractId,

      status: 'RETURNED_WITH_NOTES',

      revisionNumber: 2,

      contract: {
        contractName: 'Apartment 12 Rental',

        startDate: '2026-09-01',

        endDate: '2027-08-31',

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        notes: 'Landlord contract notes.',

        upfront: {
          received: true,
          amount: 900,
        },
      },

      property: {
        name: 'Al Yasmeen Apartment',

        type: 'APARTMENT',

        governorate: 'Amman',

        cityArea: 'Khalda',

        floorNumber: '3',

        rooms: 3,

        bathrooms: 2,

        approximateAreaSqM: 130,

        furnished: false,
      },

      calculatedPreview: {
        scheduledPaymentAmount: 450,

        fullMonthsCovered: 2,

        remainderAmount: 0,
      },

      latestTenantReturn: {
        revisionNumber: 2,

        notes: 'Please correct the property floor information.',

        returnedAt: '2026-08-10T12:10:00.000Z',
      },

      permissions: {
        canEdit: true,
      },
    });

    expect(body.data.contract.contractName).not.toBe('Older Rental Revision');

    expect(body.data.contract.notes).not.toBe(
      body.data.latestTenantReturn.notes,
    );
  });

  it('blocks the tenant from the landlord edit endpoint', async () => {
    const contractId = await seedReturnedContract();

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/edit`)
      .set('Authorization', `Bearer ${tenant.accessToken}`);

    expectError(response, 403, 'RENTAL_CONTRACT_EDIT_FORBIDDEN');
  });

  it('returns not found without exposing another object', async () => {
    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${randomUUID()}/edit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(response, 404, 'RENTAL_CONTRACT_NOT_FOUND');
  });

  it('blocks edit loading when lifecycle state is no longer Returned With Notes', async () => {
    const contractId = await seedReturnedContract({
      status: 'WAITING_FOR_TENANT_REVIEW',
    });

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/edit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(response, 409, 'RENTAL_CONTRACT_EDIT_STATE_CONFLICT');
  });

  it('refuses an incomplete persisted latest revision instead of exposing it as authoritative', async () => {
    const contractId = await seedReturnedContract();

    const latestRevision = await prisma.rentalContractRevision.findFirstOrThrow(
      {
        where: {
          contractId,
        },

        orderBy: {
          revisionNumber: 'desc',
        },

        select: {
          id: true,
        },
      },
    );

    /*
     * Simulate an incomplete persisted revision that is still
     * structurally possible in the database.
     *
     * The edit API must refuse to expose this revision as an
     * authoritative editable contract.
     */
    await prisma.rentalPropertySnapshot.delete({
      where: {
        revisionId: latestRevision.id,
      },
    });

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/edit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(response, 503, 'RENTAL_CONTRACT_EDIT_UNAVAILABLE');
  });
});
