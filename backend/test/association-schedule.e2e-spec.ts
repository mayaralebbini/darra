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

interface SeededAssociation {
  associationId: string;
  displayId: string;
  ownerMemberId: string;
  memberId: string;
}

interface ScheduleTurn {
  turnNumber: number;
  scheduledDate: string;
  assignmentState: 'OWNER_RESERVED' | 'ASSIGNED' | 'UNASSIGNED';
  timelineState: 'UPCOMING' | 'CURRENT' | 'COMPLETED';
  memberId: string | null;
  memberName: string | null;
  memberInitials: string | null;
  memberAvatarUrl: string | null;
  memberRole: 'OWNER' | 'MEMBER' | null;
}

interface ScheduleMember {
  memberId: string;
  fullName: string;
  initials: string;
  avatarUrl: string | null;
  role: 'OWNER' | 'MEMBER';
  sharesCount: number;
  assignedTurnsCount: number;
}

interface ManagementScheduleData {
  associationId: string;
  displayId: string;
  status: string;
  totalShares: number;
  startDate: string;
  receivingDay: number;
  version: number;

  permissions: {
    canManage: boolean;
    canManageSchedule: boolean;
  };

  turns: ScheduleTurn[];
  members: ScheduleMember[];
}

interface UpdatedScheduleData {
  associationId: string;
  version: number;
}

describe('DARRA Jam3ete receiving schedule batch 6F (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  let owner: TestAccount;
  let member: TestAccount;

  const password = 'BatchSixF123';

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

    termsVersion = `batch6f-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    owner = await createAccount('Batch Six F Owner');
    member = await createAccount('Batch Six F Member');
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
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const username = `batch6f_${suffix.slice(0, 18)}`;
    const email = `batch6f-${suffix}@example.test`;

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

  async function seedAssociation(input: {
    totalShares: number;
    memberShares: number;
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
    if (1 + input.memberShares > input.totalShares) {
      throw new Error(
        'Synthetic 6F seed exceeds the requested Jam3ete capacity.',
      );
    }

    const suffix = randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase();

    const displayId = `D6F-${suffix}`;

    const startDate = new Date();

    startDate.setUTCHours(0, 0, 0, 0);
    startDate.setUTCDate(5);
    startDate.setUTCMonth(startDate.getUTCMonth() + 6);

    const seeded = await prisma.$transaction(async (transaction) => {
      const association = await transaction.association.create({
        data: {
          displayId,
          ownerId: owner.id,
          name: `Batch 6F ${suffix}`,
          visibility: 'PUBLIC',
          status: input.status ?? 'OPEN_FOR_JOINING',
          monthlyReceivingAmount: input.totalShares * 100,
          monthlyContributionPerShare: 100,
          totalShares: input.totalShares,
          startDate,
          ownerReceivingTurn: 1,
          description: 'Synthetic Jam3ete for Batch 6F E2E testing.',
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

      const memberRecord = await transaction.associationMember.create({
        data: {
          associationId: association.id,
          userId: member.id,
          role: 'MEMBER',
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

      let nextShareNumber = 2;

      for (let index = 0; index < input.memberShares; index += 1) {
        await transaction.associationShare.create({
          data: {
            associationId: association.id,
            memberId: memberRecord.id,
            shareNumber: nextShareNumber,
            status: 'APPROVED',
            assignedAt: new Date(),
          },
        });

        nextShareNumber += 1;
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
        memberId: memberRecord.id,
      };
    });

    createdAssociationIds.add(seeded.associationId);

    return seeded;
  }

  function assignments(
    association: SeededAssociation,
    totalShares: number,
    memberTurns: number[],
  ) {
    return Array.from({ length: totalShares }, (_, index) => {
      const turnNumber = index + 1;

      if (turnNumber === 1) {
        return {
          turnNumber,
          memberId: association.ownerMemberId,
        };
      }

      return {
        turnNumber,
        memberId: memberTurns.includes(turnNumber)
          ? association.memberId
          : null,
      };
    });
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

  it('requires authentication for schedule read and save', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const readResponse = await request(httpServer).get(
      `/api/associations/${association.associationId}/management/schedule`,
    );

    expectError(readResponse, 401, 'AUTHENTICATION_REQUIRED');

    const saveResponse = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [2]),
      });

    expectError(saveResponse, 401, 'AUTHENTICATION_REQUIRED');
  });

  it('returns the authoritative schedule to the owner and a read-only schedule to a member', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 2,
    });

    const response = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<ManagementScheduleData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_SCHEDULE_RETRIEVED');

    expect(body.data).toMatchObject({
      associationId: association.associationId,
      displayId: association.displayId,
      status: 'OPEN_FOR_JOINING',
      totalShares: 4,
      receivingDay: 5,
      version: 1,
      permissions: {
        canManage: true,
        canManageSchedule: true,
      },
    });

    expect(body.data.turns).toHaveLength(4);

    expect(body.data.turns[0]).toMatchObject({
      turnNumber: 1,
      assignmentState: 'OWNER_RESERVED',
      memberId: association.ownerMemberId,
      memberRole: 'OWNER',
    });

    expect(
      body.data.turns.slice(1).every((turn) => turn.memberId === null),
    ).toBe(true);

    const ownerProjection = body.data.members.find(
      (item) => item.memberId === association.ownerMemberId,
    );

    const memberProjection = body.data.members.find(
      (item) => item.memberId === association.memberId,
    );

    expect(ownerProjection).toMatchObject({
      role: 'OWNER',
      sharesCount: 1,
      assignedTurnsCount: 1,
    });

    expect(memberProjection).toMatchObject({
      role: 'MEMBER',
      sharesCount: 2,
      assignedTurnsCount: 0,
    });

    const memberResponse = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${member.accessToken}`);

    expect(memberResponse.status).toBe(200);

    const memberBody =
      memberResponse.body as SuccessEnvelope<ManagementScheduleData>;

    expect(memberBody.success).toBe(true);

    expect(memberBody.data.permissions).toEqual({
      canManage: true,
      canManageSchedule: true,
      canEditSchedule: false,
    });
  });

  it('saves a partial schedule atomically, increments version, audits the change, and synchronizes the read model', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 2,
    });

    const response = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [2, 3]),
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<UpdatedScheduleData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_SCHEDULE_UPDATED');

    expect(body.data).toEqual({
      associationId: association.associationId,
      version: 2,
    });

    const persistedAssociation = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        scheduleVersion: true,
      },
    });

    expect(persistedAssociation.scheduleVersion).toBe(2);

    const persistedTurns = await prisma.associationReceivingTurn.findMany({
      where: {
        associationId: association.associationId,
      },
      orderBy: {
        turnNumber: 'asc',
      },
      select: {
        turnNumber: true,
        share: {
          select: {
            memberId: true,
          },
        },
      },
    });

    expect(persistedTurns[0].share?.memberId).toBe(association.ownerMemberId);

    expect(persistedTurns[1].share?.memberId).toBe(association.memberId);
    expect(persistedTurns[2].share?.memberId).toBe(association.memberId);
    expect(persistedTurns[3].share).toBeNull();

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_SCHEDULE_UPDATED',
          entityId: association.associationId,
        },
      }),
    ).toBe(1);

    const refreshed = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const refreshedBody =
      refreshed.body as SuccessEnvelope<ManagementScheduleData>;

    expect(refreshedBody.data.version).toBe(2);

    const memberProjection = refreshedBody.data.members.find(
      (item) => item.memberId === association.memberId,
    );

    expect(memberProjection?.assignedTurnsCount).toBe(2);

    expect(
      refreshedBody.data.turns
        .filter((turn) => turn.memberId === association.memberId)
        .map((turn) => turn.turnNumber),
    ).toEqual([2, 3]);
  });

  it('rejects an incomplete whole-schedule request structure', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const response = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: [
          {
            turnNumber: 1,
            memberId: association.ownerMemberId,
          },
          {
            turnNumber: 2,
            memberId: association.memberId,
          },
        ],
      });

    expectError(response, 400, 'INVALID_ASSOCIATION_SCHEDULE');

    const persisted = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        scheduleVersion: true,
      },
    });

    expect(persisted.scheduleVersion).toBe(1);
  });

  it('protects the owner reserved receiving turn', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const schedule = assignments(association, 4, [2]);

    schedule[0] = {
      turnNumber: 1,
      memberId: association.memberId,
    };

    const response = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: schedule,
      });

    expectError(response, 422, 'OWNER_RESERVED_TURN_REQUIRED');

    const reservedTurn = await prisma.associationReceivingTurn.findFirstOrThrow(
      {
        where: {
          associationId: association.associationId,
          ownerReserved: true,
        },
        include: {
          share: true,
        },
      },
    );

    expect(reservedTurn.turnNumber).toBe(1);

    expect(reservedTurn.share?.memberId).toBe(association.ownerMemberId);
  });

  it('rejects assigning more receiving turns than the member owns', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const response = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [2, 3]),
      });

    expectError(response, 422, 'MEMBER_TURN_CAPACITY_EXCEEDED');

    expect(
      await prisma.associationReceivingTurn.count({
        where: {
          associationId: association.associationId,
          shareId: {
            not: null,
          },
        },
      }),
    ).toBe(1);
  });

  it('rejects a stale version without overwriting the newer schedule', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const first = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [2]),
      })
      .expect(200);

    const firstBody = first.body as SuccessEnvelope<UpdatedScheduleData>;

    expect(firstBody.data.version).toBe(2);

    const stale = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [3]),
      });

    expectError(stale, 409, 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT');

    const storedAssociation = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        scheduleVersion: true,
      },
    });

    expect(storedAssociation.scheduleVersion).toBe(2);

    const turnTwo = await prisma.associationReceivingTurn.findFirstOrThrow({
      where: {
        associationId: association.associationId,
        turnNumber: 2,
      },
      include: {
        share: true,
      },
    });

    const turnThree = await prisma.associationReceivingTurn.findFirstOrThrow({
      where: {
        associationId: association.associationId,
        turnNumber: 3,
      },
      include: {
        share: true,
      },
    });

    expect(turnTwo.share?.memberId).toBe(association.memberId);
    expect(turnThree.share).toBeNull();
  });

  it('keeps schedule reads available but blocks schedule mutation after lifecycle start', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
      status: 'ACTIVE',
    });

    const read = await request(httpServer)
      .get(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .expect(200);

    const readBody = read.body as SuccessEnvelope<ManagementScheduleData>;

    expect(readBody.data.status).toBe('ACTIVE');

    const mutation = await request(httpServer)
      .put(`/api/associations/${association.associationId}/management/schedule`)
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .send({
        version: 1,
        assignments: assignments(association, 4, [2]),
      });

    expectError(mutation, 422, 'ASSOCIATION_LIFECYCLE_READ_ONLY');

    const storedAssociation = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        scheduleVersion: true,
      },
    });

    expect(storedAssociation.scheduleVersion).toBe(1);
  });

  it('serializes concurrent schedule saves so only one request can consume the same version', async () => {
    const association = await seedAssociation({
      totalShares: 4,
      memberShares: 1,
    });

    const [responseA, responseB] = await Promise.all([
      request(httpServer)
        .put(
          `/api/associations/${association.associationId}/management/schedule`,
        )
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({
          version: 1,
          assignments: assignments(association, 4, [2]),
        }),

      request(httpServer)
        .put(
          `/api/associations/${association.associationId}/management/schedule`,
        )
        .set('Authorization', `Bearer ${owner.accessToken}`)
        .send({
          version: 1,
          assignments: assignments(association, 4, [3]),
        }),
    ]);

    expect(
      [responseA.status, responseB.status].sort((left, right) => left - right),
    ).toEqual([200, 409]);

    const rejected = responseA.status === 409 ? responseA : responseB;

    expectError(rejected, 409, 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT');

    const storedAssociation = await prisma.association.findUniqueOrThrow({
      where: {
        id: association.associationId,
      },
      select: {
        scheduleVersion: true,
      },
    });

    expect(storedAssociation.scheduleVersion).toBe(2);

    const assignedMemberTurns = await prisma.associationReceivingTurn.findMany({
      where: {
        associationId: association.associationId,
        share: {
          memberId: association.memberId,
        },
      },
      orderBy: {
        turnNumber: 'asc',
      },
      select: {
        turnNumber: true,
      },
    });

    expect(assignedMemberTurns).toHaveLength(1);

    expect([2, 3]).toContain(assignedMemberTurns[0].turnNumber);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_SCHEDULE_UPDATED',
          entityId: association.associationId,
        },
      }),
    ).toBe(1);
  });
});
