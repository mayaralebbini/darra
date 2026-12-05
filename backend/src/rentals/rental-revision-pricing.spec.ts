import {
  propertyColumnsAreConsistent,
  resolvePropertyAsset,
  resolveRevisionPricing,
  scheduleAmountsAreConsistent,
} from './rental-revision-pricing';

const d = (value: string) => ({ toString: () => value });

describe('rental revision pricing (read side)', () => {
  it('reads a row written by a pre-category backend (NULL generic columns)', () => {
    const pricing = resolveRevisionPricing(
      {
        monthlyRent: d('450.00'),
        paymentFrequencyMonths: 3,
        scheduledPaymentAmount: d('1350.00'),
        pricingUnit: 'MONTH',
        unitPrice: null,
        billingEveryUnits: null,
        securityDepositAmount: d('0.00'),
      },
      'RESIDENTIAL',
    );

    expect(pricing).toEqual({
      pricingUnit: 'MONTH',
      unitPrice: 450,
      billingEveryUnits: 3,
      monthlyRent: 450,
      paymentFrequencyMonths: 3,
      scheduledPaymentAmount: 1350,
      securityDepositAmount: 0,
    });
  });

  it('reads a backfilled MONTH row identically', () => {
    expect(
      resolveRevisionPricing(
        {
          monthlyRent: d('450.00'),
          paymentFrequencyMonths: 1,
          scheduledPaymentAmount: d('450.00'),
          pricingUnit: 'MONTH',
          unitPrice: d('450.00'),
          billingEveryUnits: 1,
          securityDepositAmount: d('0.00'),
        },
        'RESIDENTIAL',
      ),
    ).toEqual(
      expect.objectContaining({ monthlyRent: 450, paymentFrequencyMonths: 1 }),
    );
  });

  it('rejects inconsistent monthly rows and annual billing outside commercial', () => {
    const base = {
      monthlyRent: d('450.00'),
      paymentFrequencyMonths: 12,
      scheduledPaymentAmount: d('5400.00'),
      pricingUnit: 'MONTH',
      unitPrice: d('450.00'),
      billingEveryUnits: 12,
      securityDepositAmount: d('0.00'),
    };

    expect(resolveRevisionPricing(base, 'RESIDENTIAL')).toBeNull();
    expect(resolveRevisionPricing(base, 'COMMERCIAL')).not.toBeNull();
    expect(
      resolveRevisionPricing({ ...base, unitPrice: d('451.00') }, 'COMMERCIAL'),
    ).toBeNull();
  });

  it('reads DAY rows with NULL legacy columns and rejects fake monthly values', () => {
    const day = {
      monthlyRent: null,
      paymentFrequencyMonths: null,
      scheduledPaymentAmount: d('350.00'),
      pricingUnit: 'DAY',
      unitPrice: d('35.00'),
      billingEveryUnits: null,
      securityDepositAmount: d('150.00'),
    };

    expect(resolveRevisionPricing(day, 'VEHICLE')).toEqual(
      expect.objectContaining({
        pricingUnit: 'DAY',
        monthlyRent: null,
        paymentFrequencyMonths: null,
        securityDepositAmount: 150,
      }),
    );

    expect(
      resolveRevisionPricing({ ...day, monthlyRent: d('1050.00') }, 'VEHICLE'),
    ).toBeNull();
  });

  it('allows only a smaller last installment for DAY / WEEK schedules', () => {
    const week = resolveRevisionPricing(
      {
        monthlyRent: null,
        paymentFrequencyMonths: null,
        scheduledPaymentAmount: d('200.00'),
        pricingUnit: 'WEEK',
        unitPrice: d('100.00'),
        billingEveryUnits: 2,
        securityDepositAmount: d('0.00'),
      },
      'VEHICLE',
    )!;

    expect(scheduleAmountsAreConsistent(week, [200, 200, 171.43])).toBe(true);
    expect(scheduleAmountsAreConsistent(week, [171.43, 200])).toBe(false);
    expect(scheduleAmountsAreConsistent(week, [200, 250])).toBe(false);

    const month = resolveRevisionPricing(
      {
        monthlyRent: d('450.00'),
        paymentFrequencyMonths: 1,
        scheduledPaymentAmount: d('450.00'),
        pricingUnit: 'MONTH',
        unitPrice: d('450.00'),
        billingEveryUnits: 1,
        securityDepositAmount: d('0.00'),
      },
      'RESIDENTIAL',
    )!;

    expect(scheduleAmountsAreConsistent(month, [450, 400])).toBe(false);
  });

  it('resolves the asset of legacy snapshots from their type and checks columns per category', () => {
    const legacy = {
      type: 'STUDIO',
      category: 'RESIDENTIAL',
      subtype: null,
      attributes: {},
      rooms: 1,
      bathrooms: 1,
      approximateAreaSqM: d('45.00'),
    };

    const asset = resolvePropertyAsset(legacy)!;

    expect(asset).toEqual({
      category: 'RESIDENTIAL',
      subtype: 'STUDIO',
      attributes: {},
    });
    expect(propertyColumnsAreConsistent(legacy, asset, 1)).toBe(true);

    const car = {
      type: null,
      category: 'VEHICLE',
      subtype: 'CAR',
      attributes: { make: 'Toyota' },
      rooms: null,
      bathrooms: null,
      approximateAreaSqM: null,
    };

    const carAsset = resolvePropertyAsset(car)!;

    expect(propertyColumnsAreConsistent(car, carAsset, 1)).toBe(true);
    expect(
      propertyColumnsAreConsistent({ ...car, rooms: 2 }, carAsset, 1),
    ).toBe(false);
    expect(resolvePropertyAsset({ ...car, type: 'OTHER' })).toBeNull();
    expect(resolvePropertyAsset({ ...car, subtype: 'SHOP' })).toBeNull();
  });

  it('keeps rooms optional only for chalets', () => {
    const chalet = {
      type: 'OTHER',
      category: 'RESIDENTIAL',
      subtype: 'CHALET_FARM',
      attributes: {},
      rooms: null,
      bathrooms: null,
      approximateAreaSqM: d('300.00'),
    };

    expect(
      propertyColumnsAreConsistent(chalet, resolvePropertyAsset(chalet)!, 1),
    ).toBe(true);

    const villa = { ...chalet, subtype: 'VILLA', type: 'VILLA' };

    expect(
      propertyColumnsAreConsistent(villa, resolvePropertyAsset(villa)!, 1),
    ).toBe(false);
  });
});
