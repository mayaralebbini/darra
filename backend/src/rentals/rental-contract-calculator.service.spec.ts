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
});
