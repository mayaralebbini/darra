import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

const FILLED_SHARE_STATUSES = [
  'RESERVED',
  'APPROVED',
  'ACTIVE',
  'COMPLETED',
] as const;

const EDITABLE_ASSOCIATION_STATUSES = [
  'DRAFT',
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
] as const;

export type AssociationScheduleMemberRole = 'OWNER' | 'MEMBER';

export interface AssociationScheduleMemberRecord {
  memberId: string;
  fullName: string;
  role: AssociationScheduleMemberRole;
  sharesCount: number;
  assignedTurnsCount: number;
}

export interface AssociationScheduleTurnRecord {
  turnNumber: number;
  scheduledDate: Date;
  ownerReserved: boolean;
  completedAt: Date | null;
  memberId: string | null;
  memberName: string | null;
  memberRole: AssociationScheduleMemberRole | null;
}

export interface AssociationScheduleRecord {
  associationId: string;
  actorRole: AssociationScheduleMemberRole;
  displayId: string;
  status: string;
  totalShares: number;
  startDate: Date;
  ownerReceivingTurn: number;
  version: number;
  members: AssociationScheduleMemberRecord[];
  turns: AssociationScheduleTurnRecord[];
}

export interface AssociationScheduleAssignmentInput {
  turnNumber: number;
  memberId: string | null;
}

export type GetAssociationScheduleResult =
  | {
      kind: 'LOADED';
      record: AssociationScheduleRecord;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_SCHEDULE_FORBIDDEN';
    }
  | {
      kind: 'ASSOCIATION_SCHEDULE_INCONSISTENT';
    };

export type UpdateAssociationScheduleResult =
  | {
      kind: 'UPDATED';
      associationId: string;
      version: number;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN';
    }
  | {
      kind: 'INVALID_ASSOCIATION_SCHEDULE';
    }
  | {
      kind: 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT';
    }
  | {
      kind: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT';
    }
  | {
      kind: 'OWNER_RESERVED_TURN_REQUIRED';
    }
  | {
      kind: 'MEMBER_TURN_CAPACITY_EXCEEDED';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY';
    };

interface InternalScheduleShare {
  id: string;
  shareNumber: number;
  receivingTurn: {
    associationId: string;
    turnNumber: number;
  } | null;
}

interface InternalScheduleMember {
  id: string;
  userId: string;
  role: AssociationScheduleMemberRole;
  user: {
    fullName: string;
  };
  shares: InternalScheduleShare[];
}

interface InternalScheduleTurn {
  id: string;
  shareId: string | null;
  turnNumber: number;
  scheduledDate: Date;
  ownerReserved: boolean;
  completedAt: Date | null;
}

interface ValidatedScheduleStructure {
  ownerMember: InternalScheduleMember;
  memberById: Map<string, InternalScheduleMember>;
  shareToMember: Map<string, InternalScheduleMember>;
  assignedTurnsByMember: Map<string, number>;
}

interface LockedAssociation {
  id: string;
  ownerId: string;
  status: string;
  totalShares: number;
  ownerReceivingTurn: number;
  scheduleVersion: number;
}

@Injectable()
export class AssociationScheduleRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getManagementSchedule(input: {
    associationId: string;
    actorUserId: string;
  }): Promise<GetAssociationScheduleResult> {
    const association = await this.prisma.association.findUnique({
      where: {
        id: input.associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        status: true,
        totalShares: true,
        startDate: true,
        ownerReceivingTurn: true,
        scheduleVersion: true,

        members: {
          where: {
            status: 'ACTIVE',
          },
          select: {
            id: true,
            userId: true,
            role: true,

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
              orderBy: {
                shareNumber: 'asc',
              },
              select: {
                id: true,
                shareNumber: true,

                receivingTurn: {
                  select: {
                    associationId: true,
                    turnNumber: true,
                  },
                },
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
          },
        },
      },
    });

    if (!association) {
      return {
        kind: 'ASSOCIATION_NOT_FOUND',
      };
    }

    const actorRole: AssociationScheduleMemberRole | null =
      association.ownerId === input.actorUserId
        ? 'OWNER'
        : association.members.some(
              (member) => member.userId === input.actorUserId,
            )
          ? 'MEMBER'
          : null;

    if (actorRole === null) {
      return {
        kind: 'ASSOCIATION_SCHEDULE_FORBIDDEN',
      };
    }

    const structure = validateScheduleStructure({
      associationId: association.id,
      ownerId: association.ownerId,
      totalShares: association.totalShares,
      ownerReceivingTurn: association.ownerReceivingTurn,
      members: association.members,
      turns: association.receivingTurns,
    });

    if (!structure) {
      return {
        kind: 'ASSOCIATION_SCHEDULE_INCONSISTENT',
      };
    }

    const members: AssociationScheduleMemberRecord[] = association.members
      .map((member) => ({
        memberId: member.id,
        fullName: member.user.fullName,
        role: member.role,
        sharesCount: member.shares.length,
        assignedTurnsCount: structure.assignedTurnsByMember.get(member.id) ?? 0,
      }))
      .sort((left, right) => {
        if (left.role === 'OWNER' && right.role !== 'OWNER') {
          return -1;
        }

        if (left.role !== 'OWNER' && right.role === 'OWNER') {
          return 1;
        }

        return left.fullName.localeCompare(right.fullName);
      });

    const turns: AssociationScheduleTurnRecord[] =
      association.receivingTurns.map((turn) => {
        const assignedMember =
          turn.shareId === null
            ? null
            : (structure.shareToMember.get(turn.shareId) ?? null);

        return {
          turnNumber: turn.turnNumber,
          scheduledDate: turn.scheduledDate,
          ownerReserved: turn.ownerReserved,
          completedAt: turn.completedAt,
          memberId: assignedMember?.id ?? null,
          memberName: assignedMember?.user.fullName ?? null,
          memberRole: assignedMember?.role ?? null,
        };
      });

    return {
      kind: 'LOADED',
      record: {
        associationId: association.id,
        actorRole,
        displayId: association.displayId,
        status: association.status,
        totalShares: association.totalShares,
        startDate: association.startDate,
        ownerReceivingTurn: association.ownerReceivingTurn,
        version: association.scheduleVersion,
        members,
        turns,
      },
    };
  }

  async updateManagementSchedule(input: {
    associationId: string;
    actorUserId: string;
    version: number;
    assignments: AssociationScheduleAssignmentInput[];
  }): Promise<UpdateAssociationScheduleResult> {
    return this.prisma.$transaction(async (transaction) => {
      const associations = await transaction.$queryRaw<LockedAssociation[]>`
        SELECT
          id,
          owner_id AS "ownerId",
          status::text AS status,
          total_shares AS "totalShares",
          owner_receiving_turn AS "ownerReceivingTurn",
          schedule_version AS "scheduleVersion"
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
          kind: 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN',
        };
      }

      if (!this.isEditableLifecycle(association.status)) {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
        };
      }

      if (association.scheduleVersion !== input.version) {
        return {
          kind: 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT',
        };
      }

      if (
        input.assignments.length !== association.totalShares ||
        association.totalShares <= 0
      ) {
        return {
          kind: 'INVALID_ASSOCIATION_SCHEDULE',
        };
      }

      const assignmentByTurn = new Map<
        number,
        AssociationScheduleAssignmentInput
      >();

      for (const assignment of input.assignments) {
        if (
          assignment.turnNumber < 1 ||
          assignment.turnNumber > association.totalShares ||
          assignmentByTurn.has(assignment.turnNumber)
        ) {
          return {
            kind: 'INVALID_ASSOCIATION_SCHEDULE',
          };
        }

        assignmentByTurn.set(assignment.turnNumber, assignment);
      }

      for (
        let turnNumber = 1;
        turnNumber <= association.totalShares;
        turnNumber += 1
      ) {
        if (!assignmentByTurn.has(turnNumber)) {
          return {
            kind: 'INVALID_ASSOCIATION_SCHEDULE',
          };
        }
      }

      const members = await transaction.associationMember.findMany({
        where: {
          associationId: input.associationId,
          status: 'ACTIVE',
        },
        select: {
          id: true,
          userId: true,
          role: true,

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
            orderBy: {
              shareNumber: 'asc',
            },
            select: {
              id: true,
              shareNumber: true,

              receivingTurn: {
                select: {
                  associationId: true,
                  turnNumber: true,
                },
              },
            },
          },
        },
      });

      const turns = await transaction.associationReceivingTurn.findMany({
        where: {
          associationId: input.associationId,
        },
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
        },
      });

      const structure = validateScheduleStructure({
        associationId: input.associationId,
        ownerId: association.ownerId,
        totalShares: association.totalShares,
        ownerReceivingTurn: association.ownerReceivingTurn,
        members,
        turns,
      });

      if (!structure) {
        return {
          kind: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT',
        };
      }

      const ownerAssignment = assignmentByTurn.get(
        association.ownerReceivingTurn,
      );

      if (
        !ownerAssignment ||
        ownerAssignment.memberId !== structure.ownerMember.id
      ) {
        return {
          kind: 'OWNER_RESERVED_TURN_REQUIRED',
        };
      }

      const requestedAssignmentCount = new Map<string, number>();

      for (const assignment of input.assignments) {
        if (assignment.memberId === null) {
          continue;
        }

        const member = structure.memberById.get(assignment.memberId);

        if (!member) {
          return {
            kind: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT',
          };
        }

        requestedAssignmentCount.set(
          member.id,
          (requestedAssignmentCount.get(member.id) ?? 0) + 1,
        );
      }

      for (const [memberId, assignmentCount] of requestedAssignmentCount) {
        const member = structure.memberById.get(memberId);

        if (!member || assignmentCount > member.shares.length) {
          return {
            kind: 'MEMBER_TURN_CAPACITY_EXCEEDED',
          };
        }
      }

      const ownerReservedTurn = turns.find((turn) => turn.ownerReserved);

      if (!ownerReservedTurn?.shareId) {
        return {
          kind: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT',
        };
      }

      const usedShareIds = new Set<string>([ownerReservedTurn.shareId]);

      const selectedShareByTurn = new Map<number, string | null>([
        [association.ownerReceivingTurn, ownerReservedTurn.shareId],
      ]);

      for (const turn of turns) {
        if (turn.turnNumber === association.ownerReceivingTurn) {
          continue;
        }

        const assignment = assignmentByTurn.get(turn.turnNumber);

        if (!assignment) {
          return {
            kind: 'INVALID_ASSOCIATION_SCHEDULE',
          };
        }

        if (assignment.memberId === null) {
          selectedShareByTurn.set(turn.turnNumber, null);
          continue;
        }

        const member = structure.memberById.get(assignment.memberId);

        if (!member) {
          return {
            kind: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT',
          };
        }

        let selectedShareId: string | null = null;

        if (
          turn.shareId !== null &&
          !usedShareIds.has(turn.shareId) &&
          structure.shareToMember.get(turn.shareId)?.id === member.id
        ) {
          selectedShareId = turn.shareId;
        }

        if (selectedShareId === null) {
          const availableMemberShare = member.shares.find(
            (share) => !usedShareIds.has(share.id),
          );

          selectedShareId = availableMemberShare?.id ?? null;
        }

        if (selectedShareId === null) {
          return {
            kind: 'MEMBER_TURN_CAPACITY_EXCEEDED',
          };
        }

        usedShareIds.add(selectedShareId);
        selectedShareByTurn.set(turn.turnNumber, selectedShareId);
      }

      await transaction.associationReceivingTurn.updateMany({
        where: {
          associationId: input.associationId,
          ownerReserved: false,
        },
        data: {
          shareId: null,
        },
      });

      for (const turn of turns) {
        if (turn.turnNumber === association.ownerReceivingTurn) {
          continue;
        }

        const shareId = selectedShareByTurn.get(turn.turnNumber) ?? null;

        if (shareId === null) {
          continue;
        }

        await transaction.associationReceivingTurn.update({
          where: {
            id: turn.id,
          },
          data: {
            shareId,
          },
        });
      }

      const updatedAssociation = await transaction.association.update({
        where: {
          id: input.associationId,
        },
        data: {
          scheduleVersion: {
            increment: 1,
          },
        },
        select: {
          id: true,
          scheduleVersion: true,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'ASSOCIATION_SCHEDULE_UPDATED',
          entityType: 'Association',
          entityId: input.associationId,
        },
      });

      return {
        kind: 'UPDATED',
        associationId: updatedAssociation.id,
        version: updatedAssociation.scheduleVersion,
      };
    });
  }

  private isEditableLifecycle(status: string): boolean {
    return EDITABLE_ASSOCIATION_STATUSES.some(
      (editableStatus) => editableStatus === status,
    );
  }
}

function validateScheduleStructure(input: {
  associationId: string;
  ownerId: string;
  totalShares: number;
  ownerReceivingTurn: number;
  members: InternalScheduleMember[];
  turns: InternalScheduleTurn[];
}): ValidatedScheduleStructure | null {
  if (
    input.totalShares <= 0 ||
    input.ownerReceivingTurn < 1 ||
    input.ownerReceivingTurn > input.totalShares ||
    input.turns.length !== input.totalShares
  ) {
    return null;
  }

  for (let index = 0; index < input.turns.length; index += 1) {
    if (input.turns[index].turnNumber !== index + 1) {
      return null;
    }
  }

  const ownerMembers = input.members.filter(
    (member) => member.role === 'OWNER' && member.userId === input.ownerId,
  );

  if (ownerMembers.length !== 1) {
    return null;
  }

  const ownerMember = ownerMembers[0];

  const memberById = new Map<string, InternalScheduleMember>();
  const shareToMember = new Map<string, InternalScheduleMember>();

  for (const member of input.members) {
    if (memberById.has(member.id) || member.shares.length === 0) {
      return null;
    }

    memberById.set(member.id, member);

    for (const share of member.shares) {
      if (shareToMember.has(share.id)) {
        return null;
      }

      if (
        share.receivingTurn !== null &&
        share.receivingTurn.associationId !== input.associationId
      ) {
        return null;
      }

      shareToMember.set(share.id, member);
    }
  }

  if (ownerMember.shares.length === 0) {
    return null;
  }

  const reservedTurns = input.turns.filter((turn) => turn.ownerReserved);

  if (
    reservedTurns.length !== 1 ||
    reservedTurns[0].turnNumber !== input.ownerReceivingTurn ||
    reservedTurns[0].shareId === null
  ) {
    return null;
  }

  const reservedShareMember = shareToMember.get(reservedTurns[0].shareId);

  if (!reservedShareMember || reservedShareMember.id !== ownerMember.id) {
    return null;
  }

  const seenAssignedShares = new Set<string>();
  const assignedTurnsByMember = new Map<string, number>();

  for (const turn of input.turns) {
    if (turn.shareId === null) {
      continue;
    }

    if (seenAssignedShares.has(turn.shareId)) {
      return null;
    }

    seenAssignedShares.add(turn.shareId);

    const member = shareToMember.get(turn.shareId);

    if (!member) {
      return null;
    }

    assignedTurnsByMember.set(
      member.id,
      (assignedTurnsByMember.get(member.id) ?? 0) + 1,
    );
  }

  for (const member of input.members) {
    const assignedTurns = assignedTurnsByMember.get(member.id) ?? 0;

    if (assignedTurns > member.shares.length) {
      return null;
    }

    for (const share of member.shares) {
      if (share.receivingTurn === null) {
        continue;
      }

      const relatedTurn = input.turns.find(
        (turn) => turn.turnNumber === share.receivingTurn?.turnNumber,
      );

      if (!relatedTurn || relatedTurn.shareId !== share.id) {
        return null;
      }
    }
  }

  return {
    ownerMember,
    memberById,
    shareToMember,
    assignedTurnsByMember,
  };
}
