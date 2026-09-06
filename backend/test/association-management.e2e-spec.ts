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
  username: string;
  fullName: string;
  email: string;
  accessToken: string;
}

type AssociationStatus =
  | 'DRAFT'
  | 'OPEN_FOR_JOINING'
  | 'FULL'
  | 'READY_TO_START'
  | 'ACTIVE'
  | 'COMPLETED'
  | 'SUSPENDED'
  | 'CANCELLED';

interface SeededAssociation {
  associationId: string;
  displayId: string;
  ownerMemberId: string;
  memberId: string | null;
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

  activeMembersCount: number;
  pendingJoinRequestsCount: number;

  startDate: string;
  receivingDay: number;

  privateAccess: {
    joinCodeAvailable: boolean;
    invitationsAvailable: boolean;
  } | null;

  permissions: {
    canManage: boolean;
    canManageMembers: boolean;
    canManageSchedule: boolean;
    canReviewJoinRequests: boolean;
    canInviteMembers: boolean;
  };

  insight: {
    type:
      | 'PENDING_JOIN_REQUESTS'
      | 'AVAILABLE_SHARES'
      | 'READY_TO_START'
      | 'ACTIVE_CYCLE'
      | 'NONE';
    title: string;
    message: string;
  };
}

interface InvitationSentData {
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

interface ManagementScheduleData {
  associationId: string;
  version: number;

  members: Array<{
    memberId: string;
    sharesCount: number;
    assignedTurnsCount: number;
  }>;
}

describe('DARRA Jam3ete management finalization batch 6G (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;

  let termsVersion: string;

  let owner: TestAccount;
  let member: TestAccount;

  const password = 'BatchSixG123';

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

    termsVersion = `batch6g-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    owner = await createAccount('Batch Six G Owner');
    member = await createAccount('Batch Six G Member');
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        const emails = Array.from(createdEmails);
        const associationIds = Array.from(createdAssociationIds);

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

        await prisma.$transaction(async (transaction) => {
          await transaction.auditEvent.deleteMany({
            where: {
              OR: [
                {
                  actorUserId: {
                    in: userIds,
                  },
                },
                {
                  entityId: {
                    in: associationIds,
                  },
                },
              ],
            },
          });

          await transaction.notification.deleteMany({
            where: {
              userId: {
                in: userIds,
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

          await transaction.associationJoinRequest.deleteMany({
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

    const username = `batch6g_${suffix.slice(0, 18)}`;
    const email = `batch6g-${suffix}@example.test`;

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
      username,
      fullName,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function seedAssociation(input: {
    visibility: 'PUBLIC' | 'PRIVATE';
    totalShares: number;
    memberShares?: number;
    status?: AssociationStatus;
  }): Promise<SeededAssociation> {
    const memberShares = input.memberShares ?? 0;

    if (1 + memberShares > input.totalShares) {
      throw new Error(
        'Synthetic 6G seed exceeds the requested Jam3ete capacity.',
      );
    }

    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const displayId = `D6G-${suffix}`;

    const startDate = new Date();

    startDate.setUTCHours(0, 0, 0, 0);
    startDate.setUTCDate(5);
    startDate.setUTCMonth(startDate.getUTCMonth() + 6);

    const seeded = await prisma.$transaction(async (transaction) => {
      const association = await transaction.association.create({
        data: {
          displayId,
          ownerId: owner.id,
          name: `Batch 6G ${suffix}`,
          visibility: input.visibility,
          status: input.status ?? 'OPEN_FOR_JOINING',
          monthlyReceivingAmount: input.totalShares * 100,
          monthlyContributionPerShare: 100,
          totalShares: input.totalShares,
          startDate,
          ownerReceivingTurn: 1,
          description: 'Synthetic Jam3ete for Batch 6G E2E testing.',
          conditions: 'Training conditions only.',
          scheduleVersion: 1,
        },
      });

      const ownerMember = await transaction.associationMember.create({
        data: {
          associationId: association.id,
          userId: owner.id,
          role: 'OWNER',
          status: 'ACTIVE',
        },
      });

      const ownerShare = await transaction.associationShare.create({
        data: {
          associationId: association.id,
          memberId: ownerMember.id,
          shareNumber: 1,
          status: 'APPROVED',
          assignedAt: new Date(),
        },
      });

      let memberId: string | null = null;

      let nextShareNumber = 2;

      if (memberShares > 0) {
        const associationMember = await transaction.associationMember.create({
          data: {
            associationId: association.id,
            userId: member.id,
            role: 'MEMBER',
            status: 'ACTIVE',
          },
        });

        memberId = associationMember.id;

        for (let index = 0; index < memberShares; index += 1) {
          await transaction.associationShare.create({
            data: {
              associationId: association.id,
              memberId: associationMember.id,
              shareNumber: nextShareNumber,
              status: 'APPROVED',
              assignedAt: new Date(),
            },
          });

          nextShareNumber += 1;
        }
      }

      while (nextShareNumber <= input.totalShares) {
        await transaction.associationShare.create({
          data: {
            associationId: association.id,
            memberId: null,
            shareNumber: nextShareNumber,
            status: 'AVAILABLE',
          },
        });

        nextShareNumber += 1;
      }

      for (
        let turnNumber = 1;
        turnNumber <= input.totalShares;
        turnNumber += 1
      ) {
        const scheduledDate = new Date(startDate);

        scheduledDate.setUTCMonth(scheduledDate.getUTCMonth() + turnNumber - 1);

        await transaction.associationReceivingTurn.create({
          data: {
            associationId: association.id,
            shareId: turnNumber === 1 ? ownerShare.id : null,
            turnNumber,
            scheduledDate,
            ownerReserved: turnNumber === 1,
          },
        });
      }

      if (input.visibility === 'PRIVATE') {
        await transaction.associationJoinCode.create({
          data: {
            associationId: association.id,
            code: suffix.slice(0, 6),
          },
        });
      }

      return {
        associationId: association.id,
        displayId: association.displayId,
        ownerMemberId: ownerMember.id,
        memberId,
      };
    });

    createdAssociationIds.add(seeded.associationId);

    return seeded;
  }

  function expectError(
    response: Response,
    expectedStatus: number,
    expectedCode: string,
  ): void {
    expect(response.status).toBe(expectedStatus);

    const body = response.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(body.code).toBe(expectedCode);
    expect(Array.isArray(body.errors)).toBe(true);
  }

  async function getManagement(associationId: string): Promise<ManagementData> {
    const response = await request(httpServer)
      .get(`/api/associations/${associationId}/management`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_MANAGEMENT_LOADED');

    return body.data;
  }

  it('requires authentication for the Jam3ete management workspace', async () => {
    const association = await seedAssociation({
      visibility: 'PUBLIC',
      totalShares: 4,
    });

    const response = await request(httpServer).get(
      `/api/associations/${association.associationId}/management`,
    );

    expectError(response, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('returns authoritative private management data to the owner and read-only management data to a member', async () => {
    const association = await seedAssociation({
      visibility: 'PRIVATE',
      totalShares: 4,
      memberShares: 1,
    });

    const data = await getManagement(association.associationId);

    expect(data).toMatchObject({
      associationId: association.associationId,
      displayId: association.displayId,

      visibility: 'PRIVATE',
      status: 'OPEN_FOR_JOINING',

      totalShares: 4,
      filledShares: 2,
      availableShares: 2,

      activeMembersCount: 2,
      pendingJoinRequestsCount: 0,

      receivingDay: 5,

      privateAccess: {
        joinCodeAvailable: true,
        invitationsAvailable: true,
      },

      permissions: {
        canManage: true,
        canManageMembers: true,
        canManageSchedule: true,
        canReviewJoinRequests: true,
        canInviteMembers: true,
      },

      insight: {
        type: 'AVAILABLE_SHARES',
        title: '2 shares are still available',
      },
    });

    const forbidden = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management`)
      .set('Authorization', `Bearer ${member.accessToken}`);

    expect(forbidden.status).toBe(200);

    const memberBody = forbidden.body as SuccessEnvelope<ManagementData>;

    expect(memberBody.success).toBe(true);

    expect(memberBody.data.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: false,
      canInviteMembers: false,
      canWithdrawShares: true,
      canCancelAssociation: false,
    });

    expect(memberBody.data.pendingJoinRequestsCount).toBe(0);
    expect(memberBody.data.privateAccess).toBeNull();
  });

  it('never exposes private Join Code availability for a Public Jam3ete', async () => {
    const association = await seedAssociation({
      visibility: 'PUBLIC',
      totalShares: 3,
    });

    const data = await getManagement(association.associationId);

    expect(data.visibility).toBe('PUBLIC');
    expect(data.privateAccess).toBeNull();
    expect(data.permissions.canInviteMembers).toBe(false);

    expect(data).toMatchObject({
      totalShares: 3,
      filledShares: 1,
      availableShares: 2,
      activeMembersCount: 1,
    });
  });

  it('reflects invitation acceptance immediately without inventing a receiving turn', async () => {
    const association = await seedAssociation({
      visibility: 'PRIVATE',
      totalShares: 4,
    });

    const before = await getManagement(association.associationId);

    expect(before).toMatchObject({
      filledShares: 1,
      availableShares: 3,
      activeMembersCount: 1,
    });

    const sentResponse = await request(httpServer)
      .post(
        `/api/associations/${association.associationId}/management/invitations`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        username: member.username,
        requestedShares: 1,
      })
      .expect(201);

    const sentBody = sentResponse.body as SuccessEnvelope<InvitationSentData>;

    expect(sentBody.success).toBe(true);
    expect(sentBody.code).toBe('ASSOCIATION_INVITATION_SENT');

    /*
     * Sending an invitation must not reserve capacity.
     */
    expect(sentBody.data.availableShares).toBe(3);

    const invitationId = sentBody.data.invitation.invitationId;

    await request(httpServer)
      .patch(`/api/association-invitations/${invitationId}/accept`)
      .set('Authorization', `Bearer ${member.accessToken}`)
      .expect(200);

    const after = await getManagement(association.associationId);

    expect(after).toMatchObject({
      filledShares: 2,
      availableShares: 2,
      activeMembersCount: 2,
    });

    const scheduleResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const scheduleBody =
      scheduleResponse.body as SuccessEnvelope<ManagementScheduleData>;

    const acceptedMember = scheduleBody.data.members.find(
      (item) => item.memberId !== association.ownerMemberId,
    );

    expect(acceptedMember).toBeDefined();

    expect(acceptedMember).toMatchObject({
      sharesCount: 1,
      assignedTurnsCount: 0,
    });
  });

  it('reflects Batch 6E share-capacity mutation immediately in ASC-08 management', async () => {
    const association = await seedAssociation({
      visibility: 'PUBLIC',
      totalShares: 4,
      memberShares: 1,
    });

    if (!association.memberId) {
      throw new Error('Expected a synthetic member.');
    }

    const before = await getManagement(association.associationId);

    expect(before).toMatchObject({
      filledShares: 2,
      availableShares: 2,
      activeMembersCount: 2,
    });

    await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${association.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 2,
      })
      .expect(200);

    const after = await getManagement(association.associationId);

    expect(after).toMatchObject({
      totalShares: 4,
      filledShares: 3,
      availableShares: 1,
      activeMembersCount: 2,
    });

    const scheduleResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const scheduleBody =
      scheduleResponse.body as SuccessEnvelope<ManagementScheduleData>;

    const targetMember = scheduleBody.data.members.find(
      (item) => item.memberId === association.memberId,
    );

    expect(targetMember).toMatchObject({
      sharesCount: 2,
      assignedTurnsCount: 0,
    });
  });

  it('keeps ASC-08 counts stable while Batch 6F atomically changes receiving-turn assignments', async () => {
    const association = await seedAssociation({
      visibility: 'PUBLIC',
      totalShares: 3,
      memberShares: 1,
    });

    if (!association.memberId) {
      throw new Error('Expected a synthetic member.');
    }

    const before = await getManagement(association.associationId);

    expect(before).toMatchObject({
      status: 'OPEN_FOR_JOINING',
      totalShares: 3,
      filledShares: 2,
      availableShares: 1,
      activeMembersCount: 2,
    });

    const scheduleResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const scheduleBody =
      scheduleResponse.body as SuccessEnvelope<ManagementScheduleData>;

    expect(scheduleBody.data.version).toBe(1);

    await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: scheduleBody.data.version,
        assignments: [
          {
            turnNumber: 1,
            memberId: association.ownerMemberId,
          },
          {
            turnNumber: 2,
            memberId: association.memberId,
          },
          {
            turnNumber: 3,
            memberId: null,
          },
        ],
      })
      .expect(200);

    const after = await getManagement(association.associationId);

    expect(after).toMatchObject({
      status: 'OPEN_FOR_JOINING',
      totalShares: 3,
      filledShares: 2,
      availableShares: 1,
      activeMembersCount: 2,
    });

    const persisted = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        status: true,
        scheduleVersion: true,
      },
    });

    expect(persisted.status).toBe('OPEN_FOR_JOINING');
    expect(persisted.scheduleVersion).toBe(2);
  });

  it('preserves historical management reads after activation while disabling joining actions', async () => {
    const association = await seedAssociation({
      visibility: 'PRIVATE',
      totalShares: 4,
      memberShares: 1,
      status: 'ACTIVE',
    });

    const data = await getManagement(association.associationId);

    expect(data).toMatchObject({
      status: 'ACTIVE',

      totalShares: 4,
      filledShares: 2,
      availableShares: 2,

      activeMembersCount: 2,
      pendingJoinRequestsCount: 0,

      privateAccess: {
        joinCodeAvailable: false,
        invitationsAvailable: false,
      },

      permissions: {
        canManage: true,
        canManageMembers: true,
        canManageSchedule: true,
        canReviewJoinRequests: false,
        canInviteMembers: false,
      },

      insight: {
        type: 'NONE',
        title: '',
        message: '',
      },
    });
  });
});
