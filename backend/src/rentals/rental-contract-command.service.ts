import { createHash, randomBytes, randomUUID } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  InternalServerErrorException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import {
  CreateRentalContractDto,
  ResubmitRentalContractDto,
} from './dto/rental-contract-mutation.dto';
import {
  RentalCalculatedScheduleItem,
  RentalContractCalculationError,
  RentalContractCalculatorService,
} from './rental-contract-calculator.service';
import {
  RENTAL_CATEGORY_REGISTRY,
  RentalAttributeValidationError,
  RentalAttributes,
  RentalCategoryCode,
  RentalPricingUnitCode,
  RentalSubtypeCode,
  allowedPricingUnits,
  isRentalCategory,
  isRentalPricingUnit,
  isRentalSubtype,
  legacyPropertyTypeFor,
  validateRentalAttributes,
} from './rental-category.registry';
import { RentalContractAttachmentsService } from './rental-contract-attachments.service';
import {
  CreateRentalContractTransactionResult,
  RentalContractCommandRepository,
  RentalContractCreatedData,
  RentalContractResubmittedData,
  RentalPropertyPersistenceInput,
  RentalPropertyTypeValue,
  RentalRevisionPersistenceInput,
  ResubmitRentalContractTransactionResult,
} from './rental-contract-command.repository';

const RENTAL_CREATE_IDEMPOTENCY_SCOPE = 'rentals.contract.create';

const RENTAL_RESUBMIT_IDEMPOTENCY_SCOPE = 'rentals.contract.resubmit';

const IDEMPOTENCY_RECORD_TTL_MS = 24 * 60 * 60 * 1000;

const CONTRACT_CODE_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

const CONTRACT_CODE_LENGTH = 6;
const CONTRACT_CODE_CANDIDATE_COUNT = 8;

const MAX_MONEY_VALUE = 9_999_999_999.99;
const MAX_AREA_VALUE = 99_999_999.99;

type RentalMutationMode = 'CREATE' | 'RESUBMIT';

interface NormalizedRentalContractMutation {
  contractName: string;

  startDate: Date;
  startDateResponse: string;

  endDate: Date;
  endDateResponse: string;

  category: RentalCategoryCode;
  pricingUnit: RentalPricingUnitCode;

  /** Price per pricing unit (equals the monthly rent for MONTH). */
  unitPrice: number;

  /** Requested billing option (months / days / weeks per installment). */
  billingEveryUnits: number | null;

  securityDepositAmount: number;

  description: string;
  terms: string;
  notes: string;

  upfrontReceived: boolean;
  upfrontAmount: number;

  property: {
    name: string;
    type: RentalPropertyTypeValue | null;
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

    approximateAreaSqM: number | null;

    furnished: boolean;

    description: string | null;
  };
}

interface UnifiedScheduleCalculation {
  scheduledPaymentAmount: number;
  billingEveryUnits: number | null;
  totalAmount: number;
  fullMonthsCovered: number;
  remainderAmount: number;
  firstDeductionDate: Date | null;
  schedule: RentalCalculatedScheduleItem[];
}

@Injectable()
export class RentalContractCommandService {
  constructor(
    private readonly repository: RentalContractCommandRepository,
    private readonly calculator: RentalContractCalculatorService,
    private readonly config: ConfigService,
    private readonly attachments: RentalContractAttachmentsService,
  ) {}

  async createContract(
    userId: string,
    dto: CreateRentalContractDto,
    idempotencyKey: string | undefined,
  ): Promise<RentalContractCreatedData> {
    const normalized = this.normalizeMutation(dto, 'CREATE');

    const idempotencyKeyValue = this.requireIdempotencyKey(idempotencyKey);

    const authoritative = this.calculateAuthoritativeSchedule(normalized);

    const revision = this.buildRevisionPersistence(normalized, authoritative);

    const appLink = this.requireShareAppLink();

    const requestHash = this.hash(
      JSON.stringify(this.canonicalMutationPayload(normalized)),
    );

    const contractId = randomUUID();

    const displayId = `RNT-${contractId
      .replace(/-/g, '')
      .slice(0, 24)
      .toUpperCase()}`;

    let result: CreateRentalContractTransactionResult;

    try {
      result = await this.repository.createContractIdempotently({
        userId,

        idempotencyScope: RENTAL_CREATE_IDEMPOTENCY_SCOPE,

        idempotencyKeyHash: this.hash(idempotencyKeyValue),

        requestHash,

        idempotencyExpiresAt: new Date(Date.now() + IDEMPOTENCY_RECORD_TTL_MS),

        contractId,
        displayId,

        appLink,

        contractCodeCandidates: this.generateContractCodeCandidates(),

        revision,
      });
    } catch {
      throw this.creationFailed();
    }

    switch (result.kind) {
      case 'CREATED':
      case 'REPLAY':
        this.validateCreatedResult(result.data);
        return result.data;

      case 'FORBIDDEN':
        throw new ForbiddenException({
          code: 'RENTAL_CONTRACT_CREATION_FORBIDDEN',
          message: 'You cannot create a rental contract.',
          errors: [],
        });

      case 'IDEMPOTENCY_CONFLICT':
      case 'IDEMPOTENCY_IN_PROGRESS':
        throw new ConflictException({
          code: 'RENTAL_CONTRACT_CREATION_CONFLICT',
          message:
            'The rental contract creation conflicts with an existing submission.',
          errors: [],
        });
    }
  }

  async resubmitContract(
    contractId: string,
    userId: string,
    dto: ResubmitRentalContractDto,
    idempotencyKey: string | undefined,
  ): Promise<RentalContractResubmittedData> {
    const normalized = this.normalizeMutation(dto, 'RESUBMIT');

    const expectedRevisionNumber = this.normalizeExpectedRevisionNumber(
      dto.expectedRevisionNumber,
    );

    const attachmentIds = this.normalizeAttachmentIds(dto.attachmentIds);

    const idempotencyKeyValue = this.requireIdempotencyKey(idempotencyKey);

    const authoritative = this.calculateAuthoritativeSchedule(normalized);

    const revision = this.buildRevisionPersistence(normalized, authoritative);

    const requestHash = this.hash(
      JSON.stringify({
        contractId,
        expectedRevisionNumber,
        ...this.canonicalMutationPayload(normalized),
        ...(attachmentIds === undefined ? {} : { attachmentIds }),
      }),
    );

    let result: ResubmitRentalContractTransactionResult;

    try {
      result = await this.repository.resubmitContractIdempotently({
        userId,
        contractId,

        expectedRevisionNumber,

        idempotencyScope: RENTAL_RESUBMIT_IDEMPOTENCY_SCOPE,

        idempotencyKeyHash: this.hash(idempotencyKeyValue),

        requestHash,

        idempotencyExpiresAt: new Date(Date.now() + IDEMPOTENCY_RECORD_TTL_MS),

        revision,

        attachmentIds,
      });
    } catch {
      throw this.resubmitFailed();
    }

    switch (result.kind) {
      case 'RESUBMITTED':
        this.validateResubmittedResult(result.data);
        await this.attachments.releaseStorageKeys(result.discardedStorageKeys);
        return result.data;

      case 'REPLAY':
        this.validateResubmittedResult(result.data);
        return result.data;

      case 'ATTACHMENT_SET_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_ATTACHMENT_SET_CONFLICT',
          message:
            'The selected contract images are no longer available. Refresh the contract images and try again.',
          errors: [],
        });

      case 'CATEGORY_LOCKED':
        throw new BadRequestException({
          code: 'INVALID_RENTAL_CONTRACT_REVISION',
          message: 'The rental category cannot be changed after creation.',
          errors: [],
        });

      case 'CONTRACT_NOT_FOUND':
        throw new NotFoundException({
          code: 'RENTAL_CONTRACT_NOT_FOUND',
          message: 'The rental contract could not be found.',
          errors: [],
        });

      case 'FORBIDDEN':
        throw new ForbiddenException({
          code: 'RENTAL_CONTRACT_RESUBMIT_FORBIDDEN',
          message: 'You cannot resubmit this rental contract.',
          errors: [],
        });

      case 'REVISION_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_REVISION_CONFLICT',
          message: 'A newer rental contract revision is available.',
          errors: [],
        });

      case 'STATE_CONFLICT':
        throw new ConflictException({
          code: 'RENTAL_CONTRACT_STATE_CONFLICT',
          message:
            'The rental contract is no longer eligible for resubmission.',
          errors: [],
        });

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
    }
  }

  private normalizeMutation(
    dto: CreateRentalContractDto | ResubmitRentalContractDto,
    mode: RentalMutationMode,
  ): NormalizedRentalContractMutation {
    const contractName = this.requiredString(
      dto.contractName,
      100,
      mode,
      'Contract name is required.',
      2,
    );

    const startDate = this.dateOnly(
      dto.startDate,
      mode,
      'Start date is invalid.',
    );

    const endDate = this.dateOnly(dto.endDate, mode, 'End date is invalid.');

    const description = this.stringValue(
      dto.description,
      mode,
      'Contract description is invalid.',
    );

    const terms = this.stringValue(
      dto.terms,
      mode,
      'Contract terms are invalid.',
    );

    const notes = this.stringValue(
      dto.notes,
      mode,
      'Contract notes are invalid.',
    );

    if (!this.isRecord(dto.upfront)) {
      throw this.invalidPayload(
        mode,
        'Upfront payment information is invalid.',
      );
    }

    if (typeof dto.upfront.received !== 'boolean') {
      throw this.invalidPayload(mode, 'Upfront received value is invalid.');
    }

    let upfrontAmount = 0;

    if (dto.upfront.amount !== undefined) {
      upfrontAmount = this.numberValue(
        dto.upfront.amount,
        mode,
        'Upfront amount is invalid.',
      );
    }

    if (!this.isRecord(dto.property)) {
      throw this.invalidPayload(mode, 'Property information is invalid.');
    }

    const property = dto.property;

    // Requests from builds without rental categories omit these fields and
    // are treated as RESIDENTIAL + MONTH, exactly as before.
    const category = this.category(dto.category, mode);
    const definition = RENTAL_CATEGORY_REGISTRY[category];

    let subtype: RentalSubtypeCode;
    let legacyType: RentalPropertyTypeValue | null;

    if (category === 'RESIDENTIAL') {
      if (this.isAbsent(property.subtype)) {
        legacyType = this.propertyType(property.type, mode);
        subtype = legacyType;
      } else {
        subtype = this.subtype(property.subtype, category, mode);
        legacyType = legacyPropertyTypeFor(category, subtype);

        if (
          !this.isAbsent(property.type) &&
          this.propertyType(property.type, mode) !== legacyType
        ) {
          throw this.invalidPayload(
            mode,
            'Property type does not match the asset type.',
          );
        }
      }
    } else {
      if (!this.isAbsent(property.type)) {
        throw this.invalidPayload(
          mode,
          'Property type applies to residential contracts only.',
        );
      }

      subtype = this.subtype(property.subtype, category, mode);
      legacyType = null;
    }

    const pricingUnit = this.pricingUnit(dto.pricingUnit, mode);

    if (!allowedPricingUnits(category, subtype).includes(pricingUnit)) {
      throw this.invalidPayload(
        mode,
        'This pricing unit is not available for the selected asset type.',
      );
    }

    let unitPrice: number;
    let billingEveryUnits: number | null;

    if (pricingUnit === 'MONTH') {
      const monthlyRent = this.isAbsent(dto.monthlyRent)
        ? undefined
        : this.numberValue(dto.monthlyRent, mode, 'Monthly rent is invalid.');

      const genericPrice = this.isAbsent(dto.unitPrice)
        ? undefined
        : this.numberValue(dto.unitPrice, mode, 'Unit price is invalid.');

      if (monthlyRent === undefined && genericPrice === undefined) {
        throw this.invalidPayload(mode, 'Monthly rent is invalid.');
      }

      if (
        monthlyRent !== undefined &&
        genericPrice !== undefined &&
        Math.round(monthlyRent * 100) !== Math.round(genericPrice * 100)
      ) {
        throw this.invalidPayload(
          mode,
          'Monthly rent and unit price must match for monthly pricing.',
        );
      }

      unitPrice = (monthlyRent ?? genericPrice)!;

      const legacyFrequency = this.isAbsent(dto.paymentFrequencyMonths)
        ? undefined
        : this.integerValue(
            dto.paymentFrequencyMonths,
            mode,
            'Payment frequency is invalid.',
          );

      const genericFrequency = this.isAbsent(dto.billingEveryUnits)
        ? undefined
        : this.integerValue(
            dto.billingEveryUnits,
            mode,
            'Payment frequency is invalid.',
          );

      if (legacyFrequency === undefined && genericFrequency === undefined) {
        throw this.invalidPayload(mode, 'Payment frequency is invalid.');
      }

      if (
        legacyFrequency !== undefined &&
        genericFrequency !== undefined &&
        legacyFrequency !== genericFrequency
      ) {
        throw this.invalidPayload(mode, 'Payment frequency is invalid.');
      }

      billingEveryUnits = (legacyFrequency ?? genericFrequency)!;
    } else {
      if (!this.isAbsent(dto.monthlyRent)) {
        throw this.invalidPayload(
          mode,
          'Monthly rent applies to monthly pricing only.',
        );
      }

      if (!this.isAbsent(dto.paymentFrequencyMonths)) {
        throw this.invalidPayload(
          mode,
          'Monthly payment frequency applies to monthly pricing only.',
        );
      }

      unitPrice = this.numberValue(
        dto.unitPrice,
        mode,
        'Unit price is invalid.',
      );

      billingEveryUnits = this.isAbsent(dto.billingEveryUnits)
        ? null
        : this.integerValue(
            dto.billingEveryUnits,
            mode,
            'Payment frequency is invalid.',
          );
    }

    let securityDepositAmount = 0;

    if (!this.isAbsent(dto.securityDepositAmount)) {
      securityDepositAmount = this.numberValue(
        dto.securityDepositAmount,
        mode,
        'Security deposit is invalid.',
      );

      if (
        securityDepositAmount < 0 ||
        securityDepositAmount > MAX_MONEY_VALUE
      ) {
        throw this.invalidPayload(mode, 'Security deposit is invalid.');
      }

      this.assertMaximumTwoDecimals(
        securityDepositAmount,
        mode,
        'Security deposit is invalid.',
      );
    }

    let attributes: RentalAttributes;

    try {
      attributes = validateRentalAttributes(
        category,
        subtype,
        property.attributes,
      );
    } catch (error) {
      if (error instanceof RentalAttributeValidationError) {
        throw this.invalidPayload(mode, error.message);
      }

      throw error;
    }

    const columns = definition.columns;

    let approximateAreaSqM: number | null = null;

    if (columns.areaSqM) {
      approximateAreaSqM = this.numberValue(
        property.approximateAreaSqM,
        mode,
        'Property area is invalid.',
      );

      if (approximateAreaSqM <= 0 || approximateAreaSqM > MAX_AREA_VALUE) {
        throw this.invalidPayload(mode, 'Property area is invalid.');
      }

      this.assertMaximumTwoDecimals(
        approximateAreaSqM,
        mode,
        'Property area is invalid.',
      );
    } else {
      this.assertAbsent(
        property.approximateAreaSqM,
        mode,
        'Property area does not apply to this category.',
      );
    }

    let rooms: number | null = null;
    let bathrooms: number | null = null;
    let furnished = false;

    if (columns.residentialLayout) {
      const roomsOptional = (definition.optionalRoomsSubtypes ?? []).includes(
        subtype,
      );

      rooms =
        roomsOptional && this.isAbsent(property.rooms)
          ? null
          : this.nonNegativeSmallInteger(
              property.rooms,
              mode,
              'Rooms value is invalid.',
            );

      bathrooms =
        roomsOptional && this.isAbsent(property.bathrooms)
          ? null
          : this.nonNegativeSmallInteger(
              property.bathrooms,
              mode,
              'Bathrooms value is invalid.',
            );

      furnished = this.booleanValue(
        property.furnished,
        mode,
        'Furnished value is invalid.',
      );
    } else {
      this.assertAbsent(
        property.rooms,
        mode,
        'Rooms do not apply to this category.',
      );
      this.assertAbsent(
        property.bathrooms,
        mode,
        'Bathrooms do not apply to this category.',
      );

      if (!this.isAbsent(property.furnished) && property.furnished !== false) {
        throw this.invalidPayload(
          mode,
          'Furnished does not apply to this category.',
        );
      }
    }

    let buildingNumber: string | null = null;
    let floorNumber: string | null = null;
    let unitNumber: string | null = null;

    if (columns.buildingAddress) {
      buildingNumber = this.optionalString(
        property.buildingNumber,
        50,
        mode,
        'Building number is invalid.',
      );
      floorNumber = this.optionalString(
        property.floorNumber,
        50,
        mode,
        'Floor number is invalid.',
      );
      unitNumber = this.optionalString(
        property.unitNumber,
        50,
        mode,
        'Unit number is invalid.',
      );
    } else {
      this.assertAbsent(
        property.buildingNumber,
        mode,
        'Building number does not apply to this category.',
      );
      this.assertAbsent(
        property.floorNumber,
        mode,
        'Floor number does not apply to this category.',
      );
      this.assertAbsent(
        property.unitNumber,
        mode,
        'Unit number does not apply to this category.',
      );
    }

    return {
      contractName,

      startDate,
      startDateResponse: this.formatDateOnly(startDate),

      endDate,
      endDateResponse: this.formatDateOnly(endDate),

      category,
      pricingUnit,
      unitPrice,
      billingEveryUnits,
      securityDepositAmount,

      description,
      terms,
      notes,

      upfrontReceived: dto.upfront.received,
      upfrontAmount,

      property: {
        name: this.requiredString(
          property.name,
          100,
          mode,
          'Property name is required.',
          2,
        ),

        type: legacyType,
        subtype,
        attributes,

        governorate: this.requiredString(
          property.governorate,
          100,
          mode,
          'Governorate is required.',
        ),

        cityArea: this.requiredString(
          property.cityArea,
          160,
          mode,
          'City or area is required.',
        ),

        detailedAddress: this.requiredString(
          property.detailedAddress,
          500,
          mode,
          'Detailed address is required.',
        ),

        buildingNumber,
        floorNumber,
        unitNumber,

        rooms,
        bathrooms,

        approximateAreaSqM,

        furnished,

        description: this.optionalText(
          property.description,
          mode,
          'Property description is invalid.',
        ),
      },
    };
  }

  private calculateAuthoritativeSchedule(
    input: NormalizedRentalContractMutation,
  ): UnifiedScheduleCalculation {
    try {
      this.assertMoneyCapacity(
        input.unitPrice,
        input.pricingUnit === 'MONTH'
          ? 'Monthly rent is outside the supported range.'
          : 'Unit price is outside the supported range.',
      );

      this.assertMoneyCapacity(
        input.upfrontAmount,
        'Upfront amount is outside the supported range.',
      );

      let result: UnifiedScheduleCalculation;

      if (input.pricingUnit === 'MONTH') {
        const monthly = this.calculator.buildAuthoritativeSchedule({
          startDate: input.startDate,
          endDate: input.endDate,

          monthlyRent: input.unitPrice,

          paymentFrequencyMonths: input.billingEveryUnits ?? 0,

          upfrontReceived: input.upfrontReceived,

          upfrontAmount: input.upfrontAmount,

          allowAnnualFrequency: input.category === 'COMMERCIAL',
        });

        result = {
          scheduledPaymentAmount: monthly.scheduledPaymentAmount,
          billingEveryUnits: input.billingEveryUnits,
          totalAmount:
            Math.round(input.unitPrice * 100 * monthly.contractMonths) / 100,
          fullMonthsCovered: monthly.fullMonthsCovered,
          remainderAmount: monthly.remainderAmount,
          firstDeductionDate: monthly.firstDeductionDate,
          schedule: monthly.schedule,
        };
      } else {
        const shortTerm = this.calculator.buildShortTermSchedule({
          pricingUnit: input.pricingUnit,
          startDate: input.startDate,
          endDate: input.endDate,
          unitPrice: input.unitPrice,
          billingEveryUnits: input.billingEveryUnits,
          upfrontReceived: input.upfrontReceived,
          upfrontAmount: input.upfrontAmount,
        });

        result = {
          scheduledPaymentAmount: shortTerm.scheduledPaymentAmount,
          billingEveryUnits: shortTerm.billingEveryUnits,
          totalAmount: shortTerm.totalAmount,
          fullMonthsCovered: 0,
          remainderAmount: 0,
          firstDeductionDate: shortTerm.firstDeductionDate,
          schedule: shortTerm.schedule,
        };
      }

      this.assertMoneyCapacity(
        result.scheduledPaymentAmount,
        'Scheduled payment amount is outside the supported range.',
      );

      this.assertMoneyCapacity(
        result.totalAmount,
        'Total contract amount is outside the supported range.',
      );

      this.assertMoneyCapacity(
        result.remainderAmount,
        'Upfront remainder amount is outside the supported range.',
      );

      return result;
    } catch (error) {
      if (error instanceof RentalContractCalculationError) {
        throw new UnprocessableEntityException({
          code: 'RENTAL_CONTRACT_VALIDATION_FAILED',

          message:
            error.kind === 'POLICY_UNRESOLVED'
              ? 'The rental payment schedule cannot be finalized under the currently approved rules.'
              : error.message,

          errors: [],
        });
      }

      if (error instanceof UnprocessableEntityException) {
        throw error;
      }

      throw new UnprocessableEntityException({
        code: 'RENTAL_CONTRACT_VALIDATION_FAILED',
        message: 'The rental contract failed business validation.',
        errors: [],
      });
    }
  }

  private buildRevisionPersistence(
    normalized: NormalizedRentalContractMutation,
    authoritative: UnifiedScheduleCalculation,
  ): RentalRevisionPersistenceInput {
    const isMonth = normalized.pricingUnit === 'MONTH';

    const property: RentalPropertyPersistenceInput = {
      name: normalized.property.name,

      type: normalized.property.type,

      category: normalized.category,

      subtype: normalized.property.subtype,

      attributes: normalized.property.attributes,

      governorate: normalized.property.governorate,

      cityArea: normalized.property.cityArea,

      detailedAddress: normalized.property.detailedAddress,

      buildingNumber: normalized.property.buildingNumber,

      floorNumber: normalized.property.floorNumber,

      unitNumber: normalized.property.unitNumber,

      rooms: normalized.property.rooms,

      bathrooms: normalized.property.bathrooms,

      approximateAreaSqMDb:
        normalized.property.approximateAreaSqM === null
          ? null
          : this.toDecimalString(normalized.property.approximateAreaSqM),

      furnished: normalized.property.furnished,

      description: normalized.property.description,
    };

    return {
      contractName: normalized.contractName,

      startDate: normalized.startDate,

      startDateResponse: normalized.startDateResponse,

      endDate: normalized.endDate,

      endDateResponse: normalized.endDateResponse,

      // Legacy monthly columns stay NULL for DAY / WEEK pricing.
      monthlyRentDb: isMonth
        ? this.toDecimalString(normalized.unitPrice)
        : null,

      monthlyRentResponse: isMonth ? normalized.unitPrice : null,

      paymentFrequencyMonths: isMonth ? authoritative.billingEveryUnits : null,

      pricingUnit: normalized.pricingUnit,

      unitPriceDb: this.toDecimalString(normalized.unitPrice),

      unitPriceResponse: normalized.unitPrice,

      billingEveryUnits: authoritative.billingEveryUnits,

      securityDepositAmountDb: this.toDecimalString(
        normalized.securityDepositAmount,
      ),

      securityDepositAmountResponse: normalized.securityDepositAmount,

      totalAmountResponse: authoritative.totalAmount,

      scheduledPaymentAmountDb: this.toDecimalString(
        authoritative.scheduledPaymentAmount,
      ),

      scheduledPaymentAmountResponse: authoritative.scheduledPaymentAmount,

      description: normalized.description,

      terms: normalized.terms,

      notes: normalized.notes,

      upfrontReceived: normalized.upfrontReceived,

      upfrontAmountDb: this.toDecimalString(normalized.upfrontAmount),

      upfrontAmountResponse: normalized.upfrontAmount,

      upfrontFullMonthsCovered: authoritative.fullMonthsCovered,

      upfrontRemainderAmountDb: this.toDecimalString(
        authoritative.remainderAmount,
      ),

      upfrontRemainderAmountResponse: authoritative.remainderAmount,

      firstDeductionDate: authoritative.firstDeductionDate,

      firstDeductionDateResponse:
        authoritative.firstDeductionDate === null
          ? null
          : this.formatDateOnly(authoritative.firstDeductionDate),

      property,

      schedule: authoritative.schedule.map((item) => ({
        sequence: item.sequence,

        periodStart: item.periodStart,

        periodStartResponse: this.formatDateOnly(item.periodStart),

        periodEnd: item.periodEnd,

        periodEndResponse: this.formatDateOnly(item.periodEnd),

        scheduledDate: item.scheduledDate,

        scheduledDateResponse: this.formatDateOnly(item.scheduledDate),

        amountDb: this.toDecimalString(item.amount),

        amountResponse: item.amount,
      })),
    };
  }

  /**
   * Canonical request payload for idempotency hashing. Category fields are
   * only included when they differ from the pre-category defaults, so a
   * legacy residential monthly request hashes exactly as it did before.
   */
  private canonicalMutationPayload(input: NormalizedRentalContractMutation) {
    const isMonth = input.pricingUnit === 'MONTH';

    const legacySubtype =
      input.category === 'RESIDENTIAL' &&
      input.property.type === input.property.subtype;

    return {
      contractName: input.contractName,

      startDate: input.startDateResponse,

      endDate: input.endDateResponse,

      monthlyRent: isMonth ? input.unitPrice : null,

      paymentFrequencyMonths: isMonth ? input.billingEveryUnits : null,

      ...(input.category === 'RESIDENTIAL' ? {} : { category: input.category }),

      ...(isMonth
        ? {}
        : {
            pricingUnit: input.pricingUnit,
            unitPrice: input.unitPrice,
            billingEveryUnits: input.billingEveryUnits,
          }),

      ...(input.securityDepositAmount === 0
        ? {}
        : { securityDepositAmount: input.securityDepositAmount }),

      description: input.description,

      terms: input.terms,

      notes: input.notes,

      upfront: {
        received: input.upfrontReceived,

        amount: input.upfrontAmount,
      },

      property: {
        name: input.property.name,

        type: input.property.type,

        ...(legacySubtype ? {} : { subtype: input.property.subtype }),

        ...(Object.keys(input.property.attributes).length === 0
          ? {}
          : { attributes: input.property.attributes }),

        governorate: input.property.governorate,

        cityArea: input.property.cityArea,

        detailedAddress: input.property.detailedAddress,

        buildingNumber: input.property.buildingNumber,

        floorNumber: input.property.floorNumber,

        unitNumber: input.property.unitNumber,

        rooms: input.property.rooms,

        bathrooms: input.property.bathrooms,

        approximateAreaSqM: input.property.approximateAreaSqM,

        furnished: input.property.furnished,

        description: input.property.description,
      },
    };
  }

  private normalizeExpectedRevisionNumber(value: unknown): number {
    if (typeof value !== 'number' || !Number.isInteger(value) || value < 1) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_CONTRACT_REVISION',
        message: 'Expected revision number is invalid.',
        errors: [],
      });
    }

    return value;
  }

  private normalizeAttachmentIds(value: unknown): string[] | undefined {
    if (value === undefined) {
      return undefined;
    }

    const uuidPattern =
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

    if (
      !Array.isArray(value) ||
      value.length > 5 ||
      value.some(
        (item) => typeof item !== 'string' || !uuidPattern.test(item),
      ) ||
      new Set(value.map((item: string) => item.toLowerCase())).size !==
        value.length
    ) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_CONTRACT_REVISION',
        message: 'Contract images are invalid.',
        errors: [],
      });
    }

    return (value as string[]).map((item) => item.toLowerCase());
  }

  private requireIdempotencyKey(value: string | undefined): string {
    if (typeof value !== 'string') {
      throw this.idempotencyKeyRequired();
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      throw this.idempotencyKeyRequired();
    }

    return normalized;
  }

  private requireShareAppLink(): string {
    const value = this.config.get<string>('rentals.shareAppLink')?.trim() ?? '';

    if (value.length === 0) {
      throw this.creationFailed();
    }

    return value;
  }

  private generateContractCodeCandidates(): string[] {
    const candidates = new Set<string>();

    while (candidates.size < CONTRACT_CODE_CANDIDATE_COUNT) {
      const random = randomBytes(CONTRACT_CODE_LENGTH);

      let candidate = '';

      for (let index = 0; index < CONTRACT_CODE_LENGTH; index += 1) {
        candidate +=
          CONTRACT_CODE_ALPHABET[random[index] % CONTRACT_CODE_ALPHABET.length];
      }

      candidates.add(candidate);
    }

    return [...candidates];
  }

  private category(
    value: unknown,
    mode: RentalMutationMode,
  ): RentalCategoryCode {
    if (this.isAbsent(value)) {
      return 'RESIDENTIAL';
    }

    const normalized =
      typeof value === 'string' ? value.trim().toUpperCase() : value;

    if (!isRentalCategory(normalized)) {
      throw this.invalidPayload(mode, 'Rental category is invalid.');
    }

    return normalized;
  }

  private subtype(
    value: unknown,
    category: RentalCategoryCode,
    mode: RentalMutationMode,
  ): RentalSubtypeCode {
    const normalized =
      typeof value === 'string' ? value.trim().toUpperCase() : value;

    if (
      !isRentalSubtype(normalized) ||
      !RENTAL_CATEGORY_REGISTRY[category].subtypes.includes(normalized)
    ) {
      throw this.invalidPayload(mode, 'Asset type is invalid.');
    }

    return normalized;
  }

  private pricingUnit(
    value: unknown,
    mode: RentalMutationMode,
  ): RentalPricingUnitCode {
    if (this.isAbsent(value)) {
      return 'MONTH';
    }

    const normalized =
      typeof value === 'string' ? value.trim().toUpperCase() : value;

    if (!isRentalPricingUnit(normalized)) {
      throw this.invalidPayload(mode, 'Pricing unit is invalid.');
    }

    return normalized;
  }

  private isAbsent(value: unknown): boolean {
    return (
      value === undefined ||
      value === null ||
      (typeof value === 'string' && value.trim().length === 0)
    );
  }

  private assertAbsent(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): void {
    if (!this.isAbsent(value)) {
      throw this.invalidPayload(mode, message);
    }
  }

  private propertyType(
    value: unknown,
    mode: RentalMutationMode,
  ): RentalPropertyTypeValue {
    if (typeof value !== 'string') {
      throw this.invalidPayload(mode, 'Property type is invalid.');
    }

    const normalized = value.trim().toUpperCase();

    if (
      normalized !== 'APARTMENT' &&
      normalized !== 'STUDIO' &&
      normalized !== 'HOUSE' &&
      normalized !== 'VILLA' &&
      normalized !== 'OTHER'
    ) {
      throw this.invalidPayload(mode, 'Property type is invalid.');
    }

    return normalized;
  }

  private dateOnly(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): Date {
    if (typeof value !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
      throw this.invalidPayload(mode, message);
    }

    const parsed = new Date(`${value}T00:00:00.000Z`);

    if (
      !Number.isFinite(parsed.getTime()) ||
      this.formatDateOnly(parsed) !== value
    ) {
      throw this.invalidPayload(mode, message);
    }

    return parsed;
  }

  private requiredString(
    value: unknown,
    maxLength: number,
    mode: RentalMutationMode,
    message: string,
    minLength = 1,
  ): string {
    if (typeof value !== 'string') {
      throw this.invalidPayload(mode, message);
    }

    const normalized = value.trim();

    if (normalized.length < minLength || normalized.length > maxLength) {
      throw this.invalidPayload(mode, message);
    }

    return normalized;
  }

  private stringValue(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): string {
    if (typeof value !== 'string') {
      throw this.invalidPayload(mode, message);
    }

    return value.trim();
  }

  private optionalString(
    value: unknown,
    maxLength: number,
    mode: RentalMutationMode,
    message: string,
  ): string | null {
    if (value === null || value === undefined) {
      return null;
    }

    if (typeof value !== 'string') {
      throw this.invalidPayload(mode, message);
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      return null;
    }

    if (normalized.length > maxLength) {
      throw this.invalidPayload(mode, message);
    }

    return normalized;
  }

  private optionalText(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): string | null {
    if (value === null || value === undefined) {
      return null;
    }

    if (typeof value !== 'string') {
      throw this.invalidPayload(mode, message);
    }

    const normalized = value.trim();

    return normalized.length === 0 ? null : normalized;
  }

  private numberValue(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): number {
    if (typeof value !== 'number' || !Number.isFinite(value)) {
      throw this.invalidPayload(mode, message);
    }

    return value;
  }

  private integerValue(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): number {
    const normalized = this.numberValue(value, mode, message);

    if (!Number.isInteger(normalized)) {
      throw this.invalidPayload(mode, message);
    }

    return normalized;
  }

  private nonNegativeSmallInteger(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): number {
    const normalized = this.integerValue(value, mode, message);

    if (normalized < 0 || normalized > 32767) {
      throw this.invalidPayload(mode, message);
    }

    return normalized;
  }

  private booleanValue(
    value: unknown,
    mode: RentalMutationMode,
    message: string,
  ): boolean {
    if (typeof value !== 'boolean') {
      throw this.invalidPayload(mode, message);
    }

    return value;
  }

  private isRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === 'object' && value !== null && !Array.isArray(value);
  }

  private assertMaximumTwoDecimals(
    value: number,
    mode: RentalMutationMode,
    message: string,
  ): void {
    const cents = value * 100;

    if (Math.abs(cents - Math.round(cents)) > 0.000001) {
      throw this.invalidPayload(mode, message);
    }
  }

  private assertMoneyCapacity(value: number, message: string): void {
    if (!Number.isFinite(value) || value < 0 || value > MAX_MONEY_VALUE) {
      throw new UnprocessableEntityException({
        code: 'RENTAL_CONTRACT_VALIDATION_FAILED',
        message,
        errors: [],
      });
    }
  }

  private toDecimalString(value: number): string {
    return value.toFixed(2);
  }

  private formatDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private hash(value: string): string {
    return createHash('sha256').update(value).digest('hex');
  }

  private validateCreatedResult(data: RentalContractCreatedData): void {
    if (
      data.contractId.trim().length === 0 ||
      data.displayId.trim().length === 0 ||
      data.contractName.trim().length === 0 ||
      data.status !== 'DRAFT' ||
      data.revisionNumber !== 1 ||
      data.share.contractCode.length !== 6 ||
      !/^[A-Z0-9]{6}$/.test(data.share.contractCode) ||
      !data.share.codeAvailable ||
      data.share.appLink.trim().length === 0 ||
      !Number.isFinite(Date.parse(data.createdAt))
    ) {
      throw this.creationFailed();
    }
  }

  private validateResubmittedResult(data: RentalContractResubmittedData): void {
    if (
      data.contractId.trim().length === 0 ||
      data.status !== 'WAITING_FOR_TENANT_REVIEW' ||
      !Number.isInteger(data.revisionNumber) ||
      data.revisionNumber < 2 ||
      !Number.isFinite(data.scheduledPaymentAmount) ||
      !Number.isFinite(Date.parse(data.updatedAt))
    ) {
      throw this.resubmitFailed();
    }
  }

  private invalidPayload(
    mode: RentalMutationMode,
    message: string,
  ): BadRequestException {
    return new BadRequestException({
      code:
        mode === 'CREATE'
          ? 'INVALID_RENTAL_CONTRACT'
          : 'INVALID_RENTAL_CONTRACT_REVISION',

      message,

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

  private creationFailed(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'RENTAL_CONTRACT_CREATION_FAILED',
      message: 'The rental contract could not be created.',
      errors: [],
    });
  }

  private resubmitFailed(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'RENTAL_CONTRACT_RESUBMIT_FAILED',
      message: 'The rental contract could not be resubmitted.',
      errors: [],
    });
  }
}
