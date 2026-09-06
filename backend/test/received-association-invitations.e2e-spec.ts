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

interface SendInvitationData {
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

interface ReceivedInvitationsData {
  invitations: Array<{
    invitationId: string;
    associationId: string;
    displayId: string;
    associationName: string;

    inviter: {
      fullName: string;
      initials: string;
    };

    requestedShares: number;
    monthlyContribution: number;

    totalShares: number;
    filledShares: number;
    availableShares: number;

    plannedStartDate: string;
    sentAt: string;
    expiresAt: string | null;

    status: 'PENDING' | 'ACCEPTED' | 'DECLINED' | 'CANCELLED' | 'EXPIRED';

    alreadyMember: boolean;

    permissions: {
      canViewDetails: boolean;
      canAccept: boolean;
      canDecline: boolean;
    };
  }>;
}

interface AcceptInvitationData {
  associationId: string;
  invitationId: string;
  invitationStatus: 'ACCEPTED';

  member: {
    memberId: string;
    role: 'MEMBER';
    sharesCount: number;
    receivingTurns: unknown[];
  };

  totalShares: number;
  filledShares: number;
  availableShares: number;
}

interface DeclineInvitationData {
  associationId: string;
  invitationId: string;
  invitationStatus: 'DECLINED';
  filledShares: number;
  availableShares: number;
}

describe('DARRA Jam3ete received invitations batch 6D-2 (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'BatchSixDTwo123';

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

    termsVersion = `batch6d2-${randomUUID().slice(0, 8)}`;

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
    fullName = 'Batch Six D Two User',
  ): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `batch6d2_${suffix.slice(0, 17)}`;

    const email = `batch6d2-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+998${mobileDigits}`;

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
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
    totalShares = 5,
  ): Promise<CreateAssociationData> {
    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `batch6d2-create-${randomUUID()}`)
      .send({
        name: `Batch 6D2 ${randomUUID().slice(0, 8)}`,
        visibility: 'PRIVATE',
        monthlyReceivingAmount: totalShares * 100,
        totalShares,
        startDate: futureDateString(),
        ownerReceivingTurn: 1,
        description: 'Synthetic Batch 6D-2 Jam3ete.',
        conditions: 'Synthetic Batch 6D-2 conditions.',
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
  ): Promise<SendInvitationData> {
    const response = await request(httpServer)
      .post(`/api/associations/${associationId}/management/invitations`)
      .set('Authorization', bearer(owner))
      .send({
        username: target.username,
        requestedShares,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<SendInvitationData>;

    return body.data;
  }

  it('protects received invitation read and response endpoints with authentication', async () => {
    const invitationId = randomUUID();

    const responses = await Promise.all([
      request(httpServer).get('/api/users/me/association-invitations'),

      request(httpServer).patch(
        `/api/association-invitations/${invitationId}/accept`,
      ),

      request(httpServer).patch(
        `/api/association-invitations/${invitationId}/decline`,
      ),
    ]);

    for (const response of responses) {
      expect(response.status).toBe(401);
    }
  });

  it('returns only invitations addressed to the authenticated user', async () => {
    const owner = await createAccount('Invitation Owner');

    const firstTarget = await createAccount('Farah Nasser');

    const secondTarget = await createAccount('Maya Ali');

    const association = await createAssociation(owner, 5);

    const firstInvitation = await sendInvitation(
      owner,
      association.associationId,
      firstTarget,
      2,
    );

    await sendInvitation(owner, association.associationId, secondTarget, 1);

    const response = await request(httpServer)
      .get('/api/users/me/association-invitations')
      .set('Authorization', bearer(firstTarget))
      .expect(200);

    const body = response.body as SuccessEnvelope<ReceivedInvitationsData>;

    expect(body).toMatchObject({
      success: true,
      code: 'RECEIVED_ASSOCIATION_INVITATIONS_LOADED',
    });

    expect(body.data.invitations).toHaveLength(1);

    expect(body.data.invitations[0]).toMatchObject({
      invitationId: firstInvitation.invitation.invitationId,

      associationId: association.associationId,

      displayId: association.displayId,

      associationName: association.name,

      inviter: {
        fullName: 'Invitation Owner',
        initials: 'IO',
      },

      requestedShares: 2,
      monthlyContribution: 100,

      totalShares: 5,
      filledShares: 1,
      availableShares: 4,

      status: 'PENDING',
      alreadyMember: false,

      permissions: {
        canViewDetails: true,
        canAccept: true,
        canDecline: true,
      },
    });

    expect(body.data.invitations[0].plannedStartDate).toEqual(
      expect.any(String),
    );

    expect(body.data.invitations[0].sentAt).toEqual(expect.any(String));
  });

  it('accepts a pending invitation atomically with membership and requested shares', async () => {
    const owner = await createAccount('Acceptance Owner');

    const target = await createAccount('Farah Nasser');

    const association = await createAssociation(owner, 5);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      2,
    );

    const response = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(target))
      .expect(200);

    const body = response.body as SuccessEnvelope<AcceptInvitationData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATION_ACCEPTED',

      data: {
        associationId: association.associationId,

        invitationId: invitation.invitation.invitationId,

        invitationStatus: 'ACCEPTED',

        member: {
          role: 'MEMBER',
          sharesCount: 2,
          receivingTurns: [],
        },

        totalShares: 5,
        filledShares: 3,
        availableShares: 2,
      },
    });

    const storedInvitation =
      await prisma.associationInvitation.findUniqueOrThrow({
        where: {
          id: invitation.invitation.invitationId,
        },
      });

    expect(storedInvitation.status).toBe('ACCEPTED');

    expect(storedInvitation.respondedAt).not.toBeNull();

    const member = await prisma.associationMember.findFirstOrThrow({
      where: {
        associationId: association.associationId,
        userId: target.id,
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

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(2);

    expect(
      await prisma.associationReceivingTurn.count({
        where: {
          associationId: association.associationId,

          shareId: {
            in: assignedShares.map((share) => share.id),
          },
        },
      }),
    ).toBe(0);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: target.id,

        action: 'ASSOCIATION_INVITATION_ACCEPTED',

        entityId: invitation.invitation.invitationId,
      },
    });

    expect(audit).not.toBeNull();

    const receivedResponse = await request(httpServer)
      .get('/api/users/me/association-invitations')
      .set('Authorization', bearer(target))
      .expect(200);

    const receivedBody =
      receivedResponse.body as SuccessEnvelope<ReceivedInvitationsData>;

    expect(receivedBody.data.invitations[0]).toMatchObject({
      invitationId: invitation.invitation.invitationId,

      status: 'ACCEPTED',
      alreadyMember: true,

      permissions: {
        canViewDetails: true,
        canAccept: false,
        canDecline: false,
      },
    });
  });

  it('declines a pending invitation without creating membership or changing capacity', async () => {
    const owner = await createAccount('Decline Owner');

    const target = await createAccount('Omar Khaled');

    const association = await createAssociation(owner, 5);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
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
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(target))
      .expect(200);

    const body = response.body as SuccessEnvelope<DeclineInvitationData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATION_DECLINED',

      data: {
        associationId: association.associationId,

        invitationId: invitation.invitation.invitationId,

        invitationStatus: 'DECLINED',

        filledShares: 1,
        availableShares: 4,
      },
    });

    const storedInvitation =
      await prisma.associationInvitation.findUniqueOrThrow({
        where: {
          id: invitation.invitation.invitationId,
        },
      });

    expect(storedInvitation.status).toBe('DECLINED');

    expect(storedInvitation.respondedAt).not.toBeNull();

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
    ).toBe(availableBefore);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: target.id,

        action: 'ASSOCIATION_INVITATION_DECLINED',

        entityId: invitation.invitation.invitationId,
      },
    });

    expect(audit).not.toBeNull();

    const receivedResponse = await request(httpServer)
      .get('/api/users/me/association-invitations')
      .set('Authorization', bearer(target))
      .expect(200);

    const receivedBody =
      receivedResponse.body as SuccessEnvelope<ReceivedInvitationsData>;

    expect(receivedBody.data.invitations[0]).toMatchObject({
      status: 'DECLINED',
      alreadyMember: false,

      permissions: {
        canAccept: false,
        canDecline: false,
      },
    });
  });

  it('allows only the invited user to accept or decline an invitation', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const stranger = await createAccount();

    const association = await createAssociation(owner);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    const acceptResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(stranger));

    expectError(acceptResponse, 403, 'INVITATION_RESPONSE_FORBIDDEN');

    const declineResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(stranger));

    expectError(declineResponse, 403, 'INVITATION_RESPONSE_FORBIDDEN');

    const stored = await prisma.associationInvitation.findUniqueOrThrow({
      where: {
        id: invitation.invitation.invitationId,
      },
    });

    expect(stored.status).toBe('PENDING');
  });

  it('exposes expired invitations as read-only and rejects response actions', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const association = await createAssociation(owner);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    await prisma.associationInvitation.update({
      where: {
        id: invitation.invitation.invitationId,
      },
      data: {
        expiresAt: new Date('2020-01-01T00:00:00.000Z'),
      },
    });

    const receivedResponse = await request(httpServer)
      .get('/api/users/me/association-invitations')
      .set('Authorization', bearer(target))
      .expect(200);

    const receivedBody =
      receivedResponse.body as SuccessEnvelope<ReceivedInvitationsData>;

    expect(receivedBody.data.invitations[0]).toMatchObject({
      status: 'EXPIRED',

      permissions: {
        canViewDetails: false,
        canAccept: false,
        canDecline: false,
      },
    });

    const acceptResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(target));

    expectError(acceptResponse, 409, 'INVITATION_EXPIRED');

    const declineResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(target));

    expectError(declineResponse, 409, 'INVITATION_EXPIRED');

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: target.id,
        },
      }),
    ).toBe(0);
  });

  it('blocks acceptance outside OPEN_FOR_JOINING while still allowing decline', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const association = await createAssociation(owner);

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

    const acceptResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(target));

    expectError(acceptResponse, 409, 'ASSOCIATION_LIFECYCLE_CONFLICT');

    const declineResponse = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(target))
      .expect(200);

    expect(declineResponse.body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_INVITATION_DECLINED',

      data: {
        invitationId: invitation.invitation.invitationId,

        invitationStatus: 'DECLINED',
      },
    });

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: target.id,
        },
      }),
    ).toBe(0);
  });

  it('revalidates capacity at acceptance time and keeps the stale invitation pending on conflict', async () => {
    const owner = await createAccount();

    const largeTarget = await createAccount();

    const competingTarget = await createAccount();

    const association = await createAssociation(owner, 3);

    const largeInvitation = await sendInvitation(
      owner,
      association.associationId,
      largeTarget,
      2,
    );

    const competingInvitation = await sendInvitation(
      owner,
      association.associationId,
      competingTarget,
      1,
    );

    await request(httpServer)
      .patch(
        `/api/association-invitations/${competingInvitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(competingTarget))
      .expect(200);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(1);

    const response = await request(httpServer)
      .patch(
        `/api/association-invitations/${largeInvitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(largeTarget));

    expectError(response, 409, 'INSUFFICIENT_SHARE_CAPACITY');

    const storedInvitation =
      await prisma.associationInvitation.findUniqueOrThrow({
        where: {
          id: largeInvitation.invitation.invitationId,
        },
      });

    expect(storedInvitation.status).toBe('PENDING');

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: largeTarget.id,
        },
      }),
    ).toBe(0);
  });

  it('processes only one of two concurrent acceptance attempts for the same invitation', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const association = await createAssociation(owner, 5);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      2,
    );

    const buildAcceptance = () =>
      request(httpServer)
        .patch(
          `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
        )
        .set('Authorization', bearer(target));

    const responses = await Promise.all([buildAcceptance(), buildAcceptance()]);

    const successResponses = responses.filter(
      (response) => response.status === 200,
    );

    const conflictResponses = responses.filter(
      (response) => response.status === 409,
    );

    expect(successResponses).toHaveLength(1);

    expect(conflictResponses).toHaveLength(1);

    expectError(conflictResponses[0], 409, 'INVITATION_ALREADY_PROCESSED');

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.associationId,
          userId: target.id,
          status: 'ACTIVE',
        },
      }),
    ).toBe(1);

    const member = await prisma.associationMember.findFirstOrThrow({
      where: {
        associationId: association.associationId,
        userId: target.id,
      },
    });

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: member.id,
          status: 'APPROVED',
        },
      }),
    ).toBe(2);
  });

  it('serializes competing invitation acceptances so capacity cannot exceed total shares', async () => {
    const owner = await createAccount();

    const firstTarget = await createAccount();

    const secondTarget = await createAccount();

    const association = await createAssociation(owner, 3);

    const firstInvitation = await sendInvitation(
      owner,
      association.associationId,
      firstTarget,
      2,
    );

    const secondInvitation = await sendInvitation(
      owner,
      association.associationId,
      secondTarget,
      2,
    );

    const buildAcceptance = (invitationId: string, target: TestAccount) =>
      request(httpServer)
        .patch(`/api/association-invitations/${invitationId}/accept`)
        .set('Authorization', bearer(target));

    const responses = await Promise.all([
      buildAcceptance(firstInvitation.invitation.invitationId, firstTarget),

      buildAcceptance(secondInvitation.invitation.invitationId, secondTarget),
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

    const invitations = await prisma.associationInvitation.findMany({
      where: {
        id: {
          in: [
            firstInvitation.invitation.invitationId,
            secondInvitation.invitation.invitationId,
          ],
        },
      },
    });

    expect(
      invitations.filter((item) => item.status === 'ACCEPTED'),
    ).toHaveLength(1);

    expect(
      invitations.filter((item) => item.status === 'PENDING'),
    ).toHaveLength(1);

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
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      }),
    ).toBe(0);
  });

  it('rejects duplicate response attempts after the invitation has been processed', async () => {
    const owner = await createAccount();

    const target = await createAccount();

    const association = await createAssociation(owner);

    const invitation = await sendInvitation(
      owner,
      association.associationId,
      target,
      1,
    );

    await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(target))
      .expect(200);

    const secondDecline = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/decline`,
      )
      .set('Authorization', bearer(target));

    expectError(secondDecline, 409, 'INVITATION_ALREADY_PROCESSED');

    const acceptAfterDecline = await request(httpServer)
      .patch(
        `/api/association-invitations/${invitation.invitation.invitationId}/accept`,
      )
      .set('Authorization', bearer(target));

    expectError(acceptAfterDecline, 409, 'INVITATION_ALREADY_PROCESSED');
  });
});
