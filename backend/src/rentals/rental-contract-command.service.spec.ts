import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import {
  CreateRentalContractDto,
  ResubmitRentalContractDto,
} from './dto/rental-contract-mutation.dto';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import {
  CreateRentalContractTransactionInput,
  CreateRentalContractTransactionResult,
  RentalContractCommandRepository,
  RentalContractCreatedData,
  RentalContractResubmittedData,
  ResubmitRentalContractTransactionInput,
  ResubmitRentalContractTransactionResult,
} from './rental-contract-command.repository';
import { RentalContractAttachmentsService } from './rental-contract-attachments.service';
import { RentalContractCommandService } from './rental-contract-command.service';

describe('RentalContractCommandService', () => {
  const shareAppLink = 'https://training.example.test/rentals/join';

  let service: RentalContractCommandService;

  let createContractIdempotently: jest.Mock<
    Promise<CreateRentalContractTransactionResult>,
    [CreateRentalContractTransactionInput]
  >;

  let resubmitContractIdempotently: jest.Mock<
    Promise<ResubmitRentalContractTransactionResult>,
    [ResubmitRentalContractTransactionInput]
  >;

  beforeEach(() => {
    createContractIdempotently = jest.fn(
      (
        input: CreateRentalContractTransactionInput,
      ): Promise<CreateRentalContractTransactionResult> =>
        Promise.resolve({
          kind: 'CREATED',
          data: buildCreatedData(input),
        }),
    );

    resubmitContractIdempotently = jest.fn(
      (
        input: ResubmitRentalContractTransactionInput,
      ): Promise<ResubmitRentalContractTransactionResult> =>
        Promise.resolve({
          kind: 'RESUBMITTED',
          data: buildResubmittedData(input),
          discardedStorageKeys: [],
        }),
    );

    const repository = {
      createContractIdempotently,
      resubmitContractIdempotently,
    } as unknown as RentalContractCommandRepository;

    const config = {
      get: jest.fn((key: string) => {
        if (key === 'rentals.shareAppLink') {
          return shareAppLink;
        }

        return undefined;
      }),
    } as unknown as ConfigService;

    service = new RentalContractCommandService(
      repository,
      new RentalContractCalculatorService(),
      config,
      {
        releaseStorageKeys: jest.fn().mockResolvedValue(undefined),
      } as unknown as RentalContractAttachmentsService,
    );
  });

  function validCreateDto(): CreateRentalContractDto {
    return {
      contractName: 'Apartment 12 Rental',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      description: 'Training rental contract.',
      terms: 'Simulated rental terms.',
      notes: 'Landlord contract notes.',

      upfront: {
        received: true,
        amount: 900,
      },

      property: {
        name: 'Al Yasmeen Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Training address only',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Synthetic property used for the training project.',
      },
    };
  }

  function validResubmitDto(): ResubmitRentalContractDto {
    return {
      ...validCreateDto(),
      contractName: 'Corrected Apartment Rental',
      notes: 'Updated after tenant feedback.',
      expectedRevisionNumber: 2,
    };
  }

  function buildCreatedData(
    input: CreateRentalContractTransactionInput,
  ): RentalContractCreatedData {
    return {
      contractId: input.contractId,
      displayId: input.displayId,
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
        contractCode: input.contractCodeCandidates[0],
        codeAvailable: true,
      },

      createdAt: '2026-08-28T20:00:00.000Z',
    };
  }

  function buildResubmittedData(
    input: ResubmitRentalContractTransactionInput,
  ): RentalContractResubmittedData {
    return {
      contractId: input.contractId,
      status: 'WAITING_FOR_TENANT_REVIEW',
      revisionNumber: input.expectedRevisionNumber + 1,

      scheduledPaymentAmount: input.revision.scheduledPaymentAmountResponse,

      updatedAt: '2026-08-28T20:10:00.000Z',
    };
  }

  async function captureError(
    action: () => Promise<unknown>,
  ): Promise<unknown> {
    try {
      await action();

      throw new Error('Expected operation to fail.');
    } catch (error: unknown) {
      return error;
    }
  }

  it('creates an authoritative initial rental contract submission', async () => {
    const result = await service.createContract(
      'landlord-1',
      validCreateDto(),
      'create-key-1',
    );

    expect(createContractIdempotently).toHaveBeenCalledTimes(1);

    const input = createContractIdempotently.mock.calls[0][0];

    expect(input.userId).toBe('landlord-1');

    expect(input.idempotencyScope).toBe('rentals.contract.create');

    expect(input.idempotencyKeyHash).toMatch(/^[a-f0-9]{64}$/);

    expect(input.requestHash).toMatch(/^[a-f0-9]{64}$/);

    expect(input.contractId).toMatch(/^[0-9a-f-]{36}$/);

    expect(input.displayId).toMatch(/^RNT-[A-F0-9]{24}$/);

    expect(input.appLink).toBe(shareAppLink);

    expect(input.contractCodeCandidates).toHaveLength(8);

    expect(new Set(input.contractCodeCandidates).size).toBe(8);

    for (const candidate of input.contractCodeCandidates) {
      expect(candidate).toMatch(/^[A-Z0-9]{6}$/);
    }

    expect(input.revision.contractName).toBe('Apartment 12 Rental');

    expect(input.revision.monthlyRentDb).toBe('450.00');

    expect(input.revision.paymentFrequencyMonths).toBe(1);

    expect(input.revision.scheduledPaymentAmountDb).toBe('450.00');

    expect(input.revision.upfrontAmountDb).toBe('900.00');

    expect(input.revision.upfrontFullMonthsCovered).toBe(2);

    expect(input.revision.upfrontRemainderAmountDb).toBe('0.00');

    expect(input.revision.firstDeductionDateResponse).toBe('2027-03-01');

    expect(input.revision.schedule).toHaveLength(10);

    expect(input.revision.schedule[0]).toMatchObject({
      sequence: 1,
      periodStartResponse: '2027-03-01',
      periodEndResponse: '2027-03-31',
      scheduledDateResponse: '2027-03-01',
      amountDb: '450.00',
      amountResponse: 450,
    });

    expect(result).toMatchObject({
      status: 'DRAFT',
      revisionNumber: 1,
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      scheduledPaymentAmount: 450,
      category: 'RESIDENTIAL',
      subtype: 'APARTMENT',
      pricingUnit: 'MONTH',
      unitPrice: 450,
      billingEveryUnits: 1,
      securityDepositAmount: 0,
      totalAmount: 5400,
      startDate: '2027-01-01',
      endDate: '2027-12-31',

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2027-03-01',
      },

      share: {
        appLink: shareAppLink,
        codeAvailable: true,
      },
    });

    expect(result.share.contractCode).toMatch(/^[A-Z0-9]{6}$/);
  });

  it('requires Idempotency-Key for contract creation', async () => {
    const error = await captureError(() =>
      service.createContract('landlord-1', validCreateDto(), undefined),
    );

    expect(error).toBeInstanceOf(BadRequestException);

    if (!(error instanceof BadRequestException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'IDEMPOTENCY_KEY_REQUIRED',
      message: 'A valid Idempotency-Key header is required.',
      errors: [],
    });

    expect(createContractIdempotently).not.toHaveBeenCalled();
  });

  it('rejects invalid contract and property names before persistence', async () => {
    const dto = validCreateDto();

    dto.contractName = 'A';

    const firstError = await captureError(() =>
      service.createContract('landlord-1', dto, 'invalid-name-key'),
    );

    expect(firstError).toBeInstanceOf(BadRequestException);

    const propertyDto = validCreateDto();

    propertyDto.property = {
      ...(propertyDto.property as Record<string, unknown>),
      name: 'X',
    };

    const secondError = await captureError(() =>
      service.createContract('landlord-1', propertyDto, 'invalid-property-key'),
    );

    expect(secondError).toBeInstanceOf(BadRequestException);

    expect(createContractIdempotently).not.toHaveBeenCalled();
  });

  it('does not invent unresolved upfront remainder behavior', async () => {
    const dto = validCreateDto();

    dto.upfront = {
      received: true,
      amount: 950,
    };

    const error = await captureError(() =>
      service.createContract('landlord-1', dto, 'remainder-key'),
    );

    expect(error).toBeInstanceOf(UnprocessableEntityException);

    if (!(error instanceof UnprocessableEntityException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_VALIDATION_FAILED',
      message:
        'The rental payment schedule cannot be finalized under the currently approved rules.',
      errors: [],
    });

    expect(createContractIdempotently).not.toHaveBeenCalled();
  });

  it('maps creation idempotency conflict without creating another contract', async () => {
    createContractIdempotently.mockResolvedValueOnce({
      kind: 'IDEMPOTENCY_CONFLICT',
    });

    const error = await captureError(() =>
      service.createContract('landlord-1', validCreateDto(), 'conflict-key'),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_CREATION_CONFLICT',
      message:
        'The rental contract creation conflicts with an existing submission.',
      errors: [],
    });
  });

  it('maps forbidden creation from authoritative repository state', async () => {
    createContractIdempotently.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    const error = await captureError(() =>
      service.createContract('landlord-1', validCreateDto(), 'forbidden-key'),
    );

    expect(error).toBeInstanceOf(ForbiddenException);

    if (!(error instanceof ForbiddenException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_CREATION_FORBIDDEN',
      message: 'You cannot create a rental contract.',
      errors: [],
    });
  });

  it('resubmits a corrected authoritative revision', async () => {
    const result = await service.resubmitContract(
      'contract-1',
      'landlord-1',
      validResubmitDto(),
      'resubmit-key-1',
    );

    expect(resubmitContractIdempotently).toHaveBeenCalledTimes(1);

    const input = resubmitContractIdempotently.mock.calls[0][0];

    expect(input).toMatchObject({
      userId: 'landlord-1',
      contractId: 'contract-1',
      expectedRevisionNumber: 2,
      idempotencyScope: 'rentals.contract.resubmit',
    });

    expect(input.revision.contractName).toBe('Corrected Apartment Rental');

    expect(input.revision.notes).toBe('Updated after tenant feedback.');

    expect(input.revision.schedule).toHaveLength(10);

    expect(result).toEqual({
      contractId: 'contract-1',
      status: 'WAITING_FOR_TENANT_REVIEW',
      revisionNumber: 3,
      scheduledPaymentAmount: 450,
      updatedAt: '2026-08-28T20:10:00.000Z',
    });
  });

  it('rejects invalid expected revision before repository mutation', async () => {
    const dto = validResubmitDto();

    dto.expectedRevisionNumber = 0;

    const error = await captureError(() =>
      service.resubmitContract(
        'contract-1',
        'landlord-1',
        dto,
        'invalid-revision-key',
      ),
    );

    expect(error).toBeInstanceOf(BadRequestException);

    if (!(error instanceof BadRequestException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'INVALID_RENTAL_CONTRACT_REVISION',
      message: 'Expected revision number is invalid.',
      errors: [],
    });

    expect(resubmitContractIdempotently).not.toHaveBeenCalled();
  });

  it('maps stale revision conflict', async () => {
    resubmitContractIdempotently.mockResolvedValueOnce({
      kind: 'REVISION_CONFLICT',
    });

    const error = await captureError(() =>
      service.resubmitContract(
        'contract-1',
        'landlord-1',
        validResubmitDto(),
        'revision-conflict-key',
      ),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_REVISION_CONFLICT',
      message: 'A newer rental contract revision is available.',
      errors: [],
    });
  });

  it('maps resubmit lifecycle conflict', async () => {
    resubmitContractIdempotently.mockResolvedValueOnce({
      kind: 'STATE_CONFLICT',
    });

    const error = await captureError(() =>
      service.resubmitContract(
        'contract-1',
        'landlord-1',
        validResubmitDto(),
        'state-conflict-key',
      ),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_STATE_CONFLICT',
      message: 'The rental contract is no longer eligible for resubmission.',
      errors: [],
    });
  });

  it('maps missing and unauthorized contracts during resubmit', async () => {
    resubmitContractIdempotently.mockResolvedValueOnce({
      kind: 'CONTRACT_NOT_FOUND',
    });

    const notFound = await captureError(() =>
      service.resubmitContract(
        'missing-contract',
        'landlord-1',
        validResubmitDto(),
        'missing-key',
      ),
    );

    expect(notFound).toBeInstanceOf(NotFoundException);

    if (!(notFound instanceof NotFoundException)) {
      throw notFound;
    }

    expect(notFound.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'The rental contract could not be found.',
      errors: [],
    });

    resubmitContractIdempotently.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    const forbidden = await captureError(() =>
      service.resubmitContract(
        'contract-1',
        'tenant-1',
        validResubmitDto(),
        'forbidden-resubmit-key',
      ),
    );

    expect(forbidden).toBeInstanceOf(ForbiddenException);

    if (!(forbidden instanceof ForbiddenException)) {
      throw forbidden;
    }

    expect(forbidden.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_RESUBMIT_FORBIDDEN',
      message: 'You cannot resubmit this rental contract.',
      errors: [],
    });
  });

  it('returns the original completed result on repository replay', async () => {
    const inputData: RentalContractCreatedData = {
      contractId: '11111111-1111-4111-8111-111111111111',
      displayId: 'RNT-111111111111111111111111',
      contractName: 'Replay Contract',
      status: 'DRAFT',
      revisionNumber: 1,
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      scheduledPaymentAmount: 450,
      category: 'RESIDENTIAL',
      subtype: 'APARTMENT',
      pricingUnit: 'MONTH',
      unitPrice: 450,
      billingEveryUnits: 1,
      securityDepositAmount: 0,
      totalAmount: 5400,
      startDate: '2027-01-01',
      endDate: '2027-12-31',

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2027-03-01',
      },

      schedule: [],

      share: {
        appLink: shareAppLink,
        contractCode: 'AB12CD',
        codeAvailable: true,
      },

      createdAt: '2026-08-28T20:00:00.000Z',
    };

    createContractIdempotently.mockResolvedValueOnce({
      kind: 'REPLAY',
      data: inputData,
    });

    await expect(
      service.createContract('landlord-1', validCreateDto(), 'replay-key'),
    ).resolves.toEqual(inputData);
  });
});
