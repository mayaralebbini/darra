import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type { Prisma } from '../generated/prisma/client';
import {
  ADMIN_ASSOCIATION_STATUSES,
  type AdminAssociationListItem,
  type AdminAssociationStatus,
  type AdminAssociationsListRepositoryInput,
  type AdminAssociationStatusMutationResult,
  type AdminAssociationTransactionSummary,
} from './admin-associations.types';

const associationListSelect = {
  id: true,
  displayId: true,
  name: true,
  visibility: true,
  status: true,
  startDate: true,
  owner: {
    select: {
      id: true,
      fullName: true,
      username: true,
    },
  },
} satisfies Prisma.AssociationSelect;

const SUSPENDABLE_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
] as const;

const CANCELLABLE_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
] as const;

@Injectable()
export class AdminAssociationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listAssociations(input: AdminAssociationsListRepositoryInput): Promise<{
    items: AdminAssociationListItem[];
    total: number;
    totalAssociations: number;
  }> {
    const search = input.search?.trim();

    const where: Prisma.AssociationWhereInput = {
      status: input.status
        ? input.status
        : {
            in: [...ADMIN_ASSOCIATION_STATUSES],
          },

      ...(input.visibility
        ? {
            visibility: input.visibility,
          }
        : {}),

      ...(input.startFrom || input.startTo
        ? {
            startDate: {
              ...(input.startFrom ? { gte: input.startFrom } : {}),
              ...(input.startTo ? { lte: input.startTo } : {}),
            },
          }
        : {}),

      ...(search
        ? {
            OR: [
              {
                name: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
              {
                owner: {
                  is: {
                    fullName: {
                      contains: search,
                      mode: 'insensitive',
                    },
                  },
                },
              },
              {
                owner: {
                  is: {
                    username: {
                      contains: search,
                      mode: 'insensitive',
                    },
                  },
                },
              },
            ],
          }
        : {}),
    };

    const [items, total, totalAssociations] = await Promise.all([
      this.prisma.association.findMany({
        where,
        orderBy: [
          {
            createdAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        skip: (input.page - 1) * input.pageSize,
        take: input.pageSize,
        select: associationListSelect,
      }),

      this.prisma.association.count({
        where,
      }),

      this.prisma.association.count({
        where: {
          status: {
            in: [...ADMIN_ASSOCIATION_STATUSES],
          },
        },
      }),
    ]);

    return {
      items: items as AdminAssociationListItem[],
      total,
      totalAssociations,
    };
  }

  async findAssociationDetails(associationId: string) {
    return this.prisma.association.findFirst({
      where: {
        id: associationId,
        status: {
          in: [...ADMIN_ASSOCIATION_STATUSES],
        },
      },
      select: {
        id: true,
        displayId: true,
        name: true,
        visibility: true,
        status: true,
        ownerId: true,
        monthlyReceivingAmount: true,
        monthlyContributionPerShare: true,
        totalShares: true,
        startDate: true,
        ownerReceivingTurn: true,
        description: true,
        conditions: true,
        suspendedAt: true,
        cancelledAt: true,
        completedAt: true,
        createdAt: true,

        owner: {
          select: {
            id: true,
            fullName: true,
            username: true,
          },
        },

        shares: {
          orderBy: {
            shareNumber: 'asc',
          },
          select: {
            id: true,
            memberId: true,
            shareNumber: true,
            status: true,
          },
        },

        members: {
          orderBy: [
            {
              joinedAt: 'asc',
            },
            {
              id: 'asc',
            },
          ],
          select: {
            id: true,
            role: true,
            status: true,
            user: {
              select: {
                id: true,
                fullName: true,
                username: true,
              },
            },
            shares: {
              orderBy: {
                shareNumber: 'asc',
              },
              select: {
                shareNumber: true,
                status: true,
              },
            },
          },
        },

        receivingTurns: {
          orderBy: {
            turnNumber: 'asc',
          },
          select: {
            id: true,
            shareId: true,
            turnNumber: true,
            scheduledDate: true,
            ownerReserved: true,
            completedAt: true,
            share: {
              select: {
                shareNumber: true,
                member: {
                  select: {
                    user: {
                      select: {
                        id: true,
                        fullName: true,
                        username: true,
                      },
                    },
                  },
                },
              },
            },
          },
        },
      },
    });
  }

  async getAssociationTransactionSummary(
    associationId: string,
  ): Promise<AdminAssociationTransactionSummary> {
    const jam3eteTypes = ['JAM3ETE_PAYOUT', 'JAM3ETE_CONTRIBUTION'] as const;

    const [total, completed, failed] = await Promise.all([
      this.prisma.walletTransaction.count({
        where: {
          sourceObjectId: associationId,
          type: {
            in: [...jam3eteTypes],
          },
        },
      }),

      this.prisma.walletTransaction.count({
        where: {
          sourceObjectId: associationId,
          type: {
            in: [...jam3eteTypes],
          },
          status: 'COMPLETED',
        },
      }),

      this.prisma.walletTransaction.count({
        where: {
          sourceObjectId: associationId,
          type: {
            in: [...jam3eteTypes],
          },
          status: 'FAILED',
        },
      }),
    ]);

    return {
      total,
      completed,
      failed,
    };
  }

  async changeAssociationStatus(input: {
    actorAdminId: string;
    associationId: string;
    nextStatus: 'SUSPENDED' | 'CANCELLED';
    now: Date;
  }): Promise<AdminAssociationStatusMutationResult> {
    return this.prisma.$transaction(async (transaction) => {
      const locks = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM associations
        WHERE id = ${input.associationId}::uuid
        FOR UPDATE
      `;

      if (locks.length !== 1) {
        return {
          kind: 'NOT_FOUND',
        } as const;
      }

      const association = await transaction.association.findUnique({
        where: {
          id: input.associationId,
        },
        select: {
          id: true,
          status: true,
          startDate: true,
          suspendedAt: true,
          cancelledAt: true,
        },
      });

      if (
        !association ||
        !ADMIN_ASSOCIATION_STATUSES.includes(
          association.status as AdminAssociationStatus,
        )
      ) {
        return {
          kind: 'NOT_FOUND',
        } as const;
      }

      const status = association.status as AdminAssociationStatus;

      if (status === input.nextStatus) {
        return {
          kind: 'UNCHANGED',
          id: association.id,
          status,
          startDate: association.startDate,
          suspendedAt: association.suspendedAt,
          cancelledAt: association.cancelledAt,
        } as const;
      }

      const allowed =
        input.nextStatus === 'SUSPENDED'
          ? SUSPENDABLE_STATUSES.includes(
              status as (typeof SUSPENDABLE_STATUSES)[number],
            )
          : CANCELLABLE_STATUSES.includes(
              status as (typeof CANCELLABLE_STATUSES)[number],
            ) &&
            this.startOfUtcDay(input.now).getTime() <
              this.startOfUtcDay(association.startDate).getTime();

      if (!allowed) {
        return {
          kind: 'BLOCKED',
          id: association.id,
          status,
          startDate: association.startDate,
        } as const;
      }

      const updated = await transaction.association.update({
        where: {
          id: association.id,
        },
        data:
          input.nextStatus === 'SUSPENDED'
            ? {
                status: 'SUSPENDED',
                suspendedAt: input.now,
              }
            : {
                status: 'CANCELLED',
                cancelledAt: input.now,
              },
        select: {
          id: true,
          status: true,
          startDate: true,
          suspendedAt: true,
          cancelledAt: true,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'ADMIN',
          actorUserId: input.actorAdminId,
          action:
            input.nextStatus === 'SUSPENDED'
              ? 'ASSOCIATION_SUSPENDED'
              : 'ASSOCIATION_CANCELLED',
          entityType: 'Association',
          entityId: association.id,
          metadata: {
            previousStatus: status,
            newStatus: input.nextStatus,
          },
        },
      });

      return {
        kind: 'UPDATED',
        id: updated.id,
        status: updated.status as AdminAssociationStatus,
        startDate: updated.startDate,
        suspendedAt: updated.suspendedAt,
        cancelledAt: updated.cancelledAt,
      } as const;
    });
  }

  private startOfUtcDay(value: Date): Date {
    return new Date(
      Date.UTC(value.getUTCFullYear(), value.getUTCMonth(), value.getUTCDate()),
    );
  }
}
