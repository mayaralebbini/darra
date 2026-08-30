import { Injectable } from '@nestjs/common';

import type { Prisma } from '../generated/prisma/client';
import { PrismaService } from '../database/prisma.service';
import type {
  AdminManagedUser,
  AdminManagedUserStatus,
  AdminUsersListRepositoryInput,
  AdminUserStatusMutationResult,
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
