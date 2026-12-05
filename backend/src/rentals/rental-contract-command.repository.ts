import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type {
  RentalAttributes,
  RentalCategoryCode,
  RentalPricingUnitCode,
  RentalSubtypeCode,
} from './rental-category.registry';
import { RentalContractAttachmentsRepository } from './rental-contract-attachments.repository';

export type RentalPropertyTypeValue =
  'APARTMENT' | 'STUDIO' | 'HOUSE' | 'VILLA' | 'OTHER';

export interface RentalPropertyPersistenceInput {
  name: string;
  /** Legacy residential type; NULL for non-residential categories. */
  type: RentalPropertyTypeValue | null;
  category: RentalCategoryCode;
  subtype: RentalSubtypeCode;
  attributes: RentalAttributes;
  governorate: string;
  cityArea: string;
  detailedAddress: string;
  buildingNumber: string | null;
  floorNumber: string | null;
  unitNumber: string | null;
  rooms: number | null;
  bathrooms: number | null;
  approximateAreaSqMDb: string | null;
  furnished: boolean;
  description: string | null;
}

export interface RentalSchedulePersistenceItem {
  sequence: number;
  periodStart: Date;
  periodStartResponse: string;
  periodEnd: Date;
  periodEndResponse: string;
  scheduledDate: Date;
  scheduledDateResponse: string;
  amountDb: string;
  amountResponse: number;
}

export interface RentalRevisionPersistenceInput {
  contractName: string;

  startDate: Date;
  startDateResponse: string;

  endDate: Date;
  endDateResponse: string;

  /** Legacy monthly columns: NULL for DAY / WEEK pricing. */
  monthlyRentDb: string | null;
  monthlyRentResponse: number | null;

  paymentFrequencyMonths: number | null;

  pricingUnit: RentalPricingUnitCode;

  unitPriceDb: string;
  unitPriceResponse: number;

  /** NULL for single-payment DAY / WEEK contracts. */
  billingEveryUnits: number | null;

  securityDepositAmountDb: string;
  securityDepositAmountResponse: number;

  totalAmountResponse: number;

  scheduledPaymentAmountDb: string;
  scheduledPaymentAmountResponse: number;

  description: string;
  terms: string;
  notes: string;

  upfrontReceived: boolean;

  upfrontAmountDb: string;
  upfrontAmountResponse: number;

  upfrontFullMonthsCovered: number;

  upfrontRemainderAmountDb: string;
  upfrontRemainderAmountResponse: number;

  /** NULL when a DAY / WEEK upfront payment covers every installment. */
  firstDeductionDate: Date | null;
  firstDeductionDateResponse: string | null;

  property: RentalPropertyPersistenceInput;

  schedule: RentalSchedulePersistenceItem[];
}

export interface RentalContractCreatedData {
  contractId: string;
  displayId: string;
  contractName: string;
  status: 'DRAFT';
  revisionNumber: 1;

  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  scheduledPaymentAmount: number;

  category: RentalCategoryCode;
  subtype: RentalSubtypeCode;
  pricingUnit: RentalPricingUnitCode;
  unitPrice: number;
  billingEveryUnits: number | null;
  securityDepositAmount: number;
  totalAmount: number;

  startDate: string;
  endDate: string;

  upfront: {
    received: boolean;
    amount: number;
    fullMonthsCovered: number;
    remainderAmount: number;
    firstDeductionDate: string | null;
  };

  schedule: Array<{
    sequence: number;
    periodStart: string;
    periodEnd: string;
    scheduledDate: string;
    amount: number;
    status: 'SCHEDULED';
  }>;

  share: {
    appLink: string;
    contractCode: string;
    codeAvailable: true;
  };

  createdAt: string;
}

export interface RentalContractResubmittedData {
  contractId: string;
  status: 'WAITING_FOR_TENANT_REVIEW';
  revisionNumber: number;
  scheduledPaymentAmount: number;
  updatedAt: string;
}

export interface CreateRentalContractTransactionInput {
  userId: string;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;

  contractId: string;
  displayId: string;

  appLink: string;

  contractCodeCandidates: string[];

  revision: RentalRevisionPersistenceInput;
}

export interface ResubmitRentalContractTransactionInput {
  userId: string;
  contractId: string;

  expectedRevisionNumber: number;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;

  revision: RentalRevisionPersistenceInput;

  /** Ordered image set for the new revision; undefined carries over. */
  attachmentIds?: string[];
}

export type CreateRentalContractTransactionResult =
  | {
      kind: 'CREATED';
      data: RentalContractCreatedData;
    }
  | {
      kind: 'REPLAY';
      data: RentalContractCreatedData;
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

export type ResubmitRentalContractTransactionResult =
  | {
      kind: 'RESUBMITTED';
      data: RentalContractResubmittedData;
      /** Storage keys of discarded staged images (post-commit cleanup). */
      discardedStorageKeys: string[];
    }
  | {
      kind: 'ATTACHMENT_SET_CONFLICT';
    }
  | {
      kind: 'REPLAY';
      data: RentalContractResubmittedData;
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
      kind: 'CATEGORY_LOCKED';
    }
  | {
      kind: 'FORBIDDEN';
    }
  | {
      kind: 'REVISION_CONFLICT';
    }
  | {
      kind: 'STATE_CONFLICT';
    };

interface LockedRentalContractForResubmit {
  id: string;
  landlordId: string;
  tenantId: string | null;
  status: string;
}

class RentalContractCodeGenerationError extends Error {
  constructor() {
    super('Unable to allocate a unique Rental Contract Code.');
    this.name = 'RentalContractCodeGenerationError';
  }
}

@Injectable()
export class RentalContractCommandRepository {
  constructor(
    private readonly prisma: PrismaService,
    private readonly attachments: RentalContractAttachmentsRepository,
  ) {}

  async createContractIdempotently(
    input: CreateRentalContractTransactionInput,
  ): Promise<CreateRentalContractTransactionResult> {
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
          existing.responseCode === 'RENTAL_CONTRACT_CREATED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as RentalContractCreatedData,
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

      const users = await transaction.$queryRaw<
        Array<{
          id: string;
          status: string;
        }>
      >`
        SELECT
          id,
          status::text AS status
        FROM users
        WHERE id = ${input.userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (users.length !== 1 || users[0].status !== 'ACTIVE') {
        await releaseIdempotencyClaim();

        return {
          kind: 'FORBIDDEN',
        };
      }

      const now = new Date();

      const contract = await transaction.rentalContract.create({
        data: {
          id: input.contractId,
          displayId: input.displayId,
          landlordId: input.userId,
          tenantId: null,
          status: 'DRAFT',
        },
        select: {
          id: true,
          displayId: true,
          status: true,
          createdAt: true,
        },
      });

      const revision = await transaction.rentalContractRevision.create({
        data: {
          contractId: contract.id,
          revisionNumber: 1,
          createdByUserId: input.userId,

          contractName: input.revision.contractName,

          startDate: input.revision.startDate,
          endDate: input.revision.endDate,

          monthlyRent: input.revision.monthlyRentDb,

          paymentFrequencyMonths: input.revision.paymentFrequencyMonths,

          scheduledPaymentAmount: input.revision.scheduledPaymentAmountDb,

          pricingUnit: input.revision.pricingUnit,

          unitPrice: input.revision.unitPriceDb,

          billingEveryUnits: input.revision.billingEveryUnits,

          securityDepositAmount: input.revision.securityDepositAmountDb,

          description: input.revision.description,
          terms: input.revision.terms,
          notes: input.revision.notes,

          upfrontReceived: input.revision.upfrontReceived,

          upfrontAmount: input.revision.upfrontAmountDb,

          upfrontFullMonthsCovered: input.revision.upfrontFullMonthsCovered,

          upfrontRemainderAmount: input.revision.upfrontRemainderAmountDb,

          firstDeductionDate: input.revision.firstDeductionDate,
        },
        select: {
          id: true,
        },
      });

      await transaction.rentalPropertySnapshot.create({
        data: {
          revisionId: revision.id,

          name: input.revision.property.name,
          type: input.revision.property.type,

          category: input.revision.property.category,

          subtype: input.revision.property.subtype,

          attributes: input.revision.property.attributes,

          governorate: input.revision.property.governorate,
          cityArea: input.revision.property.cityArea,

          detailedAddress: input.revision.property.detailedAddress,

          buildingNumber: input.revision.property.buildingNumber,
          floorNumber: input.revision.property.floorNumber,
          unitNumber: input.revision.property.unitNumber,

          rooms: input.revision.property.rooms,
          bathrooms: input.revision.property.bathrooms,

          approximateAreaSqM: input.revision.property.approximateAreaSqMDb,

          furnished: input.revision.property.furnished,

          description: input.revision.property.description,
        },
      });

      if (input.revision.schedule.length > 0) {
        await transaction.rentalScheduleItem.createMany({
          data: input.revision.schedule.map((item) => ({
            revisionId: revision.id,

            sequence: item.sequence,

            periodStart: item.periodStart,
            periodEnd: item.periodEnd,

            scheduledDate: item.scheduledDate,

            amount: item.amountDb,

            status: 'SCHEDULED' as const,
          })),
        });
      }

      let contractCode: string | null = null;

      for (const candidate of input.contractCodeCandidates) {
        const codeCreation = await transaction.rentalContractCode.createMany({
          data: {
            contractId: contract.id,
            code: candidate,
            available: true,
          },
          skipDuplicates: true,
        });

        if (codeCreation.count === 1) {
          contractCode = candidate;
          break;
        }
      }

      if (contractCode === null) {
        throw new RentalContractCodeGenerationError();
      }

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,
          kind: 'CONTRACT_CREATED',
          title: 'Contract created',
          description:
            'The landlord created the initial rental contract revision.',
          revisionNumber: 1,
          occurredAt: now,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.userId,
          action: 'RENTAL_CONTRACT_CREATED',
          entityType: 'RentalContract',
          entityId: contract.id,
          metadata: {
            revisionNumber: 1,
          },
        },
      });

      const responseData: RentalContractCreatedData = {
        contractId: contract.id,

        displayId: contract.displayId,

        contractName: input.revision.contractName,

        status: 'DRAFT',

        revisionNumber: 1,

        monthlyRent: input.revision.monthlyRentResponse,

        paymentFrequencyMonths: input.revision.paymentFrequencyMonths,

        scheduledPaymentAmount: input.revision.scheduledPaymentAmountResponse,

        category: input.revision.property.category,

        subtype: input.revision.property.subtype,

        pricingUnit: input.revision.pricingUnit,

        unitPrice: input.revision.unitPriceResponse,

        billingEveryUnits: input.revision.billingEveryUnits,

        securityDepositAmount: input.revision.securityDepositAmountResponse,

        totalAmount: input.revision.totalAmountResponse,

        startDate: input.revision.startDateResponse,

        endDate: input.revision.endDateResponse,

        upfront: {
          received: input.revision.upfrontReceived,

          amount: input.revision.upfrontAmountResponse,

          fullMonthsCovered: input.revision.upfrontFullMonthsCovered,

          remainderAmount: input.revision.upfrontRemainderAmountResponse,

          firstDeductionDate: input.revision.firstDeductionDateResponse,
        },

        schedule: input.revision.schedule.map((item) => ({
          sequence: item.sequence,

          periodStart: item.periodStartResponse,

          periodEnd: item.periodEndResponse,

          scheduledDate: item.scheduledDateResponse,

          amount: item.amountResponse,

          status: 'SCHEDULED',
        })),

        share: {
          appLink: input.appLink,
          contractCode,
          codeAvailable: true,
        },

        createdAt: contract.createdAt.toISOString(),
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

          responseCode: 'RENTAL_CONTRACT_CREATED',

          responseBody: {
            ...responseData,
          },

          resourceId: contract.id,

          completedAt: now,
        },
      });

      return {
        kind: 'CREATED',
        data: responseData,
      };
    });
  }

  async resubmitContractIdempotently(
    input: ResubmitRentalContractTransactionInput,
  ): Promise<ResubmitRentalContractTransactionResult> {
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
          existing.responseCode === 'RENTAL_CONTRACT_RESUBMITTED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as RentalContractResubmittedData,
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

      const contracts = await transaction.$queryRaw<
        LockedRentalContractForResubmit[]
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

      if (contracts.length !== 1) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CONTRACT_NOT_FOUND',
        };
      }

      const contract = contracts[0];

      if (contract.landlordId !== input.userId) {
        await releaseIdempotencyClaim();

        return {
          kind: 'FORBIDDEN',
        };
      }

      if (
        contract.status !== 'RETURNED_WITH_NOTES' ||
        contract.tenantId === null
      ) {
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
            id: true,
            revisionNumber: true,

            tenantReview: {
              select: {
                status: true,
              },
            },

            property: {
              select: {
                category: true,
              },
            },
          },
        },
      );

      if (latestRevision === null) {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      if (latestRevision.revisionNumber !== input.expectedRevisionNumber) {
        await releaseIdempotencyClaim();

        return {
          kind: 'REVISION_CONFLICT',
        };
      }

      if (latestRevision.tenantReview?.status !== 'RETURNED_WITH_NOTES') {
        await releaseIdempotencyClaim();

        return {
          kind: 'STATE_CONFLICT',
        };
      }

      // The rental category is fixed by the first revision.
      if (
        latestRevision.property !== null &&
        latestRevision.property.category !== input.revision.property.category
      ) {
        await releaseIdempotencyClaim();

        return {
          kind: 'CATEGORY_LOCKED',
        };
      }

      const attachmentPlan = await this.attachments.planRevisionAttachments(
        transaction,
        contract.id,
        latestRevision.id,
        input.attachmentIds,
      );

      if (attachmentPlan === null) {
        await releaseIdempotencyClaim();

        return {
          kind: 'ATTACHMENT_SET_CONFLICT',
        };
      }

      const nextRevisionNumber = latestRevision.revisionNumber + 1;

      const revision = await transaction.rentalContractRevision.create({
        data: {
          contractId: contract.id,

          revisionNumber: nextRevisionNumber,

          createdByUserId: input.userId,

          contractName: input.revision.contractName,

          startDate: input.revision.startDate,
          endDate: input.revision.endDate,

          monthlyRent: input.revision.monthlyRentDb,

          paymentFrequencyMonths: input.revision.paymentFrequencyMonths,

          scheduledPaymentAmount: input.revision.scheduledPaymentAmountDb,

          pricingUnit: input.revision.pricingUnit,

          unitPrice: input.revision.unitPriceDb,

          billingEveryUnits: input.revision.billingEveryUnits,

          securityDepositAmount: input.revision.securityDepositAmountDb,

          description: input.revision.description,
          terms: input.revision.terms,
          notes: input.revision.notes,

          upfrontReceived: input.revision.upfrontReceived,

          upfrontAmount: input.revision.upfrontAmountDb,

          upfrontFullMonthsCovered: input.revision.upfrontFullMonthsCovered,

          upfrontRemainderAmount: input.revision.upfrontRemainderAmountDb,

          firstDeductionDate: input.revision.firstDeductionDate,
        },
        select: {
          id: true,
        },
      });

      await transaction.rentalPropertySnapshot.create({
        data: {
          revisionId: revision.id,

          name: input.revision.property.name,

          type: input.revision.property.type,

          category: input.revision.property.category,

          subtype: input.revision.property.subtype,

          attributes: input.revision.property.attributes,

          governorate: input.revision.property.governorate,

          cityArea: input.revision.property.cityArea,

          detailedAddress: input.revision.property.detailedAddress,

          buildingNumber: input.revision.property.buildingNumber,

          floorNumber: input.revision.property.floorNumber,

          unitNumber: input.revision.property.unitNumber,

          rooms: input.revision.property.rooms,

          bathrooms: input.revision.property.bathrooms,

          approximateAreaSqM: input.revision.property.approximateAreaSqMDb,

          furnished: input.revision.property.furnished,

          description: input.revision.property.description,
        },
      });

      if (input.revision.schedule.length > 0) {
        await transaction.rentalScheduleItem.createMany({
          data: input.revision.schedule.map((item) => ({
            revisionId: revision.id,

            sequence: item.sequence,

            periodStart: item.periodStart,

            periodEnd: item.periodEnd,

            scheduledDate: item.scheduledDate,

            amount: item.amountDb,

            status: 'SCHEDULED' as const,
          })),
        });
      }

      await this.attachments.applyRevisionAttachmentPlan(
        transaction,
        revision.id,
        attachmentPlan,
      );

      await transaction.rentalTenantReview.create({
        data: {
          revisionId: revision.id,

          tenantId: contract.tenantId,

          status: 'PENDING',

          notes: null,

          decidedAt: null,
        },
      });

      const updatedContract = await transaction.rentalContract.update({
        where: {
          id: contract.id,
        },
        data: {
          status: 'WAITING_FOR_TENANT_REVIEW',
        },
        select: {
          id: true,
          status: true,
          updatedAt: true,
        },
      });

      const now = new Date();

      await transaction.rentalContractHistoryEvent.create({
        data: {
          contractId: contract.id,

          kind: 'REVISION',

          title: 'Contract revision resubmitted',

          description:
            'The landlord created a new revision after tenant feedback and resubmitted it for tenant review.',

          revisionNumber: nextRevisionNumber,

          occurredAt: now,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',

          actorUserId: input.userId,

          action: 'RENTAL_CONTRACT_RESUBMITTED',

          entityType: 'RentalContract',

          entityId: contract.id,

          metadata: {
            previousRevisionNumber: latestRevision.revisionNumber,

            revisionNumber: nextRevisionNumber,

            attachmentCount:
              attachmentPlan.carryOver.length + attachmentPlan.promote.length,
          },
        },
      });

      const responseData: RentalContractResubmittedData = {
        contractId: updatedContract.id,

        status: 'WAITING_FOR_TENANT_REVIEW',

        revisionNumber: nextRevisionNumber,

        scheduledPaymentAmount: input.revision.scheduledPaymentAmountResponse,

        updatedAt: updatedContract.updatedAt.toISOString(),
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

          responseStatusCode: 200,

          responseCode: 'RENTAL_CONTRACT_RESUBMITTED',

          responseBody: {
            ...responseData,
          },

          resourceId: contract.id,

          completedAt: now,
        },
      });

      return {
        kind: 'RESUBMITTED',
        data: responseData,
        discardedStorageKeys: attachmentPlan.discard.map(
          (item) => item.storageKey,
        ),
      };
    });
  }
}
