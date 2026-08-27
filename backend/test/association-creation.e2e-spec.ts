import { createHash, randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import {
  AssociationCreationRepository,
  CreateAssociationTransactionInput,
} from '../src/associations/association-creation.repository';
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

interface CreateAssociationResponseData {
  associationId: string;
  displayId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: 'OPEN_FOR_JOINING';
  monthlyReceivingAmount: number;
  monthlyContributionPerShare: number;
  totalShares: number;
  monthlyCycles: number;
  filledShares: number;
  availableShares: number;
  ownerReceivingTurn: number;
  startDate: string;
  createdAt: string;
  privateAccess: {
    joinCode: string;
    joinCodeAvailable: true;
    invitationsAvailable: true;
  } | null;
}

interface CreateAssociationPayload {
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  monthlyReceivingAmount: number;
  totalShares: number;
  startDate: string;
  ownerReceivingTurn: number;
  description: string;
  conditions: string;
}

describe('DARRA Jam3ete creation batch 6B (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let creationRepository: AssociationCreationRepository;
  let termsVersion: string;

  const password = 'BatchSixB123';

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

    termsVersion = `batch6b-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);

    configureApplication(app, config);

    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    creationRepository = app.get(AssociationCreationRepository);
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

  function hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  function bearer(account: TestAccount): string {
    return `Bearer ${account.accessToken}`;
  }

  function futureDateString(days = 90): string {
    const date = new Date();

    date.setUTCHours(0, 0, 0, 0);
    date.setUTCDate(date.getUTCDate() + days);

    return date.toISOString().slice(0, 10);
  }

  function addCalendarMonths(startDate: Date, monthsToAdd: number): Date {
    const targetMonthStart = new Date(
      Date.UTC(
        startDate.getUTCFullYear(),
        startDate.getUTCMonth() + monthsToAdd,
        1,
      ),
    );

    const lastDayOfTargetMonth = new Date(
      Date.UTC(
        targetMonthStart.getUTCFullYear(),
        targetMonthStart.getUTCMonth() + 1,
        0,
      ),
    ).getUTCDate();

    const day = Math.min(startDate.getUTCDate(), lastDayOfTargetMonth);

    return new Date(
      Date.UTC(
        targetMonthStart.getUTCFullYear(),
        targetMonthStart.getUTCMonth(),
        day,
      ),
    );
  }

  function createPayload(
    overrides: Partial<CreateAssociationPayload> = {},
  ): CreateAssociationPayload {
    return {
      name: `Batch 6B Jam3ete ${randomUUID().slice(0, 8)}`,
      visibility: 'PUBLIC',
      monthlyReceivingAmount: 1000,
      totalShares: 4,
      startDate: futureDateString(),
      ownerReceivingTurn: 3,
      description: 'Synthetic Jam3ete created by Batch 6B E2E tests.',
      conditions: 'Synthetic training conditions for Batch 6B.',
      ...overrides,
    };
  }

  async function createAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');

    const email = `batch6b-${suffix}@example.test`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const mobileNumber = `+999${mobileDigits}`;

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Batch Six B Synthetic User',
        username: `batch6b_${suffix.slice(0, 18)}`,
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

  function rememberAssociation(associationId: string): void {
    createdAssociationIds.add(associationId);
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

  function createRepositoryInput(
    userId: string,
    options: {
      privateJoinCode?: string | null;
      totalShares?: number;
    } = {},
  ): CreateAssociationTransactionInput {
    const totalShares = options.totalShares ?? 3;

    const startDateResponse = futureDateString(150);

    const startDate = new Date(`${startDateResponse}T00:00:00.000Z`);

    const associationId = randomUUID();

    return {
      userId,

      idempotencyScope: 'ASSOCIATIONS_CREATE',

      idempotencyKeyHash: hash(`repository-key-${randomUUID()}`),

      requestHash: hash(`repository-request-${randomUUID()}`),

      idempotencyExpiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000),

      associationId,

      displayId: `DR-${randomBytes(4).toString('hex').toUpperCase()}`,

      ownerMemberId: randomUUID(),
      ownerShareId: randomUUID(),

      name: `Repository Jam3ete ${randomUUID().slice(0, 8)}`,

      visibility:
        options.privateJoinCode === undefined ||
        options.privateJoinCode === null
          ? 'PUBLIC'
          : 'PRIVATE',

      monthlyReceivingAmountDb: '600.00',
      monthlyReceivingAmountResponse: 600,

      monthlyContributionDb: (600 / totalShares).toFixed(2),

      monthlyContributionResponse: Number((600 / totalShares).toFixed(2)),

      totalShares,

      startDate,
      startDateResponse,

      ownerReceivingTurn: 2,

      description: 'Repository integration test description.',

      conditions: 'Repository integration test conditions.',

      privateJoinCode: options.privateJoinCode ?? null,

      schedule: Array.from(
        {
          length: totalShares,
        },
        (_, index) => ({
          turnNumber: index + 1,
          scheduledDate: addCalendarMonths(startDate, index),
        }),
      ),
    };
  }

  it('protects Jam3ete creation with authentication', async () => {
    await request(httpServer)
      .post('/api/associations')
      .set('Idempotency-Key', `unauthenticated-${randomUUID()}`)
      .send(createPayload())
      .expect(401);
  });

  it('requires an Idempotency-Key for creation', async () => {
    const owner = await createAccount();

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .send(createPayload());

    expectError(response, 400, 'IDEMPOTENCY_KEY_REQUIRED');
  });

  it('rejects client-supplied backend-controlled creation fields', async () => {
    const owner = await createAccount();

    const payload = createPayload();

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `backend-fields-${randomUUID()}`)
      .send({
        ...payload,
        ownerId: owner.id,
        status: 'ACTIVE',
        monthlyCycles: payload.totalShares,
        monthlyContributionPerShare: 250,
        filledShares: 1,
        availableShares: 3,
      });

    expect(response.status).toBe(400);

    expect(
      await prisma.association.count({
        where: {
          ownerId: owner.id,
          name: payload.name,
        },
      }),
    ).toBe(0);
  });

  it('creates a complete public Jam3ete transactionally', async () => {
    const owner = await createAccount();

    const payload = createPayload({
      visibility: 'PUBLIC',
      monthlyReceivingAmount: 1000,
      totalShares: 4,
      ownerReceivingTurn: 3,
    });

    const idempotencyKey = `public-create-${randomUUID()}`;

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', idempotencyKey)
      .send(payload)
      .expect(201);

    const body =
      response.body as SuccessEnvelope<CreateAssociationResponseData>;

    expect(body).toMatchObject({
      success: true,
      code: 'ASSOCIATION_CREATED',
      data: {
        name: payload.name,
        visibility: 'PUBLIC',
        status: 'OPEN_FOR_JOINING',
        monthlyReceivingAmount: 1000,
        monthlyContributionPerShare: 250,
        totalShares: 4,
        monthlyCycles: 4,
        filledShares: 1,
        availableShares: 3,
        ownerReceivingTurn: 3,
        startDate: payload.startDate,
        privateAccess: null,
      },
    });

    expect(body.data.displayId).toMatch(/^DR-\d{4}$/);

    expect(body.data.createdAt).toEqual(expect.any(String));

    rememberAssociation(body.data.associationId);

    const association = await prisma.association.findUniqueOrThrow({
      where: {
        id: body.data.associationId,
      },
    });

    expect(association.ownerId).toBe(owner.id);
    expect(association.visibility).toBe('PUBLIC');
    expect(association.status).toBe('OPEN_FOR_JOINING');

    expect(Number(association.monthlyReceivingAmount.toString())).toBe(1000);

    expect(Number(association.monthlyContributionPerShare.toString())).toBe(
      250,
    );

    expect(association.totalShares).toBe(4);
    expect(association.ownerReceivingTurn).toBe(3);

    expect(association.startDate.toISOString().slice(0, 10)).toBe(
      payload.startDate,
    );

    const members = await prisma.associationMember.findMany({
      where: {
        associationId: body.data.associationId,
      },
    });

    expect(members).toHaveLength(1);

    const ownerMember = members[0];

    expect(ownerMember).toMatchObject({
      userId: owner.id,
      role: 'OWNER',
      status: 'ACTIVE',
    });

    const shares = await prisma.associationShare.findMany({
      where: {
        associationId: body.data.associationId,
      },
      orderBy: {
        shareNumber: 'asc',
      },
    });

    expect(shares).toHaveLength(4);

    expect(shares[0]).toMatchObject({
      shareNumber: 1,
      memberId: ownerMember.id,
      status: 'APPROVED',
    });

    expect(
      shares
        .slice(1)
        .every(
          (share) => share.memberId === null && share.status === 'AVAILABLE',
        ),
    ).toBe(true);

    const turns = await prisma.associationReceivingTurn.findMany({
      where: {
        associationId: body.data.associationId,
      },
      orderBy: {
        turnNumber: 'asc',
      },
    });

    expect(turns).toHaveLength(4);

    expect(turns[0].scheduledDate.toISOString().slice(0, 10)).toBe(
      payload.startDate,
    );

    const ownerTurn = turns.find(
      (turn) => turn.turnNumber === payload.ownerReceivingTurn,
    );

    expect(ownerTurn).toMatchObject({
      turnNumber: 3,
      shareId: shares[0].id,
      ownerReserved: true,
    });

    expect(
      turns
        .filter((turn) => turn.turnNumber !== payload.ownerReceivingTurn)
        .every((turn) => turn.ownerReserved === false && turn.shareId === null),
    ).toBe(true);

    expect(
      await prisma.associationJoinCode.count({
        where: {
          associationId: body.data.associationId,
        },
      }),
    ).toBe(0);

    const audit = await prisma.auditEvent.findFirst({
      where: {
        actorUserId: owner.id,
        action: 'ASSOCIATION_CREATED',
        entityType: 'Association',
        entityId: body.data.associationId,
      },
    });

    expect(audit).not.toBeNull();

    const idempotency = await prisma.idempotencyRecord.findUnique({
      where: {
        userId_scope_keyHash: {
          userId: owner.id,
          scope: 'ASSOCIATIONS_CREATE',
          keyHash: hash(idempotencyKey),
        },
      },
    });

    expect(idempotency).toMatchObject({
      status: 'COMPLETED',
      responseStatusCode: 201,
      responseCode: 'ASSOCIATION_CREATED',
      resourceId: body.data.associationId,
    });

    expect(idempotency?.completedAt).not.toBeNull();
  });

  it('creates private access only for a private Jam3ete', async () => {
    const owner = await createAccount();

    const payload = createPayload({
      visibility: 'PRIVATE',
      monthlyReceivingAmount: 500,
      totalShares: 10,
      ownerReceivingTurn: 3,
    });

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `private-create-${randomUUID()}`)
      .send(payload)
      .expect(201);

    const body =
      response.body as SuccessEnvelope<CreateAssociationResponseData>;

    rememberAssociation(body.data.associationId);

    expect(body.data).toMatchObject({
      visibility: 'PRIVATE',
      monthlyReceivingAmount: 500,
      monthlyContributionPerShare: 50,
      totalShares: 10,
      monthlyCycles: 10,
      filledShares: 1,
      availableShares: 9,
    });

    expect(body.data.privateAccess).not.toBeNull();

    expect(body.data.privateAccess?.joinCode).toMatch(/^[A-Z0-9]{6}$/);

    expect(body.data.privateAccess).toMatchObject({
      joinCodeAvailable: true,
      invitationsAvailable: true,
    });

    const storedCode = await prisma.associationJoinCode.findFirstOrThrow({
      where: {
        associationId: body.data.associationId,
      },
    });

    expect(storedCode.code).toBe(body.data.privateAccess?.joinCode);

    expect(storedCode.usedAt).toBeNull();
  });

  it('applies backend monetary rounding', async () => {
    const owner = await createAccount();

    const payload = createPayload({
      monthlyReceivingAmount: 100,
      totalShares: 3,
      ownerReceivingTurn: 1,
    });

    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `rounding-${randomUUID()}`)
      .send(payload)
      .expect(201);

    const body =
      response.body as SuccessEnvelope<CreateAssociationResponseData>;

    rememberAssociation(body.data.associationId);

    expect(body.data.monthlyContributionPerShare).toBe(33.33);

    const association = await prisma.association.findUniqueOrThrow({
      where: {
        id: body.data.associationId,
      },
    });

    expect(Number(association.monthlyContributionPerShare.toString())).toBe(
      33.33,
    );
  });

  it('replays the original completed result for the same key and same request', async () => {
    const owner = await createAccount();

    const payload = createPayload();

    const idempotencyKey = `replay-${randomUUID()}`;

    const first = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', idempotencyKey)
      .send(payload)
      .expect(201);

    const firstBody =
      first.body as SuccessEnvelope<CreateAssociationResponseData>;

    rememberAssociation(firstBody.data.associationId);

    const second = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', idempotencyKey)
      .send(payload)
      .expect(201);

    const secondBody =
      second.body as SuccessEnvelope<CreateAssociationResponseData>;

    expect(secondBody.data).toEqual(firstBody.data);

    expect(
      await prisma.association.count({
        where: {
          ownerId: owner.id,
          name: payload.name,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.idempotencyRecord.count({
        where: {
          userId: owner.id,
          scope: 'ASSOCIATIONS_CREATE',
          keyHash: hash(idempotencyKey),
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_CREATED',
          entityId: firstBody.data.associationId,
        },
      }),
    ).toBe(1);
  });

  it('rejects reuse of the same idempotency key for a different request', async () => {
    const owner = await createAccount();

    const payload = createPayload();

    const idempotencyKey = `conflict-${randomUUID()}`;

    const first = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', idempotencyKey)
      .send(payload)
      .expect(201);

    const firstBody =
      first.body as SuccessEnvelope<CreateAssociationResponseData>;

    rememberAssociation(firstBody.data.associationId);

    const conflictingResponse = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', idempotencyKey)
      .send({
        ...payload,
        description: 'This payload is intentionally different.',
      });

    expectError(conflictingResponse, 409, 'IDEMPOTENCY_KEY_CONFLICT');

    expect(
      await prisma.association.count({
        where: {
          ownerId: owner.id,
          name: payload.name,
        },
      }),
    ).toBe(1);
  });

  it('prevents duplicate Jam3ete creation under concurrent same-key requests', async () => {
    const owner = await createAccount();

    const payload = createPayload({
      visibility: 'PRIVATE',
    });

    const idempotencyKey = `concurrent-${randomUUID()}`;

    const buildRequest = () =>
      request(httpServer)
        .post('/api/associations')
        .set('Authorization', bearer(owner))
        .set('Idempotency-Key', idempotencyKey)
        .send(payload);

    const responses = await Promise.all([buildRequest(), buildRequest()]);

    const successfulResponses = responses.filter(
      (response) => response.status === 201,
    );

    expect(successfulResponses.length).toBeGreaterThanOrEqual(1);

    const successfulBodies = successfulResponses.map(
      (response) =>
        response.body as SuccessEnvelope<CreateAssociationResponseData>,
    );

    const successfulAssociationIds = new Set(
      successfulBodies.map((body) => body.data.associationId),
    );

    expect(successfulAssociationIds.size).toBe(1);

    const associationId = Array.from(successfulAssociationIds)[0];

    rememberAssociation(associationId);

    for (const response of responses) {
      if (response.status === 201) {
        const body =
          response.body as SuccessEnvelope<CreateAssociationResponseData>;

        expect(body.data.associationId).toBe(associationId);

        continue;
      }

      expectError(response, 409, 'IDEMPOTENCY_REQUEST_IN_PROGRESS');
    }

    expect(
      await prisma.association.count({
        where: {
          ownerId: owner.id,
          name: payload.name,
        },
      }),
    ).toBe(1);

    expect(
      await prisma.idempotencyRecord.count({
        where: {
          userId: owner.id,
          scope: 'ASSOCIATIONS_CREATE',
          keyHash: hash(idempotencyKey),
        },
      }),
    ).toBe(1);

    expect(
      await prisma.auditEvent.count({
        where: {
          actorUserId: owner.id,
          action: 'ASSOCIATION_CREATED',
          entityId: associationId,
        },
      }),
    ).toBe(1);
  });

  it('does not leave a PROCESSING idempotency record for an inactive user', async () => {
    const owner = await createAccount();

    await prisma.user.update({
      where: {
        id: owner.id,
      },
      data: {
        status: 'INACTIVE',
      },
    });

    const input = createRepositoryInput(owner.id);

    const result = await creationRepository.createIdempotently(input);

    expect(result).toEqual({
      kind: 'FORBIDDEN',
    });

    expect(
      await prisma.association.findUnique({
        where: {
          id: input.associationId,
        },
      }),
    ).toBeNull();

    expect(
      await prisma.idempotencyRecord.findUnique({
        where: {
          userId_scope_keyHash: {
            userId: owner.id,
            scope: input.idempotencyScope,
            keyHash: input.idempotencyKeyHash,
          },
        },
      }),
    ).toBeNull();
  });

  it('rolls back every creation write when a late transaction step fails', async () => {
    const owner = await createAccount();

    const fixturePayload = createPayload({
      visibility: 'PRIVATE',
    });

    const fixtureResponse = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `rollback-fixture-${randomUUID()}`)
      .send(fixturePayload)
      .expect(201);

    const fixtureBody =
      fixtureResponse.body as SuccessEnvelope<CreateAssociationResponseData>;

    rememberAssociation(fixtureBody.data.associationId);

    const duplicateJoinCode = fixtureBody.data.privateAccess?.joinCode;

    if (!duplicateJoinCode) {
      throw new Error('Private creation did not return a join code.');
    }

    const failingInput = createRepositoryInput(owner.id, {
      privateJoinCode: duplicateJoinCode,
      totalShares: 3,
    });

    await expect(
      creationRepository.createIdempotently(failingInput),
    ).rejects.toBeDefined();

    expect(
      await prisma.association.findUnique({
        where: {
          id: failingInput.associationId,
        },
      }),
    ).toBeNull();

    expect(
      await prisma.associationMember.count({
        where: {
          associationId: failingInput.associationId,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.associationShare.count({
        where: {
          associationId: failingInput.associationId,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.associationReceivingTurn.count({
        where: {
          associationId: failingInput.associationId,
        },
      }),
    ).toBe(0);

    expect(
      await prisma.auditEvent.count({
        where: {
          entityId: failingInput.associationId,
          action: 'ASSOCIATION_CREATED',
        },
      }),
    ).toBe(0);

    expect(
      await prisma.idempotencyRecord.findUnique({
        where: {
          userId_scope_keyHash: {
            userId: owner.id,
            scope: failingInput.idempotencyScope,
            keyHash: failingInput.idempotencyKeyHash,
          },
        },
      }),
    ).toBeNull();
  });

  it('enforces the approved total-share boundaries through HTTP validation', async () => {
    const owner = await createAccount();

    await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `shares-low-${randomUUID()}`)
      .send(
        createPayload({
          totalShares: 1,
          ownerReceivingTurn: 1,
        }),
      )
      .expect(400);

    await request(httpServer)
      .post('/api/associations')
      .set('Authorization', bearer(owner))
      .set('Idempotency-Key', `shares-high-${randomUUID()}`)
      .send(
        createPayload({
          totalShares: 51,
          ownerReceivingTurn: 1,
        }),
      )
      .expect(400);
  });
});
