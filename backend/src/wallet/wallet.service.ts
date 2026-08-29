import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';

import { WalletRepository } from './wallet.repository';

type CompletedWalletTransaction = Awaited<
  ReturnType<WalletRepository['findCompletedTransactions']>
>[number];

type WalletTransactionRecord = Awaited<
  ReturnType<WalletRepository['findRecentTransactions']>
>[number];

type WalletTransactionTypeValue =
  'RENTAL_RECEIVED' | 'RENTAL_PAID' | 'JAM3ETE_PAYOUT' | 'JAM3ETE_CONTRIBUTION';

type WalletTransactionStatusValue = 'COMPLETED' | 'PENDING' | 'FAILED';

const DEFAULT_TRANSACTION_LIMIT = 5;
const MAX_TRANSACTION_LIMIT = 20;

@Injectable()
export class WalletService {
  constructor(private readonly repository: WalletRepository) {}

  async getWalletSummary(userId: string) {
    await this.assertActiveUser(userId, 'SUMMARY');

    let records: CompletedWalletTransaction[];

    try {
      records = await this.repository.findCompletedTransactions(userId);
    } catch {
      throw this.walletUnavailable();
    }

    const now = new Date();

    const year = now.getUTCFullYear();
    const monthIndex = now.getUTCMonth();

    const monthStart = Date.UTC(year, monthIndex, 1);
    const nextMonthStart = Date.UTC(year, monthIndex + 1, 1);

    let totalCreditedCents = 0;
    let totalDeductedCents = 0;

    let rentalReceivedCents = 0;
    let rentalPaidCents = 0;
    let jam3etePayoutsCents = 0;
    let jam3eteContributionsCents = 0;

    for (const record of records) {
      this.validateCompletedTransaction(record);

      const amountCents = this.toPositiveCents(record.amount);

      if (this.isCreditType(record.type)) {
        totalCreditedCents += amountCents;
      } else {
        totalDeductedCents += amountCents;
      }

      const occurredAt = record.occurredAt.getTime();

      if (occurredAt < monthStart || occurredAt >= nextMonthStart) {
        continue;
      }

      switch (record.type) {
        case 'RENTAL_RECEIVED':
          rentalReceivedCents += amountCents;
          break;

        case 'RENTAL_PAID':
          rentalPaidCents += amountCents;
          break;

        case 'JAM3ETE_PAYOUT':
          jam3etePayoutsCents += amountCents;
          break;

        case 'JAM3ETE_CONTRIBUTION':
          jam3eteContributionsCents += amountCents;
          break;
      }
    }

    const totalBalanceCents = totalCreditedCents - totalDeductedCents;

    return {
      currencyCode: 'JOD',

      lifetime: {
        totalBalance: this.fromCents(totalBalanceCents),
        totalCredited: this.fromCents(totalCreditedCents),
        totalDeducted: this.fromCents(totalDeductedCents),
      },

      currentMonth: {
        year,
        month: monthIndex + 1,

        rentalReceived: this.fromCents(rentalReceivedCents),
        rentalPaid: this.fromCents(rentalPaidCents),

        jam3etePayouts: this.fromCents(jam3etePayoutsCents),
        jam3eteContributions: this.fromCents(jam3eteContributionsCents),
      },

      permissions: {
        canManageMockCard: true,
      },
    };
  }

  async getTransactions(userId: string, rawLimit: string | undefined) {
    const limit = this.parseTransactionLimit(rawLimit);

    await this.assertActiveUser(userId, 'TRANSACTIONS');

    let records: WalletTransactionRecord[];

    try {
      records = await this.repository.findRecentTransactions(userId, limit);
    } catch {
      throw this.walletTransactionsUnavailable();
    }

    this.validateTransactionCollection(records);

    const jam3eteSourceIds = Array.from(
      new Set(
        records
          .filter((record) => this.isJam3eteType(record.type))
          .map((record) => record.sourceObjectId),
      ),
    );

    const rentalSourceIds = Array.from(
      new Set(
        records
          .filter((record) => this.isRentalType(record.type))
          .map((record) => record.sourceObjectId),
      ),
    );

    let openableSources: Awaited<
      ReturnType<WalletRepository['findOpenableSources']>
    >;

    try {
      openableSources = await this.repository.findOpenableSources(userId, {
        jam3eteSourceIds,
        rentalSourceIds,
      });
    } catch {
      throw this.walletTransactionsUnavailable();
    }

    const openableJam3eteIds = new Set(openableSources.jam3eteSourceIds);
    const openableRentalIds = new Set(openableSources.rentalSourceIds);

    return {
      transactions: records.map((record) => {
        const canOpenSource = this.isJam3eteType(record.type)
          ? openableJam3eteIds.has(record.sourceObjectId)
          : openableRentalIds.has(record.sourceObjectId);

        return {
          transactionId: record.id,
          paymentId: record.paymentId,

          type: record.type,
          status: record.status,

          title: record.title.trim(),

          sourceObjectId: record.sourceObjectId,
          sourceDisplayName: record.sourceDisplayName.trim(),
          canOpenSource,

          amount: this.fromCents(this.toPositiveCents(record.amount)),

          occurredAt: record.occurredAt.toISOString(),
        };
      }),
    };
  }

  private async assertActiveUser(
    userId: string,
    context: 'SUMMARY' | 'TRANSACTIONS',
  ): Promise<void> {
    let user: Awaited<ReturnType<WalletRepository['findUserAccess']>>;

    try {
      user = await this.repository.findUserAccess(userId);
    } catch {
      if (context === 'SUMMARY') {
        throw this.walletUnavailable();
      }

      throw this.walletTransactionsUnavailable();
    }

    if (user !== null && user.status === 'ACTIVE') {
      return;
    }

    if (context === 'SUMMARY') {
      throw new ForbiddenException({
        code: 'WALLET_ACCESS_FORBIDDEN',
        message: 'You are not allowed to access this Wallet.',
        errors: [],
      });
    }

    throw new ForbiddenException({
      code: 'WALLET_TRANSACTIONS_FORBIDDEN',
      message: 'You are not allowed to access Wallet transactions.',
      errors: [],
    });
  }

  private parseTransactionLimit(value: string | undefined): number {
    if (value === undefined) {
      return DEFAULT_TRANSACTION_LIMIT;
    }

    const normalized = value.trim();

    if (!/^[0-9]+$/.test(normalized)) {
      throw this.invalidTransactionQuery();
    }

    const parsed = Number(normalized);

    if (
      !Number.isInteger(parsed) ||
      parsed < 1 ||
      parsed > MAX_TRANSACTION_LIMIT
    ) {
      throw this.invalidTransactionQuery();
    }

    return parsed;
  }

  private validateCompletedTransaction(
    record: CompletedWalletTransaction,
  ): void {
    if (
      !this.isSupportedType(record.type) ||
      record.status !== 'COMPLETED' ||
      record.currencyCode !== 'JOD' ||
      !Number.isFinite(record.occurredAt.getTime())
    ) {
      throw this.walletUnavailable();
    }

    this.toPositiveCents(record.amount);
  }

  private validateTransactionCollection(
    records: WalletTransactionRecord[],
  ): void {
    const transactionIds = new Set<string>();

    let previousOccurredAt: number | null = null;

    for (const record of records) {
      const id = record.id.trim();

      const title = record.title.trim();
      const sourceDisplayName = record.sourceDisplayName.trim();

      const occurredAt = record.occurredAt.getTime();

      if (
        id.length === 0 ||
        title.length === 0 ||
        sourceDisplayName.length === 0 ||
        record.sourceObjectId.trim().length === 0 ||
        (record.paymentId !== null && record.paymentId.trim().length === 0) ||
        !this.isSupportedType(record.type) ||
        !this.isSupportedStatus(record.status) ||
        record.currencyCode !== 'JOD' ||
        !Number.isFinite(occurredAt)
      ) {
        throw this.walletTransactionsUnavailable();
      }

      if (transactionIds.has(id)) {
        throw this.walletTransactionsUnavailable();
      }

      transactionIds.add(id);

      if (previousOccurredAt !== null && occurredAt > previousOccurredAt) {
        throw this.walletTransactionsUnavailable();
      }

      previousOccurredAt = occurredAt;

      this.toPositiveCents(record.amount, () =>
        this.walletTransactionsUnavailable(),
      );
    }
  }

  private isSupportedType(value: string): value is WalletTransactionTypeValue {
    return (
      value === 'RENTAL_RECEIVED' ||
      value === 'RENTAL_PAID' ||
      value === 'JAM3ETE_PAYOUT' ||
      value === 'JAM3ETE_CONTRIBUTION'
    );
  }

  private isSupportedStatus(
    value: string,
  ): value is WalletTransactionStatusValue {
    return value === 'COMPLETED' || value === 'PENDING' || value === 'FAILED';
  }

  private isCreditType(type: WalletTransactionTypeValue): boolean {
    return type === 'RENTAL_RECEIVED' || type === 'JAM3ETE_PAYOUT';
  }

  private isJam3eteType(type: string): boolean {
    return type === 'JAM3ETE_PAYOUT' || type === 'JAM3ETE_CONTRIBUTION';
  }

  private isRentalType(type: string): boolean {
    return type === 'RENTAL_RECEIVED' || type === 'RENTAL_PAID';
  }

  private toPositiveCents(
    value: { toString(): string },
    errorFactory: () => Error = () => this.walletUnavailable(),
  ): number {
    const numberValue = Number(value.toString());

    if (!Number.isFinite(numberValue) || numberValue <= 0) {
      throw errorFactory();
    }

    const cents = Math.round(numberValue * 100);

    if (!Number.isSafeInteger(cents) || cents <= 0) {
      throw errorFactory();
    }

    return cents;
  }

  private fromCents(value: number): number {
    if (!Number.isSafeInteger(value)) {
      throw this.walletUnavailable();
    }

    return value / 100;
  }

  private invalidTransactionQuery(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_TRANSACTION_QUERY',
      message: 'The Wallet transaction query is invalid.',
      errors: [],
    });
  }

  private walletUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'WALLET_UNAVAILABLE',
      message: 'Wallet summary information is temporarily unavailable.',
      errors: [],
    });
  }

  private walletTransactionsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
      message: 'Wallet transaction information is temporarily unavailable.',
      errors: [],
    });
  }
}
