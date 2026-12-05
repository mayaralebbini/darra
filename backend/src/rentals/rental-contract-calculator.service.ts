import { Injectable } from '@nestjs/common';

import { RENTAL_PRICING_RULES } from './rental-category.registry';

export type RentalContractCalculationErrorKind =
  'VALIDATION_FAILED' | 'POLICY_UNRESOLVED';

export class RentalContractCalculationError extends Error {
  constructor(
    readonly kind: RentalContractCalculationErrorKind,
    message: string,
  ) {
    super(message);
    this.name = 'RentalContractCalculationError';
  }
}

export interface RentalContractCalculationInput {
  startDate: Date;
  endDate: Date;
  monthlyRent: number;
  paymentFrequencyMonths: number;
  upfrontReceived: boolean;
  upfrontAmount: number;
  /** Allows annual (12-month) billing. Only commercial contracts set it. */
  allowAnnualFrequency?: boolean;
}

export interface RentalContractCalculatedPreview {
  scheduledPaymentAmount: number;
  fullMonthsCovered: number;
  remainderAmount: number;
}

export interface RentalCalculatedScheduleItem {
  sequence: number;
  periodStart: Date;
  periodEnd: Date;
  scheduledDate: Date;
  amount: number;
  status: 'SCHEDULED';
}

export interface RentalAuthoritativeScheduleCalculation extends RentalContractCalculatedPreview {
  contractMonths: number;
  firstDeductionDate: Date;
  schedule: RentalCalculatedScheduleItem[];
}

export type RentalShortPricingUnit = 'DAY' | 'WEEK';

export interface RentalShortTermCalculationInput {
  pricingUnit: RentalShortPricingUnit;
  startDate: Date;
  endDate: Date;
  /** Price per day (DAY) or per week (WEEK), JOD with at most 2 decimals. */
  unitPrice: number;
  /**
   * Days (DAY: 7 | 30) or weeks (WEEK: 1 | 2) per installment. Ignored
   * (and returned as null) when the contract is one single payment.
   */
  billingEveryUnits: number | null;
  upfrontReceived: boolean;
  upfrontAmount: number;
}

export interface RentalShortTermScheduleCalculation {
  pricingUnit: RentalShortPricingUnit;
  /** Inclusive contract length in days. */
  totalDays: number;
  /** Total contract value; sum(all installments) equals it exactly. */
  totalAmount: number;
  /** null when the whole contract is one payment on the start date. */
  billingEveryUnits: number | null;
  /** Regular installment amount; the last installment may be shorter. */
  scheduledPaymentAmount: number;
  /** Number of leading installments paid by the upfront payment. */
  installmentsCoveredByUpfront: number;
  /** First remaining payment date, or null when upfront covers everything. */
  firstDeductionDate: Date | null;
  /** Remaining installments after upfront coverage, renumbered from 1. */
  schedule: RentalCalculatedScheduleItem[];
}

const DAY_MS = 24 * 60 * 60 * 1000;

@Injectable()
export class RentalContractCalculatorService {
  calculatePreview(
    input: RentalContractCalculationInput,
  ): RentalContractCalculatedPreview {
    const startDate = this.dateOnly(input.startDate);
    const endDate = this.dateOnly(input.endDate);

    if (!this.isValidDate(startDate) || !this.isValidDate(endDate)) {
      throw this.validation('Contract dates are invalid.');
    }

    if (!endDate.getTime() || endDate <= startDate) {
      throw this.validation('End date must be after the start date.');
    }

    const annualAllowed =
      input.allowAnnualFrequency === true &&
      input.paymentFrequencyMonths === 12;

    if (
      input.paymentFrequencyMonths !== 1 &&
      input.paymentFrequencyMonths !== 3 &&
      input.paymentFrequencyMonths !== 6 &&
      !annualAllowed
    ) {
      throw this.validation('Payment frequency must be 1, 3, or 6 months.');
    }

    const monthlyRentCents = this.toMoneyCents(
      input.monthlyRent,
      'Monthly rent',
    );

    if (monthlyRentCents <= 0) {
      throw this.validation('Monthly rent must be greater than zero.');
    }

    const upfrontCents = this.toMoneyCents(
      input.upfrontAmount,
      'Upfront amount',
    );

    if (input.upfrontReceived) {
      if (upfrontCents <= 0) {
        throw this.validation(
          'Upfront amount must be greater than zero when received.',
        );
      }
    } else if (upfrontCents !== 0) {
      throw this.validation(
        'Upfront amount must be zero when no upfront payment was received.',
      );
    }

    const effectiveUpfrontCents = input.upfrontReceived ? upfrontCents : 0;

    const fullMonthsCovered =
      effectiveUpfrontCents === 0
        ? 0
        : Math.floor(effectiveUpfrontCents / monthlyRentCents);

    const remainderCents =
      effectiveUpfrontCents - fullMonthsCovered * monthlyRentCents;

    return {
      scheduledPaymentAmount: this.fromMoneyCents(
        monthlyRentCents * input.paymentFrequencyMonths,
      ),
      fullMonthsCovered,
      remainderAmount: this.fromMoneyCents(remainderCents),
    };
  }

  buildAuthoritativeSchedule(
    input: RentalContractCalculationInput,
  ): RentalAuthoritativeScheduleCalculation {
    const preview = this.calculatePreview(input);

    const startDate = this.dateOnly(input.startDate);
    const endDate = this.dateOnly(input.endDate);

    const contractMonths = this.exactRentalMonths(startDate, endDate);

    if (contractMonths === null) {
      throw this.policyUnresolved(
        'The contract period requires an unapproved partial-period rule.',
      );
    }

    if (preview.remainderAmount !== 0) {
      throw this.policyUnresolved(
        'The upfront remainder allocation rule is not approved.',
      );
    }

    if (preview.fullMonthsCovered > contractMonths) {
      throw this.validation(
        'Upfront amount cannot exceed the contract rent period.',
      );
    }

    if (
      this.calendarMonthAdditionWouldClamp(startDate, preview.fullMonthsCovered)
    ) {
      throw this.policyUnresolved(
        'The payment schedule requires an unapproved calendar-boundary rule.',
      );
    }

    const firstDeductionDate = this.addCalendarMonths(
      startDate,
      preview.fullMonthsCovered,
    );

    const remainingMonths = contractMonths - preview.fullMonthsCovered;

    if (remainingMonths === 0) {
      return {
        ...preview,
        contractMonths,
        firstDeductionDate,
        schedule: [],
      };
    }

    if (remainingMonths % input.paymentFrequencyMonths !== 0) {
      throw this.policyUnresolved(
        'The final payment period requires an unapproved partial-period rule.',
      );
    }

    const schedule: RentalCalculatedScheduleItem[] = [];

    let periodStart = firstDeductionDate;
    let sequence = 1;

    while (!periodStart || periodStart <= endDate) {
      if (
        this.calendarMonthAdditionWouldClamp(
          periodStart,
          input.paymentFrequencyMonths,
        )
      ) {
        throw this.policyUnresolved(
          'The payment schedule requires an unapproved calendar-boundary rule.',
        );
      }

      const nextPeriodStart = this.addCalendarMonths(
        periodStart,
        input.paymentFrequencyMonths,
      );

      const periodEnd = new Date(
        nextPeriodStart.getTime() - 24 * 60 * 60 * 1000,
      );

      if (periodEnd > endDate) {
        throw this.policyUnresolved(
          'The final payment period requires an unapproved partial-period rule.',
        );
      }

      schedule.push({
        sequence,
        periodStart,
        periodEnd,
        scheduledDate: periodStart,
        amount: preview.scheduledPaymentAmount,
        status: 'SCHEDULED',
      });

      periodStart = nextPeriodStart;
      sequence += 1;

      if (sequence > 600) {
        throw this.policyUnresolved(
          'The payment schedule is too large to calculate safely.',
        );
      }
    }

    return {
      ...preview,
      contractMonths,
      firstDeductionDate,
      schedule,
    };
  }

  /**
   * DAY / WEEK pricing.
   *
   * Dates are inclusive on both ends (same convention as MONTH: a period
   * ends the day before the next one starts). Rules:
   * - DAY: total = dailyPrice x days.
   * - WEEK: total = weeklyPrice x wholeWeeks + roundHalfUp(weeklyPrice x
   *   leftoverDays / 7) to 0.01 JOD. Rounding happens exactly once.
   * - Short contracts (DAY <= 30 days, WEEK <= 28 days) are one payment on
   *   the start date. Longer contracts are split into consecutive periods
   *   of billingEveryUnits days / weeks; the last period holds the leftover
   *   days and its amount is total - sum(previous installments), so the
   *   schedule always sums to the total exactly.
   * - Upfront must equal the sum of the first k installments exactly
   *   (whole payments only); those installments are not scheduled.
   */
  buildShortTermSchedule(
    input: RentalShortTermCalculationInput,
  ): RentalShortTermScheduleCalculation {
    const rules = RENTAL_PRICING_RULES[input.pricingUnit];

    if (rules === undefined) {
      throw this.validation('Pricing unit is invalid.');
    }

    const startDate = this.dateOnly(input.startDate);
    const endDate = this.dateOnly(input.endDate);

    if (!this.isValidDate(startDate) || !this.isValidDate(endDate)) {
      throw this.validation('Contract dates are invalid.');
    }

    if (endDate < startDate) {
      throw this.validation('End date cannot be before the start date.');
    }

    const totalDays =
      Math.round((endDate.getTime() - startDate.getTime()) / DAY_MS) + 1;

    if (totalDays < rules.minDays || totalDays > rules.maxDays) {
      throw this.validation(
        input.pricingUnit === 'DAY'
          ? `Daily contracts must be between ${rules.minDays} and ${rules.maxDays} days.`
          : `Weekly contracts must be between ${rules.minDays} and ${rules.maxDays} days.`,
      );
    }

    const unitPriceCents = this.toMoneyCents(input.unitPrice, 'Unit price');

    if (unitPriceCents <= 0) {
      throw this.validation('Unit price must be greater than zero.');
    }

    const upfrontCents = this.toMoneyCents(
      input.upfrontAmount,
      'Upfront amount',
    );

    if (input.upfrontReceived) {
      if (upfrontCents <= 0) {
        throw this.validation(
          'Upfront amount must be greater than zero when received.',
        );
      }
    } else if (upfrontCents !== 0) {
      throw this.validation(
        'Upfront amount must be zero when no upfront payment was received.',
      );
    }

    const totalCents = this.shortTermAmountCents(
      input.pricingUnit,
      unitPriceCents,
      totalDays,
    );

    const singlePayment = totalDays <= rules.singlePaymentMaxDays;

    let billingEveryUnits: number | null = null;
    let periodDays = totalDays;

    if (!singlePayment) {
      if (
        input.billingEveryUnits === null ||
        !(rules.billingEveryUnits as readonly number[]).includes(
          input.billingEveryUnits,
        )
      ) {
        throw this.validation(
          input.pricingUnit === 'DAY'
            ? 'Payment frequency must be every 7 or 30 days.'
            : 'Payment frequency must be every 1 or 2 weeks.',
        );
      }

      billingEveryUnits = input.billingEveryUnits;
      periodDays =
        input.pricingUnit === 'DAY' ? billingEveryUnits : billingEveryUnits * 7;
    }

    const regularCents = singlePayment
      ? totalCents
      : this.shortTermAmountCents(
          input.pricingUnit,
          unitPriceCents,
          periodDays,
        );

    const installments: Array<{
      periodStart: Date;
      periodEnd: Date;
      cents: number;
    }> = [];

    let allocatedCents = 0;
    let offset = 0;

    while (offset < totalDays) {
      const length = Math.min(periodDays, totalDays - offset);
      const isLast = offset + length >= totalDays;
      const periodStart = new Date(startDate.getTime() + offset * DAY_MS);
      const periodEnd = new Date(periodStart.getTime() + (length - 1) * DAY_MS);

      const cents = isLast ? totalCents - allocatedCents : regularCents;

      if (cents <= 0) {
        throw this.policyUnresolved(
          'The payment schedule produced a non-positive installment.',
        );
      }

      installments.push({ periodStart, periodEnd, cents });
      allocatedCents += cents;
      offset += length;
    }

    if (
      allocatedCents !== totalCents ||
      !this.sameDate(installments[installments.length - 1].periodEnd, endDate)
    ) {
      throw this.policyUnresolved('The payment schedule is inconsistent.');
    }

    let installmentsCovered = 0;

    if (input.upfrontReceived) {
      let coveredCents = 0;

      while (
        installmentsCovered < installments.length &&
        coveredCents < upfrontCents
      ) {
        coveredCents += installments[installmentsCovered].cents;
        installmentsCovered += 1;
      }

      if (coveredCents !== upfrontCents) {
        throw this.validation(
          upfrontCents > totalCents
            ? 'Upfront amount cannot exceed the contract rent period.'
            : 'Upfront amount must cover whole scheduled payments exactly.',
        );
      }
    }

    const remaining = installments.slice(installmentsCovered);

    return {
      pricingUnit: input.pricingUnit,
      totalDays,
      totalAmount: this.fromMoneyCents(totalCents),
      billingEveryUnits,
      scheduledPaymentAmount: this.fromMoneyCents(regularCents),
      installmentsCoveredByUpfront: installmentsCovered,
      firstDeductionDate:
        remaining.length === 0 ? null : remaining[0].periodStart,
      schedule: remaining.map((item, index) => ({
        sequence: index + 1,
        periodStart: item.periodStart,
        periodEnd: item.periodEnd,
        scheduledDate: item.periodStart,
        amount: this.fromMoneyCents(item.cents),
        status: 'SCHEDULED' as const,
      })),
    };
  }

  /** Exact amount in cents for `days` days at the given unit price. */
  private shortTermAmountCents(
    unit: RentalShortPricingUnit,
    unitPriceCents: number,
    days: number,
  ): number {
    if (unit === 'DAY') {
      return unitPriceCents * days;
    }

    const wholeWeeks = Math.floor(days / 7);
    const leftoverDays = days % 7;
    const leftoverNumerator = unitPriceCents * leftoverDays;

    // roundHalfUp(leftoverNumerator / 7) in integer arithmetic.
    const leftoverCents = Math.floor((2 * leftoverNumerator + 7) / 14);

    return unitPriceCents * wholeWeeks + leftoverCents;
  }

  private exactRentalMonths(startDate: Date, endDate: Date): number | null {
    for (let months = 1; months <= 600; months += 1) {
      const expectedEnd = new Date(
        this.addCalendarMonths(startDate, months).getTime() -
          24 * 60 * 60 * 1000,
      );

      if (this.sameDate(expectedEnd, endDate)) {
        return months;
      }

      if (expectedEnd > endDate) {
        return null;
      }
    }

    return null;
  }

  private calendarMonthAdditionWouldClamp(
    source: Date,
    months: number,
  ): boolean {
    if (months === 0) {
      return false;
    }

    const targetMonthIndex = source.getUTCMonth() + months;

    const targetYear =
      source.getUTCFullYear() + Math.floor(targetMonthIndex / 12);

    const targetMonth = ((targetMonthIndex % 12) + 12) % 12;

    const lastDay = new Date(
      Date.UTC(targetYear, targetMonth + 1, 0),
    ).getUTCDate();

    return source.getUTCDate() > lastDay;
  }

  private addCalendarMonths(source: Date, months: number): Date {
    const targetMonthIndex = source.getUTCMonth() + months;

    const targetYear =
      source.getUTCFullYear() + Math.floor(targetMonthIndex / 12);

    const targetMonth = ((targetMonthIndex % 12) + 12) % 12;

    const lastDay = new Date(
      Date.UTC(targetYear, targetMonth + 1, 0),
    ).getUTCDate();

    const targetDay = Math.min(source.getUTCDate(), lastDay);

    return new Date(Date.UTC(targetYear, targetMonth, targetDay));
  }

  private dateOnly(value: Date): Date {
    return new Date(
      Date.UTC(value.getUTCFullYear(), value.getUTCMonth(), value.getUTCDate()),
    );
  }

  private isValidDate(value: Date): boolean {
    return Number.isFinite(value.getTime());
  }

  private sameDate(first: Date, second: Date): boolean {
    return (
      first.getUTCFullYear() === second.getUTCFullYear() &&
      first.getUTCMonth() === second.getUTCMonth() &&
      first.getUTCDate() === second.getUTCDate()
    );
  }

  private toMoneyCents(value: number, label: string): number {
    if (!Number.isFinite(value) || value < 0) {
      throw this.validation(`${label} is invalid.`);
    }

    const rawCents = value * 100;
    const roundedCents = Math.round(rawCents);

    if (Math.abs(rawCents - roundedCents) > 0.000001) {
      throw this.validation(
        `${label} cannot contain more than two decimal places.`,
      );
    }

    return roundedCents;
  }

  private fromMoneyCents(value: number): number {
    return value / 100;
  }

  private validation(message: string) {
    return new RentalContractCalculationError('VALIDATION_FAILED', message);
  }

  private policyUnresolved(message: string) {
    return new RentalContractCalculationError('POLICY_UNRESOLVED', message);
  }
}
