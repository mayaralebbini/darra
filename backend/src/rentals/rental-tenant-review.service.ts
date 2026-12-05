import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  RentalTenantReviewDecisionDto,
  ReturnRentalTenantReviewDto,
} from './dto/rental-tenant-review-decision.dto';
import {
  type RentalTenantReviewDecisionResult,
  RentalTenantReviewRepository,
} from './rental-tenant-review.repository';
import { toRentalAttachmentViews } from './rental-contract-attachment.policy';
import {
  ResolvedPropertyAsset,
  ResolvedRevisionPricing,
  categoryResponseFields,
  decimalToNumber,
  propertyColumnsAreConsistent,
  resolvePropertyAsset,
  resolveRevisionPricing,
  scheduleAmountsAreConsistent,
} from './rental-revision-pricing';

type RentalTenantReviewRecord = NonNullable<
  Awaited<ReturnType<RentalTenantReviewRepository['findTenantReview']>>
>;

type RentalTenantReviewRevision = RentalTenantReviewRecord['revisions'][number];

type ReviewPermissionState = {
  canApprove: boolean;
  canReturnWithNotes: boolean;
};

@Injectable()
export class RentalTenantReviewService {
  constructor(private readonly repository: RentalTenantReviewRepository) {}

  async getReview(contractId: string, actorUserId: string) {
    const record = await this.repository.findTenantReview(contractId);

    if (record === null) {
      throw this.contractNotFound();
    }

    if (record.tenantId === null || record.tenantId !== actorUserId) {
      throw this.reviewForbidden();
    }

    if (record.revisions.length === 0) {
      throw this.reviewUnavailable();
    }

    const latestRevision = record.revisions[0];

    if (
      latestRevision.property === null ||
      latestRevision.tenantReview === null
    ) {
      throw this.reviewUnavailable();
    }

    const latestReview = latestRevision.tenantReview;

    if (latestReview.tenantId !== actorUserId) {
      throw this.reviewUnavailable();
    }

    const permissions = this.resolvePermissions(
      record.status,
      latestReview.status,
    );

    const { asset, pricing } = this.validateRevisionIntegrity(latestRevision);

    const revisionHistory = record.revisions.slice(1).map((revision) => {
      const review = revision.tenantReview;

      if (review === null) {
        throw this.reviewUnavailable();
      }

      if (
        review.status !== 'APPROVED' &&
        review.status !== 'RETURNED_WITH_NOTES'
      ) {
        /*
         * A newer authoritative revision cannot legitimately exist
         * while an older tenant review remains pending.
         */
        throw this.reviewUnavailable();
      }

      if (review.decidedAt === null) {
        throw this.reviewUnavailable();
      }

      let tenantNotes: string | null = null;

      if (review.status === 'RETURNED_WITH_NOTES') {
        tenantNotes = review.notes?.trim() ?? '';

        if (tenantNotes.length === 0) {
          throw this.reviewUnavailable();
        }
      }

      return {
        revisionNumber: revision.revisionNumber,

        submittedAt: review.createdAt.toISOString(),

        tenantDecision: review.status,

        tenantNotes,

        decidedAt: review.decidedAt.toISOString(),

        attachmentCount: Array.isArray(revision.attachments)
          ? revision.attachments.length
          : 0,
      };
    });

    const property = latestRevision.property;

    return {
      contractId: record.id,
      displayId: record.displayId,
      contractName: latestRevision.contractName,
      status: record.status,
      revisionNumber: latestRevision.revisionNumber,

      landlord: {
        userId: record.landlord.id,
        fullName: record.landlord.fullName,
      },

      description: latestRevision.description,

      startDate: this.formatDateOnly(latestRevision.startDate),

      endDate: this.formatDateOnly(latestRevision.endDate),

      monthlyRent: pricing.monthlyRent,

      paymentFrequencyMonths: pricing.paymentFrequencyMonths,

      scheduledPaymentAmount: pricing.scheduledPaymentAmount,

      ...categoryResponseFields(asset, pricing),

      requiresDrivingLicenseConfirmation: asset.category === 'VEHICLE',

      upfront: {
        received: latestRevision.upfrontReceived,

        amount: this.toNumber(latestRevision.upfrontAmount),

        fullMonthsCovered: latestRevision.upfrontFullMonthsCovered,

        remainderAmount: this.toNumber(latestRevision.upfrontRemainderAmount),

        firstDeductionDate:
          latestRevision.firstDeductionDate === null
            ? null
            : this.formatDateOnly(latestRevision.firstDeductionDate),
      },

      terms: latestRevision.terms,
      notes: latestRevision.notes,

      attachments: toRentalAttachmentViews(
        latestRevision.attachments,
        latestRevision.revisionNumber,
      ),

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

        approximateAreaSqM: decimalToNumber(property.approximateAreaSqM),

        furnished: property.furnished,

        description: property.description ?? '',
      },

      schedule: latestRevision.schedule.map((item) => ({
        sequence: item.sequence,

        periodStart: this.formatDateOnly(item.periodStart),

        periodEnd: this.formatDateOnly(item.periodEnd),

        scheduledDate: this.formatDateOnly(item.scheduledDate),

        amount: this.toNumber(item.amount),

        status: item.status,
      })),

      revisionHistory,

      permissions,
    };
  }

  async approve(
    contractId: string,
    actorUserId: string,
    dto: RentalTenantReviewDecisionDto,
  ) {
    const revisionNumber = this.requireRevisionNumber(dto.revisionNumber);

    await this.assertReviewedAttachmentSet(
      contractId,
      actorUserId,
      revisionNumber,
      dto.attachmentIds,
    );

    const result = await this.repository.decide({
      contractId,
      actorUserId,
      revisionNumber,
      decision: 'APPROVE',
      notes: null,
      drivingLicenseConfirmed: dto.drivingLicenseConfirmed === true,
    });

    return this.resolveDecisionResult(result);
  }

  async returnWithNotes(
    contractId: string,
    actorUserId: string,
    dto: ReturnRentalTenantReviewDto,
  ) {
    const revisionNumber = this.requireRevisionNumber(dto.revisionNumber);

    const notes = this.requireReturnNotes(dto.notes);

    const result = await this.repository.decide({
      contractId,
      actorUserId,
      revisionNumber,
      decision: 'RETURN',
      notes,
    });

    return this.resolveDecisionResult(result);
  }

  /**
   * Images of a submitted revision are immutable, so the revision number
   * already identifies the reviewed image set. When the client also sends
   * the ordered attachment IDs it displayed, they must match exactly;
   * otherwise the approval is rejected as outdated.
   */
  private async assertReviewedAttachmentSet(
    contractId: string,
    actorUserId: string,
    revisionNumber: number,
    attachmentIds: unknown,
  ): Promise<void> {
    if (attachmentIds === undefined) {
      return;
    }

    if (
      !Array.isArray(attachmentIds) ||
      attachmentIds.some((item) => typeof item !== 'string')
    ) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_REVIEW_DECISION',
        message: 'Review the information and try again.',
        errors: [],
      });
    }

    const record =
      await this.repository.findLatestRevisionAttachmentIds(contractId);

    // Authorization and lifecycle errors are produced by decide().
    if (record === null || record.tenantId !== actorUserId) {
      return;
    }

    const latest = record.revisions[0];

    if (latest === undefined || latest.revisionNumber !== revisionNumber) {
      return;
    }

    const expected = latest.attachments.map((item) => item.id);

    const received = (attachmentIds as string[]).map((item) =>
      item.toLowerCase(),
    );

    if (
      expected.length !== received.length ||
      expected.some((id, index) => id !== received[index])
    ) {
      throw new ConflictException({
        code: 'RENTAL_REVISION_CONFLICT',
        message:
          'A newer contract revision is available. Review the latest version.',
        errors: [],
      });
    }
  }

  private resolveDecisionResult(result: RentalTenantReviewDecisionResult) {
    switch (result.kind) {
      case 'APPROVED':
      case 'RETURNED':
        return result.data;

      case 'CONTRACT_NOT_FOUND':
        throw this.contractNotFound();

      case 'REVIEW_FORBIDDEN':
        throw this.reviewForbidden();

      case 'REVIEW_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'RENTAL_REVIEW_ALREADY_PROCESSED',
          message: 'This contract review has already been processed.',
          errors: [],
        });

      case 'REVISION_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_REVISION_CONFLICT',
          message:
            'A newer contract revision is available. Review the latest version.',
          errors: [],
        });

      case 'CONTRACT_STATE_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_CONTRACT_STATE_CONFLICT',
          message:
            'The contract is no longer available for this review action.',
          errors: [],
        });

      case 'DRIVING_LICENSE_CONFIRMATION_REQUIRED':
        throw new BadRequestException({
          code: 'RENTAL_DRIVING_LICENSE_CONFIRMATION_REQUIRED',
          message:
            'Confirm that you hold a valid driving license before approving this contract.',
          errors: [],
        });

      case 'DECISION_UNAVAILABLE':
        throw new ServiceUnavailableException({
          code: 'RENTAL_REVIEW_DECISION_UNAVAILABLE',
          message:
            'The tenant-review decision service is temporarily unavailable.',
          errors: [],
        });
    }
  }

  private resolvePermissions(
    contractStatus: string,
    reviewStatus: string,
  ): ReviewPermissionState {
    if (
      contractStatus === 'WAITING_FOR_TENANT_REVIEW' &&
      reviewStatus === 'PENDING'
    ) {
      return {
        canApprove: true,
        canReturnWithNotes: true,
      };
    }

    if (
      contractStatus === 'RETURNED_WITH_NOTES' &&
      reviewStatus === 'RETURNED_WITH_NOTES'
    ) {
      return {
        canApprove: false,
        canReturnWithNotes: false,
      };
    }

    /*
     * An approved review may remain readable after later
     * lifecycle transitions, but it must never become
     * actionable again.
     */
    if (
      reviewStatus === 'APPROVED' &&
      [
        'APPROVED',
        'READY_TO_START',
        'ACTIVE',
        'EXPIRED',
        'TERMINATION_REQUESTED',
        'TERMINATION_REJECTED',
        'TERMINATED',
      ].includes(contractStatus)
    ) {
      return {
        canApprove: false,
        canReturnWithNotes: false,
      };
    }

    throw this.reviewUnavailable();
  }

  private validateRevisionIntegrity(revision: RentalTenantReviewRevision): {
    asset: ResolvedPropertyAsset;
    pricing: ResolvedRevisionPricing;
  } {
    if (
      revision.revisionNumber < 1 ||
      !Number.isInteger(revision.revisionNumber)
    ) {
      throw this.reviewUnavailable();
    }

    // A one-day DAY contract starts and ends on the same date.
    if (
      revision.contractName.trim().length === 0 ||
      revision.endDate < revision.startDate ||
      (revision.pricingUnit !== 'DAY' && revision.endDate <= revision.startDate)
    ) {
      throw this.reviewUnavailable();
    }

    const property = revision.property;

    if (property === null) {
      throw this.reviewUnavailable();
    }

    const asset = resolvePropertyAsset(property);

    if (asset === null) {
      throw this.reviewUnavailable();
    }

    const pricing = resolveRevisionPricing(revision, asset.category);

    if (pricing === null) {
      throw this.reviewUnavailable();
    }

    const upfrontAmount = this.toNumber(revision.upfrontAmount);

    const remainderAmount = this.toNumber(revision.upfrontRemainderAmount);

    if (
      !Number.isFinite(upfrontAmount) ||
      upfrontAmount < 0 ||
      !Number.isFinite(remainderAmount) ||
      remainderAmount < 0 ||
      !Number.isInteger(revision.upfrontFullMonthsCovered) ||
      revision.upfrontFullMonthsCovered < 0
    ) {
      throw this.reviewUnavailable();
    }

    if (
      !revision.upfrontReceived &&
      (this.toCents(upfrontAmount) !== 0 ||
        revision.upfrontFullMonthsCovered !== 0 ||
        this.toCents(remainderAmount) !== 0)
    ) {
      throw this.reviewUnavailable();
    }

    if (revision.upfrontReceived && upfrontAmount <= 0) {
      throw this.reviewUnavailable();
    }

    if (
      property.name.trim().length === 0 ||
      property.governorate.trim().length === 0 ||
      property.cityArea.trim().length === 0 ||
      property.detailedAddress.trim().length === 0 ||
      !propertyColumnsAreConsistent(property, asset, 0)
    ) {
      throw this.reviewUnavailable();
    }

    if (
      !scheduleAmountsAreConsistent(
        pricing,
        revision.schedule.map((item) => this.toNumber(item.amount)),
      )
    ) {
      throw this.reviewUnavailable();
    }

    for (let index = 0; index < revision.schedule.length; index += 1) {
      const item = revision.schedule[index];

      const expectedSequence = index + 1;

      const amount = this.toNumber(item.amount);

      if (
        item.sequence !== expectedSequence ||
        item.periodEnd < item.periodStart ||
        !Number.isFinite(amount) ||
        amount <= 0 ||
        String(item.status).trim().length === 0
      ) {
        throw this.reviewUnavailable();
      }
    }

    return { asset, pricing };
  }

  private requireRevisionNumber(value: unknown): number {
    if (typeof value !== 'number' || !Number.isInteger(value) || value < 1) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_REVIEW_DECISION',
        message: 'Review the information and try again.',
        errors: [],
      });
    }

    return value;
  }

  private requireReturnNotes(value: unknown): string {
    if (typeof value !== 'string') {
      throw this.invalidReturnNotes();
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      throw this.invalidReturnNotes();
    }

    return normalized;
  }

  private invalidReturnNotes(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_RENTAL_REVIEW_DECISION',
      message: 'Enter notes describing the requested changes.',
      errors: [],
    });
  }

  private contractNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'Rental contract not found.',
      errors: [],
    });
  }

  private reviewForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_REVIEW_FORBIDDEN',
      message: 'You do not have permission to review this contract.',
      errors: [],
    });
  }

  private reviewUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_REVIEW_UNAVAILABLE',
      message: 'The rental contract review is temporarily unavailable.',
      errors: [],
    });
  }

  private formatDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private toNumber(value: { toString(): string }): number {
    return Number(value.toString());
  }

  private toCents(value: number): number {
    return Math.round(value * 100);
  }
}
