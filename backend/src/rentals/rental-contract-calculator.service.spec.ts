import {
  RentalContractCalculationError,
  RentalContractCalculatorService,
} from './rental-contract-calculator.service';

describe('RentalContractCalculatorService', () => {
  let service: RentalContractCalculatorService;

  beforeEach(() => {
    service = new RentalContractCalculatorService();
  });

  function date(value: string) {
    return new Date(`${value}T00:00:00.000Z`);
  }

  function validInput() {
    return {
      startDate: date('2026-09-01'),
      endDate: date('2027-08-31'),
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      upfrontReceived: true,
      upfrontAmount: 900,
    };
  }

  function expectCalculationError(
    action: () => unknown,
    expectedKind: 'VALIDATION_FAILED' | 'POLICY_UNRESOLVED',
  ): void {
    try {
      action();

      throw new Error('Expected RentalContractCalculationError.');
    } catch (error: unknown) {
      expect(error).toBeInstanceOf(RentalContractCalculationError);

      if (!(error instanceof RentalContractCalculationError)) {
        throw error;
      }

      expect(error.kind).toBe(expectedKind);
    }
  }

  it('calculates the approved payment preview', () => {
    expect(service.calculatePreview(validInput())).toEqual({
      scheduledPaymentAmount: 450,
      fullMonthsCovered: 2,
      remainderAmount: 0,
    });
  });

  it('builds the authoritative schedule after whole-month upfront coverage', () => {
    const result = service.buildAuthoritativeSchedule(validInput());

    expect(result.contractMonths).toBe(12);

    expect(result.fullMonthsCovered).toBe(2);

    expect(result.remainderAmount).toBe(0);

    expect(result.firstDeductionDate.toISOString()).toBe(
      '2026-11-01T00:00:00.000Z',
    );

    expect(result.schedule).toHaveLength(10);

    expect(result.schedule[0]).toEqual({
      sequence: 1,
      periodStart: date('2026-11-01'),
      periodEnd: date('2026-11-30'),
      scheduledDate: date('2026-11-01'),
      amount: 450,
      status: 'SCHEDULED',
    });

    expect(result.schedule[9].periodEnd).toEqual(date('2027-08-31'));
  });

  it('supports approved 3-month payment frequency', () => {
    const result = service.buildAuthoritativeSchedule({
      ...validInput(),
      upfrontReceived: false,
      upfrontAmount: 0,
      paymentFrequencyMonths: 3,
    });

    expect(result.scheduledPaymentAmount).toBe(1350);

    expect(result.schedule).toHaveLength(4);
  });

  it('does not invent an upfront remainder allocation rule', () => {
    expectCalculationError(
      () =>
        service.buildAuthoritativeSchedule({
          ...validInput(),
          upfrontAmount: 950,
        }),
      'POLICY_UNRESOLVED',
    );
  });

  it('does not invent a partial final payment period', () => {
    expectCalculationError(
      () =>
        service.buildAuthoritativeSchedule({
          ...validInput(),
          upfrontAmount: 450,
          paymentFrequencyMonths: 3,
        }),
      'POLICY_UNRESOLVED',
    );
  });

  it('does not invent month-end clamping semantics', () => {
    expectCalculationError(
      () =>
        service.buildAuthoritativeSchedule({
          startDate: date('2027-01-31'),
          endDate: date('2028-01-30'),
          monthlyRent: 450,
          paymentFrequencyMonths: 1,
          upfrontReceived: false,
          upfrontAmount: 0,
        }),
      'POLICY_UNRESOLVED',
    );
  });

  it('rejects unsupported payment frequencies', () => {
    expectCalculationError(
      () =>
        service.calculatePreview({
          ...validInput(),
          paymentFrequencyMonths: 2,
        }),
      'VALIDATION_FAILED',
    );
  });

  it('rejects an upfront amount when upfront was not received', () => {
    expectCalculationError(
      () =>
        service.calculatePreview({
          ...validInput(),
          upfrontReceived: false,
          upfrontAmount: 450,
        }),
      'VALIDATION_FAILED',
    );
  });

  it('rejects upfront coverage beyond the contract period', () => {
    expectCalculationError(
      () =>
        service.buildAuthoritativeSchedule({
          ...validInput(),
          upfrontAmount: 5850,
        }),
      'VALIDATION_FAILED',
    );
  });

  it('allows annual MONTH billing only when explicitly enabled (commercial)', () => {
    const annual = {
      startDate: date('2026-01-01'),
      endDate: date('2027-12-31'),
      monthlyRent: 1000,
      paymentFrequencyMonths: 12,
      upfrontReceived: false,
      upfrontAmount: 0,
    };

    expectCalculationError(
      () => service.calculatePreview(annual),
      'VALIDATION_FAILED',
    );

    const result = service.buildAuthoritativeSchedule({
      ...annual,
      allowAnnualFrequency: true,
    });

    expect(result.scheduledPaymentAmount).toBe(12000);
    expect(result.schedule).toHaveLength(2);
    expect(result.schedule[1].periodEnd).toEqual(date('2027-12-31'));
  });

  describe('short-term (DAY / WEEK) pricing', () => {
    function shortInput(
      overrides: Partial<
        Parameters<RentalContractCalculatorService['buildShortTermSchedule']>[0]
      > = {},
    ) {
      return {
        pricingUnit: 'DAY' as const,
        startDate: date('2026-12-10'),
        endDate: date('2026-12-19'),
        unitPrice: 35,
        billingEveryUnits: null,
        upfrontReceived: false,
        upfrontAmount: 0,
        ...overrides,
      };
    }

    function sumCents(items: Array<{ amount: number }>): number {
      return items.reduce(
        (sum, item) => sum + Math.round(item.amount * 100),
        0,
      );
    }

    it('prices a 10-day car rental as one payment on the start date', () => {
      const result = service.buildShortTermSchedule(shortInput());

      expect(result.totalDays).toBe(10);
      expect(result.totalAmount).toBe(350);
      expect(result.billingEveryUnits).toBeNull();
      expect(result.scheduledPaymentAmount).toBe(350);
      expect(result.firstDeductionDate).toEqual(date('2026-12-10'));
      expect(result.schedule).toEqual([
        {
          sequence: 1,
          periodStart: date('2026-12-10'),
          periodEnd: date('2026-12-19'),
          scheduledDate: date('2026-12-10'),
          amount: 350,
          status: 'SCHEDULED',
        },
      ]);
      expect(sumCents(result.schedule)).toBe(35000);
    });

    it('allows a single-day contract (start date equals end date)', () => {
      const result = service.buildShortTermSchedule(
        shortInput({ endDate: date('2026-12-10') }),
      );

      expect(result.totalDays).toBe(1);
      expect(result.totalAmount).toBe(35);
    });

    it('splits a 45-day DAY contract every 30 days with a shorter last period', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          startDate: date('2026-12-01'),
          endDate: date('2027-01-14'),
          unitPrice: 30,
          billingEveryUnits: 30,
        }),
      );

      expect(result.totalDays).toBe(45);
      expect(result.totalAmount).toBe(1350);
      expect(result.scheduledPaymentAmount).toBe(900);
      expect(result.schedule.map((item) => item.amount)).toEqual([900, 450]);
      expect(result.schedule[0].periodEnd).toEqual(date('2026-12-30'));
      expect(result.schedule[1].periodStart).toEqual(date('2026-12-31'));
      expect(result.schedule[1].periodEnd).toEqual(date('2027-01-14'));
      expect(sumCents(result.schedule)).toBe(135000);
    });

    it('splits a long DAY contract every 7 days without gaps or overlaps', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          startDate: date('2027-02-01'),
          endDate: date('2027-03-19'),
          unitPrice: 12.35,
          billingEveryUnits: 7,
        }),
      );

      expect(result.totalDays).toBe(47);
      expect(result.schedule).toHaveLength(7);

      for (let index = 1; index < result.schedule.length; index += 1) {
        expect(result.schedule[index].periodStart.getTime()).toBe(
          result.schedule[index - 1].periodEnd.getTime() + 24 * 60 * 60 * 1000,
        );
      }

      expect(result.schedule[6].periodEnd).toEqual(date('2027-03-19'));
      expect(sumCents(result.schedule)).toBe(
        Math.round(result.totalAmount * 100),
      );
      expect(result.totalAmount).toBe(580.45);
    });

    it('prices a 17-day weekly rental with leftover days rounded half-up once', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2026-12-17'),
          unitPrice: 120,
        }),
      );

      // 2 weeks x 120 + round(120 x 3 / 7 = 51.428...) = 291.43
      expect(result.totalDays).toBe(17);
      expect(result.totalAmount).toBe(291.43);
      expect(result.schedule).toHaveLength(1);
      expect(result.schedule[0].amount).toBe(291.43);
      expect(result.schedule[0].scheduledDate).toEqual(date('2026-12-01'));
    });

    it('rounds leftover-day amounts to the nearest 0.01 JOD (x/7 is never an exact half cent)', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2026-12-11'),
          unitPrice: 0.07,
        }),
      );

      // 1 week (0.07) + leftover 4 days: 7 x 4 / 7 = 4 cents exactly
      expect(result.totalAmount).toBe(0.11);

      const halfUp = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2026-12-08'),
          unitPrice: 0.49,
        }),
      );

      // 49 x 1 / 7 = 7 cents exactly -> 0.49 + 0.07
      expect(halfUp.totalAmount).toBe(0.56);

      const roundsUp = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2026-12-08'),
          unitPrice: 0.25,
        }),
      );

      // 25 / 7 = 3.571 cents -> 4 cents
      expect(roundsUp.totalAmount).toBe(0.29);
    });

    it('bills a long WEEK contract every 2 weeks with the remainder on the last payment', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2027-01-09'),
          unitPrice: 100,
          billingEveryUnits: 2,
        }),
      );

      // 40 days = 5 weeks + 5 days -> 500 + round(71.428...) = 571.43
      expect(result.totalDays).toBe(40);
      expect(result.totalAmount).toBe(571.43);
      expect(result.scheduledPaymentAmount).toBe(200);
      expect(result.schedule.map((item) => item.amount)).toEqual([
        200, 200, 171.43,
      ]);
      expect(result.schedule[2].periodStart).toEqual(date('2026-12-29'));
      expect(result.schedule[2].periodEnd).toEqual(date('2027-01-09'));
      expect(sumCents(result.schedule)).toBe(57143);
    });

    it('bills a long WEEK contract weekly and keeps sum(schedule) == total', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2027-01-09'),
          unitPrice: 33.33,
          billingEveryUnits: 1,
        }),
      );

      expect(result.schedule).toHaveLength(6);
      expect(result.schedule[5].periodEnd).toEqual(date('2027-01-09'));
      expect(sumCents(result.schedule)).toBe(
        Math.round(result.totalAmount * 100),
      );
    });

    it('treats a matching upfront as the single payment (fully prepaid)', () => {
      const result = service.buildShortTermSchedule(
        shortInput({ upfrontReceived: true, upfrontAmount: 350 }),
      );

      expect(result.installmentsCoveredByUpfront).toBe(1);
      expect(result.schedule).toEqual([]);
      expect(result.firstDeductionDate).toBeNull();
      expect(result.totalAmount).toBe(350);
    });

    it('covers whole leading installments with upfront and schedules the rest', () => {
      const result = service.buildShortTermSchedule(
        shortInput({
          pricingUnit: 'WEEK',
          startDate: date('2026-12-01'),
          endDate: date('2027-01-09'),
          unitPrice: 100,
          billingEveryUnits: 2,
          upfrontReceived: true,
          upfrontAmount: 400,
        }),
      );

      expect(result.installmentsCoveredByUpfront).toBe(2);
      expect(result.firstDeductionDate).toEqual(date('2026-12-29'));
      expect(result.schedule).toEqual([
        expect.objectContaining({ sequence: 1, amount: 171.43 }),
      ]);
      expect(sumCents(result.schedule) + 40000).toBe(57143);
    });

    it('rejects a partial upfront credit', () => {
      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({ upfrontReceived: true, upfrontAmount: 100 }),
          ),
        'VALIDATION_FAILED',
      );
    });

    it('rejects upfront above the total', () => {
      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({ upfrontReceived: true, upfrontAmount: 400 }),
          ),
        'VALIDATION_FAILED',
      );
    });

    it('enforces DAY (1-90) and WEEK (7-366) length limits', () => {
      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({
              startDate: date('2026-01-01'),
              endDate: date('2026-04-01'),
              billingEveryUnits: 30,
            }),
          ),
        'VALIDATION_FAILED',
      );

      expect(
        service.buildShortTermSchedule(
          shortInput({
            startDate: date('2026-01-01'),
            endDate: date('2026-03-31'),
            billingEveryUnits: 30,
          }),
        ).totalDays,
      ).toBe(90);

      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({
              pricingUnit: 'WEEK',
              startDate: date('2026-01-01'),
              endDate: date('2026-01-06'),
            }),
          ),
        'VALIDATION_FAILED',
      );

      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({
              pricingUnit: 'WEEK',
              startDate: date('2026-01-01'),
              endDate: date('2027-01-02'),
              billingEveryUnits: 1,
            }),
          ),
        'VALIDATION_FAILED',
      );
    });

    it('requires a valid billing option only for multi-payment contracts', () => {
      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({
              startDate: date('2026-01-01'),
              endDate: date('2026-02-15'),
              billingEveryUnits: null,
            }),
          ),
        'VALIDATION_FAILED',
      );

      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({
              startDate: date('2026-01-01'),
              endDate: date('2026-02-15'),
              billingEveryUnits: 14,
            }),
          ),
        'VALIDATION_FAILED',
      );

      // Ignored for a single-payment contract.
      expect(
        service.buildShortTermSchedule(shortInput({ billingEveryUnits: 7 }))
          .billingEveryUnits,
      ).toBeNull();
    });

    it('rejects end dates before the start and zero prices', () => {
      expectCalculationError(
        () =>
          service.buildShortTermSchedule(
            shortInput({ endDate: date('2026-12-09') }),
          ),
        'VALIDATION_FAILED',
      );

      expectCalculationError(
        () => service.buildShortTermSchedule(shortInput({ unitPrice: 0 })),
        'VALIDATION_FAILED',
      );

      expectCalculationError(
        () => service.buildShortTermSchedule(shortInput({ unitPrice: 10.005 })),
        'VALIDATION_FAILED',
      );
    });

    it('keeps sum(schedule) == total across many DAY/WEEK combinations', () => {
      const prices = [1, 9.99, 33.33, 120, 457.77];

      for (const unitPrice of prices) {
        for (let days = 31; days <= 90; days += 7) {
          for (const billingEveryUnits of [7, 30]) {
            const end = new Date(
              date('2026-01-01').getTime() + (days - 1) * 86400000,
            );
            const result = service.buildShortTermSchedule(
              shortInput({
                startDate: date('2026-01-01'),
                endDate: end,
                unitPrice,
                billingEveryUnits,
              }),
            );
            expect(sumCents(result.schedule)).toBe(
              Math.round(result.totalAmount * 100),
            );
          }
        }

        for (let days = 29; days <= 366; days += 11) {
          for (const billingEveryUnits of [1, 2]) {
            const end = new Date(
              date('2026-01-01').getTime() + (days - 1) * 86400000,
            );
            const result = service.buildShortTermSchedule(
              shortInput({
                pricingUnit: 'WEEK',
                startDate: date('2026-01-01'),
                endDate: end,
                unitPrice,
                billingEveryUnits,
              }),
            );
            expect(sumCents(result.schedule)).toBe(
              Math.round(result.totalAmount * 100),
            );
            expect(
              result.schedule[result.schedule.length - 1].periodEnd,
            ).toEqual(end);
          }
        }
      }
    });
  });

  it('keeps sum(schedule) == monthlyRent x months for MONTH contracts', () => {
    const result = service.buildAuthoritativeSchedule({
      ...validInput(),
      upfrontReceived: false,
      upfrontAmount: 0,
    });

    const sum = result.schedule.reduce(
      (total, item) => total + Math.round(item.amount * 100),
      0,
    );

    expect(sum).toBe(450 * 12 * 100);
  });
});
