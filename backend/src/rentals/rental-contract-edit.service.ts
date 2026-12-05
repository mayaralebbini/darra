import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  RentalContractCalculatedPreview,
  RentalContractCalculatorService,
} from './rental-contract-calculator.service';
import {
  categoryResponseFields,
  propertyColumnsAreConsistent,
  resolvePropertyAsset,
  resolveRevisionPricing,
} from './rental-revision-pricing';
import { toRentalAttachmentViews } from './rental-contract-attachment.policy';
import { RentalContractEditRepository } from './rental-contract-edit.repository';

type RentalContractEditRecord = Awaited<
  ReturnType<RentalContractEditRepository['findContractForEdit']>
>;

interface DecimalLike {
  toString(): string;
}

@Injectable()
export class RentalContractEditService {
  constructor(
    private readonly repository: RentalContractEditRepository,
    private readonly calculator: RentalContractCalculatorService,
  ) {}

  async getEditData(contractId: string, actorUserId: string) {
    let record: RentalContractEditRecord;

    try {
      record = await this.repository.findContractForEdit(contractId);
    } catch {
      throw this.unavailable();
    }

    if (!record) {
      throw new NotFoundException({
        code: 'RENTAL_CONTRACT_NOT_FOUND',
        message: 'This rental contract could not be found.',
        errors: [],
      });
    }

    if (record.landlordId !== actorUserId) {
      throw new ForbiddenException({
        code: 'RENTAL_CONTRACT_EDIT_FORBIDDEN',
        message: 'You do not have permission to edit this rental contract.',
        errors: [],
      });
    }

    if (record.status !== 'RETURNED_WITH_NOTES') {
      throw new ConflictException({
        code: 'RENTAL_CONTRACT_EDIT_STATE_CONFLICT',
        message: 'The latest contract state does not allow editing.',
        errors: [],
      });
    }

    if (record.revisions.length !== 1) {
      throw this.unavailable();
    }

    const revision = record.revisions[0];
    const property = revision.property;
    const tenantReview = revision.tenantReview;

    if (
      revision.revisionNumber <= 0 ||
      !property ||
      !tenantReview ||
      tenantReview.status !== 'RETURNED_WITH_NOTES' ||
      tenantReview.notes === null ||
      tenantReview.notes.trim().length === 0 ||
      tenantReview.decidedAt === null
    ) {
      throw this.unavailable();
    }

    const asset = resolvePropertyAsset(property);
    const pricing =
      asset === null ? null : resolveRevisionPricing(revision, asset.category);

    if (
      asset === null ||
      pricing === null ||
      !propertyColumnsAreConsistent(property, asset, 0)
    ) {
      throw this.unavailable();
    }

    const upfrontAmount = this.decimalToNumber(revision.upfrontAmount);

    const persistedRemainderAmount = this.decimalToNumber(
      revision.upfrontRemainderAmount,
    );

    if (upfrontAmount < 0 || persistedRemainderAmount < 0) {
      throw this.unavailable();
    }

    let calculatedPreview: RentalContractCalculatedPreview;

    try {
      if (pricing.pricingUnit === 'MONTH') {
        calculatedPreview = this.calculator.calculatePreview({
          startDate: revision.startDate,
          endDate: revision.endDate,
          monthlyRent: pricing.unitPrice,
          paymentFrequencyMonths: pricing.billingEveryUnits ?? 0,
          upfrontReceived: revision.upfrontReceived,
          upfrontAmount,
          allowAnnualFrequency: asset.category === 'COMMERCIAL',
        });
      } else {
        const shortTerm = this.calculator.buildShortTermSchedule({
          pricingUnit: pricing.pricingUnit,
          startDate: revision.startDate,
          endDate: revision.endDate,
          unitPrice: pricing.unitPrice,
          billingEveryUnits: pricing.billingEveryUnits,
          upfrontReceived: revision.upfrontReceived,
          upfrontAmount,
        });

        calculatedPreview = {
          scheduledPaymentAmount: shortTerm.scheduledPaymentAmount,
          fullMonthsCovered: 0,
          remainderAmount: 0,
        };
      }
    } catch {
      throw this.unavailable();
    }

    if (
      !this.sameMoney(
        pricing.scheduledPaymentAmount,
        calculatedPreview.scheduledPaymentAmount,
      ) ||
      revision.upfrontFullMonthsCovered !==
        calculatedPreview.fullMonthsCovered ||
      !this.sameMoney(
        persistedRemainderAmount,
        calculatedPreview.remainderAmount,
      )
    ) {
      throw this.unavailable();
    }

    if (
      record.id.trim().length === 0 ||
      record.displayId.trim().length === 0 ||
      revision.contractName.trim().length === 0 ||
      property.name.trim().length === 0 ||
      property.governorate.trim().length === 0 ||
      property.cityArea.trim().length === 0 ||
      property.detailedAddress.trim().length === 0
    ) {
      throw this.unavailable();
    }

    return {
      contractId: record.id,
      displayId: record.displayId,
      status: 'RETURNED_WITH_NOTES' as const,
      revisionNumber: revision.revisionNumber,

      contract: {
        contractName: revision.contractName,
        startDate: this.formatDate(revision.startDate),
        endDate: this.formatDate(revision.endDate),
        monthlyRent: pricing.monthlyRent,
        paymentFrequencyMonths: pricing.paymentFrequencyMonths,
        ...categoryResponseFields(asset, pricing),
        description: revision.description,
        terms: revision.terms,
        notes: revision.notes,

        upfront: {
          received: revision.upfrontReceived,
          amount: upfrontAmount,
        },
      },

      property: {
        name: property.name,
        type: property.type,
        category: asset.category,
        subtype: asset.subtype,
        attributes: asset.attributes,
        governorate: property.governorate,
        cityArea: property.cityArea,
        detailedAddress: property.detailedAddress,
        buildingNumber: property.buildingNumber ?? '',
        floorNumber: property.floorNumber ?? '',
        unitNumber: property.unitNumber ?? '',
        rooms: property.rooms,
        bathrooms: property.bathrooms,
        approximateAreaSqM:
          property.approximateAreaSqM === null
            ? null
            : this.decimalToNumber(property.approximateAreaSqM),
        furnished: property.furnished,
        description: property.description ?? '',
      },

      calculatedPreview,

      attachments: toRentalAttachmentViews(
        revision.attachments,
        revision.revisionNumber,
      ),

      stagedAttachments: toRentalAttachmentViews(record.attachments, null),

      latestTenantReturn: {
        revisionNumber: revision.revisionNumber,
        notes: tenantReview.notes,
        returnedAt: tenantReview.decidedAt.toISOString(),
      },

      permissions: {
        canEdit: true,
      },
    };
  }

  private decimalToNumber(value: unknown): number {
    let numericValue: number;

    if (typeof value === 'number') {
      numericValue = value;
    } else if (this.isDecimalLike(value)) {
      numericValue = Number(value.toString());
    } else {
      throw this.unavailable();
    }

    if (!Number.isFinite(numericValue)) {
      throw this.unavailable();
    }

    return numericValue;
  }

  private isDecimalLike(value: unknown): value is DecimalLike {
    if (typeof value !== 'object' || value === null) {
      return false;
    }

    const candidate = value as {
      toString?: unknown;
    };

    return typeof candidate.toString === 'function';
  }

  private sameMoney(first: number, second: number): boolean {
    return Math.round(first * 100) === Math.round(second * 100);
  }

  private formatDate(value: Date): string {
    if (!Number.isFinite(value.getTime())) {
      throw this.unavailable();
    }

    return value.toISOString().slice(0, 10);
  }

  private unavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_CONTRACT_EDIT_UNAVAILABLE',
      message: 'Contract edit information is temporarily unavailable.',
      errors: [],
    });
  }
}
