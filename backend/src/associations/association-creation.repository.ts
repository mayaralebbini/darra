import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface AssociationCreatedData {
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

export interface InitialReceivingTurnInput {
  turnNumber: number;
  scheduledDate: Date;
}

export interface CreateAssociationTransactionInput {
  userId: string;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;

  associationId: string;
  displayId: string;
  ownerMemberId: string;
  ownerShareId: string;

  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';

  monthlyReceivingAmountDb: string;
  monthlyReceivingAmountResponse: number;

  monthlyContributionDb: string;
  monthlyContributionResponse: number;

  totalShares: number;
  startDate: Date;
  startDateResponse: string;
  ownerReceivingTurn: number;

  description: string;
  conditions: string;

  privateJoinCode: string | null;
  schedule: InitialReceivingTurnInput[];
}

export type CreateAssociationTransactionResult =
  | {
      kind: 'CREATED';
      data: AssociationCreatedData;
    }
  | {
      kind: 'REPLAY';
      data: AssociationCreatedData;
    }
  | {
      kind: 'IDEMPOTENCY_CONFLICT';
    }
  | {
      kind: 'IDEMPOTENCY_IN_PROGRESS';
    }
  | {
      kind: 'FORBIDDEN';
    };

@Injectable()
export class AssociationCreationRepository {
  constructor(private readonly prisma: PrismaService) {}

  async createIdempotently(
    input: CreateAssociationTransactionInput,
  ): Promise<CreateAssociationTransactionResult> {
    return this.prisma.$transaction(async (transaction) => {
      const idempotencyClaim = await transaction.idempotencyRecord.createMany({
        data: {
          userId: input.userId,
          scope: input.idempotencyScope,
          keyHash: input.idempotencyKeyHash,
          requestHash: input.requestHash,
          status: 'PROCESSING',
          expiresAt: input.idempotencyExpiresAt,
        },
        skipDuplicates: true,
      });

      if (idempotencyClaim.count === 0) {
        const existing = await transaction.idempotencyRecord.findUniqueOrThrow({
          where: {
            userId_scope_keyHash: {
              userId: input.userId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
          select: {
            requestHash: true,
            status: true,
            responseCode: true,
            responseBody: true,
          },
        });

        if (existing.requestHash !== input.requestHash) {
          return {
            kind: 'IDEMPOTENCY_CONFLICT',
          };
        }

        if (
          existing.status === 'COMPLETED' &&
          existing.responseCode === 'ASSOCIATION_CREATED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as AssociationCreatedData,
          };
        }

        return {
          kind: 'IDEMPOTENCY_IN_PROGRESS',
        };
      }

      const lockedUsers = await transaction.$queryRaw<
        Array<{
          id: string;
          status: string;
        }>
      >`
        SELECT id, status::text AS status
        FROM users
        WHERE id = ${input.userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (lockedUsers.length !== 1 || lockedUsers[0].status !== 'ACTIVE') {
        await transaction.idempotencyRecord.delete({
          where: {
            userId_scope_keyHash: {
              userId: input.userId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
        });

        return {
          kind: 'FORBIDDEN',
        };
      }
      const now = new Date();

      const association = await transaction.association.create({
        data: {
          id: input.associationId,
          displayId: input.displayId,
          ownerId: input.userId,
          name: input.name,
          visibility: input.visibility,
          status: 'OPEN_FOR_JOINING',
          monthlyReceivingAmount: input.monthlyReceivingAmountDb,
          monthlyContributionPerShare: input.monthlyContributionDb,
          totalShares: input.totalShares,
          startDate: input.startDate,
          ownerReceivingTurn: input.ownerReceivingTurn,
          description: input.description,
          conditions: input.conditions,
          scheduleVersion: 1,
        },
        select: {
          id: true,
          displayId: true,
          name: true,
          visibility: true,
          status: true,
          createdAt: true,
        },
      });

      await transaction.associationMember.create({
        data: {
          id: input.ownerMemberId,
          associationId: input.associationId,
          userId: input.userId,
          role: 'OWNER',
          status: 'ACTIVE',
          joinedAt: now,
        },
      });

      await transaction.associationShare.create({
        data: {
          id: input.ownerShareId,
          associationId: input.associationId,
          memberId: input.ownerMemberId,
          shareNumber: 1,
          status: 'APPROVED',
          assignedAt: now,
        },
      });

      const remainingShares = Array.from(
        {
          length: input.totalShares - 1,
        },
        (_, index) => ({
          associationId: input.associationId,
          memberId: null,
          shareNumber: index + 2,
          status: 'AVAILABLE' as const,
        }),
      );

      await transaction.associationShare.createMany({
        data: remainingShares,
      });

      await transaction.associationReceivingTurn.createMany({
        data: input.schedule.map((turn) => ({
          associationId: input.associationId,
          shareId:
            turn.turnNumber === input.ownerReceivingTurn
              ? input.ownerShareId
              : null,
          turnNumber: turn.turnNumber,
          scheduledDate: turn.scheduledDate,
          ownerReserved: turn.turnNumber === input.ownerReceivingTurn,
        })),
      });

      if (input.privateJoinCode !== null) {
        await transaction.associationJoinCode.create({
          data: {
            associationId: input.associationId,
            code: input.privateJoinCode,
          },
        });
      }

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.userId,
          action: 'ASSOCIATION_CREATED',
          entityType: 'Association',
          entityId: input.associationId,
        },
      });

      const responseData: AssociationCreatedData = {
        associationId: association.id,
        displayId: association.displayId,
        name: association.name,
        visibility: association.visibility,
        status: 'OPEN_FOR_JOINING',

        monthlyReceivingAmount: input.monthlyReceivingAmountResponse,

        monthlyContributionPerShare: input.monthlyContributionResponse,

        totalShares: input.totalShares,
        monthlyCycles: input.totalShares,

        filledShares: 1,
        availableShares: input.totalShares - 1,

        ownerReceivingTurn: input.ownerReceivingTurn,

        startDate: input.startDateResponse,

        createdAt: association.createdAt.toISOString(),

        privateAccess:
          input.privateJoinCode === null
            ? null
            : {
                joinCode: input.privateJoinCode,
                joinCodeAvailable: true,
                invitationsAvailable: true,
              },
      };

      await transaction.idempotencyRecord.update({
        where: {
          userId_scope_keyHash: {
            userId: input.userId,
            scope: input.idempotencyScope,
            keyHash: input.idempotencyKeyHash,
          },
        },
        data: {
          status: 'COMPLETED',
          responseStatusCode: 201,
          responseCode: 'ASSOCIATION_CREATED',
          responseBody: {
            ...responseData,
          },
          resourceId: input.associationId,
          completedAt: now,
        },
      });

      return {
        kind: 'CREATED',
        data: responseData,
      };
    });
  }
}
