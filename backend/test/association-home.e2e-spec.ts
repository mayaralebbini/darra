import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

jest.setTimeout(30_000);

interface SuccessEnvelope<T> {
  success: boolean;
  code: string;
  message: string;
  data: T;
}

interface AuthData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
  };
}

interface TestAccount {
  id: string;
  accessToken: string;
}

interface HomeGroup {
  id: string;
  name: string;
  role: 'OWNER' | 'MEMBER' | 'REQUESTER';
  status: string;
  monthlyContribution: number;
  startDate: string;
  filledShares: number;
  totalShares: number;
  pendingRequestId?: string;
  requestedShares?: number;
}

interface PendingAction {
  id: string;
  type: 'INVITATION' | 'JOIN_REQUEST';
  associationId: string;
  title: string;
  description: string;
}

interface AssociationHomeData {
  createdGroups: HomeGroup[];
  joinedGroups: HomeGroup[];
  pendingGroups: HomeGroup[];
  pendingActions: PendingAction[];
}

describe('DARRA association home (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'AssociationHome123';
  const createdUserIds = new Set<string>();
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

    termsVersion = `association-home-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);
    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma && createdUserIds.size > 0) {
        const userIds = [...createdUserIds];
        const associationIds = [...createdAssociationIds];

        await prisma.$transaction(async (transaction) => {
          if (associationIds.length > 0) {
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
          }

          await transaction.notification.deleteMany({
            where: {
              userId: {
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

          await transaction.auditEvent.deleteMany({
            where: {
              actorUserId: {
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

          await transaction.mockPaymentCard.deleteMany({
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
    const email = `association-home-${suffix}@example.test`;
    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
        username: `ah_${suffix.slice(0, 20)}`,
        email,
        mobileNumber: `+999${mobileDigits}`,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<AuthData>;

    createdUserIds.add(body.data.user.id);

    return {
      id: body.data.user.id,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function createAssociation(input: {
    ownerId: string;
    name: string;
    status: 'OPEN_FOR_JOINING' | 'FULL' | 'READY_TO_START' | 'ACTIVE';
    visibility?: 'PUBLIC' | 'PRIVATE';
    totalShares?: number;
    contribution?: number;
  }) {
    const totalShares = input.totalShares ?? 4;
    const contribution = input.contribution ?? 125;

    const association = await prisma.association.create({
      data: {
        displayId: `DR-${randomUUID().slice(0, 8)}`,
        ownerId: input.ownerId,
        name: input.name,
        visibility: input.visibility ?? 'PUBLIC',
        status: input.status,
        monthlyReceivingAmount: contribution * totalShares,
        monthlyContributionPerShare: contribution,
        totalShares,
        startDate: new Date('2030-01-15T00:00:00.000Z'),
        ownerReceivingTurn: 1,
        description: 'Synthetic association home test description.',
        conditions: 'Synthetic association home test conditions.',
      },
    });

    createdAssociationIds.add(association.id);

    const ownerMember = await prisma.associationMember.create({
      data: {
        associationId: association.id,
        userId: input.ownerId,
        role: 'OWNER',
        status: 'ACTIVE',
      },
    });

    await prisma.associationShare.create({
      data: {
        associationId: association.id,
        memberId: ownerMember.id,
        shareNumber: 1,
        status: input.status === 'ACTIVE' ? 'ACTIVE' : 'APPROVED',
        assignedAt: new Date(),
      },
    });

    return association;
  }

  function bearer(account: TestAccount): string {
    return `Bearer ${account.accessToken}`;
  }

  it('requires authentication', async () => {
    await request(httpServer)
      .get('/api/users/me/associations')
      .expect(401)
      .expect((response) => {
        expect(response.body).toMatchObject({
          success: false,
          code: 'AUTHENTICATION_REQUIRED',
        });
      });
  });

  it('returns empty authoritative collections for a user without Jam3ete data', async () => {
    const account = await createAccount('Empty Home User');

    const response = await request(httpServer)
      .get('/api/users/me/associations')
      .set('Authorization', bearer(account))
      .expect(200);

    const body = response.body as SuccessEnvelope<AssociationHomeData>;

    expect(body.code).toBe('USER_ASSOCIATIONS_RETRIEVED');
    expect(body.data).toEqual({
      createdGroups: [],
      joinedGroups: [],
      pendingGroups: [],
      pendingActions: [],
    });
  });

  it('projects created, joined, pending, invitation, and owner-attention data', async () => {
    const currentUser = await createAccount('Current Home User');
    const otherOwner = await createAccount('Other Association Owner');
    const applicant = await createAccount('Pending Applicant');

    const created = await createAssociation({
      ownerId: currentUser.id,
      name: 'Owner Home Circle',
      status: 'OPEN_FOR_JOINING',
      totalShares: 4,
      contribution: 150,
    });

    const joined = await createAssociation({
      ownerId: otherOwner.id,
      name: 'Joined Home Circle',
      status: 'ACTIVE',
      totalShares: 5,
      contribution: 200,
    });

    const joinedMember = await prisma.associationMember.create({
      data: {
        associationId: joined.id,
        userId: currentUser.id,
        role: 'MEMBER',
        status: 'ACTIVE',
      },
    });

    await prisma.associationShare.create({
      data: {
        associationId: joined.id,
        memberId: joinedMember.id,
        shareNumber: 2,
        status: 'ACTIVE',
        assignedAt: new Date(),
      },
    });

    const pending = await createAssociation({
      ownerId: otherOwner.id,
      name: 'Pending Home Circle',
      status: 'OPEN_FOR_JOINING',
      totalShares: 6,
      contribution: 75,
    });

    const pendingRequest = await prisma.associationJoinRequest.create({
      data: {
        associationId: pending.id,
        applicantId: currentUser.id,
        source: 'PUBLIC_LISTING',
        requestedShares: 2,
        status: 'PENDING',
      },
    });

    const invitationAssociation = await createAssociation({
      ownerId: otherOwner.id,
      name: 'Invitation Home Circle',
      status: 'OPEN_FOR_JOINING',
      visibility: 'PRIVATE',
      totalShares: 4,
      contribution: 100,
    });

    const invitation = await prisma.associationInvitation.create({
      data: {
        associationId: invitationAssociation.id,
        invitedUserId: currentUser.id,
        invitedById: otherOwner.id,
        requestedShares: 1,
        status: 'PENDING',
        expiresAt: new Date('2030-01-01T00:00:00.000Z'),
      },
    });

    const ownerPendingRequest = await prisma.associationJoinRequest.create({
      data: {
        associationId: created.id,
        applicantId: applicant.id,
        source: 'PUBLIC_LISTING',
        requestedShares: 1,
        status: 'PENDING',
      },
    });

    const response = await request(httpServer)
      .get('/api/users/me/associations')
      .set('Authorization', bearer(currentUser))
      .expect(200);

    const body = response.body as SuccessEnvelope<AssociationHomeData>;

    expect(body.code).toBe('USER_ASSOCIATIONS_RETRIEVED');

    expect(body.data.createdGroups).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: created.id,
          name: 'Owner Home Circle',
          role: 'OWNER',
          status: 'OPEN_FOR_JOINING',
          monthlyContribution: 150,
          filledShares: 1,
          totalShares: 4,
        }),
      ]),
    );

    expect(body.data.joinedGroups).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: joined.id,
          name: 'Joined Home Circle',
          role: 'MEMBER',
          status: 'ACTIVE',
          monthlyContribution: 200,
          filledShares: 2,
          totalShares: 5,
        }),
      ]),
    );

    expect(body.data.pendingGroups).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: pending.id,
          name: 'Pending Home Circle',
          role: 'REQUESTER',
          status: 'PENDING',
          pendingRequestId: pendingRequest.id,
          requestedShares: 2,
        }),
      ]),
    );

    expect(body.data.pendingActions).toEqual(
      expect.arrayContaining([
        expect.objectContaining({
          id: invitation.id,
          type: 'INVITATION',
          associationId: invitationAssociation.id,
          title: 'Invitation Home Circle',
        }),
        expect.objectContaining({
          id: ownerPendingRequest.id,
          type: 'JOIN_REQUEST',
          associationId: created.id,
          title: 'Owner Home Circle',
        }),
      ]),
    );
  });
});
