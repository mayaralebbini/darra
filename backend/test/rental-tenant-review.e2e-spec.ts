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

interface CreatedRentalContract {
  contractId: string;
  revisionNumber: number;

  share: {
    appLink: string;
    contractCode: string;
    codeAvailable: boolean;
  };
}

interface LinkRequestCreated {
  requestId: string;
  status: 'PENDING';
  submittedAt: string;
}

interface TenantReviewResponse {
  contractId: string;
  displayId: string;
  contractName: string;
  status: string;
  revisionNumber: number;

  landlord: {
    userId: string;
    fullName: string;
  };

  description: string;

  startDate: string;
  endDate: string;

  monthlyRent: number;
  paymentFrequencyMonths: number;
  scheduledPaymentAmount: number;

  upfront: {
    received: boolean;
    amount: number;
    fullMonthsCovered: number;
    remainderAmount: number;
    firstDeductionDate: string | null;
  };

  terms: string;
  notes: string;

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

  schedule: Array<{
    sequence: number;
    periodStart: string;
    periodEnd: string;
    scheduledDate: string;
    amount: number;
    status: string;
  }>;

  revisionHistory: Array<{
    revisionNumber: number;
    submittedAt: string;
    tenantDecision: string;
    tenantNotes: string | null;
    decidedAt: string;
  }>;

  permissions: {
    canApprove: boolean;
    canReturnWithNotes: boolean;
  };
}

interface ApprovedContract {
  contractId: string;
  status: 'APPROVED';
  revisionNumber: number;
  approvedAt: string;
}

interface ReturnedContract {
  contractId: string;
  status: 'RETURNED_WITH_NOTES';
  revisionNumber: number;
  returnedAt: string;
}

interface ResubmittedContract {
  contractId: string;
  status: 'WAITING_FOR_TENANT_REVIEW';
  revisionNumber: number;
  scheduledPaymentAmount: number;
  updatedAt: string;
}

describe('DARRA Rentals batch 7E tenant contract review (e2e)', () => {
  const shareAppLink = 'https://training.example.test/rentals/join';

  const password = 'BatchSevenE123';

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

    termsVersion = `batch7e-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    config.set('rentals.shareAppLink', shareAppLink);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven E Landlord');

    tenant = await createAccount('Batch Seven E Tenant');

    otherUser = await createAccount('Batch Seven E Other User');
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
    } finally {
      if (app) {
        await app.close();
      }
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch7e-${suffix}@example.test`;

    const username = `batch7e_${suffix.slice(0, 18)}`;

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

  function validContractPayload() {
    return {
      contractName: 'Batch 7E Apartment Rental',

      startDate: '2027-01-01',
      endDate: '2027-12-31',

      monthlyRent: 450,
      paymentFrequencyMonths: 1,

      description: 'Training rental contract for tenant review.',

      terms: 'Simulated rental terms.',

      notes: 'Training landlord notes.',

      upfront: {
        received: true,
        amount: 900,
      },

      property: {
        name: 'Batch 7E Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Synthetic training address',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Synthetic training property.',
      },
    };
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(code);
    expect(Array.isArray(body.errors)).toBe(true);
  }

  async function createReviewReadyContract(): Promise<{
    contractId: string;
    requestId: string;
    revisionNumber: number;
  }> {
    const createResponse = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `create-7e-${randomUUID()}`)
      .send(validContractPayload())
      .expect(201);

    const createdBody =
      createResponse.body as SuccessEnvelope<CreatedRentalContract>;

    const contractId = createdBody.data.contractId;

    createdContractIds.add(contractId);

    const linkResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .set('Idempotency-Key', `link-7e-${randomUUID()}`)
      .send({
        code: createdBody.data.share.contractCode,
      })
      .expect(201);

    const linkBody = linkResponse.body as SuccessEnvelope<LinkRequestCreated>;

    await request(httpServer)
      .patch(`/api/rentals/link-requests/${linkBody.data.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    return {
      contractId,
      requestId: linkBody.data.requestId,
      revisionNumber: 1,
    };
  }

  it('requires authentication for review, approval and Return With Notes', async () => {
    const contractId = randomUUID();

    const reviewResponse = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}/review`,
    );

    expectError(reviewResponse, 401, 'AUTHENTICATION_REQUIRED');

    const approveResponse = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/approve`)
      .send({
        revisionNumber: 1,
      });

    expectError(approveResponse, 401, 'AUTHENTICATION_REQUIRED');

    const returnResponse = await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/return`)
      .send({
        revisionNumber: 1,
        notes: 'Please revise.',
      });

    expectError(returnResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('loads the complete authoritative review only for the verified linked tenant', async () => {
    const contract = await createReviewReadyContract();

    const response = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<TenantReviewResponse>;

    expect(body.code).toBe('RENTAL_CONTRACT_REVIEW_LOADED');

    expect(body.data).toMatchObject({
      contractId: contract.contractId,
      contractName: 'Batch 7E Apartment Rental',
      status: 'WAITING_FOR_TENANT_REVIEW',
      revisionNumber: 1,

      landlord: {
        userId: landlord.id,
        fullName: 'Batch Seven E Landlord',
      },

      description: 'Training rental contract for tenant review.',

      startDate: '2027-01-01',
      endDate: '2027-12-31',

      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      scheduledPaymentAmount: 450,

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2027-03-01',
      },

      terms: 'Simulated rental terms.',
      notes: 'Training landlord notes.',

      property: {
        name: 'Batch 7E Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Synthetic training address',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Synthetic training property.',
      },

      revisionHistory: [],

      permissions: {
        canApprove: true,
        canReturnWithNotes: true,
      },
    });

    expect(body.data.schedule).toHaveLength(10);

    expect(body.data.schedule[0]).toEqual({
      sequence: 1,
      periodStart: '2027-03-01',
      periodEnd: '2027-03-31',
      scheduledDate: '2027-03-01',
      amount: 450,
      status: 'SCHEDULED',
    });

    const landlordResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(landlordResponse, 403, 'RENTAL_REVIEW_FORBIDDEN');

    const unrelatedResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${otherUser.accessToken}`);

    expectError(unrelatedResponse, 403, 'RENTAL_REVIEW_FORBIDDEN');
  });

  it('approves the exact latest revision and stops at APPROVED', async () => {
    const contract = await createReviewReadyContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<ApprovedContract>;

    expect(body.code).toBe('RENTAL_CONTRACT_APPROVED');

    expect(body.data).toMatchObject({
      contractId: contract.contractId,
      status: 'APPROVED',
      revisionNumber: 1,
    });

    expect(Number.isFinite(Date.parse(body.data.approvedAt))).toBe(true);

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          include: {
            tenantReview: true,
          },
        },

        historyEvents: true,
      },
    });

    /*
     * Do not invent automatic READY_TO_START /
     * ACTIVE promotion in RNT-06.
     */
    expect(persisted.status).toBe('APPROVED');

    expect(persisted.approvedAt).not.toBeNull();

    expect(persisted.revisions[0].tenantReview).toMatchObject({
      tenantId: tenant.id,
      status: 'APPROVED',
      notes: null,
    });

    expect(persisted.revisions[0].tenantReview?.decidedAt).not.toBeNull();

    expect(
      persisted.historyEvents.filter(
        (event) =>
          event.revisionNumber === 1 &&
          (event.kind === 'TENANT_REVIEW' || event.kind === 'STATUS_CHANGE'),
      ),
    ).toHaveLength(2);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: tenant.id,
          action: 'RENTAL_CONTRACT_APPROVED',
          entityId: contract.contractId,
        },
      }),
    ).toBe(1);

    const readOnlyResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const readOnlyBody =
      readOnlyResponse.body as SuccessEnvelope<TenantReviewResponse>;

    expect(readOnlyBody.data.status).toBe('APPROVED');

    expect(readOnlyBody.data.permissions).toEqual({
      canApprove: false,
      canReturnWithNotes: false,
    });
  });

  it('returns the exact revision with normalized notes and preserves it for landlord resubmission', async () => {
    const contract = await createReviewReadyContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/return`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
        notes: '  Please correct the property floor information.  ',
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<ReturnedContract>;

    expect(body.code).toBe('RENTAL_CONTRACT_RETURNED');

    expect(body.data).toMatchObject({
      contractId: contract.contractId,
      status: 'RETURNED_WITH_NOTES',
      revisionNumber: 1,
    });

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          include: {
            tenantReview: true,
          },
        },

        historyEvents: true,
      },
    });

    expect(persisted.status).toBe('RETURNED_WITH_NOTES');

    expect(persisted.revisions[0].tenantReview).toMatchObject({
      tenantId: tenant.id,
      status: 'RETURNED_WITH_NOTES',
      notes: 'Please correct the property floor information.',
    });

    expect(persisted.revisions[0].tenantReview?.decidedAt).not.toBeNull();

    const reviewResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const reviewBody =
      reviewResponse.body as SuccessEnvelope<TenantReviewResponse>;

    expect(reviewBody.data.status).toBe('RETURNED_WITH_NOTES');

    expect(reviewBody.data.permissions).toEqual({
      canApprove: false,
      canReturnWithNotes: false,
    });
  });

  it('requires meaningful Return With Notes text without mutating the pending review', async () => {
    const contract = await createReviewReadyContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/return`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
        notes: '      ',
      });

    expectError(response, 400, 'INVALID_RENTAL_REVIEW_DECISION');

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          include: {
            tenantReview: true,
          },
        },
      },
    });

    expect(persisted.status).toBe('WAITING_FOR_TENANT_REVIEW');

    expect(persisted.revisions[0].tenantReview).toMatchObject({
      status: 'PENDING',
      notes: null,
      decidedAt: null,
    });
  });

  it('rejects an outdated revision without mutating the latest review', async () => {
    const contract = await createReviewReadyContract();

    const response = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 2,
      });

    expectError(response, 409, 'RENTAL_REVISION_CONFLICT');

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          include: {
            tenantReview: true,
          },
        },
      },
    });

    expect(persisted.status).toBe('WAITING_FOR_TENANT_REVIEW');

    expect(persisted.revisions[0].tenantReview?.status).toBe('PENDING');
  });

  it('blocks non-tenants from both review decisions without mutation', async () => {
    const contract = await createReviewReadyContract();

    const landlordApprove = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        revisionNumber: 1,
      });

    expectError(landlordApprove, 403, 'RENTAL_REVIEW_FORBIDDEN');

    const unrelatedReturn = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/return`)
      .set('Authorization', `Bearer ${otherUser.accessToken}`)
      .send({
        revisionNumber: 1,
        notes: 'Unauthorized attempt.',
      });

    expectError(unrelatedReturn, 403, 'RENTAL_REVIEW_FORBIDDEN');

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },
    });

    expect(persisted.status).toBe('WAITING_FOR_TENANT_REVIEW');
  });

  it('prevents a second decision after the review was processed', async () => {
    const contract = await createReviewReadyContract();

    await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
      })
      .expect(200);

    const secondApprove = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
      });

    expectError(secondApprove, 409, 'RENTAL_REVIEW_ALREADY_PROCESSED');

    const returnAfterApproval = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/return`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
        notes: 'This must not replace the approval.',
      });

    expectError(returnAfterApproval, 409, 'RENTAL_REVIEW_ALREADY_PROCESSED');

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: tenant.id,
          action: 'RENTAL_CONTRACT_APPROVED',
          entityId: contract.contractId,
        },
      }),
    ).toBe(1);
  });

  it('serializes concurrent tenant approvals into one business decision', async () => {
    const contract = await createReviewReadyContract();

    const executeApproval = () =>
      request(httpServer)
        .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
        .set('Authorization', `Bearer ${tenant.accessToken}`)
        .send({
          revisionNumber: 1,
        });

    const responses = await Promise.all([executeApproval(), executeApproval()]);

    const statuses = responses
      .map((response) => response.status)
      .sort((left, right) => left - right);

    expect(statuses).toEqual([200, 409]);

    const conflict = responses.find((response) => response.status === 409);

    expect(conflict).toBeDefined();

    if (!conflict) {
      throw new Error('Expected one concurrent decision conflict.');
    }

    const conflictBody = conflict.body as ErrorEnvelope;

    expect([
      'RENTAL_REVIEW_ALREADY_PROCESSED',
      'RENTAL_CONTRACT_STATE_CONFLICT',
    ]).toContain(conflictBody.code);

    const revisions = await prisma.rentalContractRevision.findMany({
      where: {
        contractId: contract.contractId,
      },

      select: {
        id: true,
      },
    });

    expect(
      await prisma.rentalTenantReview.count({
        where: {
          revisionId: {
            in: revisions.map((revision) => revision.id),
          },

          status: 'APPROVED',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: tenant.id,
          action: 'RENTAL_CONTRACT_APPROVED',
          entityId: contract.contractId,
        },
      }),
    ).toBe(1);
  });

  it('preserves returned revision history through landlord resubmission and lets the tenant approve only the new revision', async () => {
    const contract = await createReviewReadyContract();

    await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/return`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
        notes: 'Please correct the property floor.',
      })
      .expect(200);

    const correctedPayload = {
      ...validContractPayload(),

      contractName: 'Batch 7E Corrected Apartment Rental',

      notes: 'Updated after tenant feedback.',

      property: {
        ...validContractPayload().property,
        floorNumber: '4',
      },

      expectedRevisionNumber: 1,
    };

    const resubmitResponse = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/resubmit`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `resubmit-7e-${randomUUID()}`)
      .send(correctedPayload)
      .expect(200);

    const resubmitBody =
      resubmitResponse.body as SuccessEnvelope<ResubmittedContract>;

    expect(resubmitBody.code).toBe('RENTAL_CONTRACT_RESUBMITTED');

    expect(resubmitBody.data).toMatchObject({
      contractId: contract.contractId,
      status: 'WAITING_FOR_TENANT_REVIEW',
      revisionNumber: 2,
      scheduledPaymentAmount: 450,
    });

    const reviewResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contract.contractId}/review`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const reviewBody =
      reviewResponse.body as SuccessEnvelope<TenantReviewResponse>;

    expect(reviewBody.data).toMatchObject({
      contractId: contract.contractId,

      contractName: 'Batch 7E Corrected Apartment Rental',

      status: 'WAITING_FOR_TENANT_REVIEW',

      revisionNumber: 2,

      notes: 'Updated after tenant feedback.',

      property: {
        floorNumber: '4',
      },

      permissions: {
        canApprove: true,
        canReturnWithNotes: true,
      },
    });

    expect(reviewBody.data.revisionHistory).toHaveLength(1);

    const previousRevision = reviewBody.data.revisionHistory[0];

    expect(previousRevision).toMatchObject({
      revisionNumber: 1,
      tenantDecision: 'RETURNED_WITH_NOTES',
      tenantNotes: 'Please correct the property floor.',
    });

    expect(Number.isFinite(Date.parse(previousRevision.submittedAt))).toBe(
      true,
    );

    expect(Number.isFinite(Date.parse(previousRevision.decidedAt))).toBe(true);

    /*
     * The stale revision must no longer be actionable.
     */
    const staleApproval = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 1,
      });

    expectError(staleApproval, 409, 'RENTAL_REVISION_CONFLICT');

    /*
     * Only the latest revision may now receive final
     * tenant approval.
     */
    const latestApproval = await request(httpServer)
      .patch(`/api/rentals/contracts/${contract.contractId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        revisionNumber: 2,
      })
      .expect(200);

    const latestApprovalBody =
      latestApproval.body as SuccessEnvelope<ApprovedContract>;

    expect(latestApprovalBody.data).toMatchObject({
      contractId: contract.contractId,
      status: 'APPROVED',
      revisionNumber: 2,
    });

    const persisted = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contract.contractId,
      },

      include: {
        revisions: {
          orderBy: {
            revisionNumber: 'asc',
          },

          include: {
            tenantReview: true,
            property: true,
          },
        },
      },
    });

    expect(persisted.status).toBe('APPROVED');

    expect(persisted.revisions).toHaveLength(2);

    expect(persisted.revisions[0].tenantReview).toMatchObject({
      status: 'RETURNED_WITH_NOTES',
      notes: 'Please correct the property floor.',
    });

    expect(persisted.revisions[1].tenantReview).toMatchObject({
      status: 'APPROVED',
      notes: null,
    });

    expect(persisted.revisions[1].property?.floorNumber).toBe('4');
  });
});
