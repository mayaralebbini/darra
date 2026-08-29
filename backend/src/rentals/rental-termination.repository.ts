import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface RentalTerminationRequestCreatedData {
  requestId: string;
  contractId: string;
  status: 'PENDING';
  contractStatus: 'TERMINATION_REQUESTED';
  requestedByRole: 'LANDLORD' | 'TENANT';
  requestedAt: string;
}

export interface CreateRentalTerminationRequestInput {
  contractId: string;
  actorUserId: string;
  reason: string;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;
}

export type CreateRentalTerminationRequestResult =
  | {
      kind: 'CREATED';
      data: RentalTerminationRequestCreatedData;
    }
  | {
      kind: 'REPLAY';
      data: RentalTerminationRequestCreatedData;
    }
  | {
      kind: 'IDEMPOTENCY_CONFLICT';
    }
  | {
      kind: 'IDEMPOTENCY_IN_PROGRESS';
    }
  | {
      kind: 'CONTRACT_NOT_FOUND';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'ALREADY_PENDING';
    }
  | {
      kind: 'STATE_CONFLICT';
    }
  | {
      kind: 'UNAVAILABLE';
    };

export interface RentalTerminationDecisionInput {
  requestId: string;
  actorUserId: string;
  decision: 'APPROVE' | 'REJECT';
  decisionNote: string | null;
}

export interface RentalTerminationApprovedData {
  requestId: string;
  contractId: string;
  requestStatus: 'APPROVED';
  contractStatus: 'TERMINATED';
  effectiveAt: string;
}

export interface RentalTerminationRejectedData {
  requestId: string;
  contractId: string;
  requestStatus: 'REJECTED';
  contractStatus: 'TERMINATION_REJECTED';
  decidedAt: string;
}

export type RentalTerminationDecisionResult =
  | {
      kind: 'APPROVED';
      data: RentalTerminationApprovedData;
    }
  | {
      kind: 'REJECTED';
      data: RentalTerminationRejectedData;
    }
  | {
      kind: 'REQUEST_NOT_FOUND';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'ALREADY_DECIDED';
    }
  | {
      kind: 'STATE_CONFLICT';
    }
  | {
      kind: 'UNAVAILABLE';
    };

interface LockedRentalContract {
  id: string;
  landlordId: string;
  tenantId: string | null;
  status: string;
}

interface LockedRow {
  id: string;
}

@Injectable()
export class RentalTerminationRepository {
  constructor(private readonly prisma: PrismaService) {}

  findTerminationRequestForContract(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        landlordId: true,
        tenantId: true,
        status: true,

        landlord: {
          select: {
            id: true,
            fullName: true,
          },
        },

        tenant: {
          select: {
            id: true,
            fullName: true,
          },
        },

        terminationRequests: {
          orderBy: [
            {
              requestedAt: 'desc',
            },
            {
              createdAt: 'desc',
            },
            {
              id: 'asc',
            },
          ],
          take: 1,
          select: {
            id: true,
            contractId: true,
            requesterUserId: true,
            requesterRole: true,
            reason: true,
            status: true,
            decisionByUserId: true,
            decisionNote: true,
            requestedAt: true,
            decidedAt: true,
            effectiveAt: true,

            requester: {
              select: {
                id: true,
                fullName: true,
              },
            },
          },
        },
      },
    });
  }

  async createIdempotently(
    input: CreateRentalTerminationRequestInput,
  ): Promise<CreateRentalTerminationRequestResult> {
    return this.prisma.$transaction(async (transaction) => {
      const idempotencyClaim = await transaction.idempotencyRecord.createMany({
        data: {
          userId: input.actorUserId,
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
              userId: input.actorUserId,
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
          existing.responseCode === 'RENTAL_TERMINATION_REQUEST_CREATED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as RentalTerminationRequestCreatedData,
          };
        }

        return {
          kind: 'IDEMPOTENCY_IN_PROGRESS',
        };
      }

      const releaseIdempotencyClaim = async (): Promise<void> => {
        await transaction.idempotencyRecord.delete({
          where: {
            userId_scope_keyHash: {
              userId: input.actorUserId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
        });
      };

      /*
       * Rental termination mutations use RentalContract as the
       * authoritative lifecycle lock.
       *
       * All state checks below happen after this row lock.
       */
      const lockedContracts = await transaction.$queryRaw<
        LockedRentalContract[]
      >`
        SELECT
          id,
          landlord_id AS "landlordId",
          tenant_id AS "tenantId",
          status::text AS status
        FROM rental_contracts
        WHERE id = ${input.contractId}::uuid
        FOR UPDATE
      `;

      if (lockedContracts.length !== 1) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_NOT_FOUND',
        };
      }

      const contract = lockedContracts[0];

      const actorIsLandlord = contract.landlordId === input.actorUserId;

      const actorIsTenant =
        contract.tenantId !== null && contract.tenantId === input.actorUserId;

      if (!actorIsLandlord && !actorIsTenant) {
        await releaseIdempotencyClaim();

        return {
          kind: 'FORBIDDEN',
        };
      }

      if (contract.tenantId === null) {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const pendingRequests =
        await transaction.rentalTerminationRequest.findMany({
          where: {
            contractId: contract.id,
            status: 'PENDING',
          },
          orderBy: {
            requestedAt: 'desc',
          },
          take: 2,
          select: {
            id: true,
          },
        });

      /*
       * A correctly persisted pending termination request owns the
       * TERMINATION_REQUESTED lifecycle state.
       *
       * A second create attempt with a different Idempotency-Key must
       * not create another request.
       */
      if (contract.status === 'TERMINATION_REQUESTED') {
        await releaseIdempotencyClaim();

        if (pendingRequests.length === 1) {
          return {
            kind: 'ALREADY_PENDING',
          };
        }

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      /*
       * The approved first termination entry point is ACTIVE only.
       *
       * TERMINATION_REJECTED is intentionally not reopened here.
       * Future eligibility after a rejection remains an explicit
       * backend/business-policy decision.
       */
      if (contract.status !== 'ACTIVE') {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      /*
       * ACTIVE must never coexist with a pending termination request.
       * Treat that combination as corrupted lifecycle state rather
       * than silently creating or reusing a request.
       */
      if (pendingRequests.length !== 0) {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const latestRevision = await transaction.rentalContractRevision.findFirst(
        {
          where: {
            contractId: contract.id,
          },
          orderBy: {
            revisionNumber: 'desc',
          },
          select: {
            revisionNumber: true,
          },
        },
      );

      if (latestRevision === null) {
        await releaseIdempotencyClaim();

        return {
          kind: 'UNAVAILABLE',
        };
      }

      const requesterRole: 'LANDLORD' | 'TENANT' = actorIsLandlord
        ? 'LANDLORD'
        : 'TENANT';

      const otherPartyUserId =
        requesterRole === 'LANDLORD' ? contract.tenantId : contract.landlordId;

      if (otherPartyUserId === null) {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const now = new Date();

      /*
       * A request does not terminate the contract.
       *
       * TERMINATION_REQUESTED is an active/pending mutual-decision
       * lifecycle state. Financial history is not rewritten here.
       */
      await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          status: 'TERMINATION_REQUESTED',
        },
      });

      const request = await transaction.rentalTerminationRequest.create({
        data: {
          contractId: contract.id,
          requesterUserId: input.actorUserId,
          requesterRole,
          reason: input.reason,
          status: 'PENDING',
          requestedAt: now,
        },
        select: {
          id: true,
          status: true,
          requestedAt: true,
        },
      });

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,
          kind: 'TERMINATION',
          title: 'Termination Requested',
          description:
            requesterRole === 'LANDLORD'
              ? 'The landlord submitted a mutual contract termination request.'
              : 'The tenant submitted a mutual contract termination request.',
          revisionNumber: latestRevision.revisionNumber,
          occurredAt: now,
        },
      });

      await transaction.notification.create({
        data: {
          userId: otherPartyUserId,
          module: 'RENTALS',
          type: 'RENTAL_TERMINATION_REQUESTED',
          title: 'Rental termination request',
          message: 'A mutual rental termination request requires your review.',
          target: {
            create: {
              type: 'RENTAL_TERMINATION_REVIEW',
              rentalContractId: contract.id,
              rentalTerminationRequestId: request.id,
            },
          },
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'RENTAL_TERMINATION_REQUEST_CREATED',
          entityType: 'RentalTerminationRequest',
          entityId: request.id,
          metadata: {
            contractId: contract.id,
            requesterRole,
          },
        },
      });

      const responseData: RentalTerminationRequestCreatedData = {
        requestId: request.id,
        contractId: contract.id,
        status: 'PENDING',
        contractStatus: 'TERMINATION_REQUESTED',
        requestedByRole: requesterRole,
        requestedAt: request.requestedAt.toISOString(),
      };

      await transaction.idempotencyRecord.update({
        where: {
          userId_scope_keyHash: {
            userId: input.actorUserId,
            scope: input.idempotencyScope,
            keyHash: input.idempotencyKeyHash,
          },
        },
        data: {
          status: 'COMPLETED',
          responseStatusCode: 201,
          responseCode: 'RENTAL_TERMINATION_REQUEST_CREATED',
          responseBody: {
            ...responseData,
          },
          resourceId: request.id,
          completedAt: now,
        },
      });

      return {
        kind: 'CREATED',
        data: responseData,
      };
    });
  }

  async decide(
    input: RentalTerminationDecisionInput,
  ): Promise<RentalTerminationDecisionResult> {
    return this.prisma.$transaction(async (transaction) => {
      /*
       * First resolve the parent Contract ID without making a
       * business decision. The authoritative lock order is then:
       *
       * 1. RentalContract
       * 2. RentalTerminationRequest
       *
       * This keeps concurrent Approve / Reject decisions serialized.
       */
      const requestLookup =
        await transaction.rentalTerminationRequest.findUnique({
          where: {
            id: input.requestId,
          },
          select: {
            contractId: true,
          },
        });

      if (requestLookup === null) {
        return {
          kind: 'REQUEST_NOT_FOUND',
        };
      }

      const lockedContracts = await transaction.$queryRaw<LockedRow[]>`
        SELECT id
        FROM rental_contracts
        WHERE id = ${requestLookup.contractId}::uuid
        FOR UPDATE
      `;

      if (lockedContracts.length !== 1) {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const lockedRequests = await transaction.$queryRaw<LockedRow[]>`
        SELECT id
        FROM rental_termination_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (lockedRequests.length !== 1) {
        return {
          kind: 'REQUEST_NOT_FOUND',
        };
      }

      const request = await transaction.rentalTerminationRequest.findUnique({
        where: {
          id: input.requestId,
        },
        select: {
          id: true,
          contractId: true,
          requesterUserId: true,
          requesterRole: true,
          reason: true,
          status: true,
          requestedAt: true,
          decisionByUserId: true,
          decisionNote: true,
          decidedAt: true,
          effectiveAt: true,

          contract: {
            select: {
              id: true,
              landlordId: true,
              tenantId: true,
              status: true,

              revisions: {
                orderBy: {
                  revisionNumber: 'desc',
                },
                take: 1,
                select: {
                  revisionNumber: true,
                },
              },
            },
          },
        },
      });

      if (request === null) {
        return {
          kind: 'REQUEST_NOT_FOUND',
        };
      }

      const contract = request.contract;

      const actorIsLandlord = contract.landlordId === input.actorUserId;

      const actorIsTenant =
        contract.tenantId !== null && contract.tenantId === input.actorUserId;

      if (!actorIsLandlord && !actorIsTenant) {
        return {
          kind: 'FORBIDDEN',
        };
      }

      if (contract.tenantId === null) {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const expectedRequesterRole =
        request.requesterUserId === contract.landlordId
          ? 'LANDLORD'
          : request.requesterUserId === contract.tenantId
            ? 'TENANT'
            : null;

      if (
        expectedRequesterRole === null ||
        expectedRequesterRole !== request.requesterRole
      ) {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      /*
       * The requester may read their request but can never make
       * the second-party decision.
       */
      if (request.requesterUserId === input.actorUserId) {
        return {
          kind: 'FORBIDDEN',
        };
      }

      if (request.status !== 'PENDING') {
        return {
          kind: 'ALREADY_DECIDED',
        };
      }

      if (contract.status !== 'TERMINATION_REQUESTED') {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      if (
        request.decisionByUserId !== null ||
        request.decisionNote !== null ||
        request.decidedAt !== null ||
        request.effectiveAt !== null
      ) {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const pendingRequests =
        await transaction.rentalTerminationRequest.findMany({
          where: {
            contractId: contract.id,
            status: 'PENDING',
          },
          orderBy: {
            requestedAt: 'desc',
          },
          take: 2,
          select: {
            id: true,
          },
        });

      if (
        pendingRequests.length !== 1 ||
        pendingRequests[0].id !== request.id
      ) {
        return {
          kind: 'STATE_CONFLICT',
        };
      }

      const latestRevision = contract.revisions[0];

      if (latestRevision === undefined) {
        return {
          kind: 'UNAVAILABLE',
        };
      }

      const now = new Date();

      if (input.decision === 'APPROVE') {
        /*
         * The backend owns effectiveAt.
         *
         * Approval time and effective termination time are the same
         * authoritative transaction timestamp in the approved flow.
         */
        await transaction.rentalTerminationRequest.update({
          where: {
            id: request.id,
          },
          data: {
            status: 'APPROVED',
            decisionByUserId: input.actorUserId,
            decisionNote: null,
            decidedAt: now,
            effectiveAt: now,
          },
        });

        await transaction.rentalContract.update({
          where: {
            id: contract.id,
          },
          data: {
            status: 'TERMINATED',
            terminatedAt: now,
          },
        });

        await transaction.rentalContractHistoryEvent.create({
          data: {
            contractId: contract.id,
            kind: 'TERMINATION',
            title: 'Contract Terminated',
            description:
              'Mutual contract termination was approved. The contract is now terminated.',
            revisionNumber: latestRevision.revisionNumber,
            occurredAt: now,
          },
        });

        await transaction.notification.create({
          data: {
            userId: request.requesterUserId,
            module: 'RENTALS',
            type: 'RENTAL_TERMINATION_UPDATED',
            title: 'Rental termination approved',
            message: 'Your mutual rental termination request was approved.',
            target: {
              create: {
                type: 'RENTAL_DETAILS',
                rentalContractId: contract.id,
              },
            },
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.actorUserId,
            action: 'RENTAL_TERMINATION_APPROVED',
            entityType: 'RentalTerminationRequest',
            entityId: request.id,
            metadata: {
              contractId: contract.id,
              requesterUserId: request.requesterUserId,
              effectiveAt: now.toISOString(),
            },
          },
        });

        return {
          kind: 'APPROVED',
          data: {
            requestId: request.id,
            contractId: contract.id,
            requestStatus: 'APPROVED',
            contractStatus: 'TERMINATED',
            effectiveAt: now.toISOString(),
          },
        };
      }

      /*
       * Rejection does not terminate the contract.
       *
       * TERMINATION_REJECTED is intentionally retained as the
       * authoritative lifecycle state. It must not be interpreted as
       * TERMINATED, and this batch does not silently reopen a new
       * termination-request eligibility rule.
       */
      await transaction.rentalTerminationRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'REJECTED',
          decisionByUserId: input.actorUserId,
          decisionNote: input.decisionNote,
          decidedAt: now,
          effectiveAt: null,
        },
      });

      await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          status: 'TERMINATION_REJECTED',
        },
      });

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,
          kind: 'TERMINATION',
          title: 'Termination Rejected',
          description:
            'The mutual termination request was rejected. The rental contract continues.',
          revisionNumber: latestRevision.revisionNumber,
          occurredAt: now,
        },
      });

      await transaction.notification.create({
        data: {
          userId: request.requesterUserId,
          module: 'RENTALS',
          type: 'RENTAL_TERMINATION_UPDATED',
          title: 'Rental termination rejected',
          message: 'Your mutual rental termination request was rejected.',
          target: {
            create: {
              type: 'RENTAL_DETAILS',
              rentalContractId: contract.id,
            },
          },
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'RENTAL_TERMINATION_REJECTED',
          entityType: 'RentalTerminationRequest',
          entityId: request.id,
          metadata: {
            contractId: contract.id,
            requesterUserId: request.requesterUserId,
            hasDecisionNote: input.decisionNote !== null,
          },
        },
      });

      return {
        kind: 'REJECTED',
        data: {
          requestId: request.id,
          contractId: contract.id,
          requestStatus: 'REJECTED',
          contractStatus: 'TERMINATION_REJECTED',
          decidedAt: now.toISOString(),
        },
      };
    });
  }
}
