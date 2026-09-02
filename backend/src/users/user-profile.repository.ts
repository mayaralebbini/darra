import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface ProfileIdentityRecord {
  id: string;
  fullName: string;
  username: string;
  status: string;
}

export interface UpdateProfileIdentityInput {
  userId: string;
  fullName: string;
  username: string;
}

export type UpdateProfileIdentityResult =
  | {
      kind: 'UPDATED';
      user: ProfileIdentityRecord;
    }
  | {
      kind: 'UNCHANGED';
      user: ProfileIdentityRecord;
    }
  | {
      kind: 'USERNAME_TAKEN';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'UNAVAILABLE';
    };

@Injectable()
export class UserProfileRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getParticipationCounts(userId: string) {
    const [jam3eteCount, rentalContractsCount] = await Promise.all([
      this.prisma.associationMember.count({
        where: {
          userId,
          status: 'ACTIVE',
        },
      }),

      this.prisma.rentalContract.count({
        where: {
          OR: [
            {
              landlordId: userId,
            },
            {
              tenantId: userId,
            },
          ],
        },
      }),
    ]);

    return {
      jam3eteCount,
      rentalContractsCount,
    };
  }

  async updateIdentity(
    input: UpdateProfileIdentityInput,
  ): Promise<UpdateProfileIdentityResult> {
    try {
      return await this.prisma.$transaction(async (transaction) => {
        const lockedUsers = await transaction.$queryRaw<
          ProfileIdentityRecord[]
        >`
          SELECT
            id,
            full_name AS "fullName",
            username,
            status::text AS status
          FROM users
          WHERE id = ${input.userId}::uuid
          FOR NO KEY UPDATE
        `;

        if (lockedUsers.length !== 1) {
          return {
            kind: 'UNAVAILABLE' as const,
          };
        }

        const current = lockedUsers[0];

        if (current.status !== 'ACTIVE') {
          return {
            kind: 'FORBIDDEN' as const,
          };
        }

        const changedFields: string[] = [];

        if (current.fullName !== input.fullName) {
          changedFields.push('fullName');
        }

        if (current.username !== input.username) {
          changedFields.push('username');
        }

        if (changedFields.length === 0) {
          return {
            kind: 'UNCHANGED' as const,
            user: current,
          };
        }

        if (current.username !== input.username) {
          const usernameConflict = await transaction.user.findFirst({
            where: {
              username: input.username,
              id: {
                not: input.userId,
              },
            },
            select: {
              id: true,
            },
          });

          if (usernameConflict) {
            return {
              kind: 'USERNAME_TAKEN' as const,
            };
          }
        }

        const updated = await transaction.user.update({
          where: {
            id: input.userId,
          },
          data: {
            fullName: input.fullName,
            username: input.username,
          },
          select: {
            id: true,
            fullName: true,
            username: true,
            status: true,
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.userId,
            action: 'USER_PROFILE_UPDATED',
            entityType: 'User',
            entityId: input.userId,
            metadata: {
              changedFields,
            },
          },
        });

        return {
          kind: 'UPDATED' as const,
          user: updated,
        };
      });
    } catch (error) {
      // The pre-check gives a friendly conflict result, while P2002 is
      // still required to close the concurrent uniqueness race.
      if (this.isPrismaUniqueConstraintError(error)) {
        return {
          kind: 'USERNAME_TAKEN',
        };
      }

      throw error;
    }
  }

  private isPrismaUniqueConstraintError(error: unknown): boolean {
    if (typeof error !== 'object' || error === null || !('code' in error)) {
      return false;
    }

    return error.code === 'P2002';
  }
}
