import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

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

interface AssociationSummary {
  id: string;
  name: string;
  ownerName: string;
  visibility: string;
  status: string;
  monthlyContribution: number;
  startDate: string;
  totalShares: number;
  filledShares: number;
  availableShares: number;
}

interface AssociationDetailsData {
  id: string;
  relationship: string;
  filledShares: number;
  availableShares: number;
  membership: {
    memberId: string;
    ownedShares: Array<{
      shareId: string;
      shareNumber: number;
      status: string;
    }>;
  } | null;
  pendingJoinRequest: {
    requestId: string;
  } | null;
  invitation: {
    invitationId: string;
  } | null;
  permissions: {
    canRequestToJoin: boolean;
    canCancelJoinRequest: boolean;
    canOpenManagement: boolean;
    canAcceptInvitation: boolean;
    canRejectInvitation: boolean;
  };
}

interface JoinCodeData {
  codeStatus: string;
  associationId: string;
  name: string;
  ownerName: string;
  monthlyContribution: number;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  startDate: string;
}

type AssociationStatus =
  'OPEN_FOR_JOINING' | 'FULL' | 'READY_TO_START' | 'ACTIVE';

type AssociationVisibility = 'PUBLIC' | 'PRIVATE';

type ShareStatus =
  'AVAILABLE' | 'RESERVED' | 'APPROVED' | 'ACTIVE' | 'WITHDRAWN' | 'COMPLETED';

describe('DARRA associations batch 6A (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  const password = 'BatchSix123';

  const createdEmails: string[] = [];
  const createdAssociationIds: string[] = [];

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

    termsVersion = `batch6-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        await prisma.$transaction(async (transaction) => {
          const users = await transaction.user.findMany({
            where: {
              email: {
                in: createdEmails,
              },
            },
            select: {
              id: true,
            },
          });

          const userIds = users.map((user) => user.id);

          await transaction.associationInvitation.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.associationJoinRequest.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.associationJoinCode.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.associationReceivingTurn.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.associationShare.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.associationMember.deleteMany({
            where: {
              associationId: {
                in: createdAssociationIds,
              },
            },
          });

          await transaction.association.deleteMany({
            where: {
              id: {
                in: createdAssociationIds,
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
                in: createdAssociationIds,
              },
            },
          }),
        ).toBe(0);

        expect(
          await prisma.user.count({
            where: {
              email: {
                in: createdEmails,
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

  async function createAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `batch6-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    createdEmails.push(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Batch Six Synthetic User',
        username: `batch6_${suffix.slice(0, 20)}`,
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
    ownerId: string,
    visibility: AssociationVisibility,
    options: {
      totalShares?: number;
      status?: AssociationStatus;
      name?: string;
    } = {},
  ) {
    const totalShares = options.totalShares ?? 4;
    const monthlyReceivingAmount = totalShares * 100;

    const association = await prisma.association.create({
      data: {
        displayId: `DR-${randomUUID().slice(0, 8)}`,
        ownerId,
        name:
          options.name ?? `Batch Six ${visibility} ${randomUUID().slice(0, 6)}`,
        visibility,
        status: options.status ?? 'OPEN_FOR_JOINING',
        monthlyReceivingAmount,
        monthlyContributionPerShare: monthlyReceivingAmount / totalShares,
        totalShares,
        startDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
        ownerReceivingTurn: 1,
        description: 'Synthetic Jam3ete test description.',
        conditions: 'Synthetic Jam3ete test conditions.',
      },
    });

    createdAssociationIds.push(association.id);

    return association;
  }

  function bearer(account: TestAccount): string {
    return `Bearer ${account.accessToken}`;
  }

  async function createMember(
    associationId: string,
    userId: string,
    role: 'OWNER' | 'MEMBER' = 'MEMBER',
  ) {
    return prisma.associationMember.create({
      data: {
        associationId,
        userId,
        role,
        status: 'ACTIVE',
      },
    });
  }

  async function createShare(
    associationId: string,
    shareNumber: number,
    status: ShareStatus,
    memberId: string | null,
  ) {
    return prisma.associationShare.create({
      data: {
        associationId,
        shareNumber,
        status,
        memberId,
        assignedAt: memberId ? new Date() : null,
      },
    });
  }

  function nextJoinCode(): string {
    return randomBytes(3).toString('hex').toUpperCase();
  }

  async function createJoinCode(
    associationId: string,
    options: {
      code?: string;
      expiresAt?: Date | null;
      usedAt?: Date | null;
      createdAt?: Date;
    } = {},
  ) {
    return prisma.associationJoinCode.create({
      data: {
        associationId,
        code: options.code ?? nextJoinCode(),
        expiresAt: options.expiresAt ?? null,
        usedAt: options.usedAt ?? null,
        ...(options.createdAt
          ? {
              createdAt: options.createdAt,
            }
          : {}),
      },
    });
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

  it('protects all Batch 6A endpoints with the access guard', async () => {
    const responses = await Promise.all([
      request(httpServer).get('/api/associations?visibility=PUBLIC'),

      request(httpServer).get(`/api/associations/${randomUUID()}`),

      request(httpServer).post('/api/associations/join-codes/validate').send({
        code: 'ABC123',
      }),
    ]);

    for (const response of responses) {
      expectError(response, 401, 'AUTHENTICATION_REQUIRED');
    }
  });

  it('validates the directory query, association UUID and join-code format', async () => {
    const account = await createAccount();

    await request(httpServer)
      .get('/api/associations')
      .set('Authorization', bearer(account))
      .expect(400);

    await request(httpServer)
      .get('/api/associations?visibility=PRIVATE')
      .set('Authorization', bearer(account))
      .expect(400);

    await request(httpServer)
      .get('/api/associations/not-a-uuid')
      .set('Authorization', bearer(account))
      .expect(400);

    await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(account))
      .send({
        code: 'abc',
      })
      .expect(400);
  });

  it('returns public Jam3ete only and calculates capacity without withdrawn shares', async () => {
    const owner = await createAccount();
    const viewer = await createAccount();

    const publicAssociation = await createAssociation(owner.id, 'PUBLIC', {
      totalShares: 4,
      name: 'Visible Batch Six Circle',
    });

    const privateAssociation = await createAssociation(owner.id, 'PRIVATE', {
      totalShares: 4,
      name: 'Hidden Batch Six Circle',
    });

    const ownerMember = await createMember(
      publicAssociation.id,
      owner.id,
      'OWNER',
    );

    await createShare(publicAssociation.id, 1, 'ACTIVE', ownerMember.id);

    await createShare(publicAssociation.id, 2, 'WITHDRAWN', ownerMember.id);

    await createShare(publicAssociation.id, 3, 'AVAILABLE', null);

    await createShare(publicAssociation.id, 4, 'AVAILABLE', null);

    const response = await request(httpServer)
      .get('/api/associations?visibility=PUBLIC')
      .set('Authorization', bearer(viewer))
      .expect(200);

    const body = response.body as SuccessEnvelope<{
      associations: AssociationSummary[];
    }>;

    expect(body.code).toBe('PUBLIC_ASSOCIATIONS_RETRIEVED');

    const publicResult = body.data.associations.find(
      (association) => association.id === publicAssociation.id,
    );

    expect(publicResult).toMatchObject({
      id: publicAssociation.id,
      visibility: 'PUBLIC',
      totalShares: 4,
      filledShares: 1,
      availableShares: 3,
    });

    expect(
      body.data.associations.some(
        (association) => association.id === privateAssociation.id,
      ),
    ).toBe(false);
  });

  it('allows a guest to read public details with backend-calculated permissions', async () => {
    const owner = await createAccount();
    const guest = await createAccount();

    const association = await createAssociation(owner.id, 'PUBLIC');

    const response = await request(httpServer)
      .get(`/api/associations/${association.id}`)
      .set('Authorization', bearer(guest))
      .expect(200);

    const body = response.body as SuccessEnvelope<AssociationDetailsData>;

    expect(body.code).toBe('ASSOCIATION_RETRIEVED');
    expect(body.data.relationship).toBe('GUEST');

    expect(body.data.permissions).toEqual({
      canRequestToJoin: true,
      canCancelJoinRequest: false,
      canOpenManagement: false,
      canAcceptInvitation: false,
      canRejectInvitation: false,
    });
  });

  it('blocks unrelated private access while allowing owner and active member access', async () => {
    const owner = await createAccount();
    const memberUser = await createAccount();
    const stranger = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE', {
      totalShares: 4,
    });

    const forbidden = await request(httpServer)
      .get(`/api/associations/${association.id}`)
      .set('Authorization', bearer(stranger));

    expectError(forbidden, 403, 'ASSOCIATION_DETAILS_FORBIDDEN');

    const ownerResponse = await request(httpServer)
      .get(`/api/associations/${association.id}`)
      .set('Authorization', bearer(owner))
      .expect(200);

    const ownerBody =
      ownerResponse.body as SuccessEnvelope<AssociationDetailsData>;

    expect(ownerBody.data.relationship).toBe('OWNER');
    expect(ownerBody.data.permissions.canOpenManagement).toBe(true);

    const member = await createMember(association.id, memberUser.id);

    await createShare(association.id, 1, 'APPROVED', member.id);

    await createShare(association.id, 2, 'WITHDRAWN', member.id);

    const memberResponse = await request(httpServer)
      .get(`/api/associations/${association.id}`)
      .set('Authorization', bearer(memberUser))
      .expect(200);

    const memberBody =
      memberResponse.body as SuccessEnvelope<AssociationDetailsData>;

    expect(memberBody.data.relationship).toBe('MEMBER');
    expect(memberBody.data.filledShares).toBe(1);
    expect(memberBody.data.membership?.ownedShares).toHaveLength(1);
    expect(memberBody.data.permissions.canOpenManagement).toBe(false);
  });

  it('allows private details for a pending requester', async () => {
    const owner = await createAccount();
    const applicant = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE');

    const code = await createJoinCode(association.id);

    const joinRequest = await prisma.associationJoinRequest.create({
      data: {
        associationId: association.id,
        applicantId: applicant.id,
        joinCodeId: code.id,
        source: 'PRIVATE_CODE',
        requestedShares: 1,
        status: 'PENDING',
      },
    });

    const response = await request(httpServer)
      .get(`/api/associations/${association.id}`)
      .set('Authorization', bearer(applicant))
      .expect(200);

    const body = response.body as SuccessEnvelope<AssociationDetailsData>;

    expect(body.data.relationship).toBe('PENDING_REQUESTER');
    expect(body.data.pendingJoinRequest?.requestId).toBe(joinRequest.id);
    expect(body.data.permissions.canCancelJoinRequest).toBe(true);
  });

  it('allows a valid invitee to read private details but an expired invitation grants no access', async () => {
    const owner = await createAccount();
    const validInvitee = await createAccount();
    const expiredInvitee = await createAccount();

    const validAssociation = await createAssociation(owner.id, 'PRIVATE');

    const expiredAssociation = await createAssociation(owner.id, 'PRIVATE');

    await prisma.associationInvitation.create({
      data: {
        associationId: validAssociation.id,
        invitedUserId: validInvitee.id,
        invitedById: owner.id,
        requestedShares: 1,
        status: 'PENDING',
        expiresAt: new Date(Date.now() + 60_000),
      },
    });

    const sentAt = new Date(Date.now() - 30 * 60_000);

    await prisma.associationInvitation.create({
      data: {
        associationId: expiredAssociation.id,
        invitedUserId: expiredInvitee.id,
        invitedById: owner.id,
        requestedShares: 1,
        status: 'PENDING',
        sentAt,
        expiresAt: new Date(Date.now() - 15 * 60_000),
      },
    });

    const validResponse = await request(httpServer)
      .get(`/api/associations/${validAssociation.id}`)
      .set('Authorization', bearer(validInvitee))
      .expect(200);

    const validBody =
      validResponse.body as SuccessEnvelope<AssociationDetailsData>;

    expect(validBody.data.relationship).toBe('INVITED');
    expect(validBody.data.permissions.canAcceptInvitation).toBe(true);
    expect(validBody.data.permissions.canRejectInvitation).toBe(true);

    const expiredResponse = await request(httpServer)
      .get(`/api/associations/${expiredAssociation.id}`)
      .set('Authorization', bearer(expiredInvitee));

    expectError(expiredResponse, 403, 'ASSOCIATION_DETAILS_FORBIDDEN');
  });

  it('normalizes a valid private join code and performs validation without mutation', async () => {
    const owner = await createAccount();
    const viewer = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE', {
      totalShares: 4,
    });

    const ownerMember = await createMember(association.id, owner.id, 'OWNER');

    await createShare(association.id, 1, 'ACTIVE', ownerMember.id);

    const joinCode = await createJoinCode(association.id, {
      expiresAt: new Date(Date.now() + 60_000),
    });

    const membersBefore = await prisma.associationMember.count({
      where: {
        associationId: association.id,
      },
    });

    const requestsBefore = await prisma.associationJoinRequest.count({
      where: {
        associationId: association.id,
      },
    });

    const response = await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(viewer))
      .send({
        code: joinCode.code.toLowerCase(),
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<JoinCodeData>;

    expect(body).toMatchObject({
      success: true,
      code: 'JOIN_CODE_VALID',
      data: {
        codeStatus: 'VALID',
        associationId: association.id,
        totalShares: 4,
        filledShares: 1,
        availableShares: 3,
      },
    });

    const storedCode = await prisma.associationJoinCode.findUniqueOrThrow({
      where: {
        id: joinCode.id,
      },
    });

    expect(storedCode.usedAt).toBeNull();

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: association.id,
        },
      }),
    ).toBe(membersBefore);

    expect(
      await prisma.associationJoinRequest.count({
        where: {
          associationId: association.id,
        },
      }),
    ).toBe(requestsBefore);
  });

  it('rejects an expired join code', async () => {
    const owner = await createAccount();
    const viewer = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE');

    const createdAt = new Date(Date.now() - 30 * 60_000);

    const joinCode = await createJoinCode(association.id, {
      createdAt,
      expiresAt: new Date(Date.now() - 15 * 60_000),
    });

    const response = await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(viewer))
      .send({
        code: joinCode.code,
      });

    expectError(response, 409, 'JOIN_CODE_EXPIRED');
  });

  it('rejects an already-used join code', async () => {
    const owner = await createAccount();
    const viewer = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE');

    const joinCode = await createJoinCode(association.id, {
      usedAt: new Date(),
    });

    const response = await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(viewer))
      .send({
        code: joinCode.code,
      });

    expectError(response, 409, 'JOIN_CODE_ALREADY_USED');
  });

  it('rejects a join code when all shares are occupied', async () => {
    const owner = await createAccount();
    const viewer = await createAccount();

    const association = await createAssociation(owner.id, 'PRIVATE', {
      totalShares: 2,
    });

    const member = await createMember(association.id, owner.id, 'OWNER');

    await createShare(association.id, 1, 'ACTIVE', member.id);

    await createShare(association.id, 2, 'APPROVED', member.id);

    const joinCode = await createJoinCode(association.id);

    const response = await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(viewer))
      .send({
        code: joinCode.code,
      });

    expectError(response, 409, 'JOIN_CODE_UNAVAILABLE');
  });

  it('returns not found for a correctly formatted unknown join code', async () => {
    const viewer = await createAccount();

    let code = nextJoinCode();

    while (
      await prisma.associationJoinCode.findUnique({
        where: {
          code,
        },
      })
    ) {
      code = nextJoinCode();
    }

    const response = await request(httpServer)
      .post('/api/associations/join-codes/validate')
      .set('Authorization', bearer(viewer))
      .send({
        code,
      });

    expectError(response, 404, 'JOIN_CODE_NOT_FOUND');
  });
});
