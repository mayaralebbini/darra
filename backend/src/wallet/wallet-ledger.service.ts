import { createHash } from 'node:crypto';

import {
  BadRequestException,
  ForbiddenException,
  HttpException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { WalletLedgerRepository } from './wallet-ledger.repository';
import {
  PAYMENT_STATUSES,
  WALLET_TRANSACTION_STATUSES,
  WALLET_TRANSACTION_TYPES,
  directionForTransactionType,
  moduleForTransactionType,
  transactionTypesForModule,
  type FinancialSourceModuleValue,
  type ParsedWalletTransactionsQuery,
  type PaymentStatusValue,
  type WalletTransactionCursor,
  type WalletTransactionDirectionValue,
  type WalletTransactionStatusValue,
  type WalletTransactionTypeValue,
} from './wallet-ledger.types';

type TransactionListRecord = Awaited<
  ReturnType<WalletLedgerRepository['findTransactions']>
>[number];

type TransactionDetailRecord = NonNullable<
  Awaited<ReturnType<WalletLedgerRepository['findTransactionById']>>
>;

type PaymentDetailRecord = NonNullable<
  Awaited<ReturnType<WalletLedgerRepository['findPaymentById']>>
>;

const ALLOWED_TRANSACTION_QUERY_KEYS = new Set([
  'module',
  'direction',
  'status',
  'from',
  'to',
  'sourceObjectId',
  'limit',
  'cursor',
]);

const UUID_V4_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

const DATE_ONLY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;

@Injectable()
export class WalletLedgerService {
  constructor(
    private readonly repository: WalletLedgerRepository,
    private readonly configService: ConfigService,
  ) {}

  async getTransactionFilterOptions(actorUserId: string) {
    try {
      await this.requireActiveWalletUser(
        actorUserId,
        this.walletTransactionsForbidden(),
      );

      const rows = await this.repository.findTransactionSourceRows(actorUserId);

      const jam3eteSources: Array<{
        sourceObjectId: string;
        module: 'JAM3ETE';
        displayName: string;
      }> = [];

      const rentalSources: Array<{
        sourceObjectId: string;
        module: 'RENTALS';
        displayName: string;
      }> = [];

      const seenJam3ete = new Set<string>();
      const seenRentals = new Set<string>();

      for (const row of rows) {
        const type = this.requireTransactionType(row.type);
        const module = moduleForTransactionType(type);
        const sourceObjectId = this.requireUuid(row.sourceObjectId);
        const displayName = this.requireNonEmptyText(row.sourceDisplayName);

        if (!Number.isFinite(row.occurredAt.getTime())) {
          throw this.filterOptionsUnavailable();
        }

        if (module === 'JAM3ETE') {
          if (!seenJam3ete.has(sourceObjectId)) {
            seenJam3ete.add(sourceObjectId);
            jam3eteSources.push({
              sourceObjectId,
              module: 'JAM3ETE',
              displayName,
            });
          }

          continue;
        }

        if (!seenRentals.has(sourceObjectId)) {
          seenRentals.add(sourceObjectId);
          rentalSources.push({
            sourceObjectId,
            module: 'RENTALS',
            displayName,
          });
        }
      }

      return {
        jam3eteSources,
        rentalSources,
      };
    } catch (error) {
      this.rethrowKnown(error);
      throw this.filterOptionsUnavailable();
    }
  }

  async getTransactions(
    actorUserId: string,
    rawQuery: Record<string, unknown>,
  ) {
    const query = this.parseTransactionsQuery(rawQuery);

    try {
      await this.requireActiveWalletUser(
        actorUserId,
        this.walletTransactionsForbidden(),
      );

      const types = this.resolveTransactionTypes(query.module, query.direction);

      if (query.sourceObjectId !== null) {
        if (query.module === null) {
          throw this.invalidTransactionQuery();
        }

        const sourceHistory = await this.repository.findSourceInUserHistory(
          actorUserId,
          query.sourceObjectId,
          transactionTypesForModule(query.module),
        );

        if (sourceHistory === null) {
          throw this.transactionSourceNotFound();
        }
      }

      if (query.mode === 'RECENT') {
        const rows = await this.repository.findTransactions({
          userId: actorUserId,
          types: null,
          status: null,
          sourceObjectId: null,
          from: null,
          toExclusive: null,
          cursor: null,
          take: query.limit,
        });

        this.validateTransactionCollection(rows, actorUserId);

        return {
          transactions: await this.projectTransactions(rows, actorUserId),
        };
      }

      const querySignature = this.buildQuerySignature(query);
      const cursor =
        query.cursorText === null
          ? null
          : this.decodeCursor(query.cursorText, querySignature);

      const rows = await this.repository.findTransactions({
        userId: actorUserId,
        types,
        status: query.status,
        sourceObjectId: query.sourceObjectId,
        from: query.from,
        toExclusive: query.toExclusive,
        cursor,
        take: query.limit + 1,
      });

      this.validateTransactionCollection(rows, actorUserId);

      const hasMore = rows.length > query.limit;
      const pageRows = hasMore ? rows.slice(0, query.limit) : rows;

      if (hasMore && pageRows.length === 0) {
        throw this.walletTransactionsUnavailable();
      }

      const nextCursor =
        hasMore && pageRows.length > 0
          ? this.encodeCursor(pageRows[pageRows.length - 1], querySignature)
          : null;

      return {
        transactions: await this.projectTransactions(pageRows, actorUserId),
        hasMore,
        nextCursor,
      };
    } catch (error) {
      this.rethrowKnown(error);
      throw this.walletTransactionsUnavailable();
    }
  }

  async getTransactionDetails(actorUserId: string, transactionId: string) {
    if (!this.isUuidV4(transactionId)) {
      throw this.invalidTransactionId();
    }

    try {
      await this.requireActiveWalletUser(
        actorUserId,
        this.transactionForbidden(),
      );

      const record = await this.repository.findTransactionById(transactionId);

      if (record === null) {
        throw this.transactionNotFound();
      }

      if (record.userId !== actorUserId) {
        throw this.transactionForbidden();
      }

      this.validateTransactionRecord(record, actorUserId);

      const projected = await this.projectTransaction(
        record,
        actorUserId,
        new Map<string, Promise<boolean>>(),
      );

      return {
        ...projected,
        currencyCode: 'JOD' as const,
      };
    } catch (error) {
      this.rethrowKnown(error);
      throw this.transactionUnavailable();
    }
  }

  async getPaymentDetails(actorUserId: string, paymentId: string) {
    if (!this.isUuidV4(paymentId)) {
      throw this.invalidPaymentId();
    }

    try {
      await this.requireActiveWalletUser(actorUserId, this.paymentForbidden());

      const record = await this.repository.findPaymentById(paymentId);

      if (record === null) {
        throw this.paymentNotFound();
      }

      const canReadPayment = await this.canReadPayment(record, actorUserId);

      if (!canReadPayment) {
        throw this.paymentForbidden();
      }

      this.validatePaymentRecord(record);

      const sourceCanOpen = await this.canOpenSource(
        record.sourceModule,
        record.sourceObjectId,
        actorUserId,
      );

      const coverage =
        record.sourceModule === 'RENTALS'
          ? {
              periodStart: this.formatDateOnly(
                this.requireDate(record.rentalPeriodStart),
              ),
              periodEnd: this.formatDateOnly(
                this.requireDate(record.rentalPeriodEnd),
              ),
            }
          : {
              cycleNumber: this.requirePositiveInteger(
                record.jam3eteCycleNumber,
              ),
              shareNumber: this.requirePositiveInteger(
                record.jam3eteShareNumber,
              ),
            };

      return {
        paymentId: record.id,
        paymentNumber: record.paymentNumber.trim(),
        source: {
          module: record.sourceModule,
          objectId: record.sourceObjectId,
          displayName: record.sourceDisplayName.trim(),
          canOpen: sourceCanOpen,
        },
        amount: this.toPositiveMoney(record.amount),
        currencyCode: 'JOD' as const,
        status: record.status,
        dueDate: this.formatDateOnly(record.dueDate),
        coverage,
        paidAt: record.paidAt === null ? null : record.paidAt.toISOString(),
        transactionId: record.transaction?.id ?? null,
        canOpenTransaction: record.transaction?.userId === actorUserId,
        timeline: record.timelineEvents.map((event) => {
          return {
            status: event.status,
            occurredAt: event.occurredAt.toISOString(),
          };
        }),
      };
    } catch (error) {
      this.rethrowKnown(error);
      throw this.paymentUnavailable();
    }
  }

  private parseTransactionsQuery(
    rawQuery: Record<string, unknown>,
  ): ParsedWalletTransactionsQuery {
    for (const key of Object.keys(rawQuery)) {
      if (!ALLOWED_TRANSACTION_QUERY_KEYS.has(key)) {
        throw this.invalidTransactionQuery();
      }
    }

    const moduleText = this.readOptionalScalar(rawQuery, 'module');
    const directionText = this.readOptionalScalar(rawQuery, 'direction');
    const statusText = this.readOptionalScalar(rawQuery, 'status');
    const fromText = this.readOptionalScalar(rawQuery, 'from');
    const toText = this.readOptionalScalar(rawQuery, 'to');
    const sourceObjectIdText = this.readOptionalScalar(
      rawQuery,
      'sourceObjectId',
    );
    const limitText = this.readOptionalScalar(rawQuery, 'limit');
    const cursorText = this.readOptionalScalar(rawQuery, 'cursor');

    const module = this.parseModule(moduleText);
    const direction = this.parseDirection(directionText);
    const status = this.parseTransactionStatus(statusText);

    const from = fromText === null ? null : this.parseDateOnly(fromText);

    const to = toText === null ? null : this.parseDateOnly(toText);

    if (from !== null && to !== null && from.getTime() > to.getTime()) {
      throw this.invalidTransactionQuery();
    }

    const toExclusive =
      toText === null
        ? null
        : this.parseDateOnly(this.addCalendarDays(toText, 1));

    const sourceObjectId =
      sourceObjectIdText === null
        ? null
        : this.parseUuidOrInvalidQuery(sourceObjectIdText);

    if (sourceObjectId !== null && module === null) {
      throw this.invalidTransactionQuery();
    }

    const limit = this.parseTransactionLimit(limitText);

    const hasFullHistoryQuery =
      module !== null ||
      direction !== null ||
      status !== null ||
      fromText !== null ||
      toText !== null ||
      sourceObjectId !== null ||
      cursorText !== null;

    if (hasFullHistoryQuery && limit !== 20) {
      throw this.invalidTransactionQuery();
    }

    const mode = hasFullHistoryQuery || limit === 20 ? 'PAGED' : 'RECENT';

    return {
      mode,
      module,
      direction,
      status,
      sourceObjectId,
      from,
      toExclusive,
      fromDateText: fromText,
      toDateText: toText,
      cursorText,
      limit,
    };
  }

  private parseTransactionLimit(value: string | null): number {
    if (value === null) {
      return 5;
    }

    if (!/^\d+$/.test(value)) {
      throw this.invalidTransactionQuery();
    }

    const parsed = Number(value);

    if (!Number.isSafeInteger(parsed) || parsed < 1 || parsed > 20) {
      throw this.invalidTransactionQuery();
    }

    return parsed;
  }

  private parseModule(value: string | null): FinancialSourceModuleValue | null {
    if (value === null) {
      return null;
    }

    if (value === 'RENTALS' || value === 'JAM3ETE') {
      return value;
    }

    throw this.invalidTransactionQuery();
  }

  private parseDirection(
    value: string | null,
  ): WalletTransactionDirectionValue | null {
    if (value === null) {
      return null;
    }

    if (value === 'CREDIT' || value === 'DEBIT') {
      return value;
    }

    throw this.invalidTransactionQuery();
  }

  private parseTransactionStatus(
    value: string | null,
  ): WalletTransactionStatusValue | null {
    if (value === null) {
      return null;
    }

    if (
      WALLET_TRANSACTION_STATUSES.includes(
        value as WalletTransactionStatusValue,
      )
    ) {
      return value as WalletTransactionStatusValue;
    }

    throw this.invalidTransactionQuery();
  }

  private resolveTransactionTypes(
    module: FinancialSourceModuleValue | null,
    direction: WalletTransactionDirectionValue | null,
  ): WalletTransactionTypeValue[] | null {
    if (module === null && direction === null) {
      return null;
    }

    return WALLET_TRANSACTION_TYPES.filter((type) => {
      if (module !== null && moduleForTransactionType(type) !== module) {
        return false;
      }

      if (
        direction !== null &&
        directionForTransactionType(type) !== direction
      ) {
        return false;
      }

      return true;
    });
  }

  private readOptionalScalar(
    query: Record<string, unknown>,
    key: string,
  ): string | null {
    const value = query[key];

    if (value === undefined) {
      return null;
    }

    if (typeof value !== 'string') {
      throw this.invalidTransactionQuery();
    }

    const normalized = value.trim();

    if (normalized.length === 0) {
      throw this.invalidTransactionQuery();
    }

    return normalized;
  }

  private parseDateOnly(value: string): Date {
    const parts = this.parseCalendarDate(value);

    return this.applicationDateStart(parts);
  }

  private parseCalendarDate(value: string): {
    year: number;
    month: number;
    day: number;
  } {
    if (!DATE_ONLY_PATTERN.test(value)) {
      throw this.invalidTransactionQuery();
    }

    const [yearText, monthText, dayText] = value.split('-');
    const year = Number(yearText);
    const month = Number(monthText);
    const day = Number(dayText);

    const normalized = new Date(Date.UTC(year, month - 1, day, 0, 0, 0, 0));

    if (
      !Number.isInteger(year) ||
      !Number.isInteger(month) ||
      !Number.isInteger(day) ||
      this.formatDateOnly(normalized) !== value
    ) {
      throw this.invalidTransactionQuery();
    }

    return {
      year,
      month,
      day,
    };
  }

  private addCalendarDays(value: string, days: number): string {
    const parts = this.parseCalendarDate(value);
    const next = new Date(
      Date.UTC(parts.year, parts.month - 1, parts.day + days),
    );

    return this.formatDateOnly(next);
  }

  private applicationDateStart(parts: {
    year: number;
    month: number;
    day: number;
  }): Date {
    const timeZone = this.applicationTimeZone();
    const targetWallClock = Date.UTC(
      parts.year,
      parts.month - 1,
      parts.day,
      0,
      0,
      0,
      0,
    );

    let guess = targetWallClock;

    for (let attempt = 0; attempt < 4; attempt += 1) {
      const zoned = this.zonedDateTimeParts(new Date(guess), timeZone);
      const representedAsUtc = Date.UTC(
        zoned.year,
        zoned.month - 1,
        zoned.day,
        zoned.hour,
        zoned.minute,
        zoned.second,
        0,
      );

      const offsetMilliseconds = representedAsUtc - guess;
      const nextGuess = targetWallClock - offsetMilliseconds;

      if (nextGuess === guess) {
        break;
      }

      guess = nextGuess;
    }

    const result = new Date(guess);
    const resolved = this.zonedDateTimeParts(result, timeZone);

    if (
      resolved.year !== parts.year ||
      resolved.month !== parts.month ||
      resolved.day !== parts.day
    ) {
      throw this.walletTransactionsUnavailable();
    }

    return result;
  }

  private applicationTimeZone(): string {
    const configured =
      this.configService.get<string>('DARRA_TIMEZONE')?.trim() ?? '';

    const timeZone = configured.length > 0 ? configured : 'Asia/Amman';

    try {
      new Intl.DateTimeFormat('en-US', {
        timeZone,
      }).format(new Date());
    } catch {
      throw this.walletTransactionsUnavailable();
    }

    return timeZone;
  }

  private zonedDateTimeParts(
    value: Date,
    timeZone: string,
  ): {
    year: number;
    month: number;
    day: number;
    hour: number;
    minute: number;
    second: number;
  } {
    const formatter = new Intl.DateTimeFormat('en-CA-u-ca-gregory-nu-latn', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      hourCycle: 'h23',
    });

    const values = new Map(
      formatter
        .formatToParts(value)
        .filter((part) => part.type !== 'literal')
        .map((part) => [part.type, part.value]),
    );

    const year = Number(values.get('year'));
    const month = Number(values.get('month'));
    const day = Number(values.get('day'));
    const hour = Number(values.get('hour'));
    const minute = Number(values.get('minute'));
    const second = Number(values.get('second'));

    if (
      !Number.isInteger(year) ||
      !Number.isInteger(month) ||
      !Number.isInteger(day) ||
      !Number.isInteger(hour) ||
      !Number.isInteger(minute) ||
      !Number.isInteger(second)
    ) {
      throw this.walletTransactionsUnavailable();
    }

    return {
      year,
      month,
      day,
      hour,
      minute,
      second,
    };
  }

  private parseUuidOrInvalidQuery(value: string): string {
    if (!this.isUuidV4(value)) {
      throw this.invalidTransactionQuery();
    }

    return value.toLowerCase();
  }

  private buildQuerySignature(query: ParsedWalletTransactionsQuery): string {
    const canonical = JSON.stringify({
      module: query.module,
      direction: query.direction,
      status: query.status,
      from: query.fromDateText,
      to: query.toDateText,
      sourceObjectId: query.sourceObjectId,
      limit: query.limit,
    });

    return createHash('sha256').update(canonical).digest('hex');
  }

  private encodeCursor(
    record: TransactionListRecord,
    querySignature: string,
  ): string {
    const payload = {
      v: 1,
      at: record.occurredAt.toISOString(),
      id: record.id,
      q: querySignature,
    };

    return Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  }

  private decodeCursor(
    cursorText: string,
    querySignature: string,
  ): WalletTransactionCursor {
    try {
      const decoded = Buffer.from(cursorText, 'base64url').toString('utf8');

      const value: unknown = JSON.parse(decoded);

      if (!this.isPlainObject(value)) {
        throw new Error('Invalid cursor.');
      }

      if (
        value.v !== 1 ||
        typeof value.at !== 'string' ||
        typeof value.id !== 'string' ||
        typeof value.q !== 'string' ||
        value.q !== querySignature ||
        !this.isUuidV4(value.id)
      ) {
        throw new Error('Invalid cursor.');
      }

      const occurredAt = new Date(value.at);

      if (
        !Number.isFinite(occurredAt.getTime()) ||
        occurredAt.toISOString() !== value.at
      ) {
        throw new Error('Invalid cursor.');
      }

      return {
        version: 1,
        occurredAt,
        transactionId: value.id.toLowerCase(),
        querySignature,
      };
    } catch {
      throw this.invalidTransactionQuery();
    }
  }

  private validateTransactionCollection(
    records: TransactionListRecord[],
    actorUserId: string,
  ): void {
    const ids = new Set<string>();

    for (let index = 0; index < records.length; index += 1) {
      const current = records[index];

      this.validateTransactionRecord(current, actorUserId);

      if (ids.has(current.id)) {
        throw this.walletTransactionsUnavailable();
      }

      ids.add(current.id);

      if (index === 0) {
        continue;
      }

      const previous = records[index - 1];

      if (current.occurredAt.getTime() > previous.occurredAt.getTime()) {
        throw this.walletTransactionsUnavailable();
      }

      if (
        current.occurredAt.getTime() === previous.occurredAt.getTime() &&
        current.id >= previous.id
      ) {
        throw this.walletTransactionsUnavailable();
      }
    }
  }

  private validateTransactionRecord(
    record: TransactionDetailRecord | TransactionListRecord,
    expectedUserId: string,
  ): void {
    if (
      record.userId !== expectedUserId ||
      !this.isUuidV4(record.id) ||
      (record.paymentId !== null && !this.isUuidV4(record.paymentId)) ||
      !this.isUuidV4(record.sourceObjectId) ||
      record.currencyCode !== 'JOD' ||
      !Number.isFinite(record.occurredAt.getTime())
    ) {
      throw new Error('Inconsistent Wallet transaction record.');
    }

    this.requireTransactionType(record.type);
    this.requireTransactionStatus(record.status);
    this.requireNonEmptyText(record.title);
    this.requireNonEmptyText(record.sourceDisplayName);
    this.toPositiveMoney(record.amount);
  }

  private validatePaymentRecord(record: PaymentDetailRecord): void {
    if (
      !this.isUuidV4(record.userId) ||
      !this.isUuidV4(record.id) ||
      !this.isUuidV4(record.sourceObjectId) ||
      record.currencyCode !== 'JOD' ||
      record.paymentNumber.trim().length === 0 ||
      record.sourceDisplayName.trim().length === 0 ||
      !Number.isFinite(record.dueDate.getTime())
    ) {
      throw this.paymentUnavailable();
    }

    const status = this.requirePaymentStatus(record.status);
    const amount = this.toPositiveMoney(record.amount);

    if (status === 'PAID') {
      if (record.paidAt === null || !Number.isFinite(record.paidAt.getTime())) {
        throw this.paymentUnavailable();
      }
    } else if (record.paidAt !== null) {
      throw this.paymentUnavailable();
    }

    if (record.sourceModule === 'RENTALS') {
      if (
        record.rentalScheduleItemId === null ||
        !this.isUuidV4(record.rentalScheduleItemId) ||
        record.rentalPeriodStart === null ||
        record.rentalPeriodEnd === null ||
        record.jam3eteCycleNumber !== null ||
        record.jam3eteShareNumber !== null ||
        record.rentalPeriodEnd.getTime() < record.rentalPeriodStart.getTime()
      ) {
        throw this.paymentUnavailable();
      }
    } else if (record.sourceModule === 'JAM3ETE') {
      if (
        record.rentalScheduleItemId !== null ||
        record.rentalPeriodStart !== null ||
        record.rentalPeriodEnd !== null ||
        !this.isPositiveInteger(record.jam3eteCycleNumber) ||
        !this.isPositiveInteger(record.jam3eteShareNumber)
      ) {
        throw this.paymentUnavailable();
      }
    } else {
      throw this.paymentUnavailable();
    }

    if (record.timelineEvents.length === 0) {
      throw this.paymentUnavailable();
    }

    for (let index = 0; index < record.timelineEvents.length; index += 1) {
      const event = record.timelineEvents[index];

      this.requirePaymentStatus(event.status);

      if (!Number.isFinite(event.occurredAt.getTime())) {
        throw this.paymentUnavailable();
      }

      if (
        index > 0 &&
        event.occurredAt.getTime() <
          record.timelineEvents[index - 1].occurredAt.getTime()
      ) {
        throw this.paymentUnavailable();
      }
    }

    if (
      record.timelineEvents[record.timelineEvents.length - 1].status !== status
    ) {
      throw this.paymentUnavailable();
    }

    const transaction = record.transaction;

    if (transaction !== null) {
      this.validateTransactionRecord(transaction, record.userId);

      const expectedType =
        record.sourceModule === 'RENTALS'
          ? 'RENTAL_PAID'
          : 'JAM3ETE_CONTRIBUTION';

      if (
        transaction.paymentId !== record.id ||
        transaction.type !== expectedType ||
        transaction.sourceObjectId !== record.sourceObjectId ||
        transaction.currencyCode !== record.currencyCode ||
        this.toPositiveMoney(transaction.amount) !== amount
      ) {
        throw this.paymentUnavailable();
      }
    }
  }

  private async projectTransactions(
    records: TransactionListRecord[],
    actorUserId: string,
  ) {
    const accessCache = new Map<string, Promise<boolean>>();

    return Promise.all(
      records.map((record) => {
        return this.projectTransaction(record, actorUserId, accessCache);
      }),
    );
  }

  private async projectTransaction(
    record: TransactionDetailRecord | TransactionListRecord,
    actorUserId: string,
    accessCache: Map<string, Promise<boolean>>,
  ) {
    const type = this.requireTransactionType(record.type);
    const module = moduleForTransactionType(type);
    const cacheKey = `${module}:${record.sourceObjectId}`;

    let access = accessCache.get(cacheKey);

    if (access === undefined) {
      access = this.canOpenSource(module, record.sourceObjectId, actorUserId);

      accessCache.set(cacheKey, access);
    }

    return {
      transactionId: record.id,
      paymentId: record.paymentId,
      type,
      status: this.requireTransactionStatus(record.status),
      title: record.title.trim(),
      sourceObjectId: record.sourceObjectId,
      sourceDisplayName: record.sourceDisplayName.trim(),
      canOpenSource: await access,
      amount: this.toPositiveMoney(record.amount),
      occurredAt: record.occurredAt.toISOString(),
    };
  }

  private async canReadPayment(
    record: PaymentDetailRecord,
    actorUserId: string,
  ): Promise<boolean> {
    if (record.userId === actorUserId) {
      return true;
    }

    if (record.sourceModule === 'RENTALS') {
      const source = await this.repository.findRentalSourceAccess(
        record.sourceObjectId,
      );

      if (source === null) {
        return false;
      }

      return (
        source.landlordId === actorUserId || source.tenantId === actorUserId
      );
    }

    if (record.sourceModule === 'JAM3ETE') {
      const source = await this.repository.findJam3eteSourceAccess(
        record.sourceObjectId,
        actorUserId,
      );

      if (source === null) {
        return false;
      }

      return source.ownerId === actorUserId;
    }

    return false;
  }

  private async canOpenSource(
    module: FinancialSourceModuleValue,
    sourceObjectId: string,
    actorUserId: string,
  ): Promise<boolean> {
    if (module === 'RENTALS') {
      const source =
        await this.repository.findRentalSourceAccess(sourceObjectId);

      if (source === null) {
        return false;
      }

      return (
        source.landlordId === actorUserId || source.tenantId === actorUserId
      );
    }

    const source = await this.repository.findJam3eteSourceAccess(
      sourceObjectId,
      actorUserId,
    );

    if (source === null) {
      return false;
    }

    return (
      source.visibility === 'PUBLIC' ||
      source.ownerId === actorUserId ||
      source.members.length > 0 ||
      source.joinRequests.length > 0 ||
      source.invitations.length > 0
    );
  }

  private async requireActiveWalletUser(
    userId: string,
    forbidden: ForbiddenException,
  ): Promise<void> {
    const user = await this.repository.findUserStatus(userId);

    if (user === null || user.status !== 'ACTIVE') {
      throw forbidden;
    }
  }

  private requireTransactionType(value: string): WalletTransactionTypeValue {
    if (
      WALLET_TRANSACTION_TYPES.includes(value as WalletTransactionTypeValue)
    ) {
      return value as WalletTransactionTypeValue;
    }

    throw new Error('Unsupported Wallet transaction type.');
  }

  private requireTransactionStatus(
    value: string,
  ): WalletTransactionStatusValue {
    if (
      WALLET_TRANSACTION_STATUSES.includes(
        value as WalletTransactionStatusValue,
      )
    ) {
      return value as WalletTransactionStatusValue;
    }

    throw new Error('Unsupported Wallet transaction status.');
  }

  private requirePaymentStatus(value: string): PaymentStatusValue {
    if (PAYMENT_STATUSES.includes(value as PaymentStatusValue)) {
      return value as PaymentStatusValue;
    }

    throw this.paymentUnavailable();
  }

  private requireUuid(value: string): string {
    if (!this.isUuidV4(value)) {
      throw this.filterOptionsUnavailable();
    }

    return value.toLowerCase();
  }

  private requireNonEmptyText(value: string): string {
    const normalized = value.trim();

    if (normalized.length === 0) {
      throw new Error('Expected non-empty Wallet text.');
    }

    return normalized;
  }

  private requireDate(value: Date | null): Date {
    if (value === null || !Number.isFinite(value.getTime())) {
      throw this.paymentUnavailable();
    }

    return value;
  }

  private requirePositiveInteger(value: number | null): number {
    if (!this.isPositiveInteger(value)) {
      throw this.paymentUnavailable();
    }

    return value;
  }

  private isPositiveInteger(value: number | null): value is number {
    return typeof value === 'number' && Number.isInteger(value) && value > 0;
  }

  private toPositiveMoney(value: { toString(): string }): number {
    const parsed = Number(value.toString());

    if (!Number.isFinite(parsed) || parsed <= 0) {
      throw new Error('Expected a positive Wallet amount.');
    }

    return parsed;
  }

  private formatDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private isUuidV4(value: string): boolean {
    return UUID_V4_PATTERN.test(value.trim());
  }

  private isPlainObject(value: unknown): value is Record<string, unknown> {
    return typeof value === 'object' && value !== null && !Array.isArray(value);
  }

  private rethrowKnown(error: unknown): void {
    if (error instanceof HttpException) {
      throw error;
    }
  }

  private invalidTransactionQuery(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_TRANSACTION_QUERY',
      message: 'The transaction query is invalid.',
      errors: [],
    });
  }

  private walletTransactionsForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'WALLET_TRANSACTIONS_FORBIDDEN',
      message: 'You are not allowed to access wallet transactions.',
      errors: [],
    });
  }

  private transactionSourceNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'TRANSACTION_SOURCE_NOT_FOUND',
      message: 'The selected transaction source could not be found.',
      errors: [],
    });
  }

  private walletTransactionsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
      message: 'Wallet transactions are temporarily unavailable.',
      errors: [],
    });
  }

  private filterOptionsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'WALLET_TRANSACTION_FILTER_OPTIONS_UNAVAILABLE',
      message: 'Transaction filter options are temporarily unavailable.',
      errors: [],
    });
  }

  private invalidTransactionId(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_TRANSACTION_ID',
      message: 'The transaction identifier is invalid.',
      errors: [],
    });
  }

  private transactionForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'TRANSACTION_FORBIDDEN',
      message: 'You are not allowed to access this transaction.',
      errors: [],
    });
  }

  private transactionNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'TRANSACTION_NOT_FOUND',
      message: 'The transaction could not be found.',
      errors: [],
    });
  }

  private transactionUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'TRANSACTION_UNAVAILABLE',
      message: 'Transaction details are temporarily unavailable.',
      errors: [],
    });
  }

  private invalidPaymentId(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_PAYMENT_ID',
      message: 'The payment identifier is invalid.',
      errors: [],
    });
  }

  private paymentForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'PAYMENT_FORBIDDEN',
      message: 'You are not allowed to access this payment.',
      errors: [],
    });
  }

  private paymentNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'PAYMENT_NOT_FOUND',
      message: 'The payment could not be found.',
      errors: [],
    });
  }

  private paymentUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'PAYMENT_UNAVAILABLE',
      message: 'Payment details are temporarily unavailable.',
      errors: [],
    });
  }
}
