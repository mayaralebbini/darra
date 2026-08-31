import { randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';

jest.setTimeout(90_000);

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

interface RegisterData {
  user: {
    id: string;
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
}

interface LoginData {
  user: {
    id: string;
    role: 'USER' | 'ADMIN';
    status: 'ACTIVE' | 'INACTIVE';
  };
  tokens: {
    accessToken: string;
    refreshToken: string;
  };
}

interface TestAccount {
  id: string;
  fullName: string;
  username: string;
  email: string;
  password: string;
  accessToken: string;
}

interface CreatedAssociation {
  associationId: string;
  displayId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: string;
}

interface AdminManagedUser {
  id: string;
  fullName: string;
  username: string;
  email: string;
  mobileNumber: string;
  status: 'ACTIVE' | 'INACTIVE';
  createdAt: string;
}

interface AdminUsersData {
  items: AdminManagedUser[];
  totalRegisteredUsers: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

interface AdminUserSummaryData {
  partial: boolean;
  unavailableSections: string[];
  associations: {
    totalAssociations: number;
    totalShares: number;
    items: Array<{
      id: string;
      displayId: string;
      name: string;
      role: 'OWNER' | 'MEMBER';
      shares: number;
      status: string;
    }>;
  } | null;
  mockCard: {
    last4: string;
    expiryMonth: number;
    expiryYear: number;
    status: 'ACTIVE';
  } | null;
  transactions: {
    total: number;
    completed: number;
    failed: number;
  } | null;
}

interface AdminAssociationsData {
  items: Array<{
    id: string;
    displayId: string;
    name: string;
    owner: {
      id: string;
      fullName: string;
      username: string;
    };
    visibility: 'PUBLIC' | 'PRIVATE';
    status: string;
    startDate: string;
  }>;
  totalAssociations: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

interface AdminAssociationDetailsData {
  id: string;
  displayId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: string;
  owner: {
    id: string;
    fullName: string;
    username: string;
  };
  members: unknown[];
  schedule: unknown[];
  readiness: {
    shareCapacity: {
      complete: boolean;
      assignedShares: number;
      totalShares: number;
    };
    receivingSchedule: {
      complete: boolean;
      preparedTurns: number;
      totalTurns: number;
    };
    readyToStart: boolean;
  };
  transactions: {
    total: number;
    completed: number;
    failed: number;
  };
  actions: {
    canSuspend: boolean;
    canCancel: boolean;
  };
}

interface AdminAssociationStatusData {
  id: string;
  status: string;
  suspendedAt: string | null;
  cancelledAt: string | null;
  actions: {
    canSuspend: boolean;
    canCancel: boolean;
  };
}

interface AdminTransactionsData {
  items: Array<{
    id: string;
    title: string;
    user: {
      id: string;
      fullName: string;
      username: string;
    };
    module: 'JAM3ETE' | 'RENTALS';
    direction: 'CREDIT' | 'DEBIT';
    amount: number;
    currencyCode: 'JOD';
    status: 'COMPLETED' | 'PENDING' | 'FAILED';
    sourceObjectId: string;
    sourceDisplayName: string;
    sourceKind: 'ASSOCIATION' | 'RENTAL';
    occurredAt: string;
  }>;
  totalTransactions: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

describe('DARRA Administration phase 9.9 consolidated regression (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let termsVersion: string;

  let admin: TestAccount;
  let regularUser: TestAccount;

  let suspendAssociation: CreatedAssociation;
  let cancelAssociation: CreatedAssociation;
  let seededTransactionId: string;

  const createdEmails = new Set<string>();
  const createdAssociationIds = new Set<string>();

  beforeAll(async () => {
    const testingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = testingModule.createNestApplication();

    const config = app.get(ConfigService);

    config.set('jwt.accessSecret', randomBytes(32).toString('hex'));
    config.set('jwt.refreshSecret', randomBytes(32).toString('hex'));
    config.set('jwt.accessTtlSeconds', 3600);
    config.set('jwt.refreshTtlSeconds', 3600);
    config.set('jwt.rememberMeRefreshTtlSeconds', 7200);

    termsVersion = `admin-portal-${randomUUID().slice(0, 8)}`;
    config.set('terms.currentVersion', termsVersion);
    config.set('DARRA_TIMEZONE', 'Asia/Amman');

    configureApplication(app, config);
    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);

    admin = await createAccount('Admin Portal Synthetic Administrator');
    regularUser = await createAccount('Admin Portal Synthetic User');

    await prisma.user.update({
      where: {
        id: admin.id,
      },
      data: {
        role: 'ADMIN',
      },
    });

    admin = await loginAsAdmin(admin);

    suspendAssociation = await createAssociation(
      regularUser,
      'Admin Portal Suspend Circle',
      'PUBLIC',
      75,
    );

    cancelAssociation = await createAssociation(
      regularUser,
      'Admin Portal Cancel Circle',
      'PUBLIC',
      90,
    );

    const transaction = await prisma.walletTransaction.create({
      data: {
        userId: regularUser.id,
        paymentId: null,
        type: 'JAM3ETE_CONTRIBUTION',
        status: 'FAILED',
        title: 'Admin portal synthetic contribution',
        sourceObjectId: suspendAssociation.associationId,
        sourceDisplayName: suspendAssociation.name,
        amount: '125.00',
        currencyCode: 'JOD',
        occurredAt: new Date(),
      },
      select: {
        id: true,
      },
    });

    seededTransactionId = transaction.id;
  }, 45_000);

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
          await transaction.notification.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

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
                    in: [...associationIds, ...userIds],
                  },
                },
              ],
            },
          });

          await transaction.idempotencyRecord.deleteMany({
            where: {
              userId: {
                in: userIds,
              },
            },
          });

          await transaction.walletTransaction.deleteMany({
            where: {
              OR: [
                {
                  userId: {
                    in: userIds,
                  },
                },
                {
                  sourceObjectId: {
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
  }, 45_000);

  it('enforces ADMIN authorization across all phase 9.4-9.8 read surfaces', async () => {
    const protectedReads = [
      '/api/admin/users',
      `/api/admin/users/${regularUser.id}`,
      `/api/admin/users/${regularUser.id}/summary`,
      '/api/admin/associations',
      `/api/admin/associations/${suspendAssociation.associationId}`,
      '/api/admin/transactions',
    ];

    for (const path of protectedReads) {
      const userResponse = await request(httpServer)
        .get(path)
        .set('Authorization', `Bearer ${regularUser.accessToken}`)
        .expect(403);

      expectError(userResponse, 403, 'ADMIN_ACCESS_FORBIDDEN');

      const unauthenticatedResponse = await request(httpServer)
        .get(path)
        .expect(401);

      const body = unauthenticatedResponse.body as ErrorEnvelope;

      expect(body.success).toBe(false);
      expect(Array.isArray(body.errors)).toBe(true);
    }
  });

  it('blocks non-admin user and association status mutations', async () => {
    const userMutation = await request(httpServer)
      .patch(`/api/admin/users/${regularUser.id}/status`)
      .set('Authorization', `Bearer ${regularUser.accessToken}`)
      .send({
        status: 'INACTIVE',
      })
      .expect(403);

    expectError(userMutation, 403, 'ADMIN_ACCESS_FORBIDDEN');

    const associationMutation = await request(httpServer)
      .patch(
        `/api/admin/associations/${suspendAssociation.associationId}/status`,
      )
      .set('Authorization', `Bearer ${regularUser.accessToken}`)
      .send({
        status: 'SUSPENDED',
      })
      .expect(403);

    expectError(associationMutation, 403, 'ADMIN_ACCESS_FORBIDDEN');

    const unauthenticatedMutation = await request(httpServer)
      .patch(`/api/admin/users/${regularUser.id}/status`)
      .send({
        status: 'INACTIVE',
      })
      .expect(401);

    const body = unauthenticatedMutation.body as ErrorEnvelope;

    expect(body.success).toBe(false);
    expect(Array.isArray(body.errors)).toBe(true);
  });

  it('returns server-side filtered and paginated USER accounts to ADMIN', async () => {
    const response = await request(httpServer)
      .get('/api/admin/users')
      .query({
        search: regularUser.username,
        status: 'ACTIVE',
        page: '1',
        pageSize: '10',
      })
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<AdminUsersData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ADMIN_USERS_RETRIEVED');
    expect(body.data.items).toHaveLength(1);

    expect(body.data.items[0]).toMatchObject({
      id: regularUser.id,
      fullName: regularUser.fullName,
      username: regularUser.username,
      email: regularUser.email,
      status: 'ACTIVE',
    });

    expect(body.data.pagination).toEqual({
      page: 1,
      pageSize: 10,
      total: 1,
      totalPages: 1,
    });

    expect(body.data.items.some((item) => item.id === admin.id)).toBe(false);
  });

  it('returns user details and real cross-module summary data to ADMIN', async () => {
    const detailResponse = await request(httpServer)
      .get(`/api/admin/users/${regularUser.id}`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const detailBody = detailResponse.body as SuccessEnvelope<AdminManagedUser>;

    expect(detailBody.success).toBe(true);
    expect(detailBody.code).toBe('ADMIN_USER_RETRIEVED');

    expect(detailBody.data).toMatchObject({
      id: regularUser.id,
      fullName: regularUser.fullName,
      username: regularUser.username,
      email: regularUser.email,
      status: 'ACTIVE',
    });

    expect(Number.isFinite(new Date(detailBody.data.createdAt).getTime())).toBe(
      true,
    );

    const summaryResponse = await request(httpServer)
      .get(`/api/admin/users/${regularUser.id}/summary`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const summaryBody =
      summaryResponse.body as SuccessEnvelope<AdminUserSummaryData>;

    expect(summaryBody.success).toBe(true);
    expect(summaryBody.code).toBe('ADMIN_USER_SUMMARY_RETRIEVED');
    expect(summaryBody.data.partial).toBe(false);
    expect(summaryBody.data.unavailableSections).toEqual([]);

    expect(summaryBody.data.associations).not.toBeNull();
    expect(
      summaryBody.data.associations!.totalAssociations,
    ).toBeGreaterThanOrEqual(2);
    expect(
      summaryBody.data.associations!.items.some(
        (item) => item.id === suspendAssociation.associationId,
      ),
    ).toBe(true);

    expect(summaryBody.data.transactions).not.toBeNull();
    expect(summaryBody.data.transactions!.total).toBeGreaterThanOrEqual(1);
    expect(summaryBody.data.transactions!.failed).toBeGreaterThanOrEqual(1);
  });

  it('deactivates and reactivates a USER account with persisted audit history', async () => {
    const beforeAuditCount = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: regularUser.id,
      },
    });

    const deactivateResponse = await request(httpServer)
      .patch(`/api/admin/users/${regularUser.id}/status`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .send({
        status: 'INACTIVE',
      })
      .expect(200);

    const deactivateBody =
      deactivateResponse.body as SuccessEnvelope<AdminManagedUser>;

    expect(deactivateBody.success).toBe(true);
    expect(deactivateBody.code).toBe('ADMIN_USER_STATUS_UPDATED');
    expect(deactivateBody.data.id).toBe(regularUser.id);
    expect(deactivateBody.data.status).toBe('INACTIVE');

    const storedInactive = await prisma.user.findUniqueOrThrow({
      where: {
        id: regularUser.id,
      },
      select: {
        status: true,
      },
    });

    expect(storedInactive.status).toBe('INACTIVE');

    const afterDeactivateAuditCount = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: regularUser.id,
      },
    });

    expect(afterDeactivateAuditCount).toBe(beforeAuditCount + 1);

    const inactiveListResponse = await request(httpServer)
      .get('/api/admin/users')
      .query({
        search: regularUser.email,
        status: 'INACTIVE',
        page: '1',
        pageSize: '10',
      })
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const inactiveListBody =
      inactiveListResponse.body as SuccessEnvelope<AdminUsersData>;

    expect(inactiveListBody.data.items).toHaveLength(1);
    expect(inactiveListBody.data.items[0].id).toBe(regularUser.id);
    expect(inactiveListBody.data.items[0].status).toBe('INACTIVE');

    const activateResponse = await request(httpServer)
      .patch(`/api/admin/users/${regularUser.id}/status`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .send({
        status: 'ACTIVE',
      })
      .expect(200);

    const activateBody =
      activateResponse.body as SuccessEnvelope<AdminManagedUser>;

    expect(activateBody.success).toBe(true);
    expect(activateBody.code).toBe('ADMIN_USER_STATUS_UPDATED');
    expect(activateBody.data.id).toBe(regularUser.id);
    expect(activateBody.data.status).toBe('ACTIVE');

    const storedActive = await prisma.user.findUniqueOrThrow({
      where: {
        id: regularUser.id,
      },
      select: {
        status: true,
      },
    });

    expect(storedActive.status).toBe('ACTIVE');

    const afterReactivateAuditCount = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: regularUser.id,
      },
    });

    expect(afterReactivateAuditCount).toBe(beforeAuditCount + 2);
  });

  it('returns filtered operational associations and detailed oversight data', async () => {
    const listResponse = await request(httpServer)
      .get('/api/admin/associations')
      .query({
        search: suspendAssociation.name,
        visibility: 'PUBLIC',
        status: 'OPEN_FOR_JOINING',
        page: '1',
        pageSize: '10',
      })
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const listBody =
      listResponse.body as SuccessEnvelope<AdminAssociationsData>;

    expect(listBody.success).toBe(true);
    expect(listBody.code).toBe('ADMIN_ASSOCIATIONS_RETRIEVED');
    expect(listBody.data.items).toHaveLength(1);

    expect(listBody.data.items[0]).toMatchObject({
      id: suspendAssociation.associationId,
      displayId: suspendAssociation.displayId,
      name: suspendAssociation.name,
      owner: {
        id: regularUser.id,
        fullName: regularUser.fullName,
        username: regularUser.username,
      },
      visibility: 'PUBLIC',
      status: 'OPEN_FOR_JOINING',
    });

    expect(listBody.data.pagination.total).toBe(1);

    const detailResponse = await request(httpServer)
      .get(`/api/admin/associations/${suspendAssociation.associationId}`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const detailBody =
      detailResponse.body as SuccessEnvelope<AdminAssociationDetailsData>;

    expect(detailBody.success).toBe(true);
    expect(detailBody.code).toBe('ADMIN_ASSOCIATION_RETRIEVED');

    expect(detailBody.data).toMatchObject({
      id: suspendAssociation.associationId,
      displayId: suspendAssociation.displayId,
      name: suspendAssociation.name,
      visibility: 'PUBLIC',
      status: 'OPEN_FOR_JOINING',
      owner: {
        id: regularUser.id,
        fullName: regularUser.fullName,
        username: regularUser.username,
      },
    });

    expect(detailBody.data.members.length).toBeGreaterThanOrEqual(1);
    expect(detailBody.data.schedule.length).toBe(5);

    expect(detailBody.data.readiness.shareCapacity).toMatchObject({
      assignedShares: 1,
      totalShares: 5,
    });

    expect(detailBody.data.readiness.receivingSchedule.totalTurns).toBe(5);

    expect(detailBody.data.transactions.total).toBeGreaterThanOrEqual(1);
    expect(detailBody.data.transactions.failed).toBeGreaterThanOrEqual(1);
    expect(detailBody.data.actions.canSuspend).toBe(true);
    expect(detailBody.data.actions.canCancel).toBe(true);
  });

  it('returns read-only Mock Transactions with backend-derived module and direction', async () => {
    const response = await request(httpServer)
      .get('/api/admin/transactions')
      .query({
        transactionId: seededTransactionId.slice(-8),
        user: regularUser.username,
        module: 'JAM3ETE',
        direction: 'DEBIT',
        status: 'FAILED',
        sourceObjectId: suspendAssociation.associationId,
        page: '1',
        pageSize: '10',
      })
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<AdminTransactionsData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ADMIN_TRANSACTIONS_RETRIEVED');
    expect(body.data.items).toHaveLength(1);

    expect(body.data.items[0]).toMatchObject({
      id: seededTransactionId,
      title: 'Admin portal synthetic contribution',
      user: {
        id: regularUser.id,
        fullName: regularUser.fullName,
        username: regularUser.username,
      },
      module: 'JAM3ETE',
      direction: 'DEBIT',
      amount: 125,
      currencyCode: 'JOD',
      status: 'FAILED',
      sourceObjectId: suspendAssociation.associationId,
      sourceDisplayName: suspendAssociation.name,
      sourceKind: 'ASSOCIATION',
    });

    expect(
      Number.isFinite(new Date(body.data.items[0].occurredAt).getTime()),
    ).toBe(true);

    expect(body.data.pagination).toEqual({
      page: 1,
      pageSize: 10,
      total: 1,
      totalPages: 1,
    });
  });

  it('suspends and cancels eligible Jam3ete records and preserves audit history', async () => {
    const suspendAuditBefore = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: suspendAssociation.associationId,
      },
    });

    const suspendResponse = await request(httpServer)
      .patch(
        `/api/admin/associations/${suspendAssociation.associationId}/status`,
      )
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .send({
        status: 'SUSPENDED',
      })
      .expect(200);

    const suspendBody =
      suspendResponse.body as SuccessEnvelope<AdminAssociationStatusData>;

    expect(suspendBody.success).toBe(true);
    expect(suspendBody.code).toBe('ADMIN_ASSOCIATION_STATUS_UPDATED');
    expect(suspendBody.data.id).toBe(suspendAssociation.associationId);
    expect(suspendBody.data.status).toBe('SUSPENDED');
    expect(suspendBody.data.suspendedAt).not.toBeNull();
    expect(suspendBody.data.actions.canSuspend).toBe(false);
    expect(suspendBody.data.actions.canCancel).toBe(false);

    const storedSuspended = await prisma.association.findUniqueOrThrow({
      where: {
        id: suspendAssociation.associationId,
      },
      select: {
        status: true,
        suspendedAt: true,
      },
    });

    expect(storedSuspended.status).toBe('SUSPENDED');
    expect(storedSuspended.suspendedAt).not.toBeNull();

    const suspendAuditAfter = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: suspendAssociation.associationId,
      },
    });

    expect(suspendAuditAfter).toBe(suspendAuditBefore + 1);

    const suspendedDetail = await request(httpServer)
      .get(`/api/admin/associations/${suspendAssociation.associationId}`)
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const suspendedDetailBody =
      suspendedDetail.body as SuccessEnvelope<AdminAssociationDetailsData>;

    expect(suspendedDetailBody.data.status).toBe('SUSPENDED');
    expect(suspendedDetailBody.data.members.length).toBeGreaterThanOrEqual(1);
    expect(suspendedDetailBody.data.schedule.length).toBe(5);

    const cancelAuditBefore = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: cancelAssociation.associationId,
      },
    });

    const cancelResponse = await request(httpServer)
      .patch(
        `/api/admin/associations/${cancelAssociation.associationId}/status`,
      )
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .send({
        status: 'CANCELLED',
      })
      .expect(200);

    const cancelBody =
      cancelResponse.body as SuccessEnvelope<AdminAssociationStatusData>;

    expect(cancelBody.success).toBe(true);
    expect(cancelBody.code).toBe('ADMIN_ASSOCIATION_STATUS_UPDATED');
    expect(cancelBody.data.id).toBe(cancelAssociation.associationId);
    expect(cancelBody.data.status).toBe('CANCELLED');
    expect(cancelBody.data.cancelledAt).not.toBeNull();
    expect(cancelBody.data.actions.canSuspend).toBe(false);
    expect(cancelBody.data.actions.canCancel).toBe(false);

    const storedCancelled = await prisma.association.findUniqueOrThrow({
      where: {
        id: cancelAssociation.associationId,
      },
      select: {
        status: true,
        cancelledAt: true,
      },
    });

    expect(storedCancelled.status).toBe('CANCELLED');
    expect(storedCancelled.cancelledAt).not.toBeNull();

    const cancelAuditAfter = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: cancelAssociation.associationId,
      },
    });

    expect(cancelAuditAfter).toBe(cancelAuditBefore + 1);
  });

  it('rejects forbidden Jam3ete status transitions without changing history', async () => {
    const auditBefore = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: cancelAssociation.associationId,
      },
    });

    const response = await request(httpServer)
      .patch(
        `/api/admin/associations/${cancelAssociation.associationId}/status`,
      )
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .send({
        status: 'SUSPENDED',
      })
      .expect(409);

    expectError(response, 409, 'ADMIN_ASSOCIATION_STATUS_CONFLICT');

    const stored = await prisma.association.findUniqueOrThrow({
      where: {
        id: cancelAssociation.associationId,
      },
      select: {
        status: true,
      },
    });

    expect(stored.status).toBe('CANCELLED');

    const auditAfter = await prisma.auditEvent.count({
      where: {
        actorUserId: admin.id,
        entityId: cancelAssociation.associationId,
      },
    });

    expect(auditAfter).toBe(auditBefore);
  });

  it('keeps the dashboard available after the administration mutations', async () => {
    const response = await request(httpServer)
      .get('/api/admin/dashboard')
      .set('Authorization', `Bearer ${admin.accessToken}`)
      .expect(200);

    const body = response.body as SuccessEnvelope<{
      partial: boolean;
      unavailableSections: string[];
    }>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ADMIN_DASHBOARD_RETRIEVED');
    expect(body.data.partial).toBe(false);
    expect(body.data.unavailableSections).toEqual([]);
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `admin-portal-${suffix}@example.test`;
    const username = `adminportal_${suffix.slice(0, 17)}`;

    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    const password = 'AdminPortal2026!';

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
      username,
      email,
      password,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function loginAsAdmin(account: TestAccount): Promise<TestAccount> {
    const response = await request(httpServer)
      .post('/api/auth/login')
      .send({
        identifier: account.email,
        password: account.password,
        rememberMe: false,
      })
      .expect(200);

    const body = response.body as SuccessEnvelope<LoginData>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('LOGIN_SUCCESS');
    expect(body.data.user.id).toBe(account.id);
    expect(body.data.user.role).toBe('ADMIN');
    expect(body.data.user.status).toBe('ACTIVE');

    return {
      ...account,
      accessToken: body.data.tokens.accessToken,
    };
  }

  async function createAssociation(
    owner: TestAccount,
    name: string,
    visibility: 'PUBLIC' | 'PRIVATE',
    startInDays: number,
  ): Promise<CreatedAssociation> {
    const response = await request(httpServer)
      .post('/api/associations')
      .set('Authorization', `Bearer ${owner.accessToken}`)
      .set('Idempotency-Key', randomUUID())
      .send({
        name,
        visibility,
        monthlyReceivingAmount: 500,
        totalShares: 5,
        startDate: dateOnlyDaysFromNow(startInDays),
        ownerReceivingTurn: 1,
        description: 'Synthetic Jam3ete for administration portal regression.',
        conditions: 'Training-only synthetic conditions.',
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<CreatedAssociation>;

    expect(body.success).toBe(true);
    expect(body.code).toBe('ASSOCIATION_CREATED');

    createdAssociationIds.add(body.data.associationId);

    return body.data;
  }

  function dateOnlyDaysFromNow(offset: number): string {
    const now = new Date();

    const date = new Date(
      Date.UTC(
        now.getUTCFullYear(),
        now.getUTCMonth(),
        now.getUTCDate() + offset,
      ),
    );

    return date.toISOString().slice(0, 10);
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
});
