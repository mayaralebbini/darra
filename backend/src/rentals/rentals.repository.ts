import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface RentalLinkRequestCreatedData {
  requestId: string;
  status: 'PENDING';
  submittedAt: string;
}

export interface CreateRentalLinkRequestInput {
  userId: string;
  normalizedCode: string;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;
}

export type CreateRentalLinkRequestResult =
  | {
      kind: 'CREATED';
      data: RentalLinkRequestCreatedData;
    }
  | {
      kind: 'REPLAY';
      data: RentalLinkRequestCreatedData;
    }
  | {
      kind: 'IDEMPOTENCY_CONFLICT';
    }
  | {
      kind: 'IDEMPOTENCY_IN_PROGRESS';
    }
  | {
      kind: 'CONTRACT_CODE_NOT_FOUND';
    }
  | {
      kind: 'CONTRACT_CODE_UNAVAILABLE';
    }
  | {
      kind: 'DUPLICATE_RENTAL_LINK_REQUEST';
    };

interface LockedRentalContract {
  id: string;
  landlordId: string;
  tenantId: string | null;
  status: string;
}

interface LockedRentalContractCode {
  id: string;
  contractId: string;
  code: string;
  available: boolean;
}

@Injectable()
export class RentalsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findHomeContracts(userId: string) {
    return this.prisma.rentalContract.findMany({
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
      orderBy: [
        {
          createdAt: 'desc',
        },
        {
          id: 'asc',
        },
      ],
      select: {
        id: true,
        displayId: true,
        landlordId: true,
        tenantId: true,
        status: true,
        createdAt: true,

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

        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          select: {
            revisionNumber: true,
            contractName: true,
            startDate: true,
            endDate: true,
            monthlyRent: true,
            paymentFrequencyMonths: true,
            createdAt: true,

            property: {
              select: {
                name: true,
              },
            },

            tenantReview: {
              select: {
                status: true,
                notes: true,
                decidedAt: true,
                createdAt: true,
                updatedAt: true,
              },
            },
          },
        },

        linkRequests: {
          where: {
            status: 'PENDING',
          },
          orderBy: {
            requestedAt: 'desc',
          },
          select: {
            id: true,
            requesterUserId: true,
            requestedAt: true,
          },
        },

        terminationRequests: {
          where: {
            status: 'PENDING',
          },
          orderBy: {
            requestedAt: 'desc',
          },
          select: {
            id: true,
            requesterUserId: true,
            requestedAt: true,
          },
        },
      },
    });
  }

  async createLinkRequestIdempotently(
    input: CreateRentalLinkRequestInput,
  ): Promise<CreateRentalLinkRequestResult> {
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
          existing.responseCode === 'RENTAL_LINK_REQUEST_CREATED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as RentalLinkRequestCreatedData,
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
              userId: input.userId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
        });
      };

      const codeLookup = await transaction.rentalContractCode.findUnique({
        where: {
          code: input.normalizedCode,
        },
        select: {
          id: true,
          contractId: true,
        },
      });

      if (!codeLookup) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_CODE_NOT_FOUND',
        };
      }

      /*
       * All tenant-link mutations use a stable lock order:
       *
       * 1. Rental contract
       * 2. Rental Contract Code
       *
       * Batch 7D must preserve this order when approving
       * or rejecting a tenant verification request.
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
          WHERE id = ${codeLookup.contractId}::uuid
          FOR UPDATE
        `;

      if (lockedContracts.length !== 1) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_CODE_NOT_FOUND',
        };
      }

      const contract = lockedContracts[0];

      const lockedCodes = await transaction.$queryRaw<
        LockedRentalContractCode[]
      >`
          SELECT
            id,
            contract_id AS "contractId",
            code,
            available
          FROM rental_contract_codes
          WHERE id = ${codeLookup.id}::uuid
          FOR UPDATE
        `;

      if (lockedCodes.length !== 1) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_CODE_UNAVAILABLE',
        };
      }

      const contractCode = lockedCodes[0];

      if (
        contractCode.contractId !== contract.id ||
        contractCode.code.trim() !== input.normalizedCode ||
        !contractCode.available
      ) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_CODE_UNAVAILABLE',
        };
      }

      /*
       * Submit Contract Code is allowed only while the contract
       * is explicitly waiting for tenant verification.
       *
       * TENANT_VERIFICATION_REJECTED is intentionally NOT reopened
       * here because Contract Code reuse/regeneration after rejection
       * remains an unresolved business decision.
       *
       * This endpoint must not silently create that lifecycle rule.
       */
      if (
        contract.landlordId === input.userId ||
        contract.tenantId !== null ||
        contract.status !== 'WAITING_FOR_TENANT_VERIFICATION'
      ) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_CODE_UNAVAILABLE',
        };
      }

      const existingPendingRequest =
        await transaction.rentalLinkRequest.findFirst({
          where: {
            contractId: contract.id,
            requesterUserId: input.userId,
            status: 'PENDING',
          },
          select: {
            id: true,
          },
        });

      if (existingPendingRequest) {
        await releaseIdempotencyClaim();

        return {
          kind: 'DUPLICATE_RENTAL_LINK_REQUEST',
        };
      }

      const now = new Date();

      const linkRequest = await transaction.rentalLinkRequest.create({
        data: {
          contractId: contract.id,
          contractCodeId: contractCode.id,
          requesterUserId: input.userId,
          status: 'PENDING',
        },
        select: {
          id: true,
          status: true,
          requestedAt: true,
        },
      });

      /*
       * Important:
       *
       * Merely submitting the Contract Code does NOT:
       * - link the requester as tenant;
       * - expose protected contract data;
       * - consume the Contract Code;
       * - change the contract lifecycle.
       *
       * Successful tenant verification in Batch 7D owns
       * those authoritative changes.
       */

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.userId,
          action: 'RENTAL_LINK_REQUEST_CREATED',
          entityType: 'RentalLinkRequest',
          entityId: linkRequest.id,
        },
      });

      const responseData: RentalLinkRequestCreatedData = {
        requestId: linkRequest.id,
        status: 'PENDING',
        submittedAt: linkRequest.requestedAt.toISOString(),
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
          responseCode: 'RENTAL_LINK_REQUEST_CREATED',
          responseBody: {
            ...responseData,
          },
          resourceId: linkRequest.id,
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
