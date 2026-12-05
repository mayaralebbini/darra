import { createHash } from 'node:crypto';

import {
  BadRequestException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { CreateRentalContractDto } from './dto/rental-contract-mutation.dto';
import { RentalContractAttachmentsService } from './rental-contract-attachments.service';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import {
  CreateRentalContractTransactionInput,
  CreateRentalContractTransactionResult,
  RentalContractCommandRepository,
  ResubmitRentalContractTransactionInput,
  ResubmitRentalContractTransactionResult,
} from './rental-contract-command.repository';
import { RentalContractCommandService } from './rental-contract-command.service';

/**
 * Rental categories: backward compatibility of legacy residential payloads
 * and backend-authoritative validation of the new categories.
 */
describe('RentalContractCommandService (rental categories)', () => {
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
    createContractIdempotently = jest.fn<
      Promise<CreateRentalContractTransactionResult>,
      [CreateRentalContractTransactionInput]
    >(() => Promise.resolve({ kind: 'FORBIDDEN' }));
    resubmitContractIdempotently = jest.fn<
      Promise<ResubmitRentalContractTransactionResult>,
      [ResubmitRentalContractTransactionInput]
    >(() => Promise.resolve({ kind: 'CATEGORY_LOCKED' }));

    service = new RentalContractCommandService(
      {
        createContractIdempotently,
        resubmitContractIdempotently,
      } as unknown as RentalContractCommandRepository,
      new RentalContractCalculatorService(),
      {
        get: jest.fn(() => 'https://training.example.test/rentals/join'),
      } as unknown as ConfigService,
      {
        releaseStorageKeys: jest.fn(),
      } as unknown as RentalContractAttachmentsService,
    );
  });

  function legacyProperty() {
    return {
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
      description: 'Synthetic property.',
    };
  }

  function legacyDto(): CreateRentalContractDto {
    return {
      contractName: 'Apartment 12 Rental',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      description: 'Training rental contract.',
      terms: 'Simulated rental terms.',
      notes: 'Landlord contract notes.',
      upfront: { received: true, amount: 900 },
      property: legacyProperty(),
    };
  }

  function carDto(overrides: Record<string, unknown> = {}) {
    return {
      contractName: 'Corolla rental',
      startDate: '2027-01-10',
      endDate: '2027-01-19',
      category: 'VEHICLE',
      pricingUnit: 'DAY',
      unitPrice: 35,
      securityDepositAmount: 150,
      description: '',
      terms: '',
      notes: '',
      upfront: { received: false, amount: 0 },
      property: {
        name: 'Toyota Corolla 2022',
        subtype: 'CAR',
        governorate: 'Amman',
        cityArea: 'Sweifieh',
        detailedAddress: 'Pickup at the owner office',
        attributes: {
          make: 'Toyota',
          model: 'Corolla',
          year: 2022,
          plateNumber: '12-34567',
          odometerKm: 45000,
          transmission: 'automatic',
          includedKmPerDay: 200,
          extraKmFee: 0.15,
        },
      },
      ...overrides,
    } as unknown as CreateRentalContractDto;
  }

  async function capture(dto: CreateRentalContractDto) {
    await service.createContract('user-1', dto, 'key-1').catch(() => undefined);

    expect(createContractIdempotently).toHaveBeenCalledTimes(1);

    return createContractIdempotently.mock.calls[0][0];
  }

  async function expectError(
    dto: CreateRentalContractDto,
    type: typeof BadRequestException | typeof UnprocessableEntityException,
    message?: string,
  ) {
    const error: unknown = await service
      .createContract('user-1', dto, 'key-1')
      .catch((caught: unknown) => caught);

    expect(error).toBeInstanceOf(type);

    if (message !== undefined) {
      expect((error as BadRequestException).getResponse()).toEqual(
        expect.objectContaining({ message }),
      );
    }

    expect(createContractIdempotently).not.toHaveBeenCalled();
  }

  it('treats a legacy residential payload as RESIDENTIAL + MONTH with unchanged values', async () => {
    const input = await capture(legacyDto());

    expect(input.revision).toEqual(
      expect.objectContaining({
        monthlyRentDb: '450.00',
        paymentFrequencyMonths: 1,
        pricingUnit: 'MONTH',
        unitPriceDb: '450.00',
        billingEveryUnits: 1,
        securityDepositAmountDb: '0.00',
        scheduledPaymentAmountDb: '450.00',
        upfrontFullMonthsCovered: 2,
        totalAmountResponse: 5400,
      }),
    );

    expect(input.revision.property).toEqual(
      expect.objectContaining({
        type: 'APARTMENT',
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        attributes: {},
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqMDb: '130.00',
      }),
    );

    expect(input.revision.schedule).toHaveLength(10);
  });

  it('hashes a legacy payload exactly as before categories existed (idempotency retries across deploys)', async () => {
    const input = await capture(legacyDto());

    // Canonical payload shape used by the pre-category backend.
    const legacyCanonical = {
      contractName: 'Apartment 12 Rental',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      description: 'Training rental contract.',
      terms: 'Simulated rental terms.',
      notes: 'Landlord contract notes.',
      upfront: { received: true, amount: 900 },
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
        description: 'Synthetic property.',
      },
    };

    expect(input.requestHash).toBe(
      createHash('sha256')
        .update(JSON.stringify(legacyCanonical))
        .digest('hex'),
    );
  });

  it('accepts the same residential contract sent with the new generic fields', async () => {
    const dto = {
      ...legacyDto(),
      monthlyRent: undefined,
      paymentFrequencyMonths: undefined,
      category: 'RESIDENTIAL',
      pricingUnit: 'MONTH',
      unitPrice: 450,
      billingEveryUnits: 1,
      property: { ...legacyProperty(), subtype: 'APARTMENT' },
    } as unknown as CreateRentalContractDto;

    const input = await capture(dto);

    expect(input.revision.monthlyRentDb).toBe('450.00');
    expect(input.revision.paymentFrequencyMonths).toBe(1);
  });

  it('creates a 10-day car rental without any legacy monthly value', async () => {
    const input = await capture(carDto());

    expect(input.revision).toEqual(
      expect.objectContaining({
        monthlyRentDb: null,
        monthlyRentResponse: null,
        paymentFrequencyMonths: null,
        pricingUnit: 'DAY',
        unitPriceDb: '35.00',
        billingEveryUnits: null,
        securityDepositAmountDb: '150.00',
        scheduledPaymentAmountDb: '350.00',
        totalAmountResponse: 350,
        upfrontFullMonthsCovered: 0,
      }),
    );

    expect(input.revision.property).toEqual(
      expect.objectContaining({
        type: null,
        category: 'VEHICLE',
        subtype: 'CAR',
        rooms: null,
        bathrooms: null,
        approximateAreaSqMDb: null,
        buildingNumber: null,
        furnished: false,
        attributes: {
          make: 'Toyota',
          model: 'Corolla',
          year: 2022,
          plateNumber: '12-34567',
          odometerKm: 45000,
          transmission: 'AUTOMATIC',
          includedKmPerDay: 200,
          extraKmFee: 0.15,
        },
      }),
    );

    expect(input.revision.schedule).toEqual([
      expect.objectContaining({
        sequence: 1,
        periodStartResponse: '2027-01-10',
        periodEndResponse: '2027-01-19',
        amountDb: '350.00',
      }),
    ]);
  });

  it('allows DAY / WEEK only for chalets among residential subtypes and keeps rooms optional', async () => {
    const chalet = {
      ...legacyDto(),
      monthlyRent: undefined,
      paymentFrequencyMonths: undefined,
      startDate: '2027-01-08',
      endDate: '2027-01-09',
      pricingUnit: 'DAY',
      unitPrice: 120,
      upfront: { received: false },
      property: {
        ...legacyProperty(),
        type: undefined,
        subtype: 'CHALET_FARM',
        rooms: undefined,
        bathrooms: undefined,
        attributes: { maxGuests: 15, hasPool: true },
      },
    } as unknown as CreateRentalContractDto;

    const input = await capture(chalet);

    expect(input.revision.property).toEqual(
      expect.objectContaining({
        type: 'OTHER',
        subtype: 'CHALET_FARM',
        rooms: null,
        bathrooms: null,
      }),
    );
    expect(input.revision.totalAmountResponse).toBe(240);
  });

  it('rejects DAY pricing for an apartment', async () => {
    await expectError(
      {
        ...legacyDto(),
        monthlyRent: undefined,
        paymentFrequencyMonths: undefined,
        pricingUnit: 'DAY',
        unitPrice: 20,
      },
      BadRequestException,
      'This pricing unit is not available for the selected asset type.',
    );
  });

  it('rejects monthly fields on DAY / WEEK contracts instead of storing fake monthly amounts', async () => {
    await expectError(
      carDto({ monthlyRent: 1050 }),
      BadRequestException,
      'Monthly rent applies to monthly pricing only.',
    );
  });

  it('rejects unknown attribute keys and wrong attribute types with 400', async () => {
    const unknownKey = carDto();
    (
      unknownKey.property as { attributes: Record<string, unknown> }
    ).attributes.licenseNumber = 'X';

    await expectError(unknownKey, BadRequestException);

    createContractIdempotently.mockClear();

    const wrongType = carDto();
    (
      wrongType.property as { attributes: Record<string, unknown> }
    ).attributes.year = '2022';

    await expectError(wrongType, BadRequestException);
  });

  it('rejects residential-only columns and the legacy type on non-residential contracts', async () => {
    const withRooms = carDto();
    (withRooms.property as Record<string, unknown>).rooms = 2;

    await expectError(withRooms, BadRequestException);

    createContractIdempotently.mockClear();

    const withType = carDto();
    (withType.property as Record<string, unknown>).type = 'OTHER';

    await expectError(
      withType,
      BadRequestException,
      'Property type applies to residential contracts only.',
    );
  });

  it('rejects a subtype from another category', async () => {
    const wrongSubtype = carDto();
    (wrongSubtype.property as Record<string, unknown>).subtype = 'EXCAVATOR';

    await expectError(
      wrongSubtype,
      BadRequestException,
      'Asset type is invalid.',
    );
  });

  it('allows annual billing for commercial contracts only', async () => {
    const shop = {
      ...legacyDto(),
      category: 'COMMERCIAL',
      paymentFrequencyMonths: 12,
      upfront: { received: false },
      property: {
        name: 'Downtown shop',
        subtype: 'SHOP',
        governorate: 'Amman',
        cityArea: 'Downtown',
        detailedAddress: 'King Faisal Street',
        approximateAreaSqM: 45,
        attributes: {
          permittedActivity: 'Clothing retail',
          frontageWidthM: 4.5,
        },
      },
    } as unknown as CreateRentalContractDto;

    const input = await capture(shop);

    expect(input.revision.paymentFrequencyMonths).toBe(12);
    expect(input.revision.scheduledPaymentAmountDb).toBe('5400.00');
    expect(input.revision.property.type).toBeNull();

    createContractIdempotently.mockClear();

    await expectError(
      {
        ...legacyDto(),
        paymentFrequencyMonths: 12,
        upfront: { received: false },
      },
      UnprocessableEntityException,
    );
  });

  it('requires the permitted business activity for commercial contracts', async () => {
    await expectError(
      {
        ...legacyDto(),
        category: 'COMMERCIAL',
        upfront: { received: false },
        property: {
          name: 'Abdali office',
          subtype: 'OFFICE',
          governorate: 'Amman',
          cityArea: 'Abdali',
          detailedAddress: 'Boulevard',
          approximateAreaSqM: 80,
          attributes: { frontageWidthM: 3 },
        },
      },
      BadRequestException,
    );
  });

  it('rejects a partial upfront credit on DAY contracts with a clear 422', async () => {
    await expectError(
      carDto({ upfront: { received: true, amount: 100 } }),
      UnprocessableEntityException,
      'Upfront amount must cover whole scheduled payments exactly.',
    );
  });

  it('rejects DAY contracts longer than 90 days', async () => {
    await expectError(
      carDto({ endDate: '2027-05-01', billingEveryUnits: 30 }),
      UnprocessableEntityException,
    );
  });

  it('maps a category change on resubmit to a 400', async () => {
    const error: unknown = await service
      .resubmitContract(
        'contract-1',
        'user-1',
        {
          ...(carDto() as object),
          expectedRevisionNumber: 1,
        } as never,
        'key-1',
      )
      .catch((caught: unknown) => caught);

    expect(error).toBeInstanceOf(BadRequestException);
    expect((error as BadRequestException).getResponse()).toEqual(
      expect.objectContaining({
        message: 'The rental category cannot be changed after creation.',
      }),
    );
  });
});
