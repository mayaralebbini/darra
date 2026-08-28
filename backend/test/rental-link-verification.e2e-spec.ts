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

interface VerificationView {
  requestId: string;
  contractId: string;
  contractDisplayId: string;
  contractName: string;
  propertyName: string;

  requester: {
    userId: string;
    username: string;
    fullName: string;
    initials: string;
  };

  status: 'PENDING' | 'APPROVED' | 'REJECTED';

  requestedAt: string;

  permissions: {
    canApprove: boolean;
    canReject: boolean;
  };
}

interface ApprovedVerification {
  requestId: string;
  contractId: string;
  requestStatus: 'APPROVED';
  contractStatus: 'WAITING_FOR_TENANT_REVIEW';

  tenant: {
    userId: string;
    username: string;
    fullName: string;
  };
}

interface RejectedVerification {
  requestId: string;
  contractId: string;
  requestStatus: 'REJECTED';
  contractStatus: 'TENANT_VERIFICATION_REJECTED';
}

describe('DARRA Rentals batch 7D tenant verification (e2e)', () => {
  const shareAppLink = 'https://training.example.test/rentals/join';

  const password = 'BatchSevenD123';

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

    termsVersion = `batch7d-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    config.set('rentals.shareAppLink', shareAppLink);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Batch Seven D Landlord');

    tenant = await createAccount('Batch Seven D Tenant');

    otherUser = await createAccount('Batch Seven D Other User');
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

    const email = `batch7d-${suffix}@example.test`;

    const username = `batch7d_${suffix.slice(0, 18)}`;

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
      contractName: 'Batch 7D Apartment Rental',

      startDate: '2027-01-01',
      endDate: '2027-12-31',

      monthlyRent: 450,
      paymentFrequencyMonths: 1,

      description: 'Training rental contract for tenant verification.',

      terms: 'Simulated rental terms.',

      notes: 'Training notes.',

      upfront: {
        received: true,
        amount: 900,
      },

      property: {
        name: 'Batch 7D Apartment',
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

  async function createVerificationRequest(
    requester: TestAccount = tenant,
  ): Promise<{
    contractId: string;
    contractCode: string;
    requestId: string;
  }> {
    const createResponse = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .set('Idempotency-Key', `create-7d-${randomUUID()}`)
      .send(validContractPayload())
      .expect(201);

    const createdBody =
      createResponse.body as SuccessEnvelope<CreatedRentalContract>;

    createdContractIds.add(createdBody.data.contractId);

    const linkResponse = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', `Bearer ${requester.accessToken}`)
      .set('Idempotency-Key', `link-7d-${randomUUID()}`)
      .send({
        code: createdBody.data.share.contractCode,
      })
      .expect(201);

    const linkBody = linkResponse.body as SuccessEnvelope<LinkRequestCreated>;

    return {
      contractId: createdBody.data.contractId,
      contractCode: createdBody.data.share.contractCode,
      requestId: linkBody.data.requestId,
    };
  }

  it('requires authentication for verification read, approval and rejection', async () => {
    const requestId = randomUUID();

    const readResponse = await request(httpServer).get(
      `/api/rentals/link-requests/${requestId}`,
    );

    expectError(readResponse, 401, 'AUTHENTICATION_REQUIRED');

    const approveResponse = await request(httpServer).patch(
      `/api/rentals/link-requests/${requestId}/approve`,
    );

    expectError(approveResponse, 401, 'AUTHENTICATION_REQUIRED');

    const rejectResponse = await request(httpServer)
      .patch(`/api/rentals/link-requests/${requestId}/reject`)
      .send({
        reason: 'Not the intended tenant.',
      });

    expectError(rejectResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('loads only the landlord verification context and blocks other users', async () => {
    const verification = await createVerificationRequest();

    const landlordResponse = await request(httpServer)
      .get(`/api/rentals/link-requests/${verification.requestId}`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const landlordBody =
      landlordResponse.body as SuccessEnvelope<VerificationView>;

    expect(landlordBody.code).toBe('RENTAL_LINK_REQUEST_LOADED');

    expect(landlordBody.data).toMatchObject({
      requestId: verification.requestId,
      contractId: verification.contractId,
      contractName: 'Batch 7D Apartment Rental',
      propertyName: 'Batch 7D Apartment',

      requester: {
        userId: tenant.id,
        fullName: 'Batch Seven D Tenant',
        initials: 'BT',
      },

      status: 'PENDING',

      permissions: {
        canApprove: true,
        canReject: true,
      },
    });

    expect(landlordBody.data.requester.username).toBeTruthy();

    const tenantResponse = await request(httpServer)
      .get(`/api/rentals/link-requests/${verification.requestId}`)
      .set('Authorization', `Bearer ${tenant.accessToken}`);

    expectError(tenantResponse, 403, 'RENTAL_LINK_REQUEST_FORBIDDEN');

    const otherResponse = await request(httpServer)
      .get(`/api/rentals/link-requests/${verification.requestId}`)
      .set('Authorization', `Bearer ${otherUser.accessToken}`);

    expectError(otherResponse, 403, 'RENTAL_LINK_REQUEST_FORBIDDEN');
  });

  it('approves tenant verification atomically, links the tenant, consumes the code and opens tenant review', async () => {
    const verification = await createVerificationRequest();

    const response = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ApprovedVerification>;

    expect(body.code).toBe('RENTAL_TENANT_VERIFIED');

    expect(body.data).toMatchObject({
      requestId: verification.requestId,
      contractId: verification.contractId,
      requestStatus: 'APPROVED',
      contractStatus: 'WAITING_FOR_TENANT_REVIEW',

      tenant: {
        userId: tenant.id,
        fullName: 'Batch Seven D Tenant',
      },
    });

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: verification.contractId,
      },

      include: {
        codes: true,

        linkRequests: {
          where: {
            id: verification.requestId,
          },
        },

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

    expect(contract.status).toBe('WAITING_FOR_TENANT_REVIEW');

    expect(contract.tenantId).toBe(tenant.id);

    expect(contract.tenantLinkedAt).not.toBeNull();

    expect(contract.codes).toHaveLength(1);

    expect(contract.codes[0].available).toBe(false);

    expect(contract.codes[0].unavailableAt).not.toBeNull();

    expect(contract.linkRequests).toHaveLength(1);

    expect(contract.linkRequests[0].status).toBe('APPROVED');

    expect(contract.linkRequests[0].decisionByUserId).toBe(landlord.id);

    expect(contract.linkRequests[0].decidedAt).not.toBeNull();

    expect(contract.linkRequests[0].rejectionReason).toBeNull();

    expect(contract.revisions).toHaveLength(1);

    expect(contract.revisions[0].tenantReview).toMatchObject({
      tenantId: tenant.id,
      status: 'PENDING',
      notes: null,
      decidedAt: null,
    });

    expect(
      contract.historyEvents.some((event) => event.kind === 'TENANT_LINK'),
    ).toBe(true);

    expect(
      await prisma.notification.count({
        where: {
          userId: tenant.id,
          module: 'RENTALS',
          type: 'RENTAL_CONTRACT_REVIEW',
        },
      }),
    ).toBeGreaterThanOrEqual(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TENANT_VERIFIED',
          entityId: verification.requestId,
        },
      }),
    ).toBe(1);
  });

  it('rejects tenant verification without linking the tenant or consuming the code', async () => {
    const verification = await createVerificationRequest();

    const response = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/reject`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        reason: '  This is not the intended tenant account.  ',
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<RejectedVerification>;

    expect(body.code).toBe('RENTAL_TENANT_VERIFICATION_REJECTED');

    expect(body.data).toEqual({
      requestId: verification.requestId,
      contractId: verification.contractId,
      requestStatus: 'REJECTED',
      contractStatus: 'TENANT_VERIFICATION_REJECTED',
    });

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: verification.contractId,
      },

      include: {
        codes: true,

        linkRequests: {
          where: {
            id: verification.requestId,
          },
        },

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

    expect(contract.status).toBe('TENANT_VERIFICATION_REJECTED');

    expect(contract.tenantId).toBeNull();

    expect(contract.tenantLinkedAt).toBeNull();

    expect(contract.codes).toHaveLength(1);

    /*
     * Rejection does not invent a Contract Code
     * consume/regenerate/re-enable policy.
     */
    expect(contract.codes[0].available).toBe(true);

    expect(contract.codes[0].unavailableAt).toBeNull();

    expect(contract.linkRequests).toHaveLength(1);

    expect(contract.linkRequests[0].status).toBe('REJECTED');

    expect(contract.linkRequests[0].decisionByUserId).toBe(landlord.id);

    expect(contract.linkRequests[0].rejectionReason).toBe(
      'This is not the intended tenant account.',
    );

    expect(contract.linkRequests[0].decidedAt).not.toBeNull();

    expect(contract.revisions[0].tenantReview).toBeNull();

    expect(
      contract.historyEvents.some((event) => event.kind === 'STATUS_CHANGE'),
    ).toBe(true);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TENANT_VERIFICATION_REJECTED',
          entityId: verification.requestId,
        },
      }),
    ).toBe(1);
  });

  it('blocks non-landlords from deciding a verification request', async () => {
    const verification = await createVerificationRequest();

    const approveResponse = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
      .set('Authorization', `Bearer ${otherUser.accessToken}`);

    expectError(approveResponse, 403, 'RENTAL_LINK_REQUEST_DECISION_FORBIDDEN');

    const rejectResponse = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/reject`)
      .set('Authorization', `Bearer ${tenant.accessToken}`)
      .send({
        reason: 'Unauthorized attempt',
      });

    expectError(rejectResponse, 403, 'RENTAL_LINK_REQUEST_DECISION_FORBIDDEN');

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: verification.contractId,
      },

      include: {
        codes: true,

        linkRequests: {
          where: {
            id: verification.requestId,
          },
        },
      },
    });

    expect(contract.status).toBe('WAITING_FOR_TENANT_VERIFICATION');

    expect(contract.tenantId).toBeNull();

    expect(contract.codes[0].available).toBe(true);

    expect(contract.linkRequests[0].status).toBe('PENDING');
  });

  it('rejects a second decision after approval without duplicating tenant review or audit events', async () => {
    const verification = await createVerificationRequest();

    await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .expect(200);

    const secondApprove = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(secondApprove, 409, 'RENTAL_LINK_REQUEST_ALREADY_PROCESSED');

    const rejectAfterApproval = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/reject`)
      .set('Authorization', `Bearer ${landlord.accessToken}`)
      .send({
        reason: 'This decision must not replace approval.',
      });

    expectError(
      rejectAfterApproval,
      409,
      'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
    );

    const revisions = await prisma.rentalContractRevision.findMany({
      where: {
        contractId: verification.contractId,
      },

      select: {
        id: true,
      },
    });

    const revisionIds = revisions.map((revision) => revision.id);

    expect(
      await prisma.rentalTenantReview.count({
        where: {
          revisionId: {
            in: revisionIds,
          },
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TENANT_VERIFIED',
          entityId: verification.requestId,
        },
      }),
    ).toBe(1);
  });

  it('serializes concurrent approval attempts into exactly one successful business decision', async () => {
    const verification = await createVerificationRequest();

    const executeApproval = () =>
      request(httpServer)
        .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
        .set('Authorization', `Bearer ${landlord.accessToken}`);

    const responses = await Promise.all([executeApproval(), executeApproval()]);

    const statuses = responses
      .map((response) => response.status)
      .sort((left, right) => left - right);

    expect(statuses).toEqual([200, 409]);

    const conflictResponse = responses.find(
      (response) => response.status === 409,
    );

    expect(conflictResponse).toBeDefined();

    if (!conflictResponse) {
      throw new Error('Expected one concurrent approval conflict.');
    }

    const conflictBody = conflictResponse.body as ErrorEnvelope;

    expect([
      'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
      'RENTAL_LINK_REQUEST_STATE_CONFLICT',
    ]).toContain(conflictBody.code);

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: verification.contractId,
      },

      include: {
        codes: true,

        linkRequests: {
          where: {
            id: verification.requestId,
          },
        },

        revisions: {
          select: {
            id: true,
          },
        },
      },
    });

    expect(contract.tenantId).toBe(tenant.id);

    expect(contract.status).toBe('WAITING_FOR_TENANT_REVIEW');

    expect(contract.codes[0].available).toBe(false);

    expect(contract.linkRequests[0].status).toBe('APPROVED');

    const revisionIds = contract.revisions.map((revision) => revision.id);

    expect(
      await prisma.rentalTenantReview.count({
        where: {
          revisionId: {
            in: revisionIds,
          },
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: landlord.id,
          action: 'RENTAL_TENANT_VERIFIED',
          entityId: verification.requestId,
        },
      }),
    ).toBe(1);
  });

  it('refuses approval when the authoritative contract lifecycle changed', async () => {
    const verification = await createVerificationRequest();

    await prisma.rentalContract.update({
      where: {
        id: verification.contractId,
      },

      data: {
        status: 'DRAFT',
      },
    });

    const response = await request(httpServer)
      .patch(`/api/rentals/link-requests/${verification.requestId}/approve`)
      .set('Authorization', `Bearer ${landlord.accessToken}`);

    expectError(response, 409, 'RENTAL_LINK_REQUEST_STATE_CONFLICT');

    const contract = await prisma.rentalContract.findUniqueOrThrow({
      where: {
        id: verification.contractId,
      },

      include: {
        codes: true,

        linkRequests: {
          where: {
            id: verification.requestId,
          },
        },
      },
    });

    expect(contract.status).toBe('DRAFT');
    expect(contract.tenantId).toBeNull();
    expect(contract.codes[0].available).toBe(true);

    expect(contract.linkRequests[0].status).toBe('PENDING');
  });
});
