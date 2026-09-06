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

interface MemberPermissions {
  canAdjustShares: boolean;
  canAssignTurns: boolean;
  canRemoveMember: boolean;
}

interface MemberProjection {
  memberId: string;
  fullName: string;
  avatarUrl: string | null;
  initials: string;
  role: 'OWNER' | 'MEMBER';
  sharesCount: number;
  receivingTurns: number[];
  contributionStatus: 'NOT_STARTED' | 'DUE' | 'PAID' | 'OVERDUE' | 'COMPLETED';
  permissions: MemberPermissions;
}

interface ManagementMembersData {
  associationId: string;
  displayId: string;
  status: string;
  totalMembers: number;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  permissions: {
    canManage: boolean;
    canManageMembers: boolean;
    canInviteMembers: boolean;
  };
  members: MemberProjection[];
}

interface UpdatedMemberSharesData {
  associationId: string;
  member: MemberProjection;
  totalMembers: number;
  totalShares: number;
  filledShares: number;
  availableShares: number;
}

interface RemovedMemberData {
  associationId: string;
  removedMemberId: string;
  releasedShares: number;
  releasedReceivingTurns: number[];
  totalMembers: number;
  totalShares: number;
  filledShares: number;
  availableShares: number;
}

interface SeedMemberInput {
  account: TestAccount;
  sharesCount: number;
}

interface SeededMember {
  memberId: string;
  shareIds: string[];
}

interface SeededAssociation {
  associationId: string;
  displayId: string;
  ownerMemberId: string;
  ownerShareId: string;
  members: Record<string, SeededMember>;
}

describe('DARRA Jam3ete members and shares batch 6E (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'BatchSixE123';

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

    termsVersion = `batch6e-${randomUUID().slice(0, 8)}`;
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

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const username = `batch6e_${suffix.slice(0, 18)}`;
    const email = `batch6e-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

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
    owner: TestAccount;
    totalShares: number;
    members?: SeedMemberInput[];
    status?:
      | 'DRAFT'
      | 'OPEN_FOR_JOINING'
      | 'FULL'
      | 'READY_TO_START'
      | 'ACTIVE'
      | 'COMPLETED'
      | 'SUSPENDED'
      | 'CANCELLED';
  }): Promise<SeededAssociation> {
    const members = input.members ?? [];
    const requestedShares =
      1 + members.reduce((total, member) => total + member.sharesCount, 0);

    if (requestedShares > input.totalShares) {
      throw new Error(
        'Synthetic 6E seed exceeds the requested Jam3ete capacity.',
      );
    }

    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();
    const displayId = `D6E-${suffix}`;

    const startDate = new Date();
    startDate.setUTCHours(0, 0, 0, 0);
    startDate.setUTCDate(1);
    startDate.setUTCMonth(startDate.getUTCMonth() + 6);

    const seeded = await prisma.$transaction(async (transaction) => {
      const association = await transaction.association.create({
        data: {
          displayId,
          ownerId: input.owner.id,
          name: `Batch 6E ${suffix}`,
          visibility: 'PUBLIC',
          status: input.status ?? 'OPEN_FOR_JOINING',
          monthlyReceivingAmount: input.totalShares * 100,
          monthlyContributionPerShare: 100,
          totalShares: input.totalShares,
          startDate,
          ownerReceivingTurn: 1,
          description: 'Synthetic Jam3ete for Batch 6E E2E testing.',
          conditions: 'Training conditions only.',
          scheduleVersion: 1,
        },
      });

      const ownerMember = await transaction.associationMember.create({
        data: {
          associationId: association.id,
          userId: input.owner.id,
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

      const seededMembers: Record<string, SeededMember> = {};

      let nextShareNumber = 2;

      for (const memberInput of members) {
        const member = await transaction.associationMember.create({
          data: {
            associationId: association.id,
            userId: memberInput.account.id,
            role: 'MEMBER',
            status: 'ACTIVE',
          },
        });

        const shareIds: string[] = [];

        for (let index = 0; index < memberInput.sharesCount; index += 1) {
          const share = await transaction.associationShare.create({
            data: {
              associationId: association.id,
              memberId: member.id,
              shareNumber: nextShareNumber,
              status: 'APPROVED',
              assignedAt: new Date(),
            },
          });

          shareIds.push(share.id);
          nextShareNumber += 1;
        }

        seededMembers[memberInput.account.id] = {
          memberId: member.id,
          shareIds,
        };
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

      return {
        associationId: association.id,
        displayId: association.displayId,
        ownerMemberId: ownerMember.id,
        ownerShareId: ownerShare.id,
        members: seededMembers,
      };
    });

    createdAssociationIds.add(seeded.associationId);

    return seeded;
  }

  async function assignReceivingTurns(
    associationId: string,
    memberId: string,
    count: number,
  ): Promise<number[]> {
    const shares = await prisma.associationShare.findMany({
      where: {
        associationId,
        memberId,
        status: 'APPROVED',
      },
      orderBy: {
        shareNumber: 'asc',
      },
    });

    if (shares.length < count) {
      throw new Error(
        'Synthetic member does not own enough shares for turn assignment.',
      );
    }

    const turns = await prisma.associationReceivingTurn.findMany({
      where: {
        associationId,
        shareId: null,
        ownerReserved: false,
      },
      orderBy: {
        turnNumber: 'asc',
      },
      take: count,
    });

    if (turns.length < count) {
      throw new Error(
        'Synthetic Jam3ete does not have enough unassigned receiving turns.',
      );
    }

    for (let index = 0; index < count; index += 1) {
      await prisma.associationReceivingTurn.update({
        where: {
          id: turns[index].id,
        },
        data: {
          shareId: shares[index].id,
        },
      });
    }

    return turns.map((turn) => turn.turnNumber);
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

  it('requires authentication for members read, share update, and member removal', async () => {
    const owner = await createAccount('Batch Six E Auth Owner');
    const member = await createAccount('Batch Six E Auth Member');

    const association = await seedAssociation({
      owner,
      totalShares: 4,
      members: [
        {
          account: member,
          sharesCount: 1,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const readResponse = await request(httpServer).get(
      `/api/associations/${association.associationId}/management/members`,
    );

    expectError(readResponse, 401, 'AUTHENTICATION_REQUIRED');

    const updateResponse = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .send({
        sharesCount: 2,
      });

    expectError(updateResponse, 401, 'AUTHENTICATION_REQUIRED');

    const removeResponse = await request(httpServer).delete(
      `/api/associations/${association.associationId}/members/${targetMember.memberId}`,
    );

    expectError(removeResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('returns the authoritative approved-member directory to the owner and a read-only directory to a member', async () => {
    const owner = await createAccount('Batch Six E Directory Owner');
    const member = await createAccount('Batch Six E Directory Member');

    const association = await seedAssociation({
      owner,
      totalShares: 5,
      members: [
        {
          account: member,
          sharesCount: 2,
        },
      ],
    });

    const response = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/members`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementMembersData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_MEMBERS_LOADED');

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      displayId: association.displayId,
      status: 'OPEN_FOR_JOINING',
      totalMembers: 2,
      totalShares: 5,
      filledShares: 3,
      availableShares: 2,
      permissions: {
        canManage: true,
        canManageMembers: true,
        canInviteMembers: false,
      },
    });

    expect(body.data.members).toHaveLength(2);

    const ownerProjection = body.data.members[0];

    expect(ownerProjection).toMatchObject({
      memberId: association.ownerMemberId,
      fullName: owner.fullName,
      avatarUrl: null,
      role: 'OWNER',
      sharesCount: 1,
      receivingTurns: [1],
      contributionStatus: 'NOT_STARTED',
      permissions: {
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: false,
      },
    });

    const memberProjection = body.data.members.find(
      (item) => item.memberId === association.members[member.id].memberId,
    );

    expect(memberProjection).toBeDefined();

    expect(memberProjection).toMatchObject({
      fullName: member.fullName,
      avatarUrl: null,
      role: 'MEMBER',
      sharesCount: 2,
      receivingTurns: [],
      contributionStatus: 'NOT_STARTED',
      permissions: {
        canAdjustShares: true,
        canAssignTurns: true,
        canRemoveMember: true,
      },
    });

    const memberResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/members`)
      .set('Authorization', `Bearer ${member.accessToken}`);

    expect(memberResponse.status).toBe(200);

    const memberBody =
      memberResponse.body as SuccessEnvelope<ManagementMembersData>;

    expect(memberBody.success).toBe(true);

    expect(memberBody.data.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canInviteMembers: false,
    });

    for (const item of memberBody.data.members) {
      expect(item.permissions).toEqual({
        canAdjustShares: false,
        canAssignTurns: false,
        canRemoveMember: false,
      });
    }

    const forbiddenUpdate = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${association.members[member.id].memberId}/shares`,
      )
      .set('Authorization', `Bearer ${member.accessToken}`)
      .send({
        sharesCount: 1,
      });

    expectError(forbiddenUpdate, 403, 'MEMBER_SHARE_UPDATE_FORBIDDEN');

    const forbiddenRemoval = await request(httpServer)
      .delete(
        `/api/associations/${association.associationId}/members/${association.members[member.id].memberId}`,
      )
      .set('Authorization', `Bearer ${member.accessToken}`);

    expectError(forbiddenRemoval, 403, 'MEMBER_REMOVAL_FORBIDDEN');
  });

  it('increases member shares atomically without inventing receiving-turn assignments', async () => {
    const owner = await createAccount('Batch Six E Increase Owner');
    const member = await createAccount('Batch Six E Increase Member');

    const association = await seedAssociation({
      owner,
      totalShares: 5,
      members: [
        {
          account: member,
          sharesCount: 1,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const response = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 3,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<UpdatedMemberSharesData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_MEMBER_SHARES_UPDATED');

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      totalMembers: 2,
      totalShares: 5,
      filledShares: 4,
      availableShares: 1,
    });

    expect(body.data.member).toMatchObject({
      memberId: targetMember.memberId,
      fullName: member.fullName,
      role: 'MEMBER',
      sharesCount: 3,
      receivingTurns: [],
      contributionStatus: 'NOT_STARTED',
    });

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: targetMember.memberId,
          status: 'APPROVED',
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
    ).toBe(1);

    const ownedShares = await prisma.associationShare.findMany({
      where: {
        associationId: association.associationId,
        memberId: targetMember.memberId,
      },
      select: {
        id: true,
      },
    });

    expect(
      await prisma.associationReceivingTurn.count({
        where: {
          associationId: association.associationId,
          shareId: {
            in: ownedShares.map((share) => share.id),
          },
        },
      }),
    ).toBe(0);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
        },
      }),
    ).toBe(1);
  });

  it('decreases only unassigned member shares and restores authoritative capacity', async () => {
    const owner = await createAccount('Batch Six E Decrease Owner');
    const member = await createAccount('Batch Six E Decrease Member');

    const association = await seedAssociation({
      owner,
      totalShares: 5,
      members: [
        {
          account: member,
          sharesCount: 3,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const response = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 1,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<UpdatedMemberSharesData>;

    expect(body.code).toBe('ASSOCIATION_MEMBER_SHARES_UPDATED');

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      totalMembers: 2,
      totalShares: 5,
      filledShares: 2,
      availableShares: 3,
    });

    expect(body.data.member).toMatchObject({
      memberId: targetMember.memberId,
      sharesCount: 1,
      receivingTurns: [],
    });

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: targetMember.memberId,
          status: 'APPROVED',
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
    ).toBe(3);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
        },
      }),
    ).toBe(1);
  });

  it('enforces share-count, owner-minimum, and capacity validation using stable codes', async () => {
    const owner = await createAccount('Batch Six E Validation Owner');
    const member = await createAccount('Batch Six E Validation Member');

    const association = await seedAssociation({
      owner,
      totalShares: 4,
      members: [
        {
          account: member,
          sharesCount: 1,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const fractional = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 1.5,
      });

    expectError(fractional, 400, 'INVALID_MEMBER_SHARE_COUNT');

    const zeroMemberShares = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 0,
      });

    expectError(zeroMemberShares, 400, 'INVALID_MEMBER_SHARE_COUNT');

    const ownerMinimum = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${association.ownerMemberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 0,
      });

    expectError(ownerMinimum, 422, 'OWNER_MINIMUM_SHARE_REQUIRED');

    const insufficientCapacity = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 4,
      });

    expectError(insufficientCapacity, 422, 'INSUFFICIENT_SHARE_CAPACITY');

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: targetMember.memberId,
          status: 'APPROVED',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
        },
      }),
    ).toBe(0);
  });

  it('rejects a share reduction that would destructively break assigned receiving turns', async () => {
    const owner = await createAccount('Batch Six E Schedule Owner');
    const member = await createAccount('Batch Six E Schedule Member');

    const association = await seedAssociation({
      owner,
      totalShares: 4,
      members: [
        {
          account: member,
          sharesCount: 2,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const assignedTurns = await assignReceivingTurns(
      association.associationId,
      targetMember.memberId,
      2,
    );

    expect(assignedTurns).toHaveLength(2);

    const response = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 1,
      });

    expectError(response, 409, 'MEMBER_SHARE_UPDATE_CONFLICT');

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: targetMember.memberId,
          status: 'APPROVED',
        },
      }),
    ).toBe(2);

    const linkedTurns = await prisma.associationReceivingTurn.findMany({
      where: {
        associationId: association.associationId,
        turnNumber: {
          in: assignedTurns,
        },
      },
      orderBy: {
        turnNumber: 'asc',
      },
    });

    expect(linkedTurns).toHaveLength(2);
    expect(linkedTurns.every((turn) => turn.shareId !== null)).toBe(true);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
        },
      }),
    ).toBe(0);
  });

  it('keeps the directory readable but makes member mutations read-only after lifecycle start', async () => {
    const owner = await createAccount('Batch Six E Lifecycle Owner');
    const member = await createAccount('Batch Six E Lifecycle Member');

    const association = await seedAssociation({
      owner,
      totalShares: 4,
      members: [
        {
          account: member,
          sharesCount: 1,
        },
      ],
    });

    const targetMember = association.members[member.id];

    await prisma.association.update({
      where: {
        id: association.associationId,
      },
      data: {
        status: 'ACTIVE',
      },
    });

    const readResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/members`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const readBody =
      readResponse.body as SuccessEnvelope<ManagementMembersData>;

    expect(readBody.data.status).toBe('ACTIVE');

    for (const projectedMember of readBody.data.members) {
      expect(projectedMember.permissions.canAdjustShares).toBe(false);
      expect(projectedMember.permissions.canAssignTurns).toBe(false);
      expect(projectedMember.permissions.canRemoveMember).toBe(false);
    }

    const updateResponse = await request(httpServer)
      .patch(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}/shares`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        sharesCount: 2,
      });

    expectError(updateResponse, 422, 'ASSOCIATION_LIFECYCLE_READ_ONLY');

    const deleteResponse = await request(httpServer)
      .delete(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`);

    expectError(deleteResponse, 422, 'ASSOCIATION_LIFECYCLE_READ_ONLY');

    const storedMember = await prisma.associationMember.findUniqueOrThrow({
      where: {
        id: targetMember.memberId,
      },
    });

    expect(storedMember.status).toBe('ACTIVE');
  });

  it('removes a non-owner member atomically, releases shares, detaches assigned turns, and preserves turn rows', async () => {
    const owner = await createAccount('Batch Six E Removal Owner');
    const member = await createAccount('Batch Six E Removal Member');

    const association = await seedAssociation({
      owner,
      totalShares: 5,
      members: [
        {
          account: member,
          sharesCount: 2,
        },
      ],
    });

    const targetMember = association.members[member.id];

    const assignedTurns = await assignReceivingTurns(
      association.associationId,
      targetMember.memberId,
      1,
    );

    expect(assignedTurns).toHaveLength(1);

    const assignedTurnNumber = assignedTurns[0];

    const response = await request(httpServer)
      .delete(
        `/api/associations/${association.associationId}/members/${targetMember.memberId}`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<RemovedMemberData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_MEMBER_REMOVED');

    expect(body.data).toEqual({
      associationId: association.associationId,
      removedMemberId: targetMember.memberId,
      releasedShares: 2,
      releasedReceivingTurns: [assignedTurnNumber],
      totalMembers: 1,
      totalShares: 5,
      filledShares: 1,
      availableShares: 4,
    });

    const storedMember = await prisma.associationMember.findUniqueOrThrow({
      where: {
        id: targetMember.memberId,
      },
    });

    expect(storedMember.status).toBe('REMOVED');
    expect(storedMember.removedAt).not.toBeNull();

    for (const shareId of targetMember.shareIds) {
      const share = await prisma.associationShare.findUniqueOrThrow({
        where: {
          id: shareId,
        },
      });

      expect(share.memberId).toBeNull();
      expect(share.status).toBe('AVAILABLE');
    }

    const preservedTurn =
      await prisma.associationReceivingTurn.findFirstOrThrow({
        where: {
          associationId: association.associationId,
          turnNumber: assignedTurnNumber,
        },
      });

    expect(preservedTurn.shareId).toBeNull();
    expect(preservedTurn.ownerReserved).toBe(false);

    const refreshedResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/members`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const refreshed =
      refreshedResponse.body as SuccessEnvelope<ManagementMembersData>;

    expect(refreshed.data.totalMembers).toBe(1);
    expect(refreshed.data.filledShares).toBe(1);
    expect(refreshed.data.availableShares).toBe(4);

    expect(
      refreshed.data.members.some(
        (projectedMember) => projectedMember.memberId === targetMember.memberId,
      ),
    ).toBe(false);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_REMOVED',
        },
      }),
    ).toBe(1);
  });

  it('never allows the Jam3ete owner membership to be removed', async () => {
    const owner = await createAccount('Batch Six E Owner Protection');

    const association = await seedAssociation({
      owner,
      totalShares: 3,
    });

    const response = await request(httpServer)
      .delete(
        `/api/associations/${association.associationId}/members/${association.ownerMemberId}`,
      )
      .set('Authorization', `Bearer ${owner.accessToken}`);

    expectError(response, 403, 'OWNER_REMOVAL_FORBIDDEN');

    const ownerMembership = await prisma.associationMember.findUniqueOrThrow({
      where: {
        id: association.ownerMemberId,
      },
    });

    expect(ownerMembership.status).toBe('ACTIVE');

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          memberId: association.ownerMemberId,
          status: 'APPROVED',
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_REMOVED',
        },
      }),
    ).toBe(0);
  });

  it('serializes concurrent share increases so filled shares never exceed total capacity', async () => {
    const owner = await createAccount('Batch Six E Concurrency Owner');
    const memberA = await createAccount('Batch Six E Concurrency Member A');
    const memberB = await createAccount('Batch Six E Concurrency Member B');

    const association = await seedAssociation({
      owner,
      totalShares: 4,
      members: [
        {
          account: memberA,
          sharesCount: 1,
        },
        {
          account: memberB,
          sharesCount: 1,
        },
      ],
    });

    const targetA = association.members[memberA.id];
    const targetB = association.members[memberB.id];

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: association.associationId,
          status: 'AVAILABLE',
          memberId: null,
        },
      }),
    ).toBe(1);

    const [responseA, responseB] = await Promise.all([
      request(httpServer)
        .patch(
          `/api/associations/${association.associationId}/members/${targetA.memberId}/shares`,
        )
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({
          sharesCount: 2,
        }),

      request(httpServer)
        .patch(
          `/api/associations/${association.associationId}/members/${targetB.memberId}/shares`,
        )
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({
          sharesCount: 2,
        }),
    ]);

    expect(
      [responseA.status, responseB.status].sort(
        (first, second) => first - second,
      ),
    ).toEqual([200, 422]);

    const successfulResponse = responseA.status === 200 ? responseA : responseB;

    const rejectedResponse = responseA.status === 422 ? responseA : responseB;

    const successfulBody =
      successfulResponse.body as SuccessEnvelope<UpdatedMemberSharesData>;

    expect(successfulBody.success).toBe(true);
    expect(successfulBody.code).toBe('ASSOCIATION_MEMBER_SHARES_UPDATED');

    expectError(rejectedResponse, 422, 'INSUFFICIENT_SHARE_CAPACITY');

    const memberAShares = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        memberId: targetA.memberId,
        status: 'APPROVED',
      },
    });

    const memberBShares = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        memberId: targetB.memberId,
        status: 'APPROVED',
      },
    });

    expect([memberAShares, memberBShares].sort()).toEqual([1, 2]);

    const filledShares = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        status: 'APPROVED',
      },
    });

    const availableShares = await prisma.associationShare.count({
      where: {
        associationId: association.associationId,
        memberId: null,
        status: 'AVAILABLE',
      },
    });

    expect(filledShares).toBe(4);
    expect(availableShares).toBe(0);
    expect(filledShares).toBeLessThanOrEqual(4);

    const authoritativeResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/members`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const authoritativeBody =
      authoritativeResponse.body as SuccessEnvelope<ManagementMembersData>;

    expect(authoritativeBody.data.totalShares).toBe(4);
    expect(authoritativeBody.data.filledShares).toBe(4);
    expect(authoritativeBody.data.availableShares).toBe(0);

    expect(authoritativeBody.data.filledShares).toBeLessThanOrEqual(
      authoritativeBody.data.totalShares,
    );

    expect(
      authoritativeBody.data.filledShares +
        authoritativeBody.data.availableShares,
    ).toBe(authoritativeBody.data.totalShares);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
        },
      }),
    ).toBe(1);
  });
});
