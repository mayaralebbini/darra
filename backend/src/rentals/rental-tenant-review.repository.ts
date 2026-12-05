import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import { RENTAL_ATTACHMENT_VIEW_SELECT } from './rental-contract-attachment.policy';

export interface RentalTenantReviewApprovedData {
  contractId: string;
  status: 'APPROVED';
  revisionNumber: number;
  approvedAt: string;
}

export interface RentalTenantReviewReturnedData {
  contractId: string;
  status: 'RETURNED_WITH_NOTES';
  revisionNumber: number;
  returnedAt: string;
}

export interface DecideRentalTenantReviewInput {
  contractId: string;
  actorUserId: string;
  revisionNumber: number;
  decision: 'APPROVE' | 'RETURN';
  notes: string | null;
  /**
   * Tenant confirmed holding a valid driving license (approval only).
   * Required to approve a VEHICLE revision; no license number is stored.
   */
  drivingLicenseConfirmed?: boolean;
}

export type RentalTenantReviewDecisionResult =
  | {
      kind: 'APPROVED';
      data: RentalTenantReviewApprovedData;
    }
  | {
      kind: 'RETURNED';
      data: RentalTenantReviewReturnedData;
    }
  | {
      kind: 'CONTRACT_NOT_FOUND';
    }
  | {
      kind: 'REVIEW_FORBIDDEN';
    }
  | {
      kind: 'REVIEW_ALREADY_PROCESSED';
    }
  | {
      kind: 'REVISION_CONFLICT';
    }
  | {
      kind: 'CONTRACT_STATE_CONFLICT';
    }
  | {
      kind: 'DECISION_UNAVAILABLE';
    }
  | {
      kind: 'DRIVING_LICENSE_CONFIRMATION_REQUIRED';
    };

interface LockedRentalReviewContract {
  id: string;
  tenantId: string | null;
  status: string;
}

interface LockedRentalReviewRevision {
  id: string;
  revisionNumber: number;
  category: string | null;
}

interface LockedRentalTenantReview {
  id: string;
  tenantId: string;
  status: string;
}

@Injectable()
export class RentalTenantReviewRepository {
  constructor(private readonly prisma: PrismaService) {}

  findTenantReview(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        displayId: true,
        landlordId: true,
        tenantId: true,
        status: true,
        approvedAt: true,
        createdAt: true,
        updatedAt: true,

        landlord: {
          select: {
            id: true,
            fullName: true,
          },
        },

        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          select: {
            id: true,
            revisionNumber: true,
            contractName: true,

            startDate: true,
            endDate: true,

            monthlyRent: true,
            paymentFrequencyMonths: true,
            scheduledPaymentAmount: true,
            pricingUnit: true,
            unitPrice: true,
            billingEveryUnits: true,
            securityDepositAmount: true,

            description: true,
            terms: true,
            notes: true,

            upfrontReceived: true,
            upfrontAmount: true,
            upfrontFullMonthsCovered: true,
            upfrontRemainderAmount: true,
            firstDeductionDate: true,

            createdAt: true,

            property: {
              select: {
                name: true,
                type: true,
                category: true,
                subtype: true,
                attributes: true,
                governorate: true,
                cityArea: true,
                detailedAddress: true,

                buildingNumber: true,
                floorNumber: true,
                unitNumber: true,

                rooms: true,
                bathrooms: true,
                approximateAreaSqM: true,

                furnished: true,
                description: true,
              },
            },

            schedule: {
              orderBy: {
                sequence: 'asc',
              },
              select: {
                sequence: true,
                periodStart: true,
                periodEnd: true,
                scheduledDate: true,
                amount: true,
                status: true,
              },
            },

            tenantReview: {
              select: {
                id: true,
                tenantId: true,
                status: true,
                notes: true,
                decidedAt: true,
                createdAt: true,
                updatedAt: true,
              },
            },

            attachments: {
              orderBy: {
                displayOrder: 'asc',
              },
              select: RENTAL_ATTACHMENT_VIEW_SELECT,
            },
          },
        },
      },
    });
  }

  /** Lightweight lookup used to bind an approval to an exact image set. */
  findLatestRevisionAttachmentIds(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        tenantId: true,
        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          select: {
            revisionNumber: true,
            attachments: {
              orderBy: {
                displayOrder: 'asc',
              },
              select: {
                id: true,
              },
            },
          },
        },
      },
    });
  }

  async decide(
    input: DecideRentalTenantReviewInput,
  ): Promise<RentalTenantReviewDecisionResult> {
    return this.prisma.$transaction(async (transaction) => {
      /*
       * Lock the authoritative contract before inspecting or changing
       * the tenant-review lifecycle.
       */
      const contracts = await transaction.$queryRaw<
        LockedRentalReviewContract[]
      >`
        SELECT
          id,
          tenant_id AS "tenantId",
          status::text AS status
        FROM rental_contracts
        WHERE id = ${input.contractId}::uuid
        FOR UPDATE
      `;

      if (contracts.length !== 1) {
        return {
          kind: 'CONTRACT_NOT_FOUND',
        };
      }

      const contract = contracts[0];

      /*
       * Object-level authorization remains authoritative even when
       * the caller knows a valid contract UUID.
       */
      if (
        contract.tenantId === null ||
        contract.tenantId !== input.actorUserId
      ) {
        return {
          kind: 'REVIEW_FORBIDDEN',
        };
      }

      /*
       * Lock the actual latest revision. A tenant decision must never
       * be applied to an older revision merely because the client still
       * has it on screen.
       */
      const revisions = await transaction.$queryRaw<
        LockedRentalReviewRevision[]
      >`
        SELECT
          revision.id,
          revision.revision_number AS "revisionNumber",
          property.category::text AS category
        FROM rental_contract_revisions AS revision
        LEFT JOIN rental_property_snapshots AS property
          ON property.revision_id = revision.id
        WHERE revision.contract_id = ${input.contractId}::uuid
        ORDER BY revision.revision_number DESC
        LIMIT 1
        FOR UPDATE OF revision
      `;

      if (revisions.length !== 1) {
        return {
          kind: 'DECISION_UNAVAILABLE',
        };
      }

      const revision = revisions[0];

      if (revision.revisionNumber !== input.revisionNumber) {
        return {
          kind: 'REVISION_CONFLICT',
        };
      }

      /*
       * Lock the review belonging specifically to the latest revision.
       * One revision owns at most one tenant-review record.
       */
      const reviews = await transaction.$queryRaw<LockedRentalTenantReview[]>`
        SELECT
          id,
          tenant_id AS "tenantId",
          status::text AS status
        FROM rental_tenant_reviews
        WHERE revision_id = ${revision.id}::uuid
        FOR UPDATE
      `;

      if (reviews.length !== 1) {
        return {
          kind: 'DECISION_UNAVAILABLE',
        };
      }

      const review = reviews[0];

      if (review.tenantId !== input.actorUserId) {
        /*
         * The contract says this actor is the linked tenant but the
         * persisted review says otherwise. Do not expose inconsistent
         * protected data as an authorization result.
         */
        return {
          kind: 'DECISION_UNAVAILABLE',
        };
      }

      /*
       * Check the review first so a retry after a completed decision
       * receives the stable "already processed" conflict even though
       * the contract status has also changed.
       */
      if (review.status !== 'PENDING') {
        return {
          kind: 'REVIEW_ALREADY_PROCESSED',
        };
      }

      if (contract.status !== 'WAITING_FOR_TENANT_REVIEW') {
        return {
          kind: 'CONTRACT_STATE_CONFLICT',
        };
      }

      const now = new Date();

      const requiresDrivingLicense = revision.category === 'VEHICLE';

      if (
        input.decision === 'APPROVE' &&
        requiresDrivingLicense &&
        input.drivingLicenseConfirmed !== true
      ) {
        return {
          kind: 'DRIVING_LICENSE_CONFIRMATION_REQUIRED',
        };
      }

      if (input.decision === 'APPROVE') {
        await transaction.rentalTenantReview.update({
          where: {
            id: review.id,
          },
          data: {
            status: 'APPROVED',
            notes: null,
            decidedAt: now,
            ...(requiresDrivingLicense
              ? { drivingLicenseConfirmedAt: now }
              : {}),
          },
        });

        await transaction.rentalContract.update({
          where: {
            id: contract.id,
          },
          data: {
            status: 'APPROVED',
            approvedAt: now,
          },
        });

        await transaction.rentalContractHistoryEvent.createMany({
          data: [
            {
              contractId: contract.id,
              kind: 'TENANT_REVIEW',
              title: 'Contract Approved',
              description: `Tenant approved revision ${revision.revisionNumber}.`,
              revisionNumber: revision.revisionNumber,
              occurredAt: now,
            },
            {
              contractId: contract.id,
              kind: 'STATUS_CHANGE',
              title: 'Contract Status Changed',
              description:
                'Contract status changed from WAITING_FOR_TENANT_REVIEW to APPROVED.',
              revisionNumber: revision.revisionNumber,
              occurredAt: now,
            },
          ],
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.actorUserId,
            action: 'RENTAL_CONTRACT_APPROVED',
            entityType: 'RentalContract',
            entityId: contract.id,
            metadata: {
              tenantReviewId: review.id,
              revisionNumber: revision.revisionNumber,
              previousStatus: contract.status,
              newStatus: 'APPROVED',
              ...(requiresDrivingLicense
                ? { drivingLicenseConfirmed: true }
                : {}),
            },
          },
        });

        return {
          kind: 'APPROVED',
          data: {
            contractId: contract.id,
            status: 'APPROVED',
            revisionNumber: revision.revisionNumber,
            approvedAt: now.toISOString(),
          },
        };
      }

      if (input.notes === null) {
        /*
         * Service validation should prevent this. Keeping this guard
         * here protects the persistence boundary from an inconsistent
         * internal caller.
         */
        return {
          kind: 'DECISION_UNAVAILABLE',
        };
      }

      await transaction.rentalTenantReview.update({
        where: {
          id: review.id,
        },
        data: {
          status: 'RETURNED_WITH_NOTES',
          notes: input.notes,
          decidedAt: now,
        },
      });

      await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          status: 'RETURNED_WITH_NOTES',
        },
      });

      await transaction.rentalContractHistoryEvent.createMany({
        data: [
          {
            contractId: contract.id,
            kind: 'TENANT_REVIEW',
            title: 'Contract Returned With Notes',
            description: `Tenant returned revision ${revision.revisionNumber} with notes.`,
            revisionNumber: revision.revisionNumber,
            occurredAt: now,
          },
          {
            contractId: contract.id,
            kind: 'STATUS_CHANGE',
            title: 'Contract Status Changed',
            description:
              'Contract status changed from WAITING_FOR_TENANT_REVIEW to RETURNED_WITH_NOTES.',
            revisionNumber: revision.revisionNumber,
            occurredAt: now,
          },
        ],
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'RENTAL_CONTRACT_RETURNED_WITH_NOTES',
          entityType: 'RentalContract',
          entityId: contract.id,
          metadata: {
            tenantReviewId: review.id,
            revisionNumber: revision.revisionNumber,
            previousStatus: contract.status,
            newStatus: 'RETURNED_WITH_NOTES',
          },
        },
      });

      return {
        kind: 'RETURNED',
        data: {
          contractId: contract.id,
          status: 'RETURNED_WITH_NOTES',
          revisionNumber: revision.revisionNumber,
          returnedAt: now.toISOString(),
        },
      };
    });
  }
}
