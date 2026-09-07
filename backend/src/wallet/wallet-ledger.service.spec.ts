import { HttpException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { WalletLedgerRepository } from './wallet-ledger.repository';
import { WalletLedgerService } from './wallet-ledger.service';

type RepositoryMock = jest.Mocked<
  Pick<
    WalletLedgerRepository,
    | 'findUserStatus'
    | 'findTransactionSourceRows'
    | 'findSourceInUserHistory'
    | 'findTransactions'
    | 'findTransactionById'
    | 'findPaymentById'
    | 'findRentalSourceAccess'
    | 'findJam3eteSourceAccess'
  >
>;

type TransactionRecord = Awaited<
  ReturnType<WalletLedgerRepository['findTransactions']>
>[number];

type PaymentRecord = NonNullable<
  Awaited<ReturnType<WalletLedgerRepository['findPaymentById']>>
>;

type PaymentTransactionRecord = NonNullable<PaymentRecord['transaction']>;

type TransactionOverrides = Omit<Partial<TransactionRecord>, 'amount'> & {
  amount?: string | TransactionRecord['amount'];
};

const ACTOR_ID = '11111111-1111-4111-8111-111111111111';
const LANDLORD_ID = '22222222-2222-4222-8222-222222222222';
const TENANT_ID = '33333333-3333-4333-8333-333333333333';
const MEMBER_ID = '44444444-4444-4444-8444-444444444444';
const OUTSIDER_ID = '55555555-5555-4555-8555-555555555555';

const RENTAL_SOURCE_ID = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const JAM3ETE_SOURCE_ID = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';

const TRANSACTION_ID = 'c1111111-1111-4111-8111-111111111111';
const PAYMENT_ID = 'd1111111-1111-4111-8111-111111111111';
const SCHEDULE_ITEM_ID = 'e1111111-1111-4111-8111-111111111111';

describe('WalletLedgerService', () => {
  let repository: RepositoryMock;
  let configService: ConfigService;
  let service: WalletLedgerService;

  beforeEach(() => {
    repository = {
      findUserStatus: jest.fn(),
      findTransactionSourceRows: jest.fn(),
      findSourceInUserHistory: jest.fn(),
      findTransactions: jest.fn(),
      findTransactionById: jest.fn(),
      findPaymentById: jest.fn(),
      findRentalSourceAccess: jest.fn(),
      findJam3eteSourceAccess: jest.fn(),
    };

    repository.findUserStatus.mockResolvedValue({
      id: ACTOR_ID,
      status: 'ACTIVE',
    });

    repository.findTransactionSourceRows.mockResolvedValue([]);
    repository.findSourceInUserHistory.mockResolvedValue({
      id: TRANSACTION_ID,
    });
    repository.findTransactions.mockResolvedValue([]);
    repository.findTransactionById.mockResolvedValue(null);
    repository.findPaymentById.mockResolvedValue(null);

    repository.findRentalSourceAccess.mockResolvedValue({
      id: RENTAL_SOURCE_ID,
      landlordId: ACTOR_ID,
      tenantId: TENANT_ID,
    });

    repository.findJam3eteSourceAccess.mockResolvedValue({
      id: JAM3ETE_SOURCE_ID,
      visibility: 'PUBLIC',
      ownerId: LANDLORD_ID,
      members: [],
      joinRequests: [],
      invitations: [],
    });

    configService = {
      get: jest.fn((key: string) => {
        if (key === 'DARRA_TIMEZONE') {
          return 'Asia/Amman';
        }

        return undefined;
      }),
    } as unknown as ConfigService;

    service = new WalletLedgerService(
      repository as unknown as WalletLedgerRepository,
      configService,
    );
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('returns MOB-08 recent transactions with the fixed five-record repository boundary', async () => {
    const newest = transaction({
      id: 'f2222222-2222-4222-8222-222222222222',
      occurredAt: new Date('2026-08-29T12:00:00.000Z'),
      type: 'RENTAL_RECEIVED',
      sourceObjectId: RENTAL_SOURCE_ID,
      sourceDisplayName: 'Latest Rental',
      userId: ACTOR_ID,
    });

    const older = transaction({
      id: 'f1111111-1111-4111-8111-111111111111',
      occurredAt: new Date('2026-08-29T11:00:00.000Z'),
      type: 'JAM3ETE_PAYOUT',
      sourceObjectId: JAM3ETE_SOURCE_ID,
      sourceDisplayName: 'Family Circle',
      userId: ACTOR_ID,
    });

    repository.findTransactions.mockResolvedValue([newest, older]);

    const result = await service.getTransactions(ACTOR_ID, {
      limit: '5',
    });

    expect(repository.findTransactions).toHaveBeenCalledWith({
      userId: ACTOR_ID,
      types: null,
      status: null,
      sourceObjectId: null,
      from: null,
      toExclusive: null,
      cursor: null,
      take: 5,
    });

    expect(result).toEqual({
      transactions: [
        {
          transactionId: newest.id,
          paymentId: null,
          type: 'RENTAL_RECEIVED',
          status: 'COMPLETED',
          title: 'Training transaction',
          sourceObjectId: RENTAL_SOURCE_ID,
          sourceDisplayName: 'Latest Rental',
          canOpenSource: true,
          amount: 100,
          occurredAt: '2026-08-29T12:00:00.000Z',
        },
        {
          transactionId: older.id,
          paymentId: null,
          type: 'JAM3ETE_PAYOUT',
          status: 'COMPLETED',
          title: 'Training transaction',
          sourceObjectId: JAM3ETE_SOURCE_ID,
          sourceDisplayName: 'Family Circle',
          canOpenSource: true,
          amount: 100,
          occurredAt: '2026-08-29T11:00:00.000Z',
        },
      ],
    });
  });

  it('preserves the batch 8.1 recent-transaction contract with default five and flexible limits up to twenty', async () => {
    const recentRows = [
      transaction({
        id: 'f2222222-2222-4222-8222-222222222222',
        occurredAt: new Date('2026-08-29T12:00:00.000Z'),
        userId: ACTOR_ID,
      }),
      transaction({
        id: 'f1111111-1111-4111-8111-111111111111',
        occurredAt: new Date('2026-08-29T11:00:00.000Z'),
        userId: ACTOR_ID,
      }),
    ];

    repository.findTransactions.mockResolvedValue(recentRows);

    await service.getTransactions(ACTOR_ID, {});

    expect(repository.findTransactions).toHaveBeenLastCalledWith({
      userId: ACTOR_ID,
      types: null,
      status: null,
      sourceObjectId: null,
      from: null,
      toExclusive: null,
      cursor: null,
      take: 5,
    });

    await service.getTransactions(ACTOR_ID, {
      limit: '2',
    });

    expect(repository.findTransactions).toHaveBeenLastCalledWith({
      userId: ACTOR_ID,
      types: null,
      status: null,
      sourceObjectId: null,
      from: null,
      toExclusive: null,
      cursor: null,
      take: 2,
    });

    await service.getTransactions(ACTOR_ID, {
      limit: '10',
    });

    expect(repository.findTransactions).toHaveBeenLastCalledWith({
      userId: ACTOR_ID,
      types: null,
      status: null,
      sourceObjectId: null,
      from: null,
      toExclusive: null,
      cursor: null,
      take: 10,
    });
  });

  it('deduplicates MOB-09 source filter options and keeps the newest historical display name', async () => {
    repository.findTransactionSourceRows.mockResolvedValue([
      {
        id: '10000000-0000-4000-8000-000000000005',
        type: 'RENTAL_RECEIVED',
        sourceObjectId: RENTAL_SOURCE_ID,
        sourceDisplayName: 'Renamed Rental',
        occurredAt: new Date('2026-08-29T12:00:00.000Z'),
      },
      {
        id: '10000000-0000-4000-8000-000000000004',
        type: 'RENTAL_PAID',
        sourceObjectId: RENTAL_SOURCE_ID,
        sourceDisplayName: 'Older Rental Name',
        occurredAt: new Date('2026-08-28T12:00:00.000Z'),
      },
      {
        id: '10000000-0000-4000-8000-000000000003',
        type: 'JAM3ETE_CONTRIBUTION',
        sourceObjectId: JAM3ETE_SOURCE_ID,
        sourceDisplayName: 'Family Circle',
        occurredAt: new Date('2026-08-27T12:00:00.000Z'),
      },
      {
        id: '10000000-0000-4000-8000-000000000002',
        type: 'JAM3ETE_PAYOUT',
        sourceObjectId: JAM3ETE_SOURCE_ID,
        sourceDisplayName: 'Older Family Circle',
        occurredAt: new Date('2026-08-26T12:00:00.000Z'),
      },
    ]);

    const result = await service.getTransactionFilterOptions(ACTOR_ID);

    expect(result).toEqual({
      jam3eteSources: [
        {
          sourceObjectId: JAM3ETE_SOURCE_ID,
          module: 'JAM3ETE',
          displayName: 'Family Circle',
        },
      ],
      rentalSources: [
        {
          sourceObjectId: RENTAL_SOURCE_ID,
          module: 'RENTALS',
          displayName: 'Renamed Rental',
        },
      ],
    });
  });

  it('maps MOB-09 filters and inclusive Asia/Amman dates to one authoritative repository query', async () => {
    repository.findTransactions.mockResolvedValue([]);

    const result = await service.getTransactions(ACTOR_ID, {
      module: 'RENTALS',
      direction: 'DEBIT',
      status: 'FAILED',
      from: '2026-08-29',
      to: '2026-08-29',
      sourceObjectId: RENTAL_SOURCE_ID,
      limit: '20',
    });

    expect(repository.findSourceInUserHistory).toHaveBeenCalledWith(
      ACTOR_ID,
      RENTAL_SOURCE_ID,
      ['RENTAL_RECEIVED', 'RENTAL_PAID'],
    );

    expect(repository.findTransactions).toHaveBeenCalledWith({
      userId: ACTOR_ID,
      types: ['RENTAL_PAID'],
      status: 'FAILED',
      sourceObjectId: RENTAL_SOURCE_ID,
      from: new Date('2026-08-28T21:00:00.000Z'),
      toExclusive: new Date('2026-08-29T21:00:00.000Z'),
      cursor: null,
      take: 21,
    });

    expect(result).toEqual({
      transactions: [],
      hasMore: false,
      nextCursor: null,
    });
  });

  it('creates an opaque cursor and accepts it only for the identical query signature', async () => {
    const firstPageRows = Array.from({ length: 21 }, (_, index) =>
      transaction({
        id: uuidForIndex(900 - index),
        userId: ACTOR_ID,
        type: 'RENTAL_RECEIVED',
        sourceObjectId: RENTAL_SOURCE_ID,
        sourceDisplayName: 'Cursor Rental',
        occurredAt: new Date(
          Date.parse('2026-08-29T12:00:00.000Z') - index * 60_000,
        ),
      }),
    );

    repository.findTransactions
      .mockResolvedValueOnce(firstPageRows)
      .mockResolvedValueOnce([]);

    const first = await service.getTransactions(ACTOR_ID, {
      module: 'RENTALS',
      limit: '20',
    });

    expect(first.hasMore).toBe(true);
    expect(first.transactions).toHaveLength(20);
    expect(typeof first.nextCursor).toBe('string');
    expect(first.nextCursor).not.toContain(firstPageRows[19].id);

    const cursor = first.nextCursor;

    if (cursor === null) {
      throw new Error('Expected a cursor.');
    }

    await service.getTransactions(ACTOR_ID, {
      module: 'RENTALS',
      limit: '20',
      cursor,
    });

    expect(repository.findTransactions).toHaveBeenLastCalledWith(
      expect.objectContaining({
        userId: ACTOR_ID,
        types: ['RENTAL_RECEIVED', 'RENTAL_PAID'],
        take: 21,
        cursor: expect.objectContaining({
          version: 1,
          occurredAt: firstPageRows[19].occurredAt,
          transactionId: firstPageRows[19].id,
          querySignature: expect.any(String) as unknown,
        }) as unknown,
      }),
    );

    await expectStableError(
      service.getTransactions(ACTOR_ID, {
        module: 'JAM3ETE',
        limit: '20',
        cursor,
      }),
      400,
      'INVALID_TRANSACTION_QUERY',
    );
  });

  const invalidTransactionQueries: Array<[Record<string, unknown>, string]> = [
    [{ limit: '0' }, 'limit below supported range'],
    [{ limit: '21' }, 'limit above supported range'],
    [{ limit: '1.5' }, 'non-integer limit'],
    [
      { limit: '5', module: 'RENTALS' },
      'MOB-08 recent limit mixed with MOB-09 filters',
    ],
    [
      { limit: '20', sourceObjectId: RENTAL_SOURCE_ID },
      'source without module',
    ],
    [
      { limit: '20', from: '2026-08-30', to: '2026-08-29' },
      'reversed date range',
    ],
    [{ limit: '20', search: 'rent' }, 'unsupported text search'],
  ];

  it.each(invalidTransactionQueries)(
    'rejects invalid transaction query: %s (%s)',
    async (query) => {
      await expectStableError(
        service.getTransactions(ACTOR_ID, query),
        400,
        'INVALID_TRANSACTION_QUERY',
      );
    },
  );

  it('rejects a source filter that is not present in the authenticated user history for the selected module', async () => {
    repository.findSourceInUserHistory.mockResolvedValue(null);

    await expectStableError(
      service.getTransactions(ACTOR_ID, {
        module: 'RENTALS',
        sourceObjectId: RENTAL_SOURCE_ID,
        limit: '20',
      }),
      404,
      'TRANSACTION_SOURCE_NOT_FOUND',
    );

    expect(repository.findTransactions).not.toHaveBeenCalled();
  });

  it('returns one owned transaction detail with backend-authoritative source-open permission', async () => {
    const record = transaction({
      id: TRANSACTION_ID,
      userId: ACTOR_ID,
      type: 'RENTAL_PAID',
      sourceObjectId: RENTAL_SOURCE_ID,
      sourceDisplayName: 'Owned Rental',
      amount: '450.00',
      occurredAt: new Date('2026-08-29T10:00:00.000Z'),
    });

    repository.findTransactionById.mockResolvedValue(record);

    const result = await service.getTransactionDetails(
      ACTOR_ID,
      TRANSACTION_ID,
    );

    expect(result).toEqual({
      transactionId: TRANSACTION_ID,
      paymentId: null,
      type: 'RENTAL_PAID',
      status: 'COMPLETED',
      title: 'Training transaction',
      sourceObjectId: RENTAL_SOURCE_ID,
      sourceDisplayName: 'Owned Rental',
      canOpenSource: true,
      amount: 450,
      occurredAt: '2026-08-29T10:00:00.000Z',
      currencyCode: 'JOD',
    });
  });

  it('protects transaction details from invalid, missing, and foreign identifiers', async () => {
    await expectStableError(
      service.getTransactionDetails(ACTOR_ID, 'not-a-uuid'),
      400,
      'INVALID_TRANSACTION_ID',
    );

    repository.findTransactionById.mockResolvedValue(null);

    await expectStableError(
      service.getTransactionDetails(ACTOR_ID, TRANSACTION_ID),
      404,
      'TRANSACTION_NOT_FOUND',
    );

    repository.findTransactionById.mockResolvedValue(
      transaction({
        id: TRANSACTION_ID,
        userId: OUTSIDER_ID,
        sourceObjectId: RENTAL_SOURCE_ID,
      }),
    );

    await expectStableError(
      service.getTransactionDetails(ACTOR_ID, TRANSACTION_ID),
      403,
      'TRANSACTION_FORBIDDEN',
    );
  });

  it('fails closed when an owned transaction record is internally inconsistent', async () => {
    repository.findTransactionById.mockResolvedValue(
      transaction({
        id: TRANSACTION_ID,
        userId: ACTOR_ID,
        sourceObjectId: RENTAL_SOURCE_ID,
        amount: '0.00',
      }),
    );

    await expectStableError(
      service.getTransactionDetails(ACTOR_ID, TRANSACTION_ID),
      503,
      'TRANSACTION_UNAVAILABLE',
    );
  });

  it('allows both Rental payment owner and linked landlord to read MOB-11 while preserving the payer-owned transaction identity', async () => {
    const record = rentalPayment({
      userId: TENANT_ID,
      sourceObjectId: RENTAL_SOURCE_ID,
      transactionUserId: TENANT_ID,
    });

    repository.findUserStatus.mockResolvedValue({
      id: LANDLORD_ID,
      status: 'ACTIVE',
    });
    repository.findPaymentById.mockResolvedValue(record);
    repository.findRentalSourceAccess.mockResolvedValue({
      id: RENTAL_SOURCE_ID,
      landlordId: LANDLORD_ID,
      tenantId: TENANT_ID,
    });

    const landlordResult = await service.getPaymentDetails(
      LANDLORD_ID,
      PAYMENT_ID,
    );

    expect(landlordResult).toMatchObject({
      paymentId: PAYMENT_ID,
      paymentNumber: 'RNT-PAY-001',
      source: {
        module: 'RENTALS',
        objectId: RENTAL_SOURCE_ID,
        displayName: 'Training Rental',
        canOpen: true,
      },
      amount: 450,
      currencyCode: 'JOD',
      status: 'PAID',
      dueDate: '2026-08-29',
      coverage: {
        periodStart: '2026-08-01',
        periodEnd: '2026-08-31',
      },
      paidAt: '2026-08-29T10:05:00.000Z',
      transactionId: TRANSACTION_ID,
      canOpenTransaction: false,
    });

    repository.findUserStatus.mockResolvedValue({
      id: TENANT_ID,
      status: 'ACTIVE',
    });

    const tenantResult = await service.getPaymentDetails(TENANT_ID, PAYMENT_ID);

    expect(tenantResult.paymentId).toBe(PAYMENT_ID);
    expect(tenantResult.transactionId).toBe(TRANSACTION_ID);
    expect(tenantResult.canOpenTransaction).toBe(true);
  });

  it('forbids a Rental payment outsider even when the identifier is valid', async () => {
    repository.findUserStatus.mockResolvedValue({
      id: OUTSIDER_ID,
      status: 'ACTIVE',
    });
    repository.findPaymentById.mockResolvedValue(
      rentalPayment({
        userId: TENANT_ID,
        sourceObjectId: RENTAL_SOURCE_ID,
        transactionUserId: TENANT_ID,
      }),
    );
    repository.findRentalSourceAccess.mockResolvedValue({
      id: RENTAL_SOURCE_ID,
      landlordId: LANDLORD_ID,
      tenantId: TENANT_ID,
    });

    await expectStableError(
      service.getPaymentDetails(OUTSIDER_ID, PAYMENT_ID),
      403,
      'PAYMENT_FORBIDDEN',
    );
  });

  it('allows a Jam3ete payment owner and association owner while keeping unrelated users forbidden', async () => {
    const record = jam3etePayment({
      userId: MEMBER_ID,
      sourceObjectId: JAM3ETE_SOURCE_ID,
    });

    repository.findPaymentById.mockResolvedValue(record);

    repository.findUserStatus.mockResolvedValue({
      id: MEMBER_ID,
      status: 'ACTIVE',
    });
    repository.findJam3eteSourceAccess.mockResolvedValue({
      id: JAM3ETE_SOURCE_ID,
      visibility: 'PRIVATE',
      ownerId: LANDLORD_ID,
      members: [{ id: 'member-row' }],
      joinRequests: [],
      invitations: [],
    });

    const memberResult = await service.getPaymentDetails(MEMBER_ID, PAYMENT_ID);

    expect(memberResult.source.canOpen).toBe(true);
    expect(memberResult.canOpenTransaction).toBe(true);
    expect(memberResult.coverage).toEqual({
      cycleNumber: 2,
      shareNumber: 1,
    });

    repository.findUserStatus.mockResolvedValue({
      id: LANDLORD_ID,
      status: 'ACTIVE',
    });
    repository.findJam3eteSourceAccess.mockResolvedValue({
      id: JAM3ETE_SOURCE_ID,
      visibility: 'PRIVATE',
      ownerId: LANDLORD_ID,
      members: [],
      joinRequests: [],
      invitations: [],
    });

    const ownerResult = await service.getPaymentDetails(
      LANDLORD_ID,
      PAYMENT_ID,
    );

    expect(ownerResult.paymentId).toBe(PAYMENT_ID);
    expect(ownerResult.source.canOpen).toBe(true);
    expect(ownerResult.transactionId).toBe(TRANSACTION_ID);
    expect(ownerResult.canOpenTransaction).toBe(false);

    repository.findUserStatus.mockResolvedValue({
      id: OUTSIDER_ID,
      status: 'ACTIVE',
    });
    repository.findJam3eteSourceAccess.mockResolvedValue({
      id: JAM3ETE_SOURCE_ID,
      visibility: 'PRIVATE',
      ownerId: LANDLORD_ID,
      members: [],
      joinRequests: [],
      invitations: [],
    });

    await expectStableError(
      service.getPaymentDetails(OUTSIDER_ID, PAYMENT_ID),
      403,
      'PAYMENT_FORBIDDEN',
    );
  });

  it('rejects malformed payment identifiers and missing payment records', async () => {
    await expectStableError(
      service.getPaymentDetails(ACTOR_ID, 'bad-payment-id'),
      400,
      'INVALID_PAYMENT_ID',
    );

    repository.findPaymentById.mockResolvedValue(null);

    await expectStableError(
      service.getPaymentDetails(ACTOR_ID, PAYMENT_ID),
      404,
      'PAYMENT_NOT_FOUND',
    );
  });

  it('fails closed for an inconsistent payment lifecycle', async () => {
    const record = rentalPayment({
      userId: TENANT_ID,
      sourceObjectId: RENTAL_SOURCE_ID,
      transactionUserId: TENANT_ID,
    });

    const inconsistent = {
      ...record,
      timelineEvents: [
        {
          id: 'f1111111-aaaa-4111-8111-111111111111',
          status: 'PROCESSING' as const,
          occurredAt: new Date('2026-08-29T10:00:00.000Z'),
        },
      ],
    } as PaymentRecord;

    repository.findUserStatus.mockResolvedValue({
      id: TENANT_ID,
      status: 'ACTIVE',
    });
    repository.findPaymentById.mockResolvedValue(inconsistent);
    repository.findRentalSourceAccess.mockResolvedValue({
      id: RENTAL_SOURCE_ID,
      landlordId: LANDLORD_ID,
      tenantId: TENANT_ID,
    });

    await expectStableError(
      service.getPaymentDetails(TENANT_ID, PAYMENT_ID),
      503,
      'PAYMENT_UNAVAILABLE',
    );
  });

  it('forbids inactive or missing wallet users before protected reads are exposed', async () => {
    repository.findUserStatus.mockResolvedValue({
      id: ACTOR_ID,
      status: 'INACTIVE',
    });

    await expectStableError(
      service.getTransactions(ACTOR_ID, { limit: '5' }),
      403,
      'WALLET_TRANSACTIONS_FORBIDDEN',
    );

    repository.findUserStatus.mockResolvedValue(null);

    await expectStableError(
      service.getPaymentDetails(ACTOR_ID, PAYMENT_ID),
      403,
      'PAYMENT_FORBIDDEN',
    );
  });

  it('maps repository infrastructure failures to stable unavailable errors', async () => {
    repository.findTransactions.mockRejectedValue(
      new Error('Synthetic database failure'),
    );

    await expectStableError(
      service.getTransactions(ACTOR_ID, { limit: '5' }),
      503,
      'WALLET_TRANSACTIONS_UNAVAILABLE',
    );

    repository.findPaymentById.mockRejectedValue(
      new Error('Synthetic database failure'),
    );

    await expectStableError(
      service.getPaymentDetails(ACTOR_ID, PAYMENT_ID),
      503,
      'PAYMENT_UNAVAILABLE',
    );
  });
});

function transaction(overrides: TransactionOverrides = {}): TransactionRecord {
  return {
    id: TRANSACTION_ID,
    userId: ACTOR_ID,
    paymentId: null,
    type: 'RENTAL_RECEIVED',
    status: 'COMPLETED',
    title: 'Training transaction',
    sourceObjectId: RENTAL_SOURCE_ID,
    sourceDisplayName: 'Training Rental',
    currencyCode: 'JOD',
    occurredAt: new Date('2026-08-29T10:00:00.000Z'),
    ...overrides,
    amount:
      overrides.amount === undefined
        ? (money('100.00') as TransactionRecord['amount'])
        : typeof overrides.amount === 'string'
          ? (money(overrides.amount) as TransactionRecord['amount'])
          : overrides.amount,
  };
}

function rentalPayment(input: {
  userId: string;
  sourceObjectId: string;
  transactionUserId: string;
}): PaymentRecord {
  return {
    id: PAYMENT_ID,
    userId: input.userId,
    rentalScheduleItemId: SCHEDULE_ITEM_ID,
    paymentNumber: 'RNT-PAY-001',
    sourceModule: 'RENTALS',
    sourceObjectId: input.sourceObjectId,
    sourceDisplayName: 'Training Rental',
    amount: money('450.00') as PaymentRecord['amount'],
    currencyCode: 'JOD',
    status: 'PAID',
    dueDate: new Date('2026-08-29T00:00:00.000Z'),
    rentalPeriodStart: new Date('2026-08-01T00:00:00.000Z'),
    rentalPeriodEnd: new Date('2026-08-31T00:00:00.000Z'),
    jam3eteCycleNumber: null,
    jam3eteShareNumber: null,
    paidAt: new Date('2026-08-29T10:05:00.000Z'),
    transaction: {
      id: TRANSACTION_ID,
      userId: input.transactionUserId,
      paymentId: PAYMENT_ID,
      type: 'RENTAL_PAID',
      status: 'COMPLETED',
      title: 'Rental payment',
      sourceObjectId: input.sourceObjectId,
      sourceDisplayName: 'Training Rental',
      amount: money('450.00') as PaymentTransactionRecord['amount'],
      currencyCode: 'JOD',
      occurredAt: new Date('2026-08-29T10:05:00.000Z'),
    },
    timelineEvents: [
      {
        id: 'f1111111-aaaa-4111-8111-111111111111',
        status: 'DUE',
        occurredAt: new Date('2026-08-29T09:55:00.000Z'),
      },
      {
        id: 'f2222222-aaaa-4222-8222-222222222222',
        status: 'PROCESSING',
        occurredAt: new Date('2026-08-29T10:00:00.000Z'),
      },
      {
        id: 'f3333333-aaaa-4333-8333-333333333333',
        status: 'PAID',
        occurredAt: new Date('2026-08-29T10:05:00.000Z'),
      },
    ],
  };
}

function jam3etePayment(input: {
  userId: string;
  sourceObjectId: string;
}): PaymentRecord {
  return {
    id: PAYMENT_ID,
    userId: input.userId,
    rentalScheduleItemId: null,
    paymentNumber: 'JAM-PAY-001',
    sourceModule: 'JAM3ETE',
    sourceObjectId: input.sourceObjectId,
    sourceDisplayName: 'Private Circle',
    amount: money('100.00') as PaymentRecord['amount'],
    currencyCode: 'JOD',
    status: 'PAID',
    dueDate: new Date('2026-08-29T00:00:00.000Z'),
    rentalPeriodStart: null,
    rentalPeriodEnd: null,
    jam3eteCycleNumber: 2,
    jam3eteShareNumber: 1,
    paidAt: new Date('2026-08-29T11:00:00.000Z'),
    transaction: {
      id: TRANSACTION_ID,
      userId: input.userId,
      paymentId: PAYMENT_ID,
      type: 'JAM3ETE_CONTRIBUTION',
      status: 'COMPLETED',
      title: 'Jam3ete contribution',
      sourceObjectId: input.sourceObjectId,
      sourceDisplayName: 'Private Circle',
      amount: money('100.00') as PaymentTransactionRecord['amount'],
      currencyCode: 'JOD',
      occurredAt: new Date('2026-08-29T11:00:00.000Z'),
    },
    timelineEvents: [
      {
        id: 'f4444444-aaaa-4444-8444-444444444444',
        status: 'DUE',
        occurredAt: new Date('2026-08-29T10:50:00.000Z'),
      },
      {
        id: 'f5555555-aaaa-4555-8555-555555555555',
        status: 'PROCESSING',
        occurredAt: new Date('2026-08-29T10:55:00.000Z'),
      },
      {
        id: 'f6666666-aaaa-4666-8666-666666666666',
        status: 'PAID',
        occurredAt: new Date('2026-08-29T11:00:00.000Z'),
      },
    ],
  };
}

function money(value: string): { toString(): string } {
  return {
    toString: () => value,
  };
}

function uuidForIndex(index: number): string {
  const suffix = index.toString(16).padStart(12, '0');
  return `90000000-0000-4000-8000-${suffix}`;
}

async function expectStableError(
  operation: Promise<unknown>,
  status: number,
  code: string,
): Promise<void> {
  try {
    await operation;
    throw new Error(`Expected ${code}, but the operation succeeded.`);
  } catch (error) {
    expect(error).toBeInstanceOf(HttpException);

    const exception = error as HttpException;

    expect(exception.getStatus()).toBe(status);
    expect(exception.getResponse()).toMatchObject({
      code,
      errors: [],
    });
  }
}
