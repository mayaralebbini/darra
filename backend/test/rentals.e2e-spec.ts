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
  fullName: string;
  email: string;
  accessToken: string;
}

interface SeededRental {
  contractId: string;
  displayId: string;
  code: string;
}

interface RentalHomeData {
  summary: {
    totalContracts: number;
    needsAttentionCount: number;
  };

  permissions: {
    canCreateContract: boolean;
    canSubmitContractCode: boolean;
  };

  needsAttention: Array<{
    type: string;
    contractId: string;
    requestId: string | null;
    title: string;
    createdAt: string;
  }>;

  contracts: Array<{
    contractId: string;
    displayId: string;
    contractName: string;
    role: 'LANDLORD' | 'TENANT';
    status: string;
    propertyName: string;
    otherParty: string | null;
    monthlyRent: number;
    paymentFrequencyMonths: number;
    startDate: string;
    endDate: string;

    permissions: {
      canOpen: boolean;
      canEdit: boolean;
      canReviewTenantVerification: boolean;
      canReviewContract: boolean;
      canRequestTermination: boolean;
      canReviewTermination: boolean;
    };
  }>;
}

interface RentalLinkRequestData {
  requestId: string;
  status: 'PENDING';
  submittedAt: string;
}

describe('DARRA Rentals batch 7A (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  let landlord: TestAccount;
  let candidate: TestAccount;

  const password = 'BatchSevenA123';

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

    termsVersion = `batch7a-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven A Landlord');

    candidate = await createAccount('Batch Seven A Candidate');
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        const emails = Array.from(createdEmails);

        const contractIds = Array.from(createdContractIds);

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

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `batch7a_${suffix.slice(0, 18)}`;

    const email = `batch7a-${suffix}@example.test`;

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
      fullName,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  function generateCode(): string {
    return randomBytes(3).toString('hex').toUpperCase();
  }

  async function seedRental(input?: {
    status?:
      | 'DRAFT'
      | 'WAITING_FOR_TENANT_VERIFICATION'
      | 'TENANT_VERIFICATION_REJECTED'
      | 'WAITING_FOR_TENANT_REVIEW'
      | 'RETURNED_WITH_NOTES'
      | 'APPROVED'
      | 'READY_TO_START'
      | 'ACTIVE'
      | 'EXPIRED'
      | 'TERMINATION_REQUESTED'
      | 'TERMINATION_REJECTED'
      | 'TERMINATED'
      | 'CANCELLED';

    tenantId?: string | null;
    codeAvailable?: boolean;
  }): Promise<SeededRental> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const displayId = `RNT-${suffix}`;

    const code = generateCode();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId,
        landlordId: landlord.id,
        tenantId: input?.tenantId ?? null,
        status: input?.status ?? 'WAITING_FOR_TENANT_VERIFICATION',
      },
    });

    const revision = await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: landlord.id,

        contractName: `Batch 7A Contract ${suffix}`,

        startDate: new Date('2026-10-01T00:00:00.000Z'),

        endDate: new Date('2027-09-30T00:00:00.000Z'),

        monthlyRent: 450,

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: 450,

        description: 'Synthetic rental contract.',

        terms: 'Synthetic training terms.',

        notes: 'Training data only.',
      },
    });

    await prisma.rentalPropertySnapshot.create({
      data: {
        revisionId: revision.id,

        name: 'Batch 7A Apartment',

        type: 'APARTMENT',

        governorate: 'Amman',

        cityArea: 'Training Area',

        detailedAddress: 'Synthetic training address',

        buildingNumber: '10',

        floorNumber: '2',

        unitNumber: '4',

        rooms: 3,
        bathrooms: 2,

        approximateAreaSqM: 120,

        furnished: false,

        description: 'Synthetic property.',
      },
    });

    await prisma.rentalContractCode.create({
      data: {
        contractId: contract.id,
        code,

        available: input?.codeAvailable ?? true,

        unavailableAt: input?.codeAvailable === false ? new Date() : null,
      },
    });

    createdContractIds.add(contract.id);

    return {
      contractId: contract.id,
      displayId,
      code,
    };
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(code);
    expect(Array.isArray(body.errors)).toBe(true);
  }

  it('requires authentication for Rentals Home and Contract Code submission', async () => {
    const homeResponse = await request(httpServer).get(
      '/api/rentals/contracts/me',
    );

    expectError(homeResponse, 401, 'AUTHENTICATION_REQUIRED');

    const submitResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Idempotency-Key', randomUUID())
      .send({
        code: 'ABC123',
      });

    expectError(submitResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('returns a valid empty Rentals Home', async () => {
    const response = await request(httpServer)
      .get('/api/rentals/contracts/me')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RentalHomeData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_HOME_LOADED');

    expect(body.data).toEqual({
      summary: {
        totalContracts: 0,
        needsAttentionCount: 0,
      },

      permissions: {
        canCreateContract: true,
        canSubmitContractCode: true,
      },

      needsAttention: [],
      contracts: [],
    });
  });

  it('creates a privacy-safe tenant verification request without linking the tenant or consuming the Contract Code', async () => {
    const rental = await seedRental();

    const response = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: ` ${rental.code.toLowerCase()} `,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<RentalLinkRequestData>;

    expect(body.success).toBe(true);

    expect(body.code).toBe('RENTAL_LINK_REQUEST_CREATED');

    expect(Object.keys(body.data).sort()).toEqual(
      ['requestId', 'status', 'submittedAt'].sort(),
    );

    expect(body.data.status).toBe('PENDING');

    expect(Date.parse(body.data.submittedAt)).not.toBeNaN();

    /*
     * No protected rental data is returned to
     * the candidate through Submit Contract Code.
     */
    const serializedResponse = JSON.stringify(body.data);

    expect(serializedResponse).not.toContain(rental.displayId);

    expect(serializedResponse).not.toContain('Batch 7A Apartment');

    expect(serializedResponse).not.toContain('450');

    const storedContract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: rental.contractId,
      },
      select: {
        tenantId: true,
        status: true,
      },
    });

    expect(storedContract.tenantId).toBeNull();

    expect(storedContract.status).toBe('WAITING_FOR_TENANT_VERIFICATION');

    const storedCode = await prisma.rentalContractCode.findUniqueOrThrow({
      where: {
        code: rental.code,
      },
      select: {
        available: true,
        unavailableAt: true,
      },
    });

    expect(storedCode.available).toBe(true);

    expect(storedCode.unavailableAt).toBeNull();

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: rental.contractId,
          requesterUserId: candidate.id,
          status: 'PENDING',
        },
      }),
    ).toBe(1);

    /*
     * Candidate still has zero connected contracts.
     */
    const candidateHome = await request(httpServer)
      .get('/api/rentals/contracts/me')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .expect(200);

    const candidateBody = candidateHome.body as SuccessEnvelope<RentalHomeData>;

    expect(candidateBody.data.contracts).toEqual([]);

    expect(candidateBody.data.needsAttention).toEqual([]);

    /*
     * Landlord sees the verification action.
     */
    const landlordHome = await request(httpServer)
      .get('/api/rentals/contracts/me')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const landlordBody = landlordHome.body as SuccessEnvelope<RentalHomeData>;

    expect(landlordBody.data.summary).toEqual({
      totalContracts: 1,
      needsAttentionCount: 1,
    });

    expect(landlordBody.data.contracts[0]).toMatchObject({
      contractId: rental.contractId,
      role: 'LANDLORD',
      status: 'WAITING_FOR_TENANT_VERIFICATION',
      otherParty: null,

      permissions: {
        canReviewTenantVerification: true,
      },
    });

    expect(landlordBody.data.needsAttention[0]).toMatchObject({
      type: 'TENANT_VERIFICATION',
      contractId: rental.contractId,
      requestId: body.data.requestId,
    });
  });

  it('replays the same Idempotency-Key without creating another link request or audit event', async () => {
    const rental = await seedRental();

    const key = randomUUID();

    const first = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', key)
      .send({
        code: rental.code,
      })
      .expect(201);

    const firstBody = first.body as SuccessEnvelope<RentalLinkRequestData>;

    const second = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', key)
      .send({
        code: rental.code,
      })
      .expect(201);

    const secondBody = second.body as SuccessEnvelope<RentalLinkRequestData>;

    expect(secondBody.data).toEqual(firstBody.data);

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: rental.contractId,
          requesterUserId: candidate.id,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: candidate.id,
          action: 'RENTAL_LINK_REQUEST_CREATED',
          entityId: firstBody.data.requestId,
        },
      }),
    ).toBe(1);
  });

  it('rejects reuse of one Idempotency-Key with a different Contract Code', async () => {
    const firstRental = await seedRental();

    const secondRental = await seedRental();

    const key = randomUUID();

    await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', key)
      .send({
        code: firstRental.code,
      })
      .expect(201);

    const response = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', key)
      .send({
        code: secondRental.code,
      });

    expectError(response, 409, 'IDEMPOTENCY_CONFLICT');

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: secondRental.contractId,
          requesterUserId: candidate.id,
        },
      }),
    ).toBe(0);
  });

  it('blocks the same effective pending verification request submitted with a new key', async () => {
    const rental = await seedRental();

    await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: rental.code,
      })
      .expect(201);

    const second = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: rental.code,
      });

    expectError(second, 409, 'DUPLICATE_RENTAL_LINK_REQUEST');

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: rental.contractId,
          requesterUserId: candidate.id,
          status: 'PENDING',
        },
      }),
    ).toBe(1);
  });

  it('rejects an unavailable Contract Code and the landlord cannot use their own code', async () => {
    const unavailableRental = await seedRental({
      codeAvailable: false,
    });

    const unavailableResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: unavailableRental.code,
      });

    expectError(unavailableResponse, 409, 'CONTRACT_CODE_UNAVAILABLE');

    const ownRental = await seedRental();

    const landlordResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: ownRental.code,
      });

    expectError(landlordResponse, 409, 'CONTRACT_CODE_UNAVAILABLE');
  });

  it('does not silently reopen Contract Code reuse after tenant verification rejection', async () => {
    const rental = await seedRental({
      status: 'TENANT_VERIFICATION_REJECTED',
    });

    const response = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${candidate.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        code: rental.code,
      });

    expectError(response, 409, 'CONTRACT_CODE_UNAVAILABLE');

    const stored = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: rental.contractId,
      },
      select: {
        status: true,
        tenantId: true,
      },
    });

    expect(stored.status).toBe('TENANT_VERIFICATION_REJECTED');

    expect(stored.tenantId).toBeNull();

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: rental.contractId,
        },
      }),
    ).toBe(0);
  });

  it('serializes concurrent retry attempts without creating duplicate link requests', async () => {
    const rental = await seedRental();

    const key = randomUUID();

    const makeRequest = () =>
      request(httpServer)
        .post('/api/rentals/contracts/link-requests/by-code')
        .set('Authorization', `Bearer ${candidate.accessToken}`)
        .set('Idempotency-Key', key)
        .send({
          code: rental.code,
        });

    const [first, second] = await Promise.all([makeRequest(), makeRequest()]);

    expect([first.status, second.status].some((status) => status === 201)).toBe(
      true,
    );

    for (const response of [first, second]) {
      if (response.status === 201) {
        const body = response.body as SuccessEnvelope<RentalLinkRequestData>;

        expect(body.code).toBe('RENTAL_LINK_REQUEST_CREATED');

        continue;
      }

      expectError(response, 409, 'IDEMPOTENCY_IN_PROGRESS');
    }

    expect(
      await prisma.rentalLinkRequest.count({
        where: {
          contractId: rental.contractId,
          requesterUserId: candidate.id,
        },
      }),
    ).toBe(1);
  });
});
