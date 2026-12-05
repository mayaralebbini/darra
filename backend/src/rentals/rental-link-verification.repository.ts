import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export type RentalLinkVerificationRequestStatus =
  'PENDING' | 'APPROVED' | 'REJECTED';

export interface RentalLinkVerificationRecord {
  requestId: string;
  status: RentalLinkVerificationRequestStatus;
  requestedAt: Date;

  requester: {
    userId: string;
    username: string;
    fullName: string;
  };

  contractCode: {
    id: string;
    contractId: string;
    available: boolean;
  };

  contract: {
    id: string;
    displayId: string;
    landlordId: string;
    tenantId: string | null;
    status: string;

    latestRevision: {
      id: string;
      revisionNumber: number;
      contractName: string;
      propertyName: string | null;
      propertyCategory: string | null;
      propertySubtype: string | null;
    } | null;
  };
}

export interface RentalTenantVerifiedData {
  requestId: string;
  contractId: string;
  requestStatus: 'APPROVED';
  contractStatus: 'WAITING_FOR_TENANT_REVIEW';

  tenant: {
    userId: string;
    username: string;
    fullName: string;
  };
}

export interface RentalTenantVerificationRejectedData {
  requestId: string;
  contractId: string;
  requestStatus: 'REJECTED';
  contractStatus: 'TENANT_VERIFICATION_REJECTED';
}

export type ApproveRentalLinkRequestResult =
  | {
      kind: 'APPROVED';
      data: RentalTenantVerifiedData;
    }
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'ALREADY_PROCESSED';
    }
  | {
      kind: 'STATE_CONFLICT';
    };

export type RejectRentalLinkRequestResult =
  | {
      kind: 'REJECTED';
      data: RentalTenantVerificationRejectedData;
    }
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'ALREADY_PROCESSED';
    }
  | {
      kind: 'STATE_CONFLICT';
    };

@Injectable()
export class RentalLinkVerificationRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findVerificationRequest(
    requestId: string,
  ): Promise<RentalLinkVerificationRecord | null> {
    const record = await this.prisma.rentalLinkRequest.findUnique({
      where: {
        id: requestId,
      },
      select: {
        id: true,
        status: true,
        requestedAt: true,

        requester: {
          select: {
            id: true,
            username: true,
            fullName: true,
          },
        },

        contractCode: {
          select: {
            id: true,
            contractId: true,
            available: true,
          },
        },

        contract: {
          select: {
            id: true,
            displayId: true,
            landlordId: true,
            tenantId: true,
            status: true,

            revisions: {
              orderBy: {
                revisionNumber: 'desc',
              },
              take: 1,
              select: {
                id: true,
                revisionNumber: true,
                contractName: true,

                property: {
                  select: {
                    name: true,
                    type: true,
                    category: true,
                    subtype: true,
                  },
                },
              },
            },
          },
        },
      },
    });

    if (!record) {
      return null;
    }

    const latestRevision = record.contract.revisions[0] ?? null;

    return {
      requestId: record.id,
      status: record.status,
      requestedAt: record.requestedAt,

      requester: {
        userId: record.requester.id,
        username: record.requester.username,
        fullName: record.requester.fullName,
      },

      contractCode: {
        id: record.contractCode.id,
        contractId: record.contractCode.contractId,
        available: record.contractCode.available,
      },

      contract: {
        id: record.contract.id,
        displayId: record.contract.displayId,
        landlordId: record.contract.landlordId,
        tenantId: record.contract.tenantId,
        status: record.contract.status,

        latestRevision: latestRevision
          ? {
              id: latestRevision.id,
              revisionNumber: latestRevision.revisionNumber,
              contractName: latestRevision.contractName,
              propertyName: latestRevision.property?.name ?? null,
              propertyCategory: latestRevision.property?.category ?? null,
              propertySubtype:
                latestRevision.property?.subtype ??
                latestRevision.property?.type ??
                null,
            }
          : null,
      },
    };
  }

  async approve(input: {
    requestId: string;
    actorUserId: string;
  }): Promise<ApproveRentalLinkRequestResult> {
    const preliminary = await this.prisma.rentalLinkRequest.findUnique({
      where: {
        id: input.requestId,
      },
      select: {
        id: true,
        contractId: true,
        contractCodeId: true,
      },
    });

    if (!preliminary) {
      return {
        kind: 'NOT_FOUND',
      };
    }

    return this.prisma.$transaction(async (transaction) => {
      /*
       * Stable Rental lock order:
       *
       * 1. RentalContract
       * 2. RentalContractCode
       * 3. RentalLinkRequest
       *
       * Batch 7A uses Contract -> Code while submitting a Contract Code.
       * 7D preserves that order before locking the request so concurrent
       * submission/verification paths do not introduce an opposite lock order.
       */

      const lockedContracts = await transaction.$queryRaw<
        Array<{ id: string }>
      >`
        SELECT id
        FROM rental_contracts
        WHERE id = ${preliminary.contractId}::uuid
        FOR UPDATE
      `;

      if (lockedContracts.length !== 1) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      const lockedCodes = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_contract_codes
        WHERE id = ${preliminary.contractCodeId}::uuid
        FOR UPDATE
      `;

      if (lockedCodes.length !== 1) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      const lockedRequests = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_link_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (lockedRequests.length !== 1) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      const contract = await transaction.rentalContract.findUnique({
        where: {
          id: preliminary.contractId,
        },
        select: {
          id: true,
          landlordId: true,
          tenantId: true,
          status: true,
        },
      });

      const contractCode = await transaction.rentalContractCode.findUnique({
        where: {
          id: preliminary.contractCodeId,
        },
        select: {
          id: true,
          contractId: true,
          available: true,
        },
      });

      const request = await transaction.rentalLinkRequest.findUnique({
        where: {
          id: input.requestId,
        },
        select: {
          id: true,
          contractId: true,
          contractCodeId: true,
          requesterUserId: true,
          status: true,
        },
      });

      if (!contract || !request) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      if (!contractCode) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      /*
       * Authorization is checked against the authoritative persisted
       * landlord relationship, never against client-supplied identity.
       */
      if (contract.landlordId !== input.actorUserId) {
        return {
          kind: 'FORBIDDEN' as const,
        };
      }

      /*
       * Same request decided again is different from a contract lifecycle
       * conflict. The client can reload the historical processed request.
       */
      if (request.status !== 'PENDING') {
        return {
          kind: 'ALREADY_PROCESSED' as const,
        };
      }

      /*
       * Revalidate every relationship after obtaining the locks.
       */
      if (
        request.contractId !== contract.id ||
        request.contractCodeId !== contractCode.id ||
        contractCode.contractId !== contract.id
      ) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      /*
       * Successful tenant verification is valid only while this contract is
       * still waiting for its initial tenant verification.
       *
       * We intentionally do NOT attempt to reopen
       * TENANT_VERIFICATION_REJECTED here.
       */
      if (
        contract.status !== 'WAITING_FOR_TENANT_VERIFICATION' ||
        contract.tenantId !== null ||
        !contractCode.available ||
        request.requesterUserId === contract.landlordId
      ) {
        return {
          kind: 'STATE_CONFLICT' as const,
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
            id: true,
            revisionNumber: true,
            contractName: true,

            tenantReview: {
              select: {
                id: true,
              },
            },
          },
        },
      );

      /*
       * WAITING_FOR_TENANT_REVIEW is only valid when there is an
       * authoritative reviewable revision.
       */
      if (!latestRevision || latestRevision.tenantReview !== null) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      const tenant = await transaction.user.findUnique({
        where: {
          id: request.requesterUserId,
        },
        select: {
          id: true,
          username: true,
          fullName: true,
        },
      });

      if (!tenant) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      const now = new Date();

      /*
       * These mutations form ONE business action:
       *
       * - persist tenant link;
       * - consume Contract Code;
       * - approve verification request;
       * - enter tenant-review lifecycle;
       * - create the matching PENDING tenant review;
       * - preserve history/audit;
       * - notify the tenant.
       *
       * Any failure rolls the whole transaction back.
       */

      await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          tenantId: tenant.id,
          tenantLinkedAt: now,
          status: 'WAITING_FOR_TENANT_REVIEW',
        },
      });

      await transaction.rentalContractCode.update({
        where: {
          id: contractCode.id,
        },
        data: {
          available: false,
          unavailableAt: now,
        },
      });

      await transaction.rentalLinkRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'APPROVED',
          decisionByUserId: input.actorUserId,
          rejectionReason: null,
          decidedAt: now,
        },
      });

      await transaction.rentalTenantReview.create({
        data: {
          revisionId: latestRevision.id,
          tenantId: tenant.id,
          status: 'PENDING',
        },
      });

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,
          kind: 'TENANT_LINK',
          title: 'Tenant Verified',
          description: 'The landlord approved the tenant verification request.',
          revisionNumber: latestRevision.revisionNumber,
          occurredAt: now,
        },
      });

      /*
       * A notification target is intentionally not fabricated here.
       *
       * Notification.target is optional. We can attach the typed
       * RENTAL_TENANT_REVIEW target once the Notifications backend wiring is
       * bound to its exact persisted target schema.
       */
      await transaction.notification.create({
        data: {
          userId: tenant.id,
          module: 'RENTALS',
          type: 'RENTAL_CONTRACT_REVIEW',
          title: 'Contract Review Required',
          message: `${latestRevision.contractName} is ready for your review.`,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'RENTAL_TENANT_VERIFIED',
          entityType: 'RentalLinkRequest',
          entityId: request.id,
          metadata: {
            contractId: contract.id,
            tenantUserId: tenant.id,
            revisionNumber: latestRevision.revisionNumber,
          },
        },
      });

      const data: RentalTenantVerifiedData = {
        requestId: request.id,
        contractId: contract.id,
        requestStatus: 'APPROVED',
        contractStatus: 'WAITING_FOR_TENANT_REVIEW',

        tenant: {
          userId: tenant.id,
          username: tenant.username,
          fullName: tenant.fullName,
        },
      };

      return {
        kind: 'APPROVED' as const,
        data,
      };
    });
  }

  async reject(input: {
    requestId: string;
    actorUserId: string;
    reason: string | null;
  }): Promise<RejectRentalLinkRequestResult> {
    const preliminary = await this.prisma.rentalLinkRequest.findUnique({
      where: {
        id: input.requestId,
      },
      select: {
        id: true,
        contractId: true,
        contractCodeId: true,
      },
    });

    if (!preliminary) {
      return {
        kind: 'NOT_FOUND',
      };
    }

    return this.prisma.$transaction(async (transaction) => {
      /*
       * Preserve the same lock order used by approval and Batch 7A:
       *
       * Contract -> Code -> Link Request.
       */

      const lockedContracts = await transaction.$queryRaw<
        Array<{ id: string }>
      >`
        SELECT id
        FROM rental_contracts
        WHERE id = ${preliminary.contractId}::uuid
        FOR UPDATE
      `;

      if (lockedContracts.length !== 1) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      const lockedCodes = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_contract_codes
        WHERE id = ${preliminary.contractCodeId}::uuid
        FOR UPDATE
      `;

      if (lockedCodes.length !== 1) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      const lockedRequests = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_link_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (lockedRequests.length !== 1) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      const contract = await transaction.rentalContract.findUnique({
        where: {
          id: preliminary.contractId,
        },
        select: {
          id: true,
          landlordId: true,
          tenantId: true,
          status: true,
        },
      });

      const contractCode = await transaction.rentalContractCode.findUnique({
        where: {
          id: preliminary.contractCodeId,
        },
        select: {
          id: true,
          contractId: true,
          available: true,
        },
      });

      const request = await transaction.rentalLinkRequest.findUnique({
        where: {
          id: input.requestId,
        },
        select: {
          id: true,
          contractId: true,
          contractCodeId: true,
          requesterUserId: true,
          status: true,
        },
      });

      if (!contract || !request) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      if (!contractCode) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      if (contract.landlordId !== input.actorUserId) {
        return {
          kind: 'FORBIDDEN' as const,
        };
      }

      if (request.status !== 'PENDING') {
        return {
          kind: 'ALREADY_PROCESSED' as const,
        };
      }

      if (
        request.contractId !== contract.id ||
        request.contractCodeId !== contractCode.id ||
        contractCode.contractId !== contract.id
      ) {
        return {
          kind: 'STATE_CONFLICT' as const,
        };
      }

      if (
        contract.status !== 'WAITING_FOR_TENANT_VERIFICATION' ||
        contract.tenantId !== null ||
        !contractCode.available ||
        request.requesterUserId === contract.landlordId
      ) {
        return {
          kind: 'STATE_CONFLICT' as const,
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

      const now = new Date();

      await transaction.rentalLinkRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'REJECTED',
          decisionByUserId: input.actorUserId,
          rejectionReason: input.reason,
          decidedAt: now,
        },
      });

      /*
       * Deliberately do NOT:
       *
       * - link the requester as tenant;
       * - consume the Contract Code;
       * - regenerate the Contract Code;
       * - mark the Contract Code available again;
       * - create a tenant review;
       * - reject/cancel other pending requests.
       *
       * Contract Code reuse/regeneration after rejection remains unresolved.
       */
      await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          status: 'TENANT_VERIFICATION_REJECTED',
        },
      });

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,
          kind: 'STATUS_CHANGE',
          title: 'Tenant Verification Rejected',
          description: 'The landlord rejected the tenant verification request.',
          revisionNumber: latestRevision?.revisionNumber ?? null,
          occurredAt: now,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'RENTAL_TENANT_VERIFICATION_REJECTED',
          entityType: 'RentalLinkRequest',
          entityId: request.id,
          metadata: {
            contractId: contract.id,
            requesterUserId: request.requesterUserId,
            reasonProvided: input.reason !== null,
          },
        },
      });

      const data: RentalTenantVerificationRejectedData = {
        requestId: request.id,
        contractId: contract.id,
        requestStatus: 'REJECTED',
        contractStatus: 'TENANT_VERIFICATION_REJECTED',
      };

      return {
        kind: 'REJECTED' as const,
        data,
      };
    });
  }
}
