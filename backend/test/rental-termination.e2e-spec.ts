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

interface CreateTerminationData {
  requestId: string;
  contractId: string;
  status: 'PENDING';
  contractStatus: 'TERMINATION_REQUESTED';
  requestedByRole: 'LANDLORD' | 'TENANT';
  requestedAt: string;
}

interface ReadTerminationData {
  requestId: string;
  contractId: string;
  status: 'PENDING' | 'APPROVED' | 'REJECTED';

  requester: {
    userId: string;
    role: 'LANDLORD' | 'TENANT';
    fullName: string;
  };

  reason: string;
  requestedAt: string;

  permissions: {
    canApprove: boolean;
    canReject: boolean;
  };

  decision: {
    status: 'APPROVED' | 'REJECTED';
    decidedAt: string;
    effectiveAt: string | null;
    note: string | null;
  } | null;
}

interface ApproveTerminationData {
  requestId: string;
  contractId: string;
  requestStatus: 'APPROVED';
  contractStatus: 'TERMINATED';
  effectiveAt: string;
}

interface RejectTerminationData {
  requestId: string;
  contractId: string;
  requestStatus: 'REJECTED';
  contractStatus: 'TERMINATION_REJECTED';
  decidedAt: string;
}

type SeedContractStatus = 'ACTIVE' | 'APPROVED' | 'TERMINATION_REJECTED';

describe('DARRA Rentals batch 7G termination workflow (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let landlord: TestAccount;
  let tenant: TestAccount;
  let outsider: TestAccount;

  let termsVersion: string;

  const password = 'BatchSevenG123';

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

    termsVersion = `batch7g-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven G Landlord');
    tenant = await createAccount('Batch Seven G Tenant');
    outsider = await createAccount('Batch Seven G Outsider');
  }, 30_000);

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

    const email = `batch7g-${suffix}@example.test`;

    const username = `batch7g_${suffix.slice(0, 18)}`;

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

  async function seedContract(
    status: SeedContractStatus = 'ACTIVE',
  ): Promise<string> {
    const suffix = randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase();

    const contract = await prisma.rentalContract.create({
      data: {
        displayId: `RNT-${suffix}`,
        landlordId: landlord.id,
        tenantId: tenant.id,
        status,
      },
    });

    createdContractIds.add(contract.id);

    await prisma.rentalContractRevision.create({
      data: {
        contractId: contract.id,
        revisionNumber: 1,
        createdByUserId: landlord.id,

        contractName: 'Batch Seven G Rental',

        startDate: new Date('2026-09-01T00:00:00.000Z'),
        endDate: new Date('2027-08-31T00:00:00.000Z'),

        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: 450,

        description: 'Synthetic rental contract for batch 7G testing.',
        terms: 'Simulated rental terms only.',
        notes: 'Batch 7G landlord notes.',

        upfrontReceived: false,
        upfrontAmount: 0,
        upfrontFullMonthsCovered: 0,
        upfrontRemainderAmount: 0,

        firstDeductionDate: new Date('2026-09-01T00:00:00.000Z'),
      },
    });

    return contract.id;
  }

  async function createTerminationRequest(options: {
    contractId: string;
    actor: TestAccount;
    reason?: string;
    idempotencyKey?: string;
  }): Promise<CreateTerminationData> {
    const response = await request(httpServer)
      .post(`/api/rentals/contracts/${options.contractId}/termination-requests`)
      .set('Authorization', `Bearer ${options.actor.accessToken}`)
      .set('Idempotency-Key', options.idempotencyKey ?? randomUUID())
      .send({
        reason:
          options.reason ??
          'The parties want to end the simulated rental relationship early.',
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<CreateTerminationData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('RENTAL_TERMINATION_REQUEST_CREATED');

    return body.data;
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(code);
    expect(Array.isArray(body.errors)).toBe(true);
  }

  it('requires authentication for all RNT-08 and RNT-09 termination endpoints', async () => {
    const contractId = randomUUID();
    const requestId = randomUUID();

    const createResponse = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: 'Authentication should be required.',
      });

    expectError(createResponse, 401, 'AUTHENTICATION_REQUIRED');

    const readResponse = await request(httpServer).get(
      `/api/rentals/contracts/${contractId}/termination-request`,
    );

    expectError(readResponse, 401, 'AUTHENTICATION_REQUIRED');

    const approveResponse = await request(httpServer).patch(
      `/api/rental-termination-requests/${requestId}/approve`,
    );

    expectError(approveResponse, 401, 'AUTHENTICATION_REQUIRED');

    const rejectResponse = await request(httpServer)
      .patch(`/api/rental-termination-requests/${requestId}/reject`)
      .send({
        note: 'Authentication should be required.',
      });

    expectError(rejectResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('creates a pending mutual-termination request without terminating the contract', async () => {
    const contractId = await seedContract();

    const response = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason:
          '  The parties want to end the simulated rental relationship early.  ',
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<CreateTerminationData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('RENTAL_TERMINATION_REQUEST_CREATED');

    expect(body.message).toBe(
      "Termination request sent. The contract remains active pending the other party's decision.",
    );

    expect(body.data).toMatchObject({
      contractId,
      status: 'PENDING',
      contractStatus: 'TERMINATION_REQUESTED',
      requestedByRole: 'LANDLORD',
    });

    expect(body.data.requestId).toEqual(expect.any(String));

    expect(Number.isFinite(new Date(body.data.requestedAt).getTime())).toBe(
      true,
    );

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contractId,
      },
    });

    expect(contract.status).toBe('TERMINATION_REQUESTED');
    expect(contract.terminatedAt).toBeNull();

    const termination = await prisma.rentalTerminationRequest.findUniqueOrThrow(
      {
        where: {
          id: body.data.requestId,
        },
      },
    );

    expect(termination).toMatchObject({
      contractId,
      requesterUserId: landlord.id,
      requesterRole: 'LANDLORD',
      reason:
        'The parties want to end the simulated rental relationship early.',
      status: 'PENDING',
      decisionByUserId: null,
      decisionNote: null,
      decidedAt: null,
      effectiveAt: null,
    });

    expect(
      await prisma.rentalContractHistoryEvent.count({
        where: {
          contractId,
          kind: 'TERMINATION',
          title: 'Termination Requested',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TERMINATION_REQUEST_CREATED',
          entityId: body.data.requestId,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.notification.count({
        where: {
          userId: tenant.id,
          module: 'RENTALS',
          type: 'RENTAL_TERMINATION_REQUESTED',
        },
      }),
    ).toBeGreaterThanOrEqual(1);
  });

  it('replays the same Idempotency-Key, rejects changed reuse, and prevents another pending request', async () => {
    const contractId = await seedContract();

    const idempotencyKey = randomUUID();

    const firstResponse = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', idempotencyKey)
      .send({
        reason: 'Mutual termination requested.',
      })
      .expect(201);

    const firstBody =
      firstResponse.body as SuccessEnvelope<CreateTerminationData>;

    const replayResponse = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', idempotencyKey)
      .send({
        reason: 'Mutual termination requested.',
      })
      .expect(201);

    const replayBody =
      replayResponse.body as SuccessEnvelope<CreateTerminationData>;

    expect(replayBody.code).toBe('RENTAL_TERMINATION_REQUEST_CREATED');

    expect(replayBody.data).toEqual(firstBody.data);

    expect(
      await prisma.rentalTerminationRequest.count({
        where: {
          contractId,
        },
      }),
    ).toBe(1);

    const changedReuse = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', idempotencyKey)
      .send({
        reason: 'A different termination reason.',
      });

    expectError(changedReuse, 409, 'IDEMPOTENCY_CONFLICT');

    const secondIntentionalRequest = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: 'Another intentional request.',
      });

    expectError(
      secondIntentionalRequest,
      409,
      'RENTAL_TERMINATION_ALREADY_PENDING',
    );

    expect(
      await prisma.rentalTerminationRequest.count({
        where: {
          contractId,
          status: 'PENDING',
        },
      }),
    ).toBe(1);
  });

  it('validates RNT-08 reason, authorization, contract existence, and lifecycle eligibility', async () => {
    const activeContractId = await seedContract();

    const blankReason = await request(httpServer)
      .post(`/api/rentals/contracts/${activeContractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: '       ',
      });

    expectError(blankReason, 400, 'INVALID_TERMINATION_REQUEST');

    const missingKey = await request(httpServer)
      .post(`/api/rentals/contracts/${activeContractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        reason: 'A valid reason without an idempotency key.',
      });

    expectError(missingKey, 400, 'IDEMPOTENCY_KEY_REQUIRED');

    const outsiderAttempt = await request(httpServer)
      .post(`/api/rentals/contracts/${activeContractId}/termination-requests`)
      .set('Authorization', `Bearer ${outsider.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: 'An outsider must not request termination.',
      });

    expectError(outsiderAttempt, 403, 'RENTAL_TERMINATION_REQUEST_FORBIDDEN');

    const missingContract = await request(httpServer)
      .post(`/api/rentals/contracts/${randomUUID()}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: 'The contract does not exist.',
      });

    expectError(missingContract, 404, 'RENTAL_CONTRACT_NOT_FOUND');

    const approvedContractId = await seedContract('APPROVED');

    const wrongLifecycle = await request(httpServer)
      .post(`/api/rentals/contracts/${approvedContractId}/termination-requests`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason: 'Only the approved ACTIVE entry point is supported.',
      });

    expectError(wrongLifecycle, 409, 'RENTAL_TERMINATION_STATE_CONFLICT');
  });

  it('returns the same pending request with requester-safe and responder-actionable permissions', async () => {
    const contractId = await seedContract();

    const created = await createTerminationRequest({
      contractId,
      actor: landlord,
      reason: '  Mutual termination requested by the landlord.  ',
    });

    const requesterResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/termination-request`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const requesterBody =
      requesterResponse.body as SuccessEnvelope<ReadTerminationData>;

    expect(requesterBody.code).toBe('RENTAL_TERMINATION_REQUEST_LOADED');

    expect(requesterBody.data).toEqual({
      requestId: created.requestId,
      contractId,
      status: 'PENDING',

      requester: {
        userId: landlord.id,
        role: 'LANDLORD',
        fullName: 'Batch Seven G Landlord',
      },

      reason: 'Mutual termination requested by the landlord.',
      requestedAt: created.requestedAt,

      permissions: {
        canApprove: false,
        canReject: false,
      },

      decision: null,
    });

    const responderResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/termination-request`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const responderBody =
      responderResponse.body as SuccessEnvelope<ReadTerminationData>;

    expect(responderBody.data.requestId).toBe(created.requestId);

    expect(responderBody.data.permissions).toEqual({
      canApprove: true,
      canReject: true,
    });

    expect(responderBody.data.decision).toBeNull();

    const outsiderResponse = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/termination-request`)
      .set('Authorization', `Bearer ${outsider.accessToken}`);

    expectError(outsiderResponse, 403, 'RENTAL_TERMINATION_REQUEST_FORBIDDEN');
  });

  it('blocks the requester from deciding their own pending termination request', async () => {
    const contractId = await seedContract();

    const created = await createTerminationRequest({
      contractId,
      actor: landlord,
    });

    const approveOwnRequest = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(
      approveOwnRequest,
      403,
      'RENTAL_TERMINATION_DECISION_FORBIDDEN',
    );

    const rejectOwnRequest = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/reject`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        note: 'The requester cannot decide this request.',
      });

    expectError(rejectOwnRequest, 403, 'RENTAL_TERMINATION_DECISION_FORBIDDEN');

    const requestRecord =
      await prisma.rentalTerminationRequest.findUniqueOrThrow({
        where: {
          id: created.requestId,
        },
      });

    expect(requestRecord.status).toBe('PENDING');
    expect(requestRecord.decisionByUserId).toBeNull();
  });

  it('atomically approves mutual termination and preserves the processed request as read-only', async () => {
    const contractId = await seedContract();

    const created = await createTerminationRequest({
      contractId,
      actor: landlord,
    });

    const response = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ApproveTerminationData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('RENTAL_TERMINATION_APPROVED');

    expect(body.message).toBe('Contract terminated by mutual approval.');

    expect(body.data).toMatchObject({
      requestId: created.requestId,
      contractId,
      requestStatus: 'APPROVED',
      contractStatus: 'TERMINATED',
    });

    expect(Number.isFinite(new Date(body.data.effectiveAt).getTime())).toBe(
      true,
    );

    const requestRecord =
      await prisma.rentalTerminationRequest.findUniqueOrThrow({
        where: {
          id: created.requestId,
        },
      });

    expect(requestRecord.status).toBe('APPROVED');
    expect(requestRecord.decisionByUserId).toBe(tenant.id);
    expect(requestRecord.decisionNote).toBeNull();
    expect(requestRecord.decidedAt).not.toBeNull();
    expect(requestRecord.effectiveAt).not.toBeNull();

    expect(requestRecord.decidedAt?.getTime()).toBe(
      requestRecord.effectiveAt?.getTime(),
    );

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contractId,
      },
    });

    expect(contract.status).toBe('TERMINATED');
    expect(contract.terminatedAt).not.toBeNull();

    expect(contract.terminatedAt?.getTime()).toBe(
      requestRecord.effectiveAt?.getTime(),
    );

    expect(
      await prisma.rentalContractHistoryEvent.count({
        where: {
          contractId,
          kind: 'TERMINATION',
          title: 'Contract Terminated',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: tenant.id,
          action: 'RENTAL_TERMINATION_APPROVED',
          entityId: created.requestId,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.notification.count({
        where: {
          userId: landlord.id,
          module: 'RENTALS',
          type: 'RENTAL_TERMINATION_UPDATED',
        },
      }),
    ).toBeGreaterThanOrEqual(1);

    const processedRead = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/termination-request`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const processedBody =
      processedRead.body as SuccessEnvelope<ReadTerminationData>;

    expect(processedBody.data.status).toBe('APPROVED');

    expect(processedBody.data.permissions).toEqual({
      canApprove: false,
      canReject: false,
    });

    expect(processedBody.data.decision).toEqual({
      status: 'APPROVED',
      decidedAt: requestRecord.decidedAt?.toISOString(),
      effectiveAt: requestRecord.effectiveAt?.toISOString(),
      note: null,
    });

    const duplicateDecision = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`);

    expectError(duplicateDecision, 409, 'RENTAL_TERMINATION_ALREADY_DECIDED');
  });

  it('rejects termination, normalizes the optional note, and does not fabricate future termination eligibility', async () => {
    const contractId = await seedContract();

    const created = await createTerminationRequest({
      contractId,
      actor: tenant,
      reason: 'Tenant requests mutual termination.',
    });

    expect(created.requestedByRole).toBe('TENANT');

    const response = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/reject`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        note: '  I do not agree to terminate the contract.  ',
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<RejectTerminationData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('RENTAL_TERMINATION_REJECTED');

    expect(body.message).toBe(
      'Termination request rejected. The contract remains active.',
    );

    expect(body.data).toMatchObject({
      requestId: created.requestId,
      contractId,
      requestStatus: 'REJECTED',
      contractStatus: 'TERMINATION_REJECTED',
    });

    expect(Number.isFinite(new Date(body.data.decidedAt).getTime())).toBe(true);

    const requestRecord =
      await prisma.rentalTerminationRequest.findUniqueOrThrow({
        where: {
          id: created.requestId,
        },
      });

    expect(requestRecord.status).toBe('REJECTED');
    expect(requestRecord.decisionByUserId).toBe(landlord.id);
    expect(requestRecord.decisionNote).toBe(
      'I do not agree to terminate the contract.',
    );
    expect(requestRecord.decidedAt).not.toBeNull();
    expect(requestRecord.effectiveAt).toBeNull();

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: contractId,
      },
    });

    expect(contract.status).toBe('TERMINATION_REJECTED');
    expect(contract.terminatedAt).toBeNull();

    expect(
      await prisma.rentalContractHistoryEvent.count({
        where: {
          contractId,
          kind: 'TERMINATION',
          title: 'Termination Rejected',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TERMINATION_REJECTED',
          entityId: created.requestId,
        },
      }),
    ).toBe(1);

    const processedRead = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/termination-request`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .expect(200);

    const processedBody =
      processedRead.body as SuccessEnvelope<ReadTerminationData>;

    expect(processedBody.data.status).toBe('REJECTED');

    expect(processedBody.data.permissions).toEqual({
      canApprove: false,
      canReject: false,
    });

    expect(processedBody.data.decision).toEqual({
      status: 'REJECTED',
      decidedAt: requestRecord.decidedAt?.toISOString(),
      effectiveAt: null,
      note: 'I do not agree to terminate the contract.',
    });

    const anotherRequest = await request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/termination-requests`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        reason:
          'A rejected request must not silently restore future eligibility.',
      });

    expectError(anotherRequest, 409, 'RENTAL_TERMINATION_STATE_CONFLICT');
  });

  it('normalizes a whitespace-only rejection note to null', async () => {
    const contractId = await seedContract();

    const created = await createTerminationRequest({
      contractId,
      actor: landlord,
    });

    const response = await request(httpServer)
      .patch(`/api/rental-termination-requests/${created.requestId}/reject`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        note: '          ',
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<RejectTerminationData>;

    expect(body.code).toBe('RENTAL_TERMINATION_REJECTED');

    const requestRecord =
      await prisma.rentalTerminationRequest.findUniqueOrThrow({
        where: {
          id: created.requestId,
        },
      });

    expect(requestRecord.status).toBe('REJECTED');
    expect(requestRecord.decisionNote).toBeNull();
    expect(requestRecord.effectiveAt).toBeNull();
  });

  it('returns safe not-found errors for missing termination resources', async () => {
    const activeContractId = await seedContract();

    const noRequest = await request(httpServer)
      .get(`/api/rentals/contracts/${activeContractId}/termination-request`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(noRequest, 404, 'RENTAL_TERMINATION_REQUEST_NOT_FOUND');

    const missingContract = await request(httpServer)
      .get(`/api/rentals/contracts/${randomUUID()}/termination-request`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(missingContract, 404, 'RENTAL_TERMINATION_REQUEST_NOT_FOUND');

    const missingRequestId = randomUUID();

    const approveMissing = await request(httpServer)
      .patch(`/api/rental-termination-requests/${missingRequestId}/approve`)
      .set('Authorization', `Bearer ${tenant.accessToken}`);

    expectError(approveMissing, 404, 'RENTAL_TERMINATION_REQUEST_NOT_FOUND');

    const rejectMissing = await request(httpServer)
      .patch(`/api/rental-termination-requests/${missingRequestId}/reject`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        note: 'Missing request.',
      });

    expectError(rejectMissing, 404, 'RENTAL_TERMINATION_REQUEST_NOT_FOUND');
  });
});
