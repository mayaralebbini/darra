import {
  BadRequestException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { AdminRentalsRepository } from './admin-rentals.repository';
import {
  ADMIN_RENTAL_PAYMENT_STATUSES,
  ADMIN_RENTAL_TRANSACTION_TYPES,
  type AdminRentalDetailsData,
  type AdminRentalListItem,
  type AdminRentalsListData,
} from './admin-rentals.types';
import type { AdminRentalsQueryDto } from './dto/admin-rentals-query.dto';

const DEFAULT_PAGE_SIZE = 6;
const MAX_PAGE_SIZE = 50;

const VALID_PAYMENT_FREQUENCIES = [1, 3, 6] as const;

@Injectable()
export class AdminRentalsService {
  constructor(private readonly repository: AdminRentalsRepository) {}

  async listRentals(
    query: AdminRentalsQueryDto,
  ): Promise<AdminRentalsListData> {
    const page = this.parsePositiveInteger(query.page, 1, 'page');

    const pageSize = this.parsePositiveInteger(
      query.pageSize,
      DEFAULT_PAGE_SIZE,
      'pageSize',
    );

    if (pageSize > MAX_PAGE_SIZE) {
      throw new BadRequestException({
        code: 'ADMIN_RENTALS_PAGE_SIZE_INVALID',
        message: `pageSize must not exceed ${MAX_PAGE_SIZE}.`,
        errors: [],
      });
    }

    const startFrom = query.startFrom
      ? this.parseDateOnly(query.startFrom, 'startFrom')
      : undefined;

    const startTo = query.startTo
      ? this.parseDateOnly(query.startTo, 'startTo')
      : undefined;

    if (
      startFrom !== undefined &&
      startTo !== undefined &&
      startFrom.getTime() > startTo.getTime()
    ) {
      throw new BadRequestException({
        code: 'ADMIN_RENTALS_DATE_RANGE_INVALID',
        message: 'Start from date cannot be after start to date.',
        errors: [],
      });
    }

    const result = await this.repository.listRentals({
      search: this.normalizeSearch(query.search),
      status: query.status,
      propertyType: query.propertyType,
      startFrom,
      startTo,
      page,
      pageSize,
    });

    for (const item of result.items) {
      this.validateListItem(item);
    }

    return {
      items: result.items,
      totalContracts: result.totalContracts,
      pagination: {
        page,
        pageSize,
        total: result.total,
        totalPages: result.total === 0 ? 0 : Math.ceil(result.total / pageSize),
      },
    };
  }

  async getRental(contractId: string): Promise<AdminRentalDetailsData> {
    const result = await this.repository.findRentalDetailsById(contractId);

    if (result.kind === 'NOT_FOUND') {
      throw this.rentalNotFound();
    }

    if (result.kind === 'INCONSISTENT') {
      throw this.rentalDetailsUnavailable();
    }

    this.validateDetails(result.data);

    return result.data;
  }

  private validateListItem(item: AdminRentalListItem): void {
    if (!Number.isInteger(item.revisionNumber) || item.revisionNumber < 1) {
      throw this.rentalDataUnavailable();
    }

    if (
      !VALID_PAYMENT_FREQUENCIES.includes(
        item.paymentFrequencyMonths as 1 | 3 | 6,
      )
    ) {
      throw this.rentalDataUnavailable();
    }

    if (!Number.isFinite(item.monthlyRent) || item.monthlyRent <= 0) {
      throw this.rentalDataUnavailable();
    }

    if (!this.isDateOnly(item.startDate)) {
      throw this.rentalDataUnavailable();
    }

    if (!this.isDateOnly(item.endDate)) {
      throw this.rentalDataUnavailable();
    }

    if (item.startDate > item.endDate) {
      throw this.rentalDataUnavailable();
    }
  }

  private validateDetails(data: AdminRentalDetailsData): void {
    const revision = data.latestRevision;

    if (
      !Number.isInteger(revision.revisionNumber) ||
      revision.revisionNumber < 1
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      !VALID_PAYMENT_FREQUENCIES.includes(
        revision.paymentFrequencyMonths as 1 | 3 | 6,
      )
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (!Number.isFinite(revision.monthlyRent) || revision.monthlyRent <= 0) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      !Number.isFinite(revision.scheduledPaymentAmount) ||
      revision.scheduledPaymentAmount <= 0
    ) {
      throw this.rentalDetailsUnavailable();
    }

    const expectedScheduledAmount =
      revision.monthlyRent * revision.paymentFrequencyMonths;

    if (
      Math.abs(revision.scheduledPaymentAmount - expectedScheduledAmount) >
      0.005
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      !this.isDateOnly(revision.startDate) ||
      !this.isDateOnly(revision.endDate) ||
      revision.startDate > revision.endDate
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      revision.firstDeductionDate !== null &&
      !this.isDateOnly(revision.firstDeductionDate)
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      !Number.isFinite(revision.upfrontAmount) ||
      revision.upfrontAmount < 0 ||
      !Number.isFinite(revision.upfrontRemainderAmount) ||
      revision.upfrontRemainderAmount < 0 ||
      !Number.isInteger(revision.upfrontFullMonthsCovered) ||
      revision.upfrontFullMonthsCovered < 0
    ) {
      throw this.rentalDetailsUnavailable();
    }

    if (revision.property === null) {
      throw this.rentalDetailsUnavailable();
    }

    if (
      !Number.isFinite(revision.property.approximateAreaSqM) ||
      revision.property.approximateAreaSqM <= 0 ||
      !Number.isInteger(revision.property.rooms) ||
      revision.property.rooms < 0 ||
      !Number.isInteger(revision.property.bathrooms) ||
      revision.property.bathrooms < 0
    ) {
      throw this.rentalDetailsUnavailable();
    }

    const seenScheduleSequences = new Set<number>();

    for (const scheduleItem of revision.schedule) {
      if (
        !Number.isInteger(scheduleItem.sequence) ||
        scheduleItem.sequence < 1 ||
        seenScheduleSequences.has(scheduleItem.sequence)
      ) {
        throw this.rentalDetailsUnavailable();
      }

      seenScheduleSequences.add(scheduleItem.sequence);

      if (
        !this.isDateOnly(scheduleItem.periodStart) ||
        !this.isDateOnly(scheduleItem.periodEnd) ||
        !this.isDateOnly(scheduleItem.scheduledDate) ||
        scheduleItem.periodStart > scheduleItem.periodEnd
      ) {
        throw this.rentalDetailsUnavailable();
      }

      if (!Number.isFinite(scheduleItem.amount) || scheduleItem.amount <= 0) {
        throw this.rentalDetailsUnavailable();
      }

      if (!ADMIN_RENTAL_PAYMENT_STATUSES.includes(scheduleItem.status)) {
        throw this.rentalDetailsUnavailable();
      }

      if (
        scheduleItem.payment !== null &&
        !ADMIN_RENTAL_PAYMENT_STATUSES.includes(scheduleItem.payment.status)
      ) {
        throw this.rentalDetailsUnavailable();
      }
    }

    if (
      !Number.isInteger(data.transactions.total) ||
      data.transactions.total < 0 ||
      data.transactions.items.length > data.transactions.total ||
      data.transactions.items.length > 6
    ) {
      throw this.rentalDetailsUnavailable();
    }

    for (const transaction of data.transactions.items) {
      if (
        !ADMIN_RENTAL_TRANSACTION_TYPES.includes(transaction.type) ||
        transaction.currencyCode !== 'JOD' ||
        !Number.isFinite(transaction.amount) ||
        transaction.amount <= 0
      ) {
        throw this.rentalDetailsUnavailable();
      }
    }
  }

  private normalizeSearch(value?: string): string | undefined {
    const normalized = value?.trim();

    return normalized && normalized.length > 0 ? normalized : undefined;
  }

  private parsePositiveInteger(
    value: string | undefined,
    fallback: number,
    field: string,
  ): number {
    if (value === undefined) {
      return fallback;
    }

    const parsed = Number(value);

    if (!Number.isInteger(parsed) || parsed < 1) {
      throw new BadRequestException({
        code: 'ADMIN_RENTALS_PAGINATION_INVALID',
        message: `${field} must be a positive integer.`,
        errors: [],
      });
    }

    return parsed;
  }

  private parseDateOnly(value: string, field: string): Date {
    const parts = value.split('-');

    if (parts.length !== 3) {
      throw this.invalidDate(field);
    }

    const [yearValue, monthValue, dayValue] = parts;

    const year = Number(yearValue);
    const month = Number(monthValue);
    const day = Number(dayValue);

    const date = new Date(Date.UTC(year, month - 1, day));

    if (
      Number.isNaN(date.getTime()) ||
      date.toISOString().slice(0, 10) !== value
    ) {
      throw this.invalidDate(field);
    }

    return date;
  }

  private isDateOnly(value: string): boolean {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) {
      return false;
    }

    const date = new Date(`${value}T00:00:00.000Z`);

    return (
      !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value
    );
  }

  private invalidDate(field: string): BadRequestException {
    return new BadRequestException({
      code: 'ADMIN_RENTALS_DATE_INVALID',
      message: `${field} must be a valid date in YYYY-MM-DD format.`,
      errors: [],
    });
  }

  private rentalNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'ADMIN_RENTAL_NOT_FOUND',
      message: 'Rental contract not found.',
      errors: [],
    });
  }

  private rentalDataUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'ADMIN_RENTALS_DATA_INCONSISTENT',
      message: 'Rental contract list data is temporarily unavailable.',
      errors: [],
    });
  }

  private rentalDetailsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'ADMIN_RENTAL_DETAILS_UNAVAILABLE',
      message: 'Rental contract details are temporarily unavailable.',
      errors: [],
    });
  }
}
