import { BadRequestException, Injectable } from '@nestjs/common';

import { AdminTransactionsRepository } from './admin-transactions.repository';
import type {
  AdminTransactionDirection,
  AdminTransactionModule,
  AdminTransactionsListData,
  AdminTransactionType,
} from './admin-transactions.types';
import type { AdminTransactionsQueryDto } from './dto/admin-transactions-query.dto';

const DEFAULT_PAGE_SIZE = 6;
const MAX_PAGE_SIZE = 50;
const DAY_IN_MS = 24 * 60 * 60 * 1000;

const ALL_TRANSACTION_TYPES: AdminTransactionType[] = [
  'RENTAL_RECEIVED',
  'RENTAL_PAID',
  'JAM3ETE_PAYOUT',
  'JAM3ETE_CONTRIBUTION',
];

@Injectable()
export class AdminTransactionsService {
  constructor(private readonly repository: AdminTransactionsRepository) {}

  async listTransactions(
    query: AdminTransactionsQueryDto,
  ): Promise<AdminTransactionsListData> {
    const page = this.parsePositiveInteger(query.page, 1, 'page');
    const pageSize = this.parsePositiveInteger(
      query.pageSize,
      DEFAULT_PAGE_SIZE,
      'pageSize',
    );

    if (pageSize > MAX_PAGE_SIZE) {
      throw new BadRequestException({
        code: 'ADMIN_TRANSACTIONS_PAGE_SIZE_INVALID',
        message: `pageSize must not exceed ${MAX_PAGE_SIZE}.`,
        errors: [],
      });
    }

    const from = query.from
      ? this.parseDateOnly(query.from, 'from')
      : undefined;

    const to = query.to ? this.parseDateOnly(query.to, 'to') : undefined;

    if (from && to && from.getTime() > to.getTime()) {
      throw new BadRequestException({
        code: 'ADMIN_TRANSACTIONS_DATE_RANGE_INVALID',
        message: 'The From date cannot be after the To date.',
        errors: [],
      });
    }

    const result = await this.repository.listTransactions({
      transactionId: this.normalizeText(query.transactionId),
      user: this.normalizeText(query.user),
      types: this.resolveTypes(query.module, query.direction),
      status: query.status,
      sourceObjectId: query.sourceObjectId,
      from,
      toExclusive: to ? new Date(to.getTime() + DAY_IN_MS) : undefined,
      page,
      pageSize,
    });

    return {
      items: result.items.map((transaction) => {
        const type = transaction.type;
        const module = this.moduleForType(type);

        return {
          id: transaction.id,
          title: transaction.title,
          user: transaction.user,
          module,
          direction: this.directionForType(type),
          amount: Number(transaction.amount.toString()),
          currencyCode: 'JOD',
          status: transaction.status,
          sourceObjectId: transaction.sourceObjectId,
          sourceDisplayName: transaction.sourceDisplayName,
          sourceKind: module === 'JAM3ETE' ? 'ASSOCIATION' : 'RENTAL',
          occurredAt: transaction.occurredAt,
        };
      }),
      totalTransactions: result.totalTransactions,
      pagination: {
        page,
        pageSize,
        total: result.total,
        totalPages: result.total === 0 ? 0 : Math.ceil(result.total / pageSize),
      },
    };
  }

  private resolveTypes(
    module?: AdminTransactionModule,
    direction?: AdminTransactionDirection,
  ): AdminTransactionType[] | undefined {
    let types = [...ALL_TRANSACTION_TYPES];

    if (module === 'JAM3ETE') {
      types = types.filter(
        (type) => type === 'JAM3ETE_PAYOUT' || type === 'JAM3ETE_CONTRIBUTION',
      );
    }

    if (module === 'RENTALS') {
      types = types.filter(
        (type) => type === 'RENTAL_RECEIVED' || type === 'RENTAL_PAID',
      );
    }

    if (direction === 'CREDIT') {
      types = types.filter(
        (type) => type === 'RENTAL_RECEIVED' || type === 'JAM3ETE_PAYOUT',
      );
    }

    if (direction === 'DEBIT') {
      types = types.filter(
        (type) => type === 'RENTAL_PAID' || type === 'JAM3ETE_CONTRIBUTION',
      );
    }

    return module || direction ? types : undefined;
  }

  private moduleForType(type: AdminTransactionType): AdminTransactionModule {
    switch (type) {
      case 'RENTAL_RECEIVED':
      case 'RENTAL_PAID':
        return 'RENTALS';

      case 'JAM3ETE_PAYOUT':
      case 'JAM3ETE_CONTRIBUTION':
        return 'JAM3ETE';
    }
  }

  private directionForType(
    type: AdminTransactionType,
  ): AdminTransactionDirection {
    switch (type) {
      case 'RENTAL_RECEIVED':
      case 'JAM3ETE_PAYOUT':
        return 'CREDIT';

      case 'RENTAL_PAID':
      case 'JAM3ETE_CONTRIBUTION':
        return 'DEBIT';
    }
  }

  private normalizeText(value?: string): string | undefined {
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
        code: 'ADMIN_TRANSACTIONS_PAGINATION_INVALID',
        message: `${field} must be a positive integer.`,
        errors: [],
      });
    }

    return parsed;
  }

  private parseDateOnly(value: string, field: string): Date {
    const [yearText, monthText, dayText] = value.split('-');
    const year = Number(yearText);
    const month = Number(monthText);
    const day = Number(dayText);

    const date = new Date(Date.UTC(year, month - 1, day));

    if (
      Number.isNaN(date.getTime()) ||
      date.toISOString().slice(0, 10) !== value
    ) {
      throw new BadRequestException({
        code: 'ADMIN_TRANSACTIONS_DATE_INVALID',
        message: `${field} must be a valid date in YYYY-MM-DD format.`,
        errors: [],
      });
    }

    return date;
  }
}
