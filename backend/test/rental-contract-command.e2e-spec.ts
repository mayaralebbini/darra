import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

jest.setTimeout(120_000);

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

interface RentalCreatedData {
  contractId: string;
  displayId: string;
  contractName: string;
  status: 'DRAFT';
  revisionNumber: number;
  monthlyRent: number;
  paymentFrequencyMonths: number;
  scheduledPaymentAmount: number;
  startDate: string;
  endDate: string;

  upfront: {
    received: boolean;
    amount: number;
    fullMonthsCovered: number;
    remainderAmount: number;
    firstDeductionDate: string;
  };

  schedule: Array<{
    sequence: number;
    periodStart: string;
    periodEnd: string;
    scheduledDate: string;
    amount: number;
    status: 'SCHEDULED';
  }>;

  share: {
    appLink: string;
    contractCode: string;
    codeAvailable: boolean;
  };

  createdAt: string;
}

interface RentalResubmittedData {
  contractId: string;
  status: 'WAITING_FOR_TENANT_REVIEW';
  revisionNumber: number;
  scheduledPaymentAmount: number;
  updatedAt: string;
}

describe('DARRA Rentals batch 7C commands (e2e)', () => {
  const shareAppLink = 'https://training.example.test/rentals/join';

  const password = 'BatchSevenC123';

  let app: INestApplication;

  let httpServer: Parameters<typeof request>[0];

  let prisma: PrismaService;

  let landlord: TestAccount;
  let tenant: TestAccount;
  let otherUser: TestAccount;

  let termsVersion: string;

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

    termsVersion = `batch7c-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    config.set('rentals.shareAppLink', shareAppLink);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven C Landlord');

    tenant = await createAccount('Batch Seven C Tenant');

    otherUser = await createAccount('Batch Seven C Other User');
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

    const email = `batch7c-${suffix}@example.test`;

    const username = `batch7c_${suffix.slice(0, 18)}`;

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

  function validPayload() {
    return {
      contractName: 'Apartment 12 Rental',

      startDate: '2027-01-01',

      endDate: '2027-12-31',

      monthlyRent: 450,

      paymentFrequencyMonths: 1,

      description: 'Training rental contract.',

      terms: 'Simulated rental terms.',

      notes: 'Landlord contract notes.',

      upfront: {
        received: true,
        amount: 900,
      },

      property: {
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
    };
  }

  function validResubmitPayload(expectedRevisionNumber = 2) {
    return {
      ...validPayload(),

      contractName: 'Corrected Apartment Rental',

      notes: 'Updated after tenant feedback.',

      expectedRevisionNumber,
    };
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);

    expect(body.code).toBe(code);

    expect(Array.isArray(body.errors)).toBe(true);
  }

  async function createContractViaApi(
    idempotencyKey: string,
  ): Promise<RentalCreatedData> {
    const response = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', idempotencyKey)
      .send(validPayload())
      .expect(201);

    const body = response.body as SuccessEnvelope<RentalCreatedData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_CONTRACT_CREATED');

    createdContractIds.add(body.data.contractId);

    return body.data;
  }

  async function seedReturnedContract(): Promise<string> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `R7C-${suffix}`,

        landlordId: landlord.id,

        tenantId: tenant.id,

        status: 'RETURNED_WITH_NOTES',

        tenantLinkedAt: new Date('2026-08-20T10:00:00.000Z'),
      },
    });

    createdContractIds.add(contract.id);

    const firstRevision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,

        revisionNumber: 1,

        createdByUserId: landlord.id,

        contractName: 'Original Rental Contract',

        startDate: new Date('2027-01-01T00:00:00.000Z'),

        endDate: new Date('2027-12-31T00:00:00.000Z'),

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 450,

        description: 'Original training revision.',

        terms: 'Original simulated terms.',

        notes: 'Original landlord notes.',

        upfrontReceived: false,

        upfrontAmount: 0,

        upfrontFullMonthsCovered: 0,

        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2027-01-01T00:00:00.000Z'),
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: firstRevision.id,

        name: 'Original Apartment',

        type: 'APARTMENT',

        governorate: 'Amman',

        cityArea: 'Khalda',

        detailedAddress: 'Original synthetic address',

        buildingNumber: '12',

        floorNumber: '2',

        unitNumber: '10',

        rooms: 3,

        bathrooms: 2,

        approximateAreaSqM: 125,

        furnished: false,

        description: 'Original property snapshot.',
      },
    });

    const returnedRevision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,

        revisionNumber: 2,

        createdByUserId: landlord.id,

        contractName: 'Apartment 12 Rental',

        startDate: new Date('2027-01-01T00:00:00.000Z'),

        endDate: new Date('2027-12-31T00:00:00.000Z'),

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

        firstDeductionDate: new Date('2027-03-01T00:00:00.000Z'),
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: returnedRevision.id,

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
        revisionId: returnedRevision.id,

        tenantId: tenant.id,

        status: 'RETURNED_WITH_NOTES',

        notes: 'Please correct the property information.',

        decidedAt: new Date('2026-08-25T12:00:00.000Z'),
      },
    });

    return contract.id;
  }

  it('requires authentication for create and resubmit commands', async () => {
    const createResponse = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Idempotency-Key', 'unauthenticated-create')
      .send(validPayload());

    expectError(createResponse, 401, 'AUTHENTICATION_REQUIRED');

    const resubmitResponse = await request(httpServer)
      .patch(`/api/rentals/contracts/${randomUUID()}/resubmit`)
      .set('Idempotency-Key', 'unauthenticated-resubmit')
      .send(validResubmitPayload());

    expectError(resubmitResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('creates and atomically persists the authoritative contract revision, property, schedule and code', async () => {
    const created = await createContractViaApi(`create-${randomUUID()}`);

    expect(created).toMatchObject({
      contractName: 'Apartment 12 Rental',

      status: 'DRAFT',

      revisionNumber: 1,

      monthlyRent: 450,

      paymentFrequencyMonths: 1,

      scheduledPaymentAmount: 450,

      startDate: '2027-01-01',

      endDate: '2027-12-31',

      upfront: {
        received: true,

        amount: 900,

        fullMonthsCovered: 2,

        remainderAmount: 0,

        firstDeductionDate: '2027-03-01',
      },

      share: {
        appLink: shareAppLink,

        codeAvailable: true,
      },
    });

    expect(created.displayId).toMatch(/^RNT-[A-F0-9]{24}$/);

    expect(created.share.contractCode).toMatch(/^[A-Z0-9]{6}$/);

    expect(created.schedule).toHaveLength(10);

    expect(created.schedule[0]).toEqual({
      sequence: 1,

      periodStart: '2027-03-01',

      periodEnd: '2027-03-31',

      scheduledDate: '2027-03-01',

      amount: 450,

      status: 'SCHEDULED',
    });

    expect(created.schedule[9].periodEnd).toBe('2027-12-31');

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: created.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'asc',
          },

          include: {
            property: true,

            schedule: {
              orderBy: {
                sequence: 'asc',
              },
            },
          },
        },

        codes: true,

        historyEvents: {
          orderBy: {
            occurredAt: 'asc',
          },
        },
      },
    });

    expect(persisted.landlordId).toBe(landlord.id);

    expect(persisted.tenantId).toBeNull();

    expect(persisted.status).toBe('DRAFT');

    expect(persisted.revisions).toHaveLength(1);

    const revision = persisted.revisions[0];

    expect(revision.revisionNumber).toBe(1);

    expect(revision.createdByUserId).toBe(landlord.id);

    expect(revision.monthlyRent?.toNumber()).toBe(450);

    expect(revision.scheduledPaymentAmount.toNumber()).toBe(450);

    expect(revision.upfrontAmount.toNumber()).toBe(900);

    expect(revision.upfrontFullMonthsCovered).toBe(2);

    expect(revision.upfrontRemainderAmount.toNumber()).toBe(0);

    expect(revision.property).toMatchObject({
      name: 'Al Yasmeen Apartment',

      type: 'APARTMENT',

      governorate: 'Amman',

      cityArea: 'Khalda',

      rooms: 3,

      bathrooms: 2,

      furnished: false,
    });

    expect(revision.schedule).toHaveLength(10);

    expect(revision.schedule[0].amount.toNumber()).toBe(450);

    expect(persisted.codes).toHaveLength(1);

    expect(persisted.codes[0].code.trim()).toBe(created.share.contractCode);

    expect(persisted.codes[0].available).toBe(true);

    expect(
      persisted.historyEvents.some(
        (event) => event.kind === 'CONTRACT_CREATED',
      ),
    ).toBe(true);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,

          action: 'RENTAL_CONTRACT_CREATED',

          entityId: created.contractId,
        },
      }),
    ).toBe(1);
  });

  it('replays the same Create Idempotency-Key and rejects changed payload reuse', async () => {
    const key = `create-replay-${randomUUID()}`;

    const before = await prisma.rentalContract.count({
      where: {
        landlordId: landlord.id,
      },
    });

    const first = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', key)
      .send(validPayload())
      .expect(201);

    const firstBody = first.body as SuccessEnvelope<RentalCreatedData>;

    createdContractIds.add(firstBody.data.contractId);

    const second = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', key)
      .send(validPayload())
      .expect(201);

    const secondBody = second.body as SuccessEnvelope<RentalCreatedData>;

    expect(secondBody.data).toEqual(firstBody.data);

    const afterReplay = await prisma.rentalContract.count({
      where: {
        landlordId: landlord.id,
      },
    });

    expect(afterReplay).toBe(before + 1);

    const changed = {
      ...validPayload(),

      contractName: 'Different Rental Contract',
    };

    const conflict = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', key)
      .send(changed);

    expectError(conflict, 409, 'RENTAL_CONTRACT_CREATION_CONFLICT');

    expect(
      await prisma.rentalContract.count({
        where: {
          landlordId: landlord.id,
        },
      }),
    ).toBe(afterReplay);
  });

  it('rejects unresolved upfront remainder without persisting partial contract data', async () => {
    const before = await prisma.rentalContract.count({
      where: {
        landlordId: landlord.id,
      },
    });

    const payload = validPayload();

    payload.upfront.amount = 950;

    const response = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `remainder-${randomUUID()}`)
      .send(payload);

    expectError(response, 422, 'RENTAL_CONTRACT_VALIDATION_FAILED');

    const after = await prisma.rentalContract.count({
      where: {
        landlordId: landlord.id,
      },
    });

    expect(after).toBe(before);
  });

  it('starts tenant verification from a created DRAFT without linking the tenant or consuming the code', async () => {
    const created = await createContractViaApi(`create-code-${randomUUID()}`);

    const response = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .set('Idempotency-Key', `link-${randomUUID()}`)
      .send({
        code: created.share.contractCode,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<{
      requestId: string;
      status: 'PENDING';
      submittedAt: string;
    }>;

    expect(body.code).toBe('RENTAL_LINK_REQUEST_CREATED');

    expect(body.data.status).toBe('PENDING');

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: created.contractId,
      },

      include: {
        codes: true,

        linkRequests: true,
      },
    });

    expect(persisted.status).toBe('WAITING_FOR_TENANT_VERIFICATION');

    expect(persisted.tenantId).toBeNull();

    expect(persisted.codes).toHaveLength(1);

    expect(persisted.codes[0].available).toBe(true);

    expect(persisted.codes[0].unavailableAt).toBeNull();

    expect(persisted.linkRequests).toHaveLength(1);

    expect(persisted.linkRequests[0].requesterUserId).toBe(tenant.id);

    expect(persisted.linkRequests[0].status).toBe('PENDING');
  });

  it('resubmits a Returned With Notes contract as a new revision while preserving history', async () => {
    const contractId = await seedReturnedContract();

    const key = `resubmit-${randomUUID()}`;

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/resubmit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', key)
      .send(validResubmitPayload(2))
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalResubmittedData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_CONTRACT_RESUBMITTED');

    expect(body.data).toMatchObject({
      contractId,

      status: 'WAITING_FOR_TENANT_REVIEW',

      revisionNumber: 3,

      scheduledPaymentAmount: 450,
    });

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'asc',
          },

          include: {
            property: true,

            schedule: {
              orderBy: {
                sequence: 'asc',
              },
            },

            tenantReview: true,
          },
        },

        historyEvents: {
          orderBy: {
            occurredAt: 'asc',
          },
        },
      },
    });

    expect(persisted.status).toBe('WAITING_FOR_TENANT_REVIEW');

    expect(persisted.tenantId).toBe(tenant.id);

    expect(persisted.revisions).toHaveLength(3);

    const returnedRevision = persisted.revisions[1];

    const newRevision = persisted.revisions[2];

    expect(returnedRevision.revisionNumber).toBe(2);

    expect(returnedRevision.tenantReview).toMatchObject({
      tenantId: tenant.id,

      status: 'RETURNED_WITH_NOTES',

      notes: 'Please correct the property information.',
    });

    expect(newRevision.revisionNumber).toBe(3);

    expect(newRevision.contractName).toBe('Corrected Apartment Rental');

    expect(newRevision.notes).toBe('Updated after tenant feedback.');

    expect(newRevision.property).toMatchObject({
      name: 'Al Yasmeen Apartment',

      floorNumber: '3',
    });

    expect(newRevision.schedule).toHaveLength(10);

    expect(newRevision.tenantReview).toMatchObject({
      tenantId: tenant.id,

      status: 'PENDING',

      notes: null,

      decidedAt: null,
    });

    expect(
      persisted.historyEvents.some(
        (event) => event.kind === 'REVISION' && event.revisionNumber === 3,
      ),
    ).toBe(true);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,

          action: 'RENTAL_CONTRACT_RESUBMITTED',

          entityId: contractId,
        },
      }),
    ).toBe(1);

    const replay = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/resubmit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', key)
      .send(validResubmitPayload(2))
      .expect(200);

    const replayBody = replay.body as SuccessEnvelope<RentalResubmittedData>;

    expect(replayBody.data).toEqual(body.data);

    expect(
      await prisma.rentalContractRevision.count({
        where: {
          contractId,
        },
      }),
    ).toBe(3);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,

          action: 'RENTAL_CONTRACT_RESUBMITTED',

          entityId: contractId,
        },
      }),
    ).toBe(1);
  });

  it('rejects a stale expected revision without creating a new revision', async () => {
    const contractId = await seedReturnedContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/resubmit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `stale-${randomUUID()}`)
      .send(validResubmitPayload(1));

    expectError(response, 409, 'RENTAL_REVISION_CONFLICT');

    expect(
      await prisma.rentalContractRevision.count({
        where: {
          contractId,
        },
      }),
    ).toBe(2);

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contractId,
      },

      select: {
        status: true,
      },
    });

    expect(persisted.status).toBe('RETURNED_WITH_NOTES');
  });

  it('blocks a non-landlord from resubmitting the returned contract', async () => {
    const contractId = await seedReturnedContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/resubmit`)
      .set('Authorization', `Bearer ${otherUser.accessToken}`)
      .set('Idempotency-Key', `forbidden-${randomUUID()}`)
      .send(validResubmitPayload(2));

    expectError(response, 403, 'RENTAL_CONTRACT_RESUBMIT_FORBIDDEN');

    expect(
      await prisma.rentalContractRevision.count({
        where: {
          contractId,
        },
      }),
    ).toBe(2);
  });
});
