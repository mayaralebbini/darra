import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type { Prisma } from '../generated/prisma/client';
import type {
  AdminManagedUser,
  AdminManagedUserStatus,
  AdminUserAssociationsSummary,
  AdminUserMockCardSummary,
  AdminUsersListRepositoryInput,
  AdminUserStatusMutationResult,
  AdminUserTransactionSummary,
} from './admin-users.types';

const managedUserSelect = {
  id: true,
  fullName: true,
  username: true,
  email: true,
  mobileNumber: true,
  status: true,
  createdAt: true,
} satisfies Prisma.UserSelect;

@Injectable()
export class AdminUsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listUsers(input: AdminUsersListRepositoryInput): Promise<{
    items: AdminManagedUser[];
    total: number;
    totalRegisteredUsers: number;
  }> {
    const search = input.search?.trim();

    const where: Prisma.UserWhereInput = {
      role: 'USER',

      ...(input.status
        ? {
            status: input.status,
          }
        : {}),

      ...(input.createdFrom || input.createdToExclusive
        ? {
            createdAt: {
              ...(input.createdFrom
                ? {
                    gte: input.createdFrom,
                  }
                : {}),
              ...(input.createdToExclusive
                ? {
                    lt: input.createdToExclusive,
                  }
                : {}),
            },
          }
        : {}),

      ...(search
        ? {
            OR: [
              {
                fullName: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
              {
                username: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
              {
                email: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
              {
                mobileNumber: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
            ],
          }
        : {}),
    };

    const [items, total, totalRegisteredUsers] = await Promise.all([
      this.prisma.user.findMany({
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
        select: managedUserSelect,
      }),

      this.prisma.user.count({
        where,
      }),

      this.prisma.user.count({
        where: {
          role: 'USER',
        },
      }),
    ]);

    return {
      items,
      total,
      totalRegisteredUsers,
    };
  }

  async findManagedUserById(userId: string): Promise<AdminManagedUser | null> {
    return this.prisma.user.findFirst({
      where: {
        id: userId,
        role: 'USER',
      },
      select: managedUserSelect,
    });
  }

  async getUserAssociations(
    userId: string,
  ): Promise<AdminUserAssociationsSummary> {
    const associations = await this.prisma.association.findMany({
      where: {
        OR: [
          {
            ownerId: userId,
          },
          {
            members: {
              some: {
                userId,
              },
            },
          },
        ],
      },
      orderBy: [
        {
          createdAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      select: {
        id: true,
        displayId: true,
        name: true,
        status: true,
        ownerId: true,
        members: {
          where: {
            userId,
          },
          select: {
            role: true,
            shares: {
              select: {
                id: true,
              },
            },
          },
        },
      },
    });

    const items = associations.map((association) => {
      const membership = association.members[0];
      const shares = membership?.shares.length ?? 0;

      return {
        id: association.id,
        displayId: association.displayId,
        name: association.name,
        role:
          association.ownerId === userId
            ? ('OWNER' as const)
            : ('MEMBER' as const),
        shares,
        status: association.status,
      };
    });

    return {
      totalAssociations: items.length,
      totalShares: items.reduce((sum, item) => sum + item.shares, 0),
      items,
    };
  }

  async getUserMockCard(
    userId: string,
  ): Promise<AdminUserMockCardSummary | null> {
    const card = await this.prisma.mockPaymentCard.findUnique({
      where: {
        userId,
      },
      select: {
        last4: true,
        expiryMonth: true,
        expiryYear: true,
        status: true,
      },
    });

    if (!card) {
      return null;
    }

    return {
      last4: card.last4,
      expiryMonth: card.expiryMonth,
      expiryYear: card.expiryYear,
      status: 'ACTIVE',
    };
  }

  async getUserTransactionSummary(
    userId: string,
  ): Promise<AdminUserTransactionSummary> {
    const [total, completed, failed] = await Promise.all([
      this.prisma.walletTransaction.count({
        where: {
          userId,
        },
      }),

      this.prisma.walletTransaction.count({
        where: {
          userId,
          status: 'COMPLETED',
        },
      }),

      this.prisma.walletTransaction.count({
        where: {
          userId,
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

  async changeUserStatus(input: {
    actorAdminId: string;
    targetUserId: string;
    nextStatus: AdminManagedUserStatus;
  }): Promise<AdminUserStatusMutationResult> {
    return this.prisma.$transaction(async (transaction) => {
      const currentUser = await transaction.user.findUnique({
        where: {
          id: input.targetUserId,
        },
        select: {
          ...managedUserSelect,
          role: true,
        },
      });

      if (!currentUser || currentUser.role !== 'USER') {
        return {
          kind: 'NOT_FOUND',
        } as const;
      }

      if (currentUser.status === input.nextStatus) {
        return {
          kind: 'UNCHANGED',
          user: this.toManagedUser(currentUser),
        } as const;
      }

      const previousStatus = currentUser.status;
      const mutationTime = new Date();

      const updatedUser = await transaction.user.update({
        where: {
          id: currentUser.id,
        },
        data: {
          status: input.nextStatus,
          deactivatedAt: input.nextStatus === 'INACTIVE' ? mutationTime : null,
        },
        select: managedUserSelect,
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'ADMIN',
          actorUserId: input.actorAdminId,
          action:
            input.nextStatus === 'ACTIVE'
              ? 'USER_ACCOUNT_ACTIVATED'
              : 'USER_ACCOUNT_DEACTIVATED',
          entityType: 'User',
          entityId: currentUser.id,
          metadata: {
            previousStatus,
            newStatus: input.nextStatus,
          },
        },
      });

      return {
        kind: 'UPDATED',
        user: updatedUser,
      } as const;
    });
  }

  private toManagedUser(user: {
    id: string;
    fullName: string;
    username: string;
    email: string;
    mobileNumber: string;
    status: AdminManagedUserStatus;
    createdAt: Date;
  }): AdminManagedUser {
    return {
      id: user.id,
      fullName: user.fullName,
      username: user.username,
      email: user.email,
      mobileNumber: user.mobileNumber,
      status: user.status,
      createdAt: user.createdAt,
    };
  }
}
