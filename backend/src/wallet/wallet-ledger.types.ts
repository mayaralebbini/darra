export type FinancialSourceModuleValue = 'JAM3ETE' | 'RENTALS';

export type WalletTransactionTypeValue =
  'RENTAL_RECEIVED' | 'RENTAL_PAID' | 'JAM3ETE_PAYOUT' | 'JAM3ETE_CONTRIBUTION';

export type WalletTransactionStatusValue = 'COMPLETED' | 'PENDING' | 'FAILED';

export type WalletTransactionDirectionValue = 'CREDIT' | 'DEBIT';

export type PaymentStatusValue =
  | 'SCHEDULED'
  | 'DUE'
  | 'PROCESSING'
  | 'PAID'
  | 'FAILED'
  | 'RETRYING'
  | 'OVERDUE';

export type WalletTransactionCursor = {
  version: 1;
  occurredAt: Date;
  transactionId: string;
  querySignature: string;
};

export type WalletTransactionRepositoryQuery = {
  userId: string;
  types: WalletTransactionTypeValue[] | null;
  status: WalletTransactionStatusValue | null;
  sourceObjectId: string | null;
  from: Date | null;
  toExclusive: Date | null;
  cursor: WalletTransactionCursor | null;
  take: number;
};

export type ParsedWalletTransactionsQuery = {
  mode: 'RECENT' | 'PAGED';
  module: FinancialSourceModuleValue | null;
  direction: WalletTransactionDirectionValue | null;
  status: WalletTransactionStatusValue | null;
  sourceObjectId: string | null;
  from: Date | null;
  toExclusive: Date | null;
  fromDateText: string | null;
  toDateText: string | null;
  cursorText: string | null;
  limit: number;
};

export const WALLET_TRANSACTION_TYPES: readonly WalletTransactionTypeValue[] = [
  'RENTAL_RECEIVED',
  'RENTAL_PAID',
  'JAM3ETE_PAYOUT',
  'JAM3ETE_CONTRIBUTION',
];

export const WALLET_TRANSACTION_STATUSES: readonly WalletTransactionStatusValue[] =
  ['COMPLETED', 'PENDING', 'FAILED'];

export const PAYMENT_STATUSES: readonly PaymentStatusValue[] = [
  'SCHEDULED',
  'DUE',
  'PROCESSING',
  'PAID',
  'FAILED',
  'RETRYING',
  'OVERDUE',
];

export function moduleForTransactionType(
  type: WalletTransactionTypeValue,
): FinancialSourceModuleValue {
  switch (type) {
    case 'RENTAL_RECEIVED':
    case 'RENTAL_PAID':
      return 'RENTALS';

    case 'JAM3ETE_PAYOUT':
    case 'JAM3ETE_CONTRIBUTION':
      return 'JAM3ETE';
  }
}

export function directionForTransactionType(
  type: WalletTransactionTypeValue,
): WalletTransactionDirectionValue {
  switch (type) {
    case 'RENTAL_RECEIVED':
    case 'JAM3ETE_PAYOUT':
      return 'CREDIT';

    case 'RENTAL_PAID':
    case 'JAM3ETE_CONTRIBUTION':
      return 'DEBIT';
  }
}

export function transactionTypesForModule(
  module: FinancialSourceModuleValue,
): WalletTransactionTypeValue[] {
  switch (module) {
    case 'RENTALS':
      return ['RENTAL_RECEIVED', 'RENTAL_PAID'];

    case 'JAM3ETE':
      return ['JAM3ETE_PAYOUT', 'JAM3ETE_CONTRIBUTION'];
  }
}
