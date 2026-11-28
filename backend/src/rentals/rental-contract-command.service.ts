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
  RentalContractCalculationError,
  RentalContractCalculatorService,
} from './rental-contract-calculator.service';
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

  monthlyRent: number;
  paymentFrequencyMonths: number;

  description: string;
  terms: string;
  notes: string;

  upfrontReceived: boolean;
  upfrontAmount: number;

  property: {
    name: string;
    type: RentalPropertyTypeValue;

    governorate: string;
    cityArea: string;
    detailedAddress: string;

    buildingNumber: string | null;
    floorNumber: string | null;
    unitNumber: string | null;

    rooms: number;
    bathrooms: number;

    approximateAreaSqM: number;

    furnished: boolean;

    description: string | null;
  };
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

    const monthlyRent = this.numberValue(
      dto.monthlyRent,
      mode,
      'Monthly rent is invalid.',
    );

    const paymentFrequencyMonths = this.integerValue(
      dto.paymentFrequencyMonths,
      mode,
      'Payment frequency is invalid.',
    );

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

    const propertyType = this.propertyType(dto.property.type, mode);

    const approximateAreaSqM = this.numberValue(
      dto.property.approximateAreaSqM,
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

    return {
      contractName,

      startDate,
      startDateResponse: this.formatDateOnly(startDate),

      endDate,
      endDateResponse: this.formatDateOnly(endDate),

      monthlyRent,

      paymentFrequencyMonths,

      description,
      terms,
      notes,

      upfrontReceived: dto.upfront.received,
      upfrontAmount,

      property: {
        name: this.requiredString(
          dto.property.name,
          100,
          mode,
          'Property name is required.',
          2,
        ),

        type: propertyType,

        governorate: this.requiredString(
          dto.property.governorate,
          100,
          mode,
          'Governorate is required.',
        ),

        cityArea: this.requiredString(
          dto.property.cityArea,
          160,
          mode,
          'City or area is required.',
        ),

        detailedAddress: this.requiredString(
          dto.property.detailedAddress,
          500,
          mode,
          'Detailed address is required.',
        ),

        buildingNumber: this.optionalString(
          dto.property.buildingNumber,
          50,
          mode,
          'Building number is invalid.',
        ),

        floorNumber: this.optionalString(
          dto.property.floorNumber,
          50,
          mode,
          'Floor number is invalid.',
        ),

        unitNumber: this.optionalString(
          dto.property.unitNumber,
          50,
          mode,
          'Unit number is invalid.',
        ),

        rooms: this.nonNegativeSmallInteger(
          dto.property.rooms,
          mode,
          'Rooms value is invalid.',
        ),

        bathrooms: this.nonNegativeSmallInteger(
          dto.property.bathrooms,
          mode,
          'Bathrooms value is invalid.',
        ),

        approximateAreaSqM,

        furnished: this.booleanValue(
          dto.property.furnished,
          mode,
          'Furnished value is invalid.',
        ),

        description: this.optionalText(
          dto.property.description,
          mode,
          'Property description is invalid.',
        ),
      },
    };
  }

  private calculateAuthoritativeSchedule(
    input: NormalizedRentalContractMutation,
  ) {
    try {
      const result = this.calculator.buildAuthoritativeSchedule({
        startDate: input.startDate,
        endDate: input.endDate,

        monthlyRent: input.monthlyRent,

        paymentFrequencyMonths: input.paymentFrequencyMonths,

        upfrontReceived: input.upfrontReceived,

        upfrontAmount: input.upfrontAmount,
      });

      this.assertMoneyCapacity(
        input.monthlyRent,
        'Monthly rent is outside the supported range.',
      );

      this.assertMoneyCapacity(
        input.upfrontAmount,
        'Upfront amount is outside the supported range.',
      );

      this.assertMoneyCapacity(
        result.scheduledPaymentAmount,
        'Scheduled payment amount is outside the supported range.',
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
    authoritative: ReturnType<
      RentalContractCalculatorService['buildAuthoritativeSchedule']
    >,
  ): RentalRevisionPersistenceInput {
    const property: RentalPropertyPersistenceInput = {
      name: normalized.property.name,

      type: normalized.property.type,

      governorate: normalized.property.governorate,

      cityArea: normalized.property.cityArea,

      detailedAddress: normalized.property.detailedAddress,

      buildingNumber: normalized.property.buildingNumber,

      floorNumber: normalized.property.floorNumber,

      unitNumber: normalized.property.unitNumber,

      rooms: normalized.property.rooms,

      bathrooms: normalized.property.bathrooms,

      approximateAreaSqMDb: this.toDecimalString(
        normalized.property.approximateAreaSqM,
      ),

      furnished: normalized.property.furnished,

      description: normalized.property.description,
    };

    return {
      contractName: normalized.contractName,

      startDate: normalized.startDate,

      startDateResponse: normalized.startDateResponse,

      endDate: normalized.endDate,

      endDateResponse: normalized.endDateResponse,

      monthlyRentDb: this.toDecimalString(normalized.monthlyRent),

      monthlyRentResponse: normalized.monthlyRent,

      paymentFrequencyMonths: normalized.paymentFrequencyMonths,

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

      firstDeductionDateResponse: this.formatDateOnly(
        authoritative.firstDeductionDate,
      ),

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

  private canonicalMutationPayload(input: NormalizedRentalContractMutation) {
    return {
      contractName: input.contractName,

      startDate: input.startDateResponse,

      endDate: input.endDateResponse,

      monthlyRent: input.monthlyRent,

      paymentFrequencyMonths: input.paymentFrequencyMonths,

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
