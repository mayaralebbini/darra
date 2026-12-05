import {
  RentalAttributeValidationError,
  allowedPricingUnits,
  rentalCategoriesView,
  validateRentalAttributes,
} from './rental-category.registry';

describe('rental category registry', () => {
  const now = new Date('2026-12-05T00:00:00.000Z');

  function expectInvalid(action: () => unknown) {
    expect(action).toThrow(RentalAttributeValidationError);
  }

  it('defines allowed pricing units per category and subtype', () => {
    expect(allowedPricingUnits('RESIDENTIAL', 'APARTMENT')).toEqual(['MONTH']);
    expect(allowedPricingUnits('RESIDENTIAL', 'CHALET_FARM')).toEqual([
      'DAY',
      'WEEK',
      'MONTH',
    ]);
    expect(allowedPricingUnits('COMMERCIAL', 'SHOP')).toEqual(['MONTH']);
    expect(allowedPricingUnits('VEHICLE', 'CAR')).toEqual([
      'DAY',
      'WEEK',
      'MONTH',
    ]);
    expect(allowedPricingUnits('MACHINERY', 'GENERATOR')).toEqual([
      'DAY',
      'WEEK',
      'MONTH',
    ]);
  });

  it('accepts an empty attribute object for residential apartments', () => {
    expect(
      validateRentalAttributes('RESIDENTIAL', 'APARTMENT', undefined, now),
    ).toEqual({});
    expect(
      validateRentalAttributes('RESIDENTIAL', 'APARTMENT', {}, now),
    ).toEqual({});
  });

  it('rejects chalet-only fields on apartments', () => {
    expectInvalid(() =>
      validateRentalAttributes(
        'RESIDENTIAL',
        'APARTMENT',
        { hasPool: true },
        now,
      ),
    );
  });

  it('restricts frontage width to shops and showrooms', () => {
    expect(
      validateRentalAttributes(
        'COMMERCIAL',
        'SHOWROOM',
        { permittedActivity: 'Cars', frontageWidthM: 12 },
        now,
      ),
    ).toEqual({ permittedActivity: 'Cars', frontageWidthM: 12 });

    expectInvalid(() =>
      validateRentalAttributes(
        'COMMERCIAL',
        'WAREHOUSE',
        { permittedActivity: 'Storage', frontageWidthM: 12 },
        now,
      ),
    );
  });

  it('validates vehicle year between 1980 and next year', () => {
    const base = {
      make: 'Kia',
      model: 'Picanto',
      plateNumber: '1',
      odometerKm: 0,
    };

    expect(
      validateRentalAttributes('VEHICLE', 'CAR', { ...base, year: 2027 }, now)
        .year,
    ).toBe(2027);
    expectInvalid(() =>
      validateRentalAttributes('VEHICLE', 'CAR', { ...base, year: 2028 }, now),
    );
    expectInvalid(() =>
      validateRentalAttributes('VEHICLE', 'CAR', { ...base, year: 1979 }, now),
    );
  });

  it('requires the vehicle identity fields', () => {
    expectInvalid(() =>
      validateRentalAttributes(
        'VEHICLE',
        'CAR',
        { make: 'Kia', model: 'Rio', year: 2020, odometerKm: 1 },
        now,
      ),
    );
  });

  it('only allows the extra-km fee when a daily km limit is set', () => {
    const base = {
      make: 'Kia',
      model: 'Picanto',
      year: 2021,
      plateNumber: '22-1',
      odometerKm: 10,
    };

    expectInvalid(() =>
      validateRentalAttributes(
        'VEHICLE',
        'CAR',
        { ...base, extraKmFee: 0.1 },
        now,
      ),
    );
  });

  it('enforces the conditional machinery operator fields', () => {
    const base = { make: 'Hyundai', model: 'R220', operatorIncluded: true };

    expectInvalid(() =>
      validateRentalAttributes('MACHINERY', 'EXCAVATOR', base, now),
    );

    expectInvalid(() =>
      validateRentalAttributes(
        'MACHINERY',
        'EXCAVATOR',
        { ...base, operatorCostIncluded: false },
        now,
      ),
    );

    expect(
      validateRentalAttributes(
        'MACHINERY',
        'EXCAVATOR',
        { ...base, operatorCostIncluded: false, operatorDailyCost: 25 },
        now,
      ),
    ).toEqual({ ...base, operatorCostIncluded: false, operatorDailyCost: 25 });

    expectInvalid(() =>
      validateRentalAttributes(
        'MACHINERY',
        'EXCAVATOR',
        { ...base, operatorCostIncluded: true, operatorDailyCost: 25 },
        now,
      ),
    );

    expectInvalid(() =>
      validateRentalAttributes(
        'MACHINERY',
        'EXCAVATOR',
        {
          make: 'Hyundai',
          model: 'R220',
          operatorIncluded: false,
          operatorCostIncluded: true,
        },
        now,
      ),
    );
  });

  it('requires a capacity unit together with a capacity value', () => {
    const base = { make: 'Cummins', model: 'C100', operatorIncluded: false };

    expectInvalid(() =>
      validateRentalAttributes(
        'MACHINERY',
        'GENERATOR',
        { ...base, capacityValue: 100 },
        now,
      ),
    );

    expect(
      validateRentalAttributes(
        'MACHINERY',
        'GENERATOR',
        { ...base, capacityValue: 100, capacityUnit: 'kva' },
        now,
      ).capacityUnit,
    ).toBe('KVA');
  });

  it('enforces string length limits and trims values', () => {
    expectInvalid(() =>
      validateRentalAttributes(
        'COMMERCIAL',
        'SHOP',
        { permittedActivity: 'x'.repeat(201) },
        now,
      ),
    );

    expect(
      validateRentalAttributes(
        'COMMERCIAL',
        'SHOP',
        { permittedActivity: '  Bakery  ' },
        now,
      ),
    ).toEqual({ permittedActivity: 'Bakery' });
  });

  it('rejects non-object payloads', () => {
    expectInvalid(() => validateRentalAttributes('VEHICLE', 'CAR', [], now));
    expectInvalid(() => validateRentalAttributes('VEHICLE', 'CAR', 'x', now));
  });

  it('exposes a label-free registry view with resolved limits', () => {
    const view = rentalCategoriesView(now);

    expect(view.categories.map((item) => item.code)).toEqual([
      'RESIDENTIAL',
      'COMMERCIAL',
      'VEHICLE',
      'MACHINERY',
    ]);

    const vehicle = view.categories.find((item) => item.code === 'VEHICLE')!;
    const year = vehicle.attributes.find((item) => item.key === 'year') as {
      max: number;
    };

    expect(year.max).toBe(2027);
    expect(view.pricingRules.DAY).toEqual(
      expect.objectContaining({ minDays: 1, maxDays: 90 }),
    );
    expect(
      view.categories.find((item) => item.code === 'COMMERCIAL')!
        .billingEveryUnits.MONTH,
    ).toEqual([1, 3, 6, 12]);
  });
});
