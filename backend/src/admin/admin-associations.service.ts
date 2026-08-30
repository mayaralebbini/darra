import { BadRequestException, Injectable } from '@nestjs/common';

import { AdminAssociationsRepository } from './admin-associations.repository';
import type { AdminAssociationsListData } from './admin-associations.types';
import type { AdminAssociationsQueryDto } from './dto/admin-associations-query.dto';

const DEFAULT_PAGE_SIZE = 6;
const MAX_PAGE_SIZE = 50;

@Injectable()
export class AdminAssociationsService {
  constructor(private readonly repository: AdminAssociationsRepository) {}

  async listAssociations(
    query: AdminAssociationsQueryDto,
  ): Promise<AdminAssociationsListData> {
    const page = this.parsePositiveInteger(query.page, 1, 'page');
    const pageSize = this.parsePositiveInteger(
      query.pageSize,
      DEFAULT_PAGE_SIZE,
      'pageSize',
    );

    if (pageSize > MAX_PAGE_SIZE) {
      throw new BadRequestException({
        code: 'ADMIN_ASSOCIATIONS_PAGE_SIZE_INVALID',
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

    if (startFrom && startTo && startFrom.getTime() > startTo.getTime()) {
      throw new BadRequestException({
        code: 'ADMIN_ASSOCIATIONS_DATE_RANGE_INVALID',
        message: 'Start from date cannot be after start to date.',
        errors: [],
      });
    }

    const result = await this.repository.listAssociations({
      search: this.normalizeSearch(query.search),
      visibility: query.visibility,
      status: query.status,
      startFrom,
      startTo,
      page,
      pageSize,
    });

    return {
      items: result.items,
      totalAssociations: result.totalAssociations,
      pagination: {
        page,
        pageSize,
        total: result.total,
        totalPages: result.total === 0 ? 0 : Math.ceil(result.total / pageSize),
      },
    };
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
        code: 'ADMIN_ASSOCIATIONS_PAGINATION_INVALID',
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

  private invalidDate(field: string): BadRequestException {
    return new BadRequestException({
      code: 'ADMIN_ASSOCIATIONS_DATE_INVALID',
      message: `${field} must be a valid date in YYYY-MM-DD format.`,
      errors: [],
    });
  }
}
