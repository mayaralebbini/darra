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
  username: string;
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

interface InvitationData {
  associationId: string;
  availableShares: number;

  invitation: {
    invitationId: string;
    userId: string;
    username: string;
    fullName: string;
    initials: string;
    requestedShares: number;
    sentAt: string;
    status: 'PENDING';
  };
}

interface ManagementData {
  associationId: string;
  displayId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: string;

  totalShares: number;
  filledShares: number;
  availableShares: number;

  permissions: {
    canManage: boolean;
    canInviteMembers: boolean;
  };

  privateAccess: {
    joinCode: string;
    canCopyCode: boolean;
    canShareCode: boolean;
  } | null;

  invitations: Array<{
    invitationId: string;
    userId: string;
    username: string;
    fullName: string;
    initials: string;
    requestedShares: number;
    sentAt: string;
    status: 'PENDING' | 'ACCEPTED' | 'DECLINED' | 'CANCELLED';
  }>;
}

interface CancellationData {
  associationId: string;
  invitationId: string;
  status: 'CANCELLED';
  availableShares: number;
}

describe('DARRA Jam3ete owner invitations batch 6D-1 (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'BatchSixD123';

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

    termsVersion = `batch6d-${randomUUID().slice(0, 8)}`;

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

  async function createAccount(
    name = 'Batch Six D Synthetic User',
  ): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `batch6d_${suffix.slice(0, 18)}`;
    const email = `batch6d-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: name,
        username,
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
      username,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function createAssociation(
    owner: TestAccount,
    visibility: 'PUBLIC' | 'PRIVATE',
    totalShares = 5,
  ): Promise<CreateAssociationData> {
    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `batch6d-create-${randomUUID()}`)
      .send({
        name: `Batch 6D ${visibility} ${randomUUID().slice(0, 8)}`,
        visibility,
        monthlyReceivingAmount: totalShares * 100,
        totalShares,
        startDate: futureDateString(),
        ownerReceivingTurn: 1,
        description: 'Synthetic Batch 6D Jam3ete.',
        conditions: 'Synthetic Batch 6D conditions.',
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<CreateAssociationData>;

    createdAssociationIds.add(body.data.associationId);

    return body.data;
  }

  async function sendInvitation(
    owner: TestAccount,
    associationId: string,
    target: TestAccount,
    requestedShares = 1,
  ): Promise<InvitationData> {
    const response = await request(httpServer)
      .post(`/api/associations/${associationId}/management/invitations`)
      .set('Authorization', bearer(owner))
      .send({
        username: target.username,
        requestedShares,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<InvitationData>;

    return body.data;
  }

  it('protects all owner invitation endpoints with authentication', async () => {
    const associationId = randomUUID();
    const invitationId = randomUUID();

    const responses = await Promise.all([
      request(httpServer).get(
        `/api/associations/${associationId}/management/invitations`,
      ),

      request(httpServer)
        .post(`/api/associations/${associationId}/management/invitations`)
        .send({
          username: 'nobody',
          requestedShares: 1,
        }),

      request(httpServer).patch(
        `/api/association-invitations/${invitationId}/cancel`,
      ),
    ]);

    for (const response of responses) {
      expect(response.status).toBe(401);
    }
  });

  it('loads the public owner management view without private access data', async () => {
    const owner = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC', 5);

    const response = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATIONS_LOADED',

      data: {
        associationId: association.associationId,
        visibility: 'PUBLIC',
        status: 'OPEN_FOR_JOINING',

        totalShares: 5,
        filledShares: 1,
        availableShares: 4,

        permissions: {
          canManage: true,
          canInviteMembers: false,
        },

        privateAccess: null,
        invitations: [],
      },
    });
  });

  it('loads active Join Code controls for private owner management', async () => {
    const owner = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE', 5);

    const joinCode = association.privateAccess?.joinCode;

    if (!joinCode) {
      throw new Error('Private Jam3ete did not return a Join Code.');
    }

    const response = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementData>;

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      visibility: 'PRIVATE',

      privateAccess: {
        joinCode,
        canCopyCode: true,
        canShareCode: true,
      },
    });
  });

  it('sends a pending invitation without reserving membership or shares', async () => {
    const owner = await createAccount('Invitation Owner');

    const target = await createAccount('Farah Nasser');

    const association = await createAssociation(owner, 'PRIVATE', 5);

    const response = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .send({
        username: `  @${target.username}  `,
        requestedShares: 2,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<InvitationData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATION_SENT',

      data: {
        associationId: association.associationId,
        availableShares: 4,

        invitation: {
          userId: target.id,
          username: target.username,
          fullName: 'Farah Nasser',
          initials: 'FN',
          requestedShares: 2,
          status: 'PENDING',
        },
      },
    });

    const invitation = await prisma.associationInvitation.findUniqueOrThrow({
      where: {
        id: body.data.invitation.invitationId,
      },
    });

    expect(invitation).toMatchObject({
      associationId: association.associationId,
      invitedUserId: target.id,
      invitedById: owner.id,
      requestedShares: 2,
      status: 'PENDING',
      expiresAt: null,
      respondedAt: null,
      cancelledAt: null,
    });

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: target.id,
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
    ).toBe(4);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: owner.id,
        action: 'ASSOCIATION_INVITATION_CREATED',
        entityId: invitation.id,
      },
    });

    expect(audit).not.toBeNull();

    const notification = await prisma.notification.findFirst({
      where: {
        userId: target.id,
        module: 'JAM3ETE',
        type: 'ASSOCIATION_INVITATION',
      },
      include: {
        target: true,
      },
      orderBy: {
        createdAt: 'desc',
      },
    });

    expect(notification).not.toBeNull();

    expect(notification?.target).toMatchObject({
      type: 'ASSOCIATION_INVITATIONS',
    });

    expect(notification?.readAt).toBeNull();
  });

  it('rejects unknown users, existing members and insufficient current capacity', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE', 3);

    const unknownResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .send({
        username: `missing_${randomUUID().slice(0, 8)}`,
        requestedShares: 1,
      });

    expectError(unknownResponse, 404, 'INVITED_USER_NOT_FOUND');

    const ownerResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .send({
        username: owner.username,
        requestedShares: 1,
      });

    expectError(ownerResponse, 409, 'USER_ALREADY_ASSOCIATION_MEMBER');

    const capacityResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .send({
        username: target.username,
        requestedShares: 3,
      });

    expectError(capacityResponse, 422, 'INSUFFICIENT_SHARE_CAPACITY');

    expect(
      await prisma.associationInvitation.count({
        where: {
          associationId: association.associationId,
        },
      }),
    ).toBe(0);
  });

  it('allows only the owner to view and create managed invitations', async () => {
    const owner = await createAccount();
    const stranger = await createAccount();
    const target = await createAccount();

    const association = await createAssociation(owner, 'PUBLIC');

    const getResponse = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(stranger));

    expectError(getResponse, 403, 'ASSOCIATION_MANAGEMENT_FORBIDDEN');

    const sendResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(stranger))
      .send({
        username: target.username,
        requestedShares: 1,
      });

    expectError(sendResponse, 403, 'INVITATION_CREATION_FORBIDDEN');

    expect(
      await prisma.associationInvitation.count({
        where: {
          associationId: association.associationId,
        },
      }),
    ).toBe(0);
  });

  it('prevents duplicate pending invitations including concurrent requests', async () => {
    const owner = await createAccount();
    const target = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE', 5);

    const buildRequest = () =>
      request(httpServer)
        .post(
          `/api/associations/${association.associationId}/management/invitations`,
        )
        .set('Authorization', bearer(owner))
        .send({
          username: target.username,
          requestedShares: 2,
        });

    const responses = await Promise.all([buildRequest(), buildRequest()]);

    const successResponses = responses.filter(
      (response) => response.status === 201,
    );

    const conflictResponses = responses.filter(
      (response) => response.status === 409,
    );

    expect(successResponses).toHaveLength(1);
    expect(conflictResponses).toHaveLength(1);

    expectError(conflictResponses[0], 409, 'DUPLICATE_PENDING_INVITATION');

    expect(
      await prisma.associationInvitation.count({
        where: {
          associationId: association.associationId,
          invitedUserId: target.id,
          status: 'PENDING',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.notification.count({
        where: {
          userId: target.id,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_INVITATION',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_INVITATION_CREATED',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(4);
  });

  it('lists invitation state and lets the owner cancel without changing capacity', async () => {
    const owner = await createAccount();
    const target = await createAccount('Omar Khaled');

    const association = await createAssociation(owner, 'PRIVATE', 5);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      2,
    );

    const beforeCancel = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .expect(200);

    const beforeBody = beforeCancel.body as SuccessEnvelope<ManagementData>;

    expect(beforeBody.data.invitations).toHaveLength(1);

    expect(beforeBody.data.invitations[0]).toMatchObject({
      invitationId: invitation.invitation.invitationId,
      userId: target.id,
      username: target.username,
      fullName: 'Omar Khaled',
      initials: 'OK',
      requestedShares: 2,
      status: 'PENDING',
    });

    expect(beforeBody.data.availableShares).toBe(4);

    const cancelResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/cancel`,
      )
      .set('Authorization', bearer(owner))
      .expect(200);

    const cancelBody = cancelResponse.body as SuccessEnvelope<CancellationData>;

    expect(cancelBody).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATION_CANCELLED',

      data: {
        associationId: association.associationId,
        invitationId: invitation.invitation.invitationId,
        status: 'CANCELLED',
        availableShares: 4,
      },
    });

    const stored = await prisma.associationInvitation.findUniqueOrThrow({
      where: {
        id: invitation.invitation.invitationId,
      },
    });

    expect(stored.status).toBe('CANCELLED');
    expect(stored.cancelledAt).not.toBeNull();

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: target.id,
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
    ).toBe(4);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: owner.id,
        action: 'ASSOCIATION_INVITATION_CANCELLED',
        entityId: invitation.invitation.invitationId,
      },
    });

    expect(audit).not.toBeNull();

    const secondCancel = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/cancel`,
      )
      .set('Authorization', bearer(owner));

    expectError(secondCancel, 409, 'INVITATION_ALREADY_PROCESSED');

    const reInvitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    expect(reInvitation.invitation.invitationId).not.toBe(
      invitation.invitation.invitationId,
    );
  });

  it('blocks cancellation by a non-owner', async () => {
    const owner = await createAccount();
    const stranger = await createAccount();
    const target = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE');

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    const response = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/cancel`,
      )
      .set('Authorization', bearer(stranger));

    expectError(response, 403, 'INVITATION_CANCELLATION_FORBIDDEN');

    const stored = await prisma.associationInvitation.findUniqueOrThrow({
      where: {
        id: invitation.invitation.invitationId,
      },
    });

    expect(stored.status).toBe('PENDING');
  });

  it('blocks invitation management actions outside OPEN_FOR_JOINING', async () => {
    const owner = await createAccount();
    const target = await createAccount();
    const secondTarget = await createAccount();

    const association = await createAssociation(owner, 'PRIVATE', 5);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    await prisma.association.update({
      where: {
        id: association.associationId,
      },
      data: {
        status: 'ACTIVE',
      },
    });

    const getResponse = await request(httpServer)
      .get(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner));

    expectError(getResponse, 409, 'ASSOCIATION_MANAGEMENT_DISABLED');

    const createResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', bearer(owner))
      .send({
        username: secondTarget.username,
        requestedShares: 1,
      });

    expectError(createResponse, 409, 'ASSOCIATION_LIFECYCLE_CONFLICT');

    const cancelResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/cancel`,
      )
      .set('Authorization', bearer(owner));

    expectError(cancelResponse, 409, 'ASSOCIATION_LIFECYCLE_CONFLICT');

    const stored = await prisma.associationInvitation.findUniqueOrThrow({
      where: {
        id: invitation.invitation.invitationId,
      },
    });

    expect(stored.status).toBe('PENDING');
  });
});
