import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

const FILLED_SHARE_STATUSES = [
  'RESERVED',
  'APPROVED',
  'ACTIVE',
  'COMPLETED',
] as const;

const PRE_START_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
] as const;

export type AssociationManagementVisibility = 'PUBLIC' | 'PRIVATE';

export type AssociationManagementActorRole = 'OWNER' | 'MEMBER';

export interface AssociationReadinessRecord {
  isComplete: boolean;
  sharesAssigned: boolean;
  membersApproved: boolean;
  invitationsResolved: boolean;
  turnsAssigned: boolean;
  paymentCardsReady: boolean;
  missingItems: string[];
}

export interface AssociationOwnedShareRecord {
  shareId: string;
  shareNumber: number;
  receivingTurnNumber: number | null;
}

export interface AssociationManagementRecord {
  associationId: string;
  actorRole: AssociationManagementActorRole;
  displayId: string;
  name: string;
  visibility: AssociationManagementVisibility;
  status: string;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  activeMembersCount: number;
  pendingJoinRequestsCount: number;
  startDate: Date;
  hasUsablePrivateJoinCode: boolean;
  readiness: AssociationReadinessRecord;
  ownedShares: AssociationOwnedShareRecord[];
}

export type GetAssociationManagementResult =
  | {
      kind: 'LOADED';
      record: AssociationManagementRecord;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_MANAGEMENT_FORBIDDEN';
    };

export type WithdrawAssociationSharesResult =
  | {
      kind: 'WITHDRAWN';
      associationId: string;
      associationStatus: string;
      releasedShareIds: string[];
      releasedShareNumbers: number[];
      releasedReceivingTurns: number[];
      remainingShares: number;
      membershipStatus: 'ACTIVE' | 'WITHDRAWN';
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_WITHDRAWAL_FORBIDDEN';
    }
  | {
      kind: 'ASSOCIATION_WITHDRAWAL_NOT_ALLOWED';
    }
  | {
      kind: 'ASSOCIATION_SHARE_NOT_OWNED';
    }
  | {
      kind: 'ASSOCIATION_WITHDRAWAL_CONFLICT';
    };

export type CancelAssociationResult =
  | {
      kind: 'CANCELLED';
      associationId: string;
      status: 'CANCELLED';
      cancelledAt: Date;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_CANCELLATION_FORBIDDEN';
    }
  | {
      kind: 'ASSOCIATION_CANCELLATION_NOT_ALLOWED';
    }
  | {
      kind: 'ASSOCIATION_CANCELLATION_CONFLICT';
    };

type ReconcileAssociationResult =
  | {
      kind: 'RECONCILED';
      associationId: string;
      status: string;
      readiness: AssociationReadinessRecord;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    };

interface LockedAssociation {
  id: string;
  ownerId: string;
  status: string;
  startDate: Date;
  totalShares: number;
}

class AssociationFinalizationConflictError extends Error {
  constructor(message: string) {
    super(message);
  }
}

@Injectable()
export class AssociationManagementRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findDueAssociationIds(): Promise<string[]> {
    const today = new Date();

    const associations = await this.prisma.association.findMany({
      where: {
        startDate: {
          lte: today,
        },
        status: {
          in: [...PRE_START_STATUSES],
        },
      },
      select: {
        id: true,
      },
    });

    return associations.map((association) => association.id);
  }

  async reconcileLifecycle(
    associationId: string,
  ): Promise<ReconcileAssociationResult> {
    return this.prisma.$transaction(async (transaction) => {
      const associations = await transaction.$queryRaw<LockedAssociation[]>`
        SELECT
          id,
          owner_id AS "ownerId",
          status::text AS status,
          start_date AS "startDate",
          total_shares AS "totalShares"
        FROM associations
        WHERE id = ${associationId}::uuid
        FOR UPDATE
      `;

      if (associations.length !== 1) {
        return {
          kind: 'ASSOCIATION_NOT_FOUND',
        };
      }

      const association = associations[0];

      const [shares, members, pendingInvitations] = await Promise.all([
        transaction.associationShare.findMany({
          where: {
            associationId,
          },
          select: {
            id: true,
            memberId: true,
            status: true,
            receivingTurn: {
              select: {
                turnNumber: true,
              },
            },
          },
        }),

        transaction.associationMember.findMany({
          where: {
            associationId,
            status: 'ACTIVE',
          },
          select: {
            id: true,
            userId: true,
          },
        }),

        transaction.associationInvitation.count({
          where: {
            associationId,
            status: 'PENDING',
          },
        }),
      ]);

      const activeUserIds = members.map((member) => member.userId);

      const activeCardCount =
        activeUserIds.length === 0
          ? 0
          : await transaction.mockPaymentCard.count({
              where: {
                userId: {
                  in: activeUserIds,
                },
                status: 'ACTIVE',
              },
            });

      const activeMemberIds = new Set(members.map((member) => member.id));

      const sharesAssigned =
        shares.length === association.totalShares &&
        shares.every(
          (share) =>
            share.memberId !== null &&
            FILLED_SHARE_STATUSES.includes(
              share.status as (typeof FILLED_SHARE_STATUSES)[number],
            ),
        );

      const membersApproved =
        members.length > 0 &&
        shares
          .filter((share) => share.memberId !== null)
          .every(
            (share) =>
              share.memberId !== null && activeMemberIds.has(share.memberId),
          );

      const invitationsResolved = pendingInvitations === 0;

      const turnsAssigned =
        sharesAssigned && shares.every((share) => share.receivingTurn !== null);

      const paymentCardsReady =
        members.length > 0 && activeCardCount === members.length;

      const missingItems: string[] = [];

      if (!sharesAssigned) {
        missingItems.push('Assign all association shares.');
      }

      if (!membersApproved) {
        missingItems.push('Resolve member approval state.');
      }

      if (!invitationsResolved) {
        missingItems.push('Resolve all pending invitations.');
      }

      if (!turnsAssigned) {
        missingItems.push('Assign every receiving turn.');
      }

      if (!paymentCardsReady) {
        missingItems.push(
          'Ensure every active member has an active mock payment card.',
        );
      }

      const readiness: AssociationReadinessRecord = {
        isComplete:
          sharesAssigned &&
          membersApproved &&
          invitationsResolved &&
          turnsAssigned &&
          paymentCardsReady,
        sharesAssigned,
        membersApproved,
        invitationsResolved,
        turnsAssigned,
        paymentCardsReady,
        missingItems,
      };

      const currentStatus = association.status;

      if (
        currentStatus === 'ACTIVE' ||
        currentStatus === 'COMPLETED' ||
        currentStatus === 'SUSPENDED' ||
        currentStatus === 'CANCELLED' ||
        currentStatus === 'DRAFT'
      ) {
        return {
          kind: 'RECONCILED',
          associationId,
          status: currentStatus,
          readiness,
        };
      }

      const todayValue = this.startOfUtcDay(new Date());
      const startDateValue = this.startOfUtcDay(association.startDate);

      let targetStatus = currentStatus;

      if (readiness.isComplete) {
        targetStatus =
          todayValue >= startDateValue ? 'ACTIVE' : 'READY_TO_START';
      } else if (
        currentStatus === 'READY_TO_START' ||
        currentStatus === 'FULL'
      ) {
        targetStatus = sharesAssigned ? 'FULL' : 'OPEN_FOR_JOINING';
      }

      if (targetStatus === currentStatus) {
        return {
          kind: 'RECONCILED',
          associationId,
          status: currentStatus,
          readiness,
        };
      }

      const updated = await transaction.association.updateMany({
        where: {
          id: associationId,
          status: currentStatus as
            'OPEN_FOR_JOINING' | 'FULL' | 'READY_TO_START',
        },
        data: {
          status: targetStatus as
            'OPEN_FOR_JOINING' | 'FULL' | 'READY_TO_START' | 'ACTIVE',
        },
      });

      if (updated.count !== 1) {
        throw new AssociationFinalizationConflictError(
          'ASSOCIATION_LIFECYCLE_CONFLICT',
        );
      }

      if (targetStatus === 'ACTIVE') {
        await transaction.associationShare.updateMany({
          where: {
            associationId,
            status: {
              in: ['RESERVED', 'APPROVED'],
            },
          },
          data: {
            status: 'ACTIVE',
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            action: 'ASSOCIATION_ACTIVATED',
            entityType: 'Association',
            entityId: associationId,
            metadata: {
              previousStatus: currentStatus,
              status: 'ACTIVE',
              readiness: {
                isComplete: readiness.isComplete,
                sharesAssigned: readiness.sharesAssigned,
                membersApproved: readiness.membersApproved,
                invitationsResolved: readiness.invitationsResolved,
                turnsAssigned: readiness.turnsAssigned,
                paymentCardsReady: readiness.paymentCardsReady,
                missingItems: readiness.missingItems,
              },
            },
          },
        });

        for (const member of members) {
          await transaction.notification.create({
            data: {
              userId: member.userId,
              module: 'JAM3ETE',
              type: 'ASSOCIATION_UPDATE',
              title: 'Jam3ete activated',
              message:
                'Your Jam3ete has reached its start date and is now active.',
              target: {
                create: {
                  type: 'ASSOCIATION_DETAILS',
                  associationId,
                },
              },
            },
          });
        }
      } else if (targetStatus === 'READY_TO_START') {
        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            action: 'ASSOCIATION_READY_TO_START',
            entityType: 'Association',
            entityId: associationId,
            metadata: {
              previousStatus: currentStatus,
              status: 'READY_TO_START',
              readiness: {
                isComplete: readiness.isComplete,
                sharesAssigned: readiness.sharesAssigned,
                membersApproved: readiness.membersApproved,
                invitationsResolved: readiness.invitationsResolved,
                turnsAssigned: readiness.turnsAssigned,
                paymentCardsReady: readiness.paymentCardsReady,
                missingItems: readiness.missingItems,
              },
            },
          },
        });
      }

      return {
        kind: 'RECONCILED',
        associationId,
        status: targetStatus,
        readiness,
      };
    });
  }

  async getManagement(input: {
    associationId: string;
    actorUserId: string;
  }): Promise<GetAssociationManagementResult> {
    const reconciled = await this.reconcileLifecycle(input.associationId);

    if (reconciled.kind === 'ASSOCIATION_NOT_FOUND') {
      return {
        kind: 'ASSOCIATION_NOT_FOUND',
      };
    }

    const now = new Date();

    const association = await this.prisma.association.findUnique({
      where: {
        id: input.associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        name: true,
        visibility: true,
        status: true,
        totalShares: true,
        startDate: true,

        members: {
          where: {
            status: 'ACTIVE',
          },
          select: {
            id: true,
            userId: true,
          },
        },

        shares: {
          select: {
            id: true,
            memberId: true,
            shareNumber: true,
            status: true,
            receivingTurn: {
              select: {
                turnNumber: true,
              },
            },
          },
        },

        joinRequests: {
          where: {
            status: 'PENDING',
          },
          select: {
            id: true,
          },
        },

        joinCodes: {
          where: {
            usedAt: null,
            OR: [
              {
                expiresAt: null,
              },
              {
                expiresAt: {
                  gt: now,
                },
              },
            ],
          },
          select: {
            id: true,
          },
          take: 1,
        },
      },
    });

    if (!association) {
      return {
        kind: 'ASSOCIATION_NOT_FOUND',
      };
    }

    const actorMember =
      association.ownerId === input.actorUserId
        ? null
        : (association.members.find(
            (member) => member.userId === input.actorUserId,
          ) ?? null);

    const actorRole: AssociationManagementActorRole | null =
      association.ownerId === input.actorUserId
        ? 'OWNER'
        : actorMember !== null
          ? 'MEMBER'
          : null;

    if (actorRole === null) {
      return {
        kind: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
      };
    }

    const filledShares = association.shares.filter(
      (share) =>
        share.memberId !== null &&
        FILLED_SHARE_STATUSES.includes(
          share.status as (typeof FILLED_SHARE_STATUSES)[number],
        ),
    ).length;

    const availableShares = association.shares.filter(
      (share) => share.memberId === null && share.status === 'AVAILABLE',
    ).length;

    const ownedShares: AssociationOwnedShareRecord[] =
      actorRole === 'MEMBER' && actorMember !== null
        ? association.shares
            .filter(
              (share) =>
                share.memberId === actorMember.id &&
                FILLED_SHARE_STATUSES.includes(
                  share.status as (typeof FILLED_SHARE_STATUSES)[number],
                ),
            )
            .map((share) => ({
              shareId: share.id,
              shareNumber: share.shareNumber,
              receivingTurnNumber: share.receivingTurn?.turnNumber ?? null,
            }))
            .sort((left, right) => left.shareNumber - right.shareNumber)
        : [];

    return {
      kind: 'LOADED',
      record: {
        associationId: association.id,
        actorRole,
        displayId: association.displayId,
        name: association.name,
        visibility: association.visibility,
        status: association.status,

        totalShares: association.totalShares,
        filledShares,
        availableShares,

        activeMembersCount: association.members.length,
        pendingJoinRequestsCount: association.joinRequests.length,

        startDate: association.startDate,

        hasUsablePrivateJoinCode: association.joinCodes.length > 0,

        readiness: reconciled.readiness,
        ownedShares,
      },
    };
  }

  async withdrawShares(input: {
    associationId: string;
    actorUserId: string;
    shareIds: string[];
  }): Promise<WithdrawAssociationSharesResult> {
    try {
      return await this.prisma.$transaction(async (transaction) => {
        const associations = await transaction.$queryRaw<LockedAssociation[]>`
              SELECT
                id,
                owner_id AS "ownerId",
                status::text AS status,
                start_date AS "startDate",
                total_shares AS "totalShares"
              FROM associations
              WHERE id = ${input.associationId}::uuid
              FOR UPDATE
            `;

        if (associations.length !== 1) {
          return {
            kind: 'ASSOCIATION_NOT_FOUND',
          };
        }

        const association = associations[0];

        const today = this.startOfUtcDay(new Date());
        const startDate = this.startOfUtcDay(association.startDate);

        if (
          today >= startDate ||
          association.status === 'ACTIVE' ||
          association.status === 'COMPLETED' ||
          association.status === 'SUSPENDED' ||
          association.status === 'CANCELLED'
        ) {
          return {
            kind: 'ASSOCIATION_WITHDRAWAL_NOT_ALLOWED',
          };
        }

        const member = await transaction.associationMember.findFirst({
          where: {
            associationId: input.associationId,
            userId: input.actorUserId,
            role: 'MEMBER',
            status: 'ACTIVE',
          },
          select: {
            id: true,
          },
        });

        if (!member) {
          return {
            kind: 'ASSOCIATION_WITHDRAWAL_FORBIDDEN',
          };
        }

        const selectedShares = await transaction.associationShare.findMany({
          where: {
            id: {
              in: input.shareIds,
            },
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
                id: true,
                turnNumber: true,
              },
            },
          },
          orderBy: {
            shareNumber: 'asc',
          },
        });

        if (selectedShares.length !== input.shareIds.length) {
          return {
            kind: 'ASSOCIATION_SHARE_NOT_OWNED',
          };
        }

        const now = new Date();

        const releasedReceivingTurns = selectedShares
          .flatMap((share) =>
            share.receivingTurn ? [share.receivingTurn.turnNumber] : [],
          )
          .sort((left, right) => left - right);

        await transaction.associationReceivingTurn.updateMany({
          where: {
            shareId: {
              in: selectedShares.map((share) => share.id),
            },
          },
          data: {
            shareId: null,
          },
        });

        const released = await transaction.associationShare.updateMany({
          where: {
            id: {
              in: selectedShares.map((share) => share.id),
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
            releasedAt: now,
          },
        });

        if (released.count !== selectedShares.length) {
          throw new AssociationFinalizationConflictError(
            'ASSOCIATION_WITHDRAWAL_CONFLICT',
          );
        }

        const remainingShares = await transaction.associationShare.count({
          where: {
            associationId: input.associationId,
            memberId: member.id,
            status: {
              in: [...FILLED_SHARE_STATUSES],
            },
          },
        });

        const membershipStatus: 'ACTIVE' | 'WITHDRAWN' =
          remainingShares === 0 ? 'WITHDRAWN' : 'ACTIVE';

        if (remainingShares === 0) {
          const membershipUpdated =
            await transaction.associationMember.updateMany({
              where: {
                id: member.id,
                associationId: input.associationId,
                status: 'ACTIVE',
              },
              data: {
                status: 'WITHDRAWN',
                withdrawnAt: now,
                removedAt: null,
              },
            });

          if (membershipUpdated.count !== 1) {
            throw new AssociationFinalizationConflictError(
              'ASSOCIATION_WITHDRAWAL_CONFLICT',
            );
          }
        }

        let associationStatus = association.status;

        if (
          association.status === 'FULL' ||
          association.status === 'READY_TO_START'
        ) {
          const statusUpdated = await transaction.association.updateMany({
            where: {
              id: input.associationId,
              status: association.status as 'FULL' | 'READY_TO_START',
            },
            data: {
              status: 'OPEN_FOR_JOINING',
            },
          });

          if (statusUpdated.count !== 1) {
            throw new AssociationFinalizationConflictError(
              'ASSOCIATION_WITHDRAWAL_CONFLICT',
            );
          }

          associationStatus = 'OPEN_FOR_JOINING';
        }

        await transaction.notification.create({
          data: {
            userId: association.ownerId,
            module: 'JAM3ETE',
            type: 'ASSOCIATION_UPDATE',
            title: 'Member share withdrawal',
            message:
              'A member withdrew one or more shares before the Jam3ete start date.',
            target: {
              create: {
                type: 'ASSOCIATION_DETAILS',
                associationId: input.associationId,
              },
            },
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.actorUserId,
            action: 'ASSOCIATION_SHARES_WITHDRAWN',
            entityType: 'AssociationMember',
            entityId: member.id,
            metadata: {
              associationId: input.associationId,
              releasedShareIds: selectedShares.map((share) => share.id),
              releasedShareNumbers: selectedShares.map(
                (share) => share.shareNumber,
              ),
              releasedReceivingTurns,
              remainingShares,
              membershipStatus,
            },
          },
        });

        return {
          kind: 'WITHDRAWN',
          associationId: input.associationId,
          associationStatus,
          releasedShareIds: selectedShares.map((share) => share.id),
          releasedShareNumbers: selectedShares.map(
            (share) => share.shareNumber,
          ),
          releasedReceivingTurns,
          remainingShares,
          membershipStatus,
        };
      });
    } catch (error) {
      if (error instanceof AssociationFinalizationConflictError) {
        return {
          kind: 'ASSOCIATION_WITHDRAWAL_CONFLICT',
        };
      }

      throw error;
    }
  }

  async cancelAssociation(input: {
    associationId: string;
    actorUserId: string;
  }): Promise<CancelAssociationResult> {
    try {
      return await this.prisma.$transaction(async (transaction) => {
        const associations = await transaction.$queryRaw<LockedAssociation[]>`
              SELECT
                id,
                owner_id AS "ownerId",
                status::text AS status,
                start_date AS "startDate",
                total_shares AS "totalShares"
              FROM associations
              WHERE id = ${input.associationId}::uuid
              FOR UPDATE
            `;

        if (associations.length !== 1) {
          return {
            kind: 'ASSOCIATION_NOT_FOUND',
          };
        }

        const association = associations[0];

        if (association.ownerId !== input.actorUserId) {
          return {
            kind: 'ASSOCIATION_CANCELLATION_FORBIDDEN',
          };
        }

        const today = this.startOfUtcDay(new Date());
        const startDate = this.startOfUtcDay(association.startDate);

        if (
          today >= startDate ||
          !['DRAFT', 'OPEN_FOR_JOINING', 'FULL', 'READY_TO_START'].includes(
            association.status,
          )
        ) {
          return {
            kind: 'ASSOCIATION_CANCELLATION_NOT_ALLOWED',
          };
        }

        const cancelledAt = new Date();

        const updated = await transaction.association.updateMany({
          where: {
            id: input.associationId,
            ownerId: input.actorUserId,
            status: association.status as
              'DRAFT' | 'OPEN_FOR_JOINING' | 'FULL' | 'READY_TO_START',
          },
          data: {
            status: 'CANCELLED',
            cancelledAt,
          },
        });

        if (updated.count !== 1) {
          throw new AssociationFinalizationConflictError(
            'ASSOCIATION_CANCELLATION_CONFLICT',
          );
        }

        const members = await transaction.associationMember.findMany({
          where: {
            associationId: input.associationId,
            status: 'ACTIVE',
            userId: {
              not: input.actorUserId,
            },
          },
          select: {
            userId: true,
          },
        });

        for (const member of members) {
          await transaction.notification.create({
            data: {
              userId: member.userId,
              module: 'JAM3ETE',
              type: 'ASSOCIATION_UPDATE',
              title: 'Jam3ete cancelled',
              message:
                'The Jam3ete owner cancelled the association before its start date.',
              target: {
                create: {
                  type: 'ASSOCIATION_DETAILS',
                  associationId: input.associationId,
                },
              },
            },
          });
        }

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.actorUserId,
            action: 'ASSOCIATION_CANCELLED',
            entityType: 'Association',
            entityId: input.associationId,
            metadata: {
              previousStatus: association.status,
              status: 'CANCELLED',
              cancelledAt: cancelledAt.toISOString(),
            },
          },
        });

        return {
          kind: 'CANCELLED',
          associationId: input.associationId,
          status: 'CANCELLED',
          cancelledAt,
        };
      });
    } catch (error) {
      if (error instanceof AssociationFinalizationConflictError) {
        return {
          kind: 'ASSOCIATION_CANCELLATION_CONFLICT',
        };
      }

      throw error;
    }
  }

  private startOfUtcDay(value: Date): number {
    return Date.UTC(
      value.getUTCFullYear(),
      value.getUTCMonth(),
      value.getUTCDate(),
    );
  }
}
