import { WalletRepository } from './wallet.repository';
import { WalletService } from './wallet.service';

describe('WalletService', () => {
  let service: WalletService;

  let repository: {
    findUserAccess: jest.Mock;
    findCompletedTransactions: jest.Mock;
    findRecentTransactions: jest.Mock;
    findOpenableSources: jest.Mock;
  };

  const userId = '11111111-1111-4111-8111-111111111111';

  beforeEach(() => {
    repository = {
      findUserAccess: jest.fn(),
      findCompletedTransactions: jest.fn(),
      findRecentTransactions: jest.fn(),
      findOpenableSources: jest.fn(),
    };

    service = new WalletService(repository as unknown as WalletRepository);

    repository.findUserAccess.mockResolvedValue({
      id: userId,
      status: 'ACTIVE',
    });

    repository.findOpenableSources.mockResolvedValue({
      jam3eteSourceIds: [],
      rentalSourceIds: [],
    });
  });

  it('builds the authoritative lifetime and current-month Wallet summary from completed ledger records only', async () => {
    const now = new Date();

    repository.findCompletedTransactions.mockResolvedValue([
      completedTransaction({
        id: 'transaction-1',
        type: 'RENTAL_RECEIVED',
        amount: '1200.00',
        occurredAt: dateInCurrentUtcMonth(5),
      }),

      completedTransaction({
        id: 'transaction-2',
        type: 'RENTAL_PAID',
        amount: '450.00',
        occurredAt: dateInCurrentUtcMonth(6),
      }),

      completedTransaction({
        id: 'transaction-3',
        type: 'JAM3ETE_PAYOUT',
        amount: '1000.00',
        occurredAt: dateInCurrentUtcMonth(7),
      }),

      completedTransaction({
        id: 'transaction-4',
        type: 'JAM3ETE_CONTRIBUTION',
        amount: '100.00',
        occurredAt: dateInCurrentUtcMonth(8),
      }),

      completedTransaction({
        id: 'transaction-5',
        type: 'RENTAL_RECEIVED',
        amount: '500.00',
        occurredAt: dateInPreviousUtcMonth(15),
      }),
    ]);

    await expect(service.getWalletSummary(userId)).resolves.toEqual({
      currencyCode: 'JOD',

      lifetime: {
        totalBalance: 2150,
        totalCredited: 2700,
        totalDeducted: 550,
      },

      currentMonth: {
        year: now.getUTCFullYear(),
        month: now.getUTCMonth() + 1,

        rentalReceived: 1200,
        rentalPaid: 450,

        jam3etePayouts: 1000,
        jam3eteContributions: 100,
      },

      permissions: {
        canManageMockCard: true,
      },
    });

    expect(repository.findUserAccess).toHaveBeenCalledWith(userId);

    expect(repository.findCompletedTransactions).toHaveBeenCalledWith(userId);
  });

  it('returns a valid zero Wallet when the active user has no completed ledger activity', async () => {
    const now = new Date();

    repository.findCompletedTransactions.mockResolvedValue([]);

    await expect(service.getWalletSummary(userId)).resolves.toEqual({
      currencyCode: 'JOD',

      lifetime: {
        totalBalance: 0,
        totalCredited: 0,
        totalDeducted: 0,
      },

      currentMonth: {
        year: now.getUTCFullYear(),
        month: now.getUTCMonth() + 1,

        rentalReceived: 0,
        rentalPaid: 0,

        jam3etePayouts: 0,
        jam3eteContributions: 0,
      },

      permissions: {
        canManageMockCard: true,
      },
    });
  });

  it.each([
    null,

    {
      id: userId,
      status: 'INACTIVE',
    },
  ])(
    'blocks Wallet summary access when the authenticated account is unavailable or inactive',
    async (user) => {
      repository.findUserAccess.mockResolvedValue(user);

      await expect(service.getWalletSummary(userId)).rejects.toMatchObject({
        status: 403,

        response: {
          code: 'WALLET_ACCESS_FORBIDDEN',
          errors: [],
        },
      });

      expect(repository.findCompletedTransactions).not.toHaveBeenCalled();
    },
  );

  it('maps Wallet summary repository failures to the stable unavailable error', async () => {
    repository.findCompletedTransactions.mockRejectedValue(
      new Error('database unavailable'),
    );

    await expect(service.getWalletSummary(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_UNAVAILABLE',
        errors: [],
      },
    });
  });

  it('fails closed when a completed Wallet ledger record is structurally inconsistent', async () => {
    repository.findCompletedTransactions.mockResolvedValue([
      completedTransaction({
        id: 'transaction-invalid',
        amount: '0.00',
        occurredAt: dateInCurrentUtcMonth(10),
      }),
    ]);

    await expect(service.getWalletSummary(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_UNAVAILABLE',
        errors: [],
      },
    });
  });

  it('returns recent transactions newest-first and derives current source-open permissions from authoritative sources', async () => {
    const rentalSourceId = '22222222-2222-4222-8222-222222222222';

    const jam3eteSourceId = '33333333-3333-4333-8333-333333333333';

    const unavailableSourceId = '44444444-4444-4444-8444-444444444444';

    repository.findRecentTransactions.mockResolvedValue([
      walletTransaction({
        id: 'transaction-3',
        paymentId: null,

        type: 'JAM3ETE_PAYOUT',
        status: 'FAILED',

        title: ' Failed historical payout ',

        sourceObjectId: unavailableSourceId,

        sourceDisplayName: ' Historical Circle ',

        amount: '250.00',

        occurredAt: dateInCurrentUtcMonth(20, 14),
      }),

      walletTransaction({
        id: 'transaction-2',
        paymentId: 'payment-2',

        type: 'RENTAL_PAID',
        status: 'COMPLETED',

        title: ' Rent Payment ',

        sourceObjectId: rentalSourceId,

        sourceDisplayName: ' Dabouq Apartment ',

        amount: '450.00',

        occurredAt: dateInCurrentUtcMonth(19, 14),
      }),

      walletTransaction({
        id: 'transaction-1',
        paymentId: null,

        type: 'JAM3ETE_CONTRIBUTION',
        status: 'PENDING',

        title: ' Jam3ete Contribution ',

        sourceObjectId: jam3eteSourceId,

        sourceDisplayName: ' Family Circle ',

        amount: '100.00',

        occurredAt: dateInCurrentUtcMonth(18, 14),
      }),
    ]);

    repository.findOpenableSources.mockResolvedValue({
      jam3eteSourceIds: [jam3eteSourceId],
      rentalSourceIds: [rentalSourceId],
    });

    await expect(service.getTransactions(userId, undefined)).resolves.toEqual({
      transactions: [
        {
          transactionId: 'transaction-3',
          paymentId: null,

          type: 'JAM3ETE_PAYOUT',
          status: 'FAILED',

          title: 'Failed historical payout',

          sourceObjectId: unavailableSourceId,
          sourceDisplayName: 'Historical Circle',

          canOpenSource: false,

          amount: 250,

          occurredAt: dateInCurrentUtcMonth(20, 14).toISOString(),
        },

        {
          transactionId: 'transaction-2',
          paymentId: 'payment-2',

          type: 'RENTAL_PAID',
          status: 'COMPLETED',

          title: 'Rent Payment',

          sourceObjectId: rentalSourceId,
          sourceDisplayName: 'Dabouq Apartment',

          canOpenSource: true,

          amount: 450,

          occurredAt: dateInCurrentUtcMonth(19, 14).toISOString(),
        },

        {
          transactionId: 'transaction-1',
          paymentId: null,

          type: 'JAM3ETE_CONTRIBUTION',
          status: 'PENDING',

          title: 'Jam3ete Contribution',

          sourceObjectId: jam3eteSourceId,
          sourceDisplayName: 'Family Circle',

          canOpenSource: true,

          amount: 100,

          occurredAt: dateInCurrentUtcMonth(18, 14).toISOString(),
        },
      ],
    });

    expect(repository.findRecentTransactions).toHaveBeenCalledWith(userId, 5);

    expect(repository.findOpenableSources).toHaveBeenCalledWith(userId, {
      jam3eteSourceIds: [unavailableSourceId, jam3eteSourceId],

      rentalSourceIds: [rentalSourceId],
    });
  });

  it('accepts an explicit safe transaction limit', async () => {
    repository.findRecentTransactions.mockResolvedValue([]);

    await expect(service.getTransactions(userId, ' 2 ')).resolves.toEqual({
      transactions: [],
    });

    expect(repository.findRecentTransactions).toHaveBeenCalledWith(userId, 2);

    expect(repository.findOpenableSources).toHaveBeenCalledWith(userId, {
      jam3eteSourceIds: [],
      rentalSourceIds: [],
    });
  });

  it.each(['', '0', '-1', '1.5', 'abc', '21', '999999999999999999999'])(
    'rejects an invalid recent-transaction limit: %s',
    async (limit) => {
      await expect(
        service.getTransactions(userId, limit),
      ).rejects.toMatchObject({
        status: 400,

        response: {
          code: 'INVALID_TRANSACTION_QUERY',
          errors: [],
        },
      });

      expect(repository.findUserAccess).not.toHaveBeenCalled();

      expect(repository.findRecentTransactions).not.toHaveBeenCalled();

      expect(repository.findOpenableSources).not.toHaveBeenCalled();
    },
  );

  it('blocks transaction access for an unavailable or inactive account', async () => {
    repository.findUserAccess.mockResolvedValue({
      id: userId,
      status: 'INACTIVE',
    });

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 403,

      response: {
        code: 'WALLET_TRANSACTIONS_FORBIDDEN',
        errors: [],
      },
    });

    expect(repository.findRecentTransactions).not.toHaveBeenCalled();

    expect(repository.findOpenableSources).not.toHaveBeenCalled();
  });

  it('maps recent transaction repository failures to the stable unavailable error', async () => {
    repository.findRecentTransactions.mockRejectedValue(
      new Error('transaction database unavailable'),
    );

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
        errors: [],
      },
    });

    expect(repository.findOpenableSources).not.toHaveBeenCalled();
  });

  it('maps source-authorization repository failures to the stable unavailable error', async () => {
    repository.findRecentTransactions.mockResolvedValue([
      walletTransaction({
        id: 'transaction-source-error',
      }),
    ]);

    repository.findOpenableSources.mockRejectedValue(
      new Error('source lookup unavailable'),
    );

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
        errors: [],
      },
    });
  });

  it('rejects duplicate transaction identifiers before source authorization lookup', async () => {
    repository.findRecentTransactions.mockResolvedValue([
      walletTransaction({
        id: 'duplicate-id',

        occurredAt: new Date('2026-08-10T12:00:00.000Z'),
      }),

      walletTransaction({
        id: 'duplicate-id',

        occurredAt: new Date('2026-08-09T12:00:00.000Z'),
      }),
    ]);

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
        errors: [],
      },
    });

    expect(repository.findOpenableSources).not.toHaveBeenCalled();
  });

  it('rejects a transaction collection that is not ordered newest-first', async () => {
    repository.findRecentTransactions.mockResolvedValue([
      walletTransaction({
        id: 'older-first',

        occurredAt: new Date('2026-08-08T12:00:00.000Z'),
      }),

      walletTransaction({
        id: 'newer-second',

        occurredAt: new Date('2026-08-09T12:00:00.000Z'),
      }),
    ]);

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
        errors: [],
      },
    });

    expect(repository.findOpenableSources).not.toHaveBeenCalled();
  });

  it('rejects malformed recent transaction records before source authorization lookup', async () => {
    repository.findRecentTransactions.mockResolvedValue([
      walletTransaction({
        id: 'malformed-transaction',

        title: '   ',
      }),
    ]);

    await expect(service.getTransactions(userId, '5')).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_TRANSACTIONS_UNAVAILABLE',
        errors: [],
      },
    });

    expect(repository.findOpenableSources).not.toHaveBeenCalled();
  });
});

function money(value: string) {
  return {
    toString: () => value,
  };
}

function dateInCurrentUtcMonth(day: number, hour = 12): Date {
  const now = new Date();

  return new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), day, hour, 0, 0, 0),
  );
}

function dateInPreviousUtcMonth(day: number, hour = 12): Date {
  const now = new Date();

  return new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth() - 1, day, hour, 0, 0, 0),
  );
}

function completedTransaction(options?: {
  id?: string;

  type?:
    | 'RENTAL_RECEIVED'
    | 'RENTAL_PAID'
    | 'JAM3ETE_PAYOUT'
    | 'JAM3ETE_CONTRIBUTION';

  amount?: string;

  occurredAt?: Date;
}) {
  return {
    id: options?.id ?? 'completed-transaction',

    type: options?.type ?? 'RENTAL_RECEIVED',

    status: 'COMPLETED',

    amount: money(options?.amount ?? '100.00'),

    currencyCode: 'JOD',

    occurredAt: options?.occurredAt ?? dateInCurrentUtcMonth(10),
  };
}

function walletTransaction(options?: {
  id?: string;

  paymentId?: string | null;

  type?:
    | 'RENTAL_RECEIVED'
    | 'RENTAL_PAID'
    | 'JAM3ETE_PAYOUT'
    | 'JAM3ETE_CONTRIBUTION';

  status?: 'COMPLETED' | 'PENDING' | 'FAILED';

  title?: string;

  sourceObjectId?: string;

  sourceDisplayName?: string;

  amount?: string;

  occurredAt?: Date;
}) {
  return {
    id: options?.id ?? 'wallet-transaction',

    userId: '11111111-1111-4111-8111-111111111111',

    paymentId: options?.paymentId === undefined ? null : options.paymentId,

    type: options?.type ?? 'RENTAL_RECEIVED',

    status: options?.status ?? 'COMPLETED',

    title: options?.title ?? 'Rental Received',

    sourceObjectId:
      options?.sourceObjectId ?? '22222222-2222-4222-8222-222222222222',

    sourceDisplayName: options?.sourceDisplayName ?? 'Rental Source',

    amount: money(options?.amount ?? '100.00'),

    currencyCode: 'JOD',

    occurredAt: options?.occurredAt ?? dateInCurrentUtcMonth(10),
  };
}
