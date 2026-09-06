import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

const FILLED_SHARE_STATUSES = [
  'RESERVED',
  'APPROVED',
  'ACTIVE',
  'COMPLETED',
] as const;

export type AssociationMemberRoleValue = 'OWNER' | 'MEMBER';

export interface AssociationMemberRecord {
  memberId: string;
  fullName: string;
  role: AssociationMemberRoleValue;
  sharesCount: number;
  receivingTurns: number[];
}

export interface AssociationMembersManagementRecord {
  associationId: string;
  actorRole: AssociationMemberRoleValue;
  displayId: string;
  visibility: string;
  status: string;
  totalMembers: number;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  members: AssociationMemberRecord[];
}

export type GetAssociationMembersResult =
  | {
      kind: 'LOADED';
      record: AssociationMembersManagementRecord;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_MEMBERS_FORBIDDEN';
    };

export type UpdateAssociationMemberSharesResult =
  | {
      kind: 'UPDATED';
      associationId: string;
      associationStatus: string;
      member: AssociationMemberRecord;
      totalMembers: number;
      totalShares: number;
      filledShares: number;
      availableShares: number;
    }
  | {
      kind: 'ASSOCIATION_MEMBER_NOT_FOUND';
    }
  | {
      kind: 'MEMBER_SHARE_UPDATE_FORBIDDEN';
    }
  | {
      kind: 'INVALID_MEMBER_SHARE_COUNT';
    }
  | {
      kind: 'OWNER_MINIMUM_SHARE_REQUIRED';
    }
  | {
      kind: 'INSUFFICIENT_SHARE_CAPACITY';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY';
    }
  | {
      kind: 'MEMBER_SHARE_UPDATE_CONFLICT';
    };

export type RemoveAssociationMemberResult =
  | {
      kind: 'REMOVED';
      associationId: string;
      removedMemberId: string;
      releasedShares: number;
      releasedReceivingTurns: number[];
      totalMembers: number;
      totalShares: number;
      filledShares: number;
      availableShares: number;
    }
  | {
      kind: 'ASSOCIATION_MEMBER_NOT_FOUND';
    }
  | {
      kind: 'MEMBER_REMOVAL_FORBIDDEN';
    }
  | {
      kind: 'OWNER_REMOVAL_FORBIDDEN';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY';
    }
  | {
      kind: 'MEMBER_REMOVAL_CONFLICT';
    };

interface LockedAssociation {
  id: string;
  ownerId: string;
  status: string;
  totalShares: number;
}

class MemberShareUpdateConflictError extends Error {
  constructor() {
    super('MEMBER_SHARE_UPDATE_CONFLICT');
  }
}

class MemberRemovalConflictError extends Error {
  constructor() {
    super('MEMBER_REMOVAL_CONFLICT');
  }
}

@Injectable()
export class AssociationMembersRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getManagementMembers(input: {
    associationId: string;
    actorUserId: string;
  }): Promise<GetAssociationMembersResult> {
    const association = await this.prisma.association.findUnique({
      where: {
        id: input.associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        visibility: true,
        status: true,
        totalShares: true,
      },
    });

    if (!association) {
      return {
        kind: 'ASSOCIATION_NOT_FOUND',
      };
    }

    let actorRole: AssociationMemberRoleValue | null = null;

    if (association.ownerId === input.actorUserId) {
      actorRole = 'OWNER';
    } else {
      const actorMembership = await this.prisma.associationMember.findFirst({
        where: {
          associationId: input.associationId,
          userId: input.actorUserId,
          status: 'ACTIVE',
        },
        select: {
          role: true,
        },
      });

      if (actorMembership?.role === 'MEMBER') {
        actorRole = 'MEMBER';
      }
    }

    if (actorRole === null) {
      return {
        kind: 'ASSOCIATION_MEMBERS_FORBIDDEN',
      };
    }

    const members = await this.prisma.associationMember.findMany({
      where: {
        associationId: input.associationId,
        status: 'ACTIVE',
      },
      select: {
        id: true,
        role: true,
        joinedAt: true,
        user: {
          select: {
            fullName: true,
          },
        },
        shares: {
          where: {
            status: {
              in: [...FILLED_SHARE_STATUSES],
            },
          },
          select: {
            id: true,
            shareNumber: true,
            receivingTurn: {
              select: {
                turnNumber: true,
              },
            },
          },
        },
      },
      orderBy: {
        joinedAt: 'asc',
      },
    });

    const filledShares = await this.prisma.associationShare.count({
      where: {
        associationId: input.associationId,
        memberId: {
          not: null,
        },
        status: {
          in: [...FILLED_SHARE_STATUSES],
        },
      },
    });

    const mappedMembers = members
      .map<AssociationMemberRecord>((member) => {
        const receivingTurns = member.shares
          .flatMap((share) =>
            share.receivingTurn ? [share.receivingTurn.turnNumber] : [],
          )
          .sort((left, right) => left - right);

        return {
          memberId: member.id,
          fullName: member.user.fullName,
          role: member.role === 'OWNER' ? 'OWNER' : 'MEMBER',
          sharesCount: member.shares.length,
          receivingTurns,
        };
      })
      .sort((left, right) => {
        if (left.role === 'OWNER' && right.role !== 'OWNER') {
          return -1;
        }

        if (left.role !== 'OWNER' && right.role === 'OWNER') {
          return 1;
        }

        return left.fullName.localeCompare(right.fullName);
      });

    return {
      kind: 'LOADED',
      record: {
        associationId: association.id,
        actorRole,
        displayId: association.displayId,
        visibility: association.visibility,
        status: association.status,
        totalMembers: mappedMembers.length,
        totalShares: association.totalShares,
        filledShares,
        availableShares: association.totalShares - filledShares,
        members: mappedMembers,
      },
    };
  }

  async updateMemberShares(input: {
    associationId: string;
    memberId: string;
    actorUserId: string;
    sharesCount: number;
  }): Promise<UpdateAssociationMemberSharesResult> {
    try {
      return await this.prisma.$transaction(async (transaction) => {
        const associations = await transaction.$queryRaw<LockedAssociation[]>`
          SELECT
            id,
            owner_id AS "ownerId",
            status::text AS status,
            total_shares AS "totalShares"
          FROM associations
          WHERE id = ${input.associationId}::uuid
          FOR UPDATE
        `;

        if (associations.length !== 1) {
          return {
            kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
          };
        }

        const association = associations[0];

        if (association.ownerId !== input.actorUserId) {
          return {
            kind: 'MEMBER_SHARE_UPDATE_FORBIDDEN',
          };
        }

        const member = await transaction.associationMember.findFirst({
          where: {
            id: input.memberId,
            associationId: input.associationId,
            status: 'ACTIVE',
          },
          select: {
            id: true,
            role: true,
            user: {
              select: {
                fullName: true,
              },
            },
          },
        });

        if (!member) {
          return {
            kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
          };
        }

        if (input.sharesCount < 1) {
          if (member.role === 'OWNER') {
            return {
              kind: 'OWNER_MINIMUM_SHARE_REQUIRED',
            };
          }

          return {
            kind: 'INVALID_MEMBER_SHARE_COUNT',
          };
        }

        if (!this.isMemberMutationLifecycle(association.status)) {
          return {
            kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
          };
        }

        const currentShares = await transaction.associationShare.findMany({
          where: {
            associationId: input.associationId,
            memberId: member.id,
            status: {
              in: [...FILLED_SHARE_STATUSES],
            },
          },
          select: {
            id: true,
            shareNumber: true,
            receivingTurn: {
              select: {
                turnNumber: true,
              },
            },
          },
          orderBy: {
            shareNumber: 'asc',
          },
        });

        const currentShareCount = currentShares.length;
        const difference = input.sharesCount - currentShareCount;

        if (difference > 0) {
          const availableShares = await transaction.associationShare.findMany({
            where: {
              associationId: input.associationId,
              memberId: null,
              status: 'AVAILABLE',
            },
            select: {
              id: true,
              shareNumber: true,
            },
            orderBy: {
              shareNumber: 'asc',
            },
            take: difference,
          });

          if (availableShares.length !== difference) {
            return {
              kind: 'INSUFFICIENT_SHARE_CAPACITY',
            };
          }

          const selectedShareIds = availableShares.map((share) => share.id);

          const updateResult = await transaction.associationShare.updateMany({
            where: {
              id: {
                in: selectedShareIds,
              },
              associationId: input.associationId,
              memberId: null,
              status: 'AVAILABLE',
            },
            data: {
              memberId: member.id,
              status: 'APPROVED',
              assignedAt: new Date(),
              releasedAt: null,
            },
          });

          if (updateResult.count !== difference) {
            throw new MemberShareUpdateConflictError();
          }
        }

        if (difference < 0) {
          const sharesToRelease = Math.abs(difference);

          const releasableShares = currentShares
            .filter((share) => share.receivingTurn === null)
            .sort((left, right) => right.shareNumber - left.shareNumber)
            .slice(0, sharesToRelease);

          if (releasableShares.length !== sharesToRelease) {
            return {
              kind: 'MEMBER_SHARE_UPDATE_CONFLICT',
            };
          }

          const releasableShareIds = releasableShares.map((share) => share.id);

          const releaseResult = await transaction.associationShare.updateMany({
            where: {
              id: {
                in: releasableShareIds,
              },
              associationId: input.associationId,
              memberId: member.id,
              status: {
                in: [...FILLED_SHARE_STATUSES],
              },
            },
            data: {
              memberId: null,
              status: 'AVAILABLE',
              assignedAt: null,
              releasedAt: new Date(),
            },
          });

          if (releaseResult.count !== sharesToRelease) {
            throw new MemberShareUpdateConflictError();
          }
        }

        if (difference !== 0) {
          await transaction.auditEvent.create({
            data: {
              actorType: 'USER',
              actorUserId: input.actorUserId,
              action: 'ASSOCIATION_MEMBER_SHARES_UPDATED',
              entityType: 'AssociationMember',
              entityId: member.id,
              metadata: {
                associationId: input.associationId,
                memberId: member.id,
                previousSharesCount: currentShareCount,
                sharesCount: input.sharesCount,
              },
            },
          });
        }

        const finalShares = await transaction.associationShare.findMany({
          where: {
            associationId: input.associationId,
            memberId: member.id,
            status: {
              in: [...FILLED_SHARE_STATUSES],
            },
          },
          select: {
            receivingTurn: {
              select: {
                turnNumber: true,
              },
            },
          },
        });

        const receivingTurns = finalShares
          .flatMap((share) =>
            share.receivingTurn ? [share.receivingTurn.turnNumber] : [],
          )
          .sort((left, right) => left - right);

        const [totalMembers, filledShares] = await Promise.all([
          transaction.associationMember.count({
            where: {
              associationId: input.associationId,
              status: 'ACTIVE',
            },
          }),
          transaction.associationShare.count({
            where: {
              associationId: input.associationId,
              memberId: {
                not: null,
              },
              status: {
                in: [...FILLED_SHARE_STATUSES],
              },
            },
          }),
        ]);

        return {
          kind: 'UPDATED',
          associationId: input.associationId,
          associationStatus: association.status,
          member: {
            memberId: member.id,
            fullName: member.user.fullName,
            role: member.role === 'OWNER' ? 'OWNER' : 'MEMBER',
            sharesCount: finalShares.length,
            receivingTurns,
          },
          totalMembers,
          totalShares: association.totalShares,
          filledShares,
          availableShares: association.totalShares - filledShares,
        };
      });
    } catch (error) {
      if (error instanceof MemberShareUpdateConflictError) {
        return {
          kind: 'MEMBER_SHARE_UPDATE_CONFLICT',
        };
      }

      throw error;
    }
  }

  async removeMember(input: {
    associationId: string;
    memberId: string;
    actorUserId: string;
  }): Promise<RemoveAssociationMemberResult> {
    try {
      return await this.prisma.$transaction(async (transaction) => {
        const associations = await transaction.$queryRaw<LockedAssociation[]>`
          SELECT
            id,
            owner_id AS "ownerId",
            status::text AS status,
            total_shares AS "totalShares"
          FROM associations
          WHERE id = ${input.associationId}::uuid
          FOR UPDATE
        `;

        if (associations.length !== 1) {
          return {
            kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
          };
        }

        const association = associations[0];

        if (association.ownerId !== input.actorUserId) {
          return {
            kind: 'MEMBER_REMOVAL_FORBIDDEN',
          };
        }

        const member = await transaction.associationMember.findFirst({
          where: {
            id: input.memberId,
            associationId: input.associationId,
            status: 'ACTIVE',
          },
          select: {
            id: true,
            role: true,
          },
        });

        if (!member) {
          return {
            kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
          };
        }

        if (member.role === 'OWNER') {
          return {
            kind: 'OWNER_REMOVAL_FORBIDDEN',
          };
        }

        if (!this.isMemberMutationLifecycle(association.status)) {
          return {
            kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
          };
        }

        const memberShares = await transaction.associationShare.findMany({
          where: {
            associationId: input.associationId,
            memberId: member.id,
            status: {
              in: [...FILLED_SHARE_STATUSES],
            },
          },
          select: {
            id: true,
            shareNumber: true,
          },
          orderBy: {
            shareNumber: 'asc',
          },
        });

        const shareIds = memberShares.map((share) => share.id);

        const receivingTurns =
          shareIds.length === 0
            ? []
            : await transaction.associationReceivingTurn.findMany({
                where: {
                  shareId: {
                    in: shareIds,
                  },
                },
                select: {
                  id: true,
                  shareId: true,
                  turnNumber: true,
                },
                orderBy: {
                  turnNumber: 'asc',
                },
              });

        if (receivingTurns.length > 0) {
          const releasedTurnsResult =
            await transaction.associationReceivingTurn.updateMany({
              where: {
                id: {
                  in: receivingTurns.map((turn) => turn.id),
                },
              },
              data: {
                shareId: null,
              },
            });

          if (releasedTurnsResult.count !== receivingTurns.length) {
            throw new MemberRemovalConflictError();
          }
        }

        if (shareIds.length > 0) {
          const releasedSharesResult =
            await transaction.associationShare.updateMany({
              where: {
                id: {
                  in: shareIds,
                },
                associationId: input.associationId,
                memberId: member.id,
                status: {
                  in: [...FILLED_SHARE_STATUSES],
                },
              },
              data: {
                memberId: null,
                status: 'AVAILABLE',
                assignedAt: null,
                releasedAt: new Date(),
              },
            });

          if (releasedSharesResult.count !== shareIds.length) {
            throw new MemberRemovalConflictError();
          }
        }

        const membershipUpdateResult =
          await transaction.associationMember.updateMany({
            where: {
              id: member.id,
              associationId: input.associationId,
              status: 'ACTIVE',
            },
            data: {
              status: 'REMOVED',
              removedAt: new Date(),
              withdrawnAt: null,
            },
          });

        if (membershipUpdateResult.count !== 1) {
          throw new MemberRemovalConflictError();
        }

        const releasedReceivingTurns = receivingTurns
          .map((turn) => turn.turnNumber)
          .sort((left, right) => left - right);

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.actorUserId,
            action: 'ASSOCIATION_MEMBER_REMOVED',
            entityType: 'AssociationMember',
            entityId: member.id,
            metadata: {
              associationId: input.associationId,
              memberId: member.id,
              releasedShareIds: shareIds,
              releasedReceivingTurns,
            },
          },
        });

        const [totalMembers, filledShares] = await Promise.all([
          transaction.associationMember.count({
            where: {
              associationId: input.associationId,
              status: 'ACTIVE',
            },
          }),
          transaction.associationShare.count({
            where: {
              associationId: input.associationId,
              memberId: {
                not: null,
              },
              status: {
                in: [...FILLED_SHARE_STATUSES],
              },
            },
          }),
        ]);

        return {
          kind: 'REMOVED',
          associationId: input.associationId,
          removedMemberId: member.id,
          releasedShares: memberShares.length,
          releasedReceivingTurns,
          totalMembers,
          totalShares: association.totalShares,
          filledShares,
          availableShares: association.totalShares - filledShares,
        };
      });
    } catch (error) {
      if (error instanceof MemberRemovalConflictError) {
        return {
          kind: 'MEMBER_REMOVAL_CONFLICT',
        };
      }

      throw error;
    }
  }

  private isMemberMutationLifecycle(status: string): boolean {
    return (
      status === 'DRAFT' ||
      status === 'OPEN_FOR_JOINING' ||
      status === 'FULL' ||
      status === 'READY_TO_START'
    );
  }
}
