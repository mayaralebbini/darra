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

interface AuthData {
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

interface CreateAssociationData {
  associationId: string;
  displayId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: string;
  totalShares: number;
  filledShares: number;
  availableShares: number;

  privateAccess: {
    joinCode: string;
    joinCodeAvailable: true;
    invitationsAvailable: true;
  } | null;
}

interface JoinRequestData {
  associationId: string;
  requestId: string;
  requestStatus: 'PENDING';
  source: 'PUBLIC' | 'PRIVATE_CODE';
  requestedShares: number;
  requestedAt: string;
}

interface ManagementData {
  associationId: string;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  pendingRequestsCount: number;

  permissions: {
    canManage: boolean;
    canReviewJoinRequests: boolean;
  };

  requests: Array<{
    requestId: string;
    userId: string;
    username: string;
    fullName: string;
    initials: string;
    source: 'PUBLIC' | 'PRIVATE_CODE';
    requestedShares: number;
    requestedAt: string;
    status: 'PENDING';
  }>;
}

interface ApprovalData {
  associationId: string;
  requestId: string;
  requestStatus: 'APPROVED';

  member: {
    memberId: string;
    userId: string;
    fullName: string;
    initials: string;
    role: 'MEMBER';
    sharesCount: number;
    receivingTurns: unknown[];
  };

  totalShares: number;
  filledShares: number;
  availableShares: number;
  pendingRequestsCount: number;
}

interface RejectionData {
  associationId: string;
  requestId: string;
  requestStatus: 'REJECTED';
  filledShares: number;
  availableShares: number;
  pendingRequestsCount: number;
}

describe('DARRA Jam3ete join requests batch 6C (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'BatchSixC123';

  const createdEmails = new Set<string>();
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

    termsVersion = `batch6c-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        const emails = Array.from(createdEmails);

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

        const associationIds = Array.from(createdAssociationIds);

        await prisma.$transaction(async (transaction) => {
          await transaction.notificationTarget.deleteMany({
            where: {
              associationId: {
                in: associationIds,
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

          await transaction.associationJoinRequest.deleteMany({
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

          await transaction.idempotencyRecord.deleteMany({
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

        expect(
          await prisma.association.count({
            where: {
              id: {
                in: associationIds,
              },
            },
          }),
        ).toBe(0);

        expect(
          await prisma.user.count({
            where: {
              email: {
                in: emails,
              },
            },
          }),
        ).toBe(0);
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  function bearer(account: TestAccount): string {
    return `Bearer ${account.accessToken}`;
  }

  function futureDateString(days = 90): string {
    const date = new Date();

    date.setUTCHours(0, 0, 0, 0);
    date.setUTCDate(date.getUTCDate() + days);

    return date.toISOString().slice(0, 10);
  }

  function expectError(response: Response, status: number, code: string): void {
    expect(response.status).toBe(status);

    const body = response.body as ErrorEnvelope;

    expect(body).toMatchObject({
      success: false,
      code,
      errors: [],
    });
  }

  async function createAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch6c-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Batch Six C Synthetic User',
        username: `batch6c_${suffix.slice(0, 18)}`,
        email,
        mobileNumber,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<AuthData>;

    return {
      id: body.data.user.id,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function createAssociation(
    owner: TestAccount,
    visibility: 'PUBLIC' | 'PRIVATE',
    options: {
      totalShares?: number;
      monthlyReceivingAmount?: number;
    } = {},
  ): Promise<CreateAssociationData> {
    const totalShares = options.totalShares ?? 5;

    const monthlyReceivingAmount =
      options.monthlyReceivingAmount ?? totalShares * 100;

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `batch6c-create-${randomUUID()}`)
      .send({
        name: `Batch 6C ${visibility} ${randomUUID().slice(0, 8)}`,
        visibility,
        monthlyReceivingAmount,
        totalShares,
        startDate: futureDateString(),
        ownerReceivingTurn: 1,
        description: 'Synthetic Batch 6C Jam3ete.',
        conditions: 'Synthetic Batch 6C conditions.',
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<CreateAssociationData>;

    createdAssociationIds.add(body.data.associationId);

    return body.data;
  }

  async function submitPublicRequest(
    associationId: string,
    applicant: TestAccount,
    requestedShares: number,
  ): Promise<JoinRequestData> {
    const response = await request(httpServer)
      .post(`/api/associations/${associationId}/join-requests`)
      .set('Authorization', bearer(applicant))
      .send({
        requestedShares,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<JoinRequestData>;

    return body.data;
  }

  it('protects all join-request endpoints with authentication', async () => {
    const associationId = randomUUID();
    const requestId = randomUUID();

    const responses = await Promise.all([
      request(httpServer)
        .post(`/api/associations/${associationId}/join-requests`)
        .send({
          requestedShares: 1,
        }),

      request(httpServer).get(
        `/api/associations/${associationId}/management/join-requests`,
      ),

      request(httpServer).patch(
        `/api/association-join-requests/${requestId}/cancel`,
      ),

      request(httpServer).patch(
        `/api/association-join-requests/${requestId}/approve`,
      ),

      request(httpServer).patch(
        `/api/association-join-requests/${requestId}/reject`,
      ),
    ]);

    for (const response of responses) {
      expect(response.status).toBe(401);
    }
  });

  it('creates a public pending request without reserving shares', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', {
      totalShares: 5,
    });

    const response = await request(httpServer)
      .post(`/api/associations/${association.associationId}/join-requests`)
      .set('Authorization', bearer(applicant))
      .send({
        requestedShares: 2,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<JoinRequestData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_JOIN_REQUEST_CREATED',
      data: {
        associationId: association.associationId,
        requestStatus: 'PENDING',
        source: 'PUBLIC',
        requestedShares: 2,
      },
    });

    expect(body.data.requestedAt).toEqual(expect.any(String));

    const storedRequest = await prisma.associationJoinRequest.findUniqueOrThrow(
      {
        where: {
          id: body.data.requestId,
        },
      },
    );

    expect(storedRequest).toMatchObject({
      associationId: association.associationId,
      applicantId: applicant.id,
      source: 'PUBLIC_LISTING',
      requestedShares: 2,
      status: 'PENDING',
      joinCodeId: null,
    });

    const availableShares = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        memberId: null,
        status: 'AVAILABLE',
      },
    });

    expect(availableShares).toBe(4);

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: applicant.id,
        },
      }),
    ).toBe(0);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: applicant.id,
        action: 'ASSOCIATION_JOIN_REQUEST_CREATED',
        entityId: body.data.requestId,
      },
    });

    expect(audit).not.toBeNull();
  });

  it('normalizes and consumes a private Join Code only when the request is created', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();
    const secondApplicant = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE');

    const joinCode = association.privateAccess?.joinCode;

    if (!joinCode) {
      throw new Error('Private Jam3ete did not return a Join Code.');
    }

    const codeBefore = await prisma.associationJoinCode.findUniqueOrThrow({
      where: {
        code: joinCode,
      },
    });

    expect(codeBefore.usedAt).toBeNull();

    const response = await request(httpServer)
      .post(`/api/associations/${association.associationId}/join-requests`)
      .set('Authorization', bearer(applicant))
      .send({
        requestedShares: 1,
        joinCode: `  ${joinCode.toLowerCase()}  `,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<JoinRequestData>;

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      requestStatus: 'PENDING',
      source: 'PRIVATE_CODE',
      requestedShares: 1,
    });

    const storedCode = await prisma.associationJoinCode.findUniqueOrThrow({
      where: {
        code: joinCode,
      },
    });

    expect(storedCode.usedAt).not.toBeNull();

    const storedRequest = await prisma.associationJoinRequest.findUniqueOrThrow(
      {
        where: {
          id: body.data.requestId,
        },
      },
    );

    expect(storedRequest.joinCodeId).toBe(storedCode.id);

    const reusedResponse = await request(httpServer)
      .post(`/api/associations/${association.associationId}/join-requests`)
      .set('Authorization', bearer(secondApplicant))
      .send({
        requestedShares: 1,
        joinCode,
      });

    expectError(reusedResponse, 409, 'JOIN_CODE_ALREADY_USED');
  });

  it('does not consume a private code that belongs to another Jam3ete', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const firstAssociation = await createAssociation(owner, 'PRIVATE');

    const secondAssociation = await createAssociation(owner, 'PRIVATE');

    const joinCode = firstAssociation.privateAccess?.joinCode;

    if (!joinCode) {
      throw new Error('Private Jam3ete did not return a Join Code.');
    }

    const response = await request(httpServer)
      .post(
        `/api/associations/${secondAssociation.associationId}/join-requests`,
      )
      .set('Authorization', bearer(applicant))
      .send({
        requestedShares: 1,
        joinCode,
      });

    expectError(response, 409, 'JOIN_CODE_ASSOCIATION_MISMATCH');

    const storedCode = await prisma.associationJoinCode.findUniqueOrThrow({
      where: {
        code: joinCode,
      },
    });

    expect(storedCode.usedAt).toBeNull();

    expect(
      await prisma.associationJoinRequest.count({
        where: {
          associationId: secondAssociation.associationId,
          applicantId: applicant.id,
        },
      }),
    ).toBe(0);
  });

  it('prevents duplicate pending requests and allows resubmission after cancellation', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();
    const stranger = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC');

    const firstRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      1,
    );

    const duplicateResponse = await request(httpServer)
      .post(`/api/associations/${association.associationId}/join-requests`)
      .set('Authorization', bearer(applicant))
      .send({
        requestedShares: 1,
      });

    expectError(duplicateResponse, 409, 'JOIN_REQUEST_ALREADY_PENDING');

    const forbiddenCancel = await request(httpServer)
      .patch(`/api/association-join-requests/${firstRequest.requestId}/cancel`)
      .set('Authorization', bearer(stranger));

    expectError(forbiddenCancel, 403, 'JOIN_REQUEST_CANCEL_FORBIDDEN');

    const cancelResponse = await request(httpServer)
      .patch(`/api/association-join-requests/${firstRequest.requestId}/cancel`)
      .set('Authorization', bearer(applicant))
      .expect(200);

    expect(cancelResponse.body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_JOIN_REQUEST_CANCELLED',
      data: {
        associationId: association.associationId,
        requestId: firstRequest.requestId,
        requestStatus: 'CANCELLED',
      },
    });

    const cancelled = await prisma.associationJoinRequest.findUniqueOrThrow({
      where: {
        id: firstRequest.requestId,
      },
    });

    expect(cancelled.status).toBe('CANCELLED');

    expect(cancelled.cancelledAt).not.toBeNull();

    const secondRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      1,
    );

    expect(secondRequest.requestId).not.toBe(firstRequest.requestId);

    expect(
      await prisma.associationJoinRequest.count({
        where: {
          associationId: association.associationId,
          applicantId: applicant.id,
          status: 'PENDING',
        },
      }),
    ).toBe(1);
  });

  it('returns only pending requests to the owner management view', async () => {
    const owner = await createAccount();
    const firstApplicant = await createAccount();
    const secondApplicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', {
      totalShares: 5,
    });

    const pendingRequest = await submitPublicRequest(
      association.associationId,
      firstApplicant,
      2,
    );

    const cancelledRequest = await submitPublicRequest(
      association.associationId,
      secondApplicant,
      1,
    );

    await request(httpServer)
      .patch(
        `/api/association-join-requests/${cancelledRequest.requestId}/cancel`,
      )
      .set('Authorization', bearer(secondApplicant))
      .expect(200);

    const response = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/join-requests`,
      )
      .set('Authorization', bearer(owner))
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_JOIN_REQUESTS_LOADED',
      data: {
        associationId: association.associationId,
        totalShares: 5,
        filledShares: 1,
        availableShares: 4,
        pendingRequestsCount: 1,

        permissions: {
          canManage: true,
          canReviewJoinRequests: true,
        },
      },
    });

    expect(body.data.requests).toHaveLength(1);

    expect(body.data.requests[0]).toMatchObject({
      requestId: pendingRequest.requestId,
      userId: firstApplicant.id,
      source: 'PUBLIC',
      requestedShares: 2,
      status: 'PENDING',
    });

    expect(
      body.data.requests.some(
        (item) => item.requestId === cancelledRequest.requestId,
      ),
    ).toBe(false);

    const nonOwnerResponse = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/join-requests`,
      )
      .set('Authorization', bearer(firstApplicant));

    expectError(nonOwnerResponse, 403, 'JOIN_REQUESTS_MANAGEMENT_FORBIDDEN');
  });

  it('approves a pending request atomically with membership, shares, audit and notification', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', {
      totalShares: 5,
    });

    const joinRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      2,
    );

    const response = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/approve`)
      .set('Authorization', bearer(owner))
      .expect(200);

    const body = response.body as SuccessEnvelope<ApprovalData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_JOIN_REQUEST_APPROVED',

      data: {
        associationId: association.associationId,
        requestId: joinRequest.requestId,
        requestStatus: 'APPROVED',

        member: {
          userId: applicant.id,
          role: 'MEMBER',
          sharesCount: 2,
          receivingTurns: [],
        },

        totalShares: 5,
        filledShares: 3,
        availableShares: 2,
        pendingRequestsCount: 0,
      },
    });

    const storedRequest = await prisma.associationJoinRequest.findUniqueOrThrow(
      {
        where: {
          id: joinRequest.requestId,
        },
      },
    );

    expect(storedRequest.status).toBe('APPROVED');

    expect(storedRequest.decisionByUserId).toBe(owner.id);

    expect(storedRequest.decidedAt).not.toBeNull();

    const member = await prisma.associationMember.findFirstOrThrow({
      where: {
        associationId: association.associationId,
        userId: applicant.id,
      },
    });

    expect(member).toMatchObject({
      role: 'MEMBER',
      status: 'ACTIVE',
    });

    expect(body.data.member.memberId).toBe(member.id);

    const assignedShares = await prisma.associationShare.findMany({
      where: {
        associationId: association.associationId,
        memberId: member.id,
      },
      orderBy: {
        shareNumber: 'asc',
      },
    });

    expect(assignedShares).toHaveLength(2);

    expect(assignedShares.every((share) => share.status === 'APPROVED')).toBe(
      true,
    );

    expect(assignedShares.every((share) => share.assignedAt !== null)).toBe(
      true,
    );

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(2);

    const assignedShareIds = assignedShares.map((share) => share.id);

    expect(
      await prisma.associationReceivingTurn.count({
        where: {
          associationId: association.associationId,
          shareId: {
            in: assignedShareIds,
          },
        },
      }),
    ).toBe(0);

    const approvalAudit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: owner.id,
        action: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
        entityId: joinRequest.requestId,
      },
    });

    expect(approvalAudit).not.toBeNull();

    const notificationTarget = await prisma.notificationTarget.findFirst({
      where: {
        associationId: association.associationId,

        associationJoinRequestId: joinRequest.requestId,

        type: 'ASSOCIATION_JOIN_REQUEST',

        notification: {
          userId: applicant.id,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
        },
      },
      include: {
        notification: true,
      },
    });

    expect(notificationTarget).not.toBeNull();

    expect(notificationTarget?.notification.readAt).toBeNull();

    const notificationInboxResponse = await request(httpServer)
      .get('/api/notifications?limit=20')
      .set('Authorization', bearer(applicant))
      .expect(200);

    const notificationInboxBody =
      notificationInboxResponse.body as SuccessEnvelope<{
        notifications: Array<{
          type: string;
          target: Record<string, unknown> | null;
        }>;
      }>;

    const approvalNotification = notificationInboxBody.data.notifications.find(
      (item) => item.type === 'ASSOCIATION_JOIN_REQUEST_APPROVED',
    );

    expect(approvalNotification).toBeDefined();

    expect(approvalNotification?.target).toEqual({
      type: 'ASSOCIATION_JOIN_REQUEST',
      available: true,
      associationId: association.associationId,
      requestId: joinRequest.requestId,
    });
  });

  it('rejects a pending request without allocating membership or shares', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', {
      totalShares: 5,
    });

    const joinRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      2,
    );

    const availableBefore = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        memberId: null,
        status: 'AVAILABLE',
      },
    });

    expect(availableBefore).toBe(4);

    const response = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/reject`)
      .set('Authorization', bearer(owner))
      .expect(200);

    const body = response.body as SuccessEnvelope<RejectionData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_JOIN_REQUEST_REJECTED',

      data: {
        associationId: association.associationId,
        requestId: joinRequest.requestId,
        requestStatus: 'REJECTED',
        filledShares: 1,
        availableShares: 4,
        pendingRequestsCount: 0,
      },
    });

    const storedRequest = await prisma.associationJoinRequest.findUniqueOrThrow(
      {
        where: {
          id: joinRequest.requestId,
        },
      },
    );

    expect(storedRequest.status).toBe('REJECTED');

    expect(storedRequest.decisionByUserId).toBe(owner.id);

    expect(storedRequest.decidedAt).not.toBeNull();

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: applicant.id,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(availableBefore);

    const rejectionAudit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: owner.id,
        action: 'ASSOCIATION_JOIN_REQUEST_REJECTED',
        entityId: joinRequest.requestId,
      },
    });

    expect(rejectionAudit).not.toBeNull();
  });

  it('allows only the owner to approve or reject a pending request', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();
    const stranger = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC');

    const joinRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      1,
    );

    const approveResponse = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/approve`)
      .set('Authorization', bearer(stranger));

    expectError(approveResponse, 403, 'JOIN_REQUEST_APPROVAL_FORBIDDEN');

    const rejectResponse = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/reject`)
      .set('Authorization', bearer(stranger));

    expectError(rejectResponse, 403, 'JOIN_REQUEST_REJECTION_FORBIDDEN');

    const storedRequest = await prisma.associationJoinRequest.findUniqueOrThrow(
      {
        where: {
          id: joinRequest.requestId,
        },
      },
    );

    expect(storedRequest.status).toBe('PENDING');
  });

  it('rejects further decisions once a request has been processed', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC');

    const joinRequest = await submitPublicRequest(
      association.associationId,
      applicant,
      1,
    );

    await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/approve`)
      .set('Authorization', bearer(owner))
      .expect(200);

    const secondApproval = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/approve`)
      .set('Authorization', bearer(owner));

    expectError(secondApproval, 409, 'JOIN_REQUEST_ALREADY_PROCESSED');

    const rejectionAfterApproval = await request(httpServer)
      .patch(`/api/association-join-requests/${joinRequest.requestId}/reject`)
      .set('Authorization', bearer(owner));

    expectError(rejectionAfterApproval, 409, 'JOIN_REQUEST_ALREADY_PROCESSED');
  });

  it('prevents concurrent approvals from exceeding the final available capacity', async () => {
    const owner = await createAccount();
    const firstApplicant = await createAccount();
    const secondApplicant = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', {
      totalShares: 3,
      monthlyReceivingAmount: 300,
    });

    const firstRequest = await submitPublicRequest(
      association.associationId,
      firstApplicant,
      2,
    );

    const secondRequest = await submitPublicRequest(
      association.associationId,
      secondApplicant,
      2,
    );

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(2);

    const buildApproval = (requestId: string) =>
      request(httpServer)
        .patch(`/api/association-join-requests/${requestId}/approve`)
        .set('Authorization', bearer(owner));

    const responses = await Promise.all([
      buildApproval(firstRequest.requestId),
      buildApproval(secondRequest.requestId),
    ]);

    const successResponses = responses.filter(
      (response) => response.status === 200,
    );

    const conflictResponses = responses.filter(
      (response) => response.status === 409,
    );

    expect(successResponses).toHaveLength(1);

    expect(conflictResponses).toHaveLength(1);

    expectError(conflictResponses[0], 409, 'INSUFFICIENT_SHARE_CAPACITY');

    const requests = await prisma.associationJoinRequest.findMany({
      where: {
        id: {
          in: [firstRequest.requestId, secondRequest.requestId],
        },
      },
      orderBy: {
        id: 'asc',
      },
    });

    expect(requests.filter((item) => item.status === 'APPROVED')).toHaveLength(
      1,
    );

    expect(requests.filter((item) => item.status === 'PENDING')).toHaveLength(
      1,
    );

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          status: 'ACTIVE',
        },
      }),
    ).toBe(2);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(0);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: {
            not: null,
          },
          status: {
            in: ['RESERVED', 'APPROVED', 'ACTIVE', 'COMPLETED'],
          },
        },
      }),
    ).toBe(3);

    expect(
      await prisma.notification.count({
        where: {
          userId: {
            in: [firstApplicant.id, secondApplicant.id],
          },
          module: 'JAM3ETE',
          type: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
          entityId: {
            in: [firstRequest.requestId, secondRequest.requestId],
          },
        },
      }),
    ).toBe(1);
  });
});
