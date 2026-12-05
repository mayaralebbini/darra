import { createHash } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { SubmitRentalContractCodeDto } from './dto/submit-rental-contract-code.dto';
import {
  RentalLinkRequestCreatedData,
  RentalsRepository,
} from './rentals.repository';
import {
  RENTAL_CATEGORY_REGISTRY,
  RentalCategoryCode,
  RentalPricingUnitCode,
  RentalSubtypeCode,
  effectiveSubtype,
  isRentalCategory,
} from './rental-category.registry';
import { resolveRevisionPricing } from './rental-revision-pricing';

const RENTAL_LINK_IDEMPOTENCY_SCOPE = 'rentals.contract-link-request.by-code';

/*
 * This is infrastructure retention for the idempotency record only.
 *
 * It is NOT Rental Contract Code expiry and must never be interpreted
 * as a Contract Code business lifetime.
 */
const IDEMPOTENCY_RECORD_TTL_MS = 24 * 60 * 60 * 1000;

type RentalHomeContractRecord = Awaited<
  ReturnType<RentalsRepository['findHomeContracts']>
>[number];

export type RentalHomeAttentionType =
  | 'TENANT_VERIFICATION'
  | 'TENANT_CONTRACT_REVIEW'
  | 'RETURNED_WITH_NOTES'
  | 'PAYMENT_ISSUE'
  | 'TERMINATION_REQUEST';

export interface RentalHomeAttentionRecord {
  type: RentalHomeAttentionType;
  contractId: string;
  requestId: string | null;
  title: string;
  createdAt: Date;
}

export interface RentalHomeContractSummary {
  contractId: string;
  displayId: string;
  contractName: string;
  role: 'LANDLORD' | 'TENANT';
  status: string;
  propertyName: string;
  otherParty: string | null;
  /** Legacy monthly fields: null for DAY / WEEK contracts. */
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  category: RentalCategoryCode;
  subtype: RentalSubtypeCode;
  pricingUnit: RentalPricingUnitCode;
  unitPrice: number;
  billingEveryUnits: number | null;
  securityDepositAmount: number;
  startDate: string;
  endDate: string;
  permissions: {
    canOpen: boolean;
    canEdit: boolean;
    canReviewTenantVerification: boolean;
    canReviewContract: boolean;
    canRequestTermination: boolean;
    canReviewTermination: boolean;
  };
}

interface MappedRentalHomeContract {
  summary: RentalHomeContractSummary;
  attention: RentalHomeAttentionRecord[];
}

@Injectable()
export class RentalsService {
  constructor(private readonly rentalsRepository: RentalsRepository) {}

  async getHome(userId: string) {
    let records: RentalHomeContractRecord[];

    try {
      records = await this.rentalsRepository.findHomeContracts(userId);
    } catch {
      throw this.rentalHomeUnavailable();
    }

    const contracts: RentalHomeContractSummary[] = [];
    const needsAttention: RentalHomeAttentionRecord[] = [];

    for (const record of records) {
      const mapped = this.mapHomeContract(record, userId);

      contracts.push(mapped.summary);
      needsAttention.push(...mapped.attention);
    }

    needsAttention.sort((first, second) => {
      const timestampDifference =
        second.createdAt.getTime() - first.createdAt.getTime();

      if (timestampDifference !== 0) {
        return timestampDifference;
      }

      const contractDifference = first.contractId.localeCompare(
        second.contractId,
      );

      if (contractDifference !== 0) {
        return contractDifference;
      }

      return (first.requestId ?? '').localeCompare(second.requestId ?? '');
    });

    return {
      summary: {
        totalContracts: contracts.length,
        needsAttentionCount: needsAttention.length,
      },

      permissions: {
        canCreateContract: true,
        canSubmitContractCode: true,
      },

      needsAttention: needsAttention.map((item) => ({
        type: item.type,
        contractId: item.contractId,
        requestId: item.requestId,
        title: item.title,
        createdAt: item.createdAt.toISOString(),
      })),

      contracts,
    };
  }

  async submitContractCode(
    userId: string,
    dto: SubmitRentalContractCodeDto,
    idempotencyKey: string | undefined,
  ): Promise<RentalLinkRequestCreatedData> {
    const normalizedCode = this.normalizeContractCode(dto.code);

    const normalizedIdempotencyKey = this.requireIdempotencyKey(idempotencyKey);

    const requestHash = this.hash(
      JSON.stringify({
        code: normalizedCode,
      }),
    );

    const idempotencyKeyHash = this.hash(normalizedIdempotencyKey);

    const result = await this.rentalsRepository.createLinkRequestIdempotently({
      userId,
      normalizedCode,

      idempotencyScope: RENTAL_LINK_IDEMPOTENCY_SCOPE,
      idempotencyKeyHash,
      requestHash,

      idempotencyExpiresAt: new Date(Date.now() + IDEMPOTENCY_RECORD_TTL_MS),
    });

    switch (result.kind) {
      case 'CREATED':
      case 'REPLAY':
        this.validateLinkRequestResult(result.data);
        return result.data;

      case 'IDEMPOTENCY_CONFLICT':
        throw new ConflictException({
          code: 'IDEMPOTENCY_CONFLICT',
          message:
            'This Idempotency-Key was already used for a different request.',
          errors: [],
        });

      case 'IDEMPOTENCY_IN_PROGRESS':
        throw new ConflictException({
          code: 'IDEMPOTENCY_IN_PROGRESS',
          message:
            'A request with this Idempotency-Key is already being processed.',
          errors: [],
        });

      case 'CONTRACT_CODE_NOT_FOUND':
        throw new NotFoundException({
          code: 'CONTRACT_CODE_NOT_FOUND',
          message: 'The Rental Contract Code could not be found.',
          errors: [],
        });

      case 'CONTRACT_CODE_UNAVAILABLE':
        throw new ConflictException({
          code: 'CONTRACT_CODE_UNAVAILABLE',
          message: 'This Rental Contract Code cannot currently be used.',
          errors: [],
        });

      case 'DUPLICATE_RENTAL_LINK_REQUEST':
        throw new ConflictException({
          code: 'DUPLICATE_RENTAL_LINK_REQUEST',
          message:
            'A pending verification request already exists for this contract.',
          errors: [],
        });
    }
  }

  private mapHomeContract(
    record: RentalHomeContractRecord,
    userId: string,
  ): MappedRentalHomeContract {
    const isLandlord = record.landlordId === userId;
    const isTenant = record.tenantId === userId;

    if (!isLandlord && !isTenant) {
      throw this.rentalHomeUnavailable();
    }

    const revision = record.revisions[0];

    if (!revision || !revision.property) {
      throw this.rentalHomeUnavailable();
    }

    const contractName = revision.contractName.trim();
    const propertyName = revision.property.name.trim();
    const displayId = record.displayId.trim();

    if (
      contractName.length === 0 ||
      propertyName.length === 0 ||
      displayId.length === 0
    ) {
      throw this.rentalHomeUnavailable();
    }

    const category = revision.property.category;
    const subtype = effectiveSubtype(revision.property);

    if (
      !isRentalCategory(category) ||
      subtype === null ||
      !RENTAL_CATEGORY_REGISTRY[category].subtypes.includes(subtype)
    ) {
      throw this.rentalHomeUnavailable();
    }

    const pricing = resolveRevisionPricing(revision, category);

    if (pricing === null) {
      throw this.rentalHomeUnavailable();
    }

    if (
      !Number.isFinite(revision.startDate.getTime()) ||
      !Number.isFinite(revision.endDate.getTime()) ||
      revision.endDate.getTime() < revision.startDate.getTime() ||
      // Only a one-day DAY contract may start and end on the same date.
      (pricing.pricingUnit !== 'DAY' &&
        revision.endDate.getTime() === revision.startDate.getTime())
    ) {
      throw this.rentalHomeUnavailable();
    }

    if (record.landlord.fullName.trim().length === 0) {
      throw this.rentalHomeUnavailable();
    }

    if (record.tenantId !== null) {
      if (
        record.tenant === null ||
        record.tenant.id !== record.tenantId ||
        record.tenant.fullName.trim().length === 0
      ) {
        throw this.rentalHomeUnavailable();
      }
    }

    if (
      record.status === 'WAITING_FOR_TENANT_VERIFICATION' ||
      record.status === 'TENANT_VERIFICATION_REJECTED'
    ) {
      if (record.tenantId !== null) {
        throw this.rentalHomeUnavailable();
      }
    }

    /*
     * A pending link request belongs only to the
     * waiting-for-verification lifecycle.
     */
    if (
      record.linkRequests.length > 0 &&
      record.status !== 'WAITING_FOR_TENANT_VERIFICATION'
    ) {
      throw this.rentalHomeUnavailable();
    }

    const tenantReview = revision.tenantReview;

    if (record.status === 'WAITING_FOR_TENANT_REVIEW') {
      if (
        record.tenantId === null ||
        tenantReview === null ||
        tenantReview.status !== 'PENDING'
      ) {
        throw this.rentalHomeUnavailable();
      }
    }

    if (record.status === 'RETURNED_WITH_NOTES') {
      if (
        record.tenantId === null ||
        tenantReview === null ||
        tenantReview.status !== 'RETURNED_WITH_NOTES'
      ) {
        throw this.rentalHomeUnavailable();
      }
    }

    if (
      tenantReview?.status === 'PENDING' &&
      record.status !== 'WAITING_FOR_TENANT_REVIEW'
    ) {
      throw this.rentalHomeUnavailable();
    }

    const pendingTerminationRequests = record.terminationRequests;

    if (record.status === 'TERMINATION_REQUESTED') {
      if (record.tenantId === null || pendingTerminationRequests.length !== 1) {
        throw this.rentalHomeUnavailable();
      }
    } else if (pendingTerminationRequests.length !== 0) {
      throw this.rentalHomeUnavailable();
    }

    const pendingTerminationRequest = pendingTerminationRequests[0];

    if (
      pendingTerminationRequest &&
      pendingTerminationRequest.requesterUserId !== record.landlordId &&
      pendingTerminationRequest.requesterUserId !== record.tenantId
    ) {
      throw this.rentalHomeUnavailable();
    }

    const role: 'LANDLORD' | 'TENANT' = isLandlord ? 'LANDLORD' : 'TENANT';

    const otherParty = isLandlord
      ? record.tenant?.fullName.trim() || null
      : record.landlord.fullName.trim();

    const canReviewTenantVerification =
      isLandlord &&
      record.status === 'WAITING_FOR_TENANT_VERIFICATION' &&
      record.linkRequests.length > 0;

    const canReviewContract =
      isTenant &&
      record.status === 'WAITING_FOR_TENANT_REVIEW' &&
      tenantReview?.status === 'PENDING';

    /*
     * The currently approved RNT-02 edit workflow
     * is Returned With Notes.
     *
     * Do not silently turn DRAFT or
     * TENANT_VERIFICATION_REJECTED into editable
     * persisted-contract workflows.
     */
    const canEdit = isLandlord && record.status === 'RETURNED_WITH_NOTES';

    /*
     * RNT-08 / RNT-09 own termination lifecycle
     * finalization.
     *
     * For 7A we expose the already-approved ACTIVE
     * entry point only.
     */
    const canRequestTermination =
      record.tenantId !== null &&
      record.status === 'ACTIVE' &&
      pendingTerminationRequests.length === 0;

    const canReviewTermination =
      record.status === 'TERMINATION_REQUESTED' &&
      pendingTerminationRequest !== undefined &&
      pendingTerminationRequest.requesterUserId !== userId;

    const attention: RentalHomeAttentionRecord[] = [];

    if (canReviewTenantVerification) {
      for (const linkRequest of record.linkRequests) {
        attention.push({
          type: 'TENANT_VERIFICATION',
          contractId: record.id,
          requestId: linkRequest.id,
          title: 'Tenant verification required',
          createdAt: linkRequest.requestedAt,
        });
      }
    }

    if (canReviewContract && tenantReview !== null) {
      attention.push({
        type: 'TENANT_CONTRACT_REVIEW',
        contractId: record.id,
        requestId: null,
        title: 'Contract review required',
        createdAt: tenantReview.createdAt,
      });
    }

    if (
      isLandlord &&
      record.status === 'RETURNED_WITH_NOTES' &&
      tenantReview !== null
    ) {
      attention.push({
        type: 'RETURNED_WITH_NOTES',
        contractId: record.id,
        requestId: null,
        title: 'Contract returned with tenant notes',
        createdAt: tenantReview.decidedAt ?? tenantReview.updatedAt,
      });
    }

    if (canReviewTermination && pendingTerminationRequest !== undefined) {
      attention.push({
        type: 'TERMINATION_REQUEST',
        contractId: record.id,
        requestId: pendingTerminationRequest.id,
        title: 'Termination review required',
        createdAt: pendingTerminationRequest.requestedAt,
      });
    }

    /*
     * PAYMENT_ISSUE is an approved RNT-01 attention
     * type, but 7A has no authoritative payment-issue
     * source yet.
     *
     * Do not fabricate one from schedule dates or
     * local calculations.
     */

    return {
      summary: {
        contractId: record.id,
        displayId,
        contractName,
        role,
        status: record.status,
        propertyName,
        otherParty,
        monthlyRent: pricing.monthlyRent,
        paymentFrequencyMonths: pricing.paymentFrequencyMonths,
        category,
        subtype,
        pricingUnit: pricing.pricingUnit,
        unitPrice: pricing.unitPrice,
        billingEveryUnits: pricing.billingEveryUnits,
        securityDepositAmount: pricing.securityDepositAmount,
        startDate: this.formatDateOnly(revision.startDate),
        endDate: this.formatDateOnly(revision.endDate),

        permissions: {
          canOpen: true,
          canEdit,
          canReviewTenantVerification,
          canReviewContract,
          canRequestTermination,
          canReviewTermination,
        },
      },

      attention,
    };
  }

  private normalizeContractCode(value: unknown): string {
    if (typeof value !== 'string') {
      throw this.invalidContractCode();
    }

    const normalizedCode = value.trim().toUpperCase();

    if (!/^[A-Z0-9]{6}$/.test(normalizedCode)) {
      throw this.invalidContractCode();
    }

    return normalizedCode;
  }

  private requireIdempotencyKey(value: string | undefined): string {
    if (typeof value !== 'string') {
      throw this.idempotencyKeyRequired();
    }

    const normalizedValue = value.trim();

    if (normalizedValue.length === 0) {
      throw this.idempotencyKeyRequired();
    }

    return normalizedValue;
  }

  private validateLinkRequestResult(data: RentalLinkRequestCreatedData): void {
    if (
      data.requestId.trim().length === 0 ||
      data.status !== 'PENDING' ||
      !Number.isFinite(Date.parse(data.submittedAt))
    ) {
      throw new ServiceUnavailableException({
        code: 'RENTAL_LINK_REQUEST_UNAVAILABLE',
        message:
          'The rental verification request could not be completed safely.',
        errors: [],
      });
    }
  }

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  private formatDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private invalidContractCode(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_CONTRACT_CODE',
      message: 'The Rental Contract Code is invalid.',
      errors: [],
    });
  }

  private idempotencyKeyRequired(): BadRequestException {
    return new BadRequestException({
      code: 'IDEMPOTENCY_KEY_REQUIRED',
      message: 'A valid Idempotency-Key header is required.',
      errors: [],
    });
  }

  private rentalHomeUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_HOME_UNAVAILABLE',
      message: 'Rental contracts are temporarily unavailable.',
      errors: [],
    });
  }
}
