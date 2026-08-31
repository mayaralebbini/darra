export type AdminTransactionModule = 'JAM3ETE' | 'RENTALS';

export type AdminTransactionDirection = 'CREDIT' | 'DEBIT';

export type AdminTransactionStatus = 'COMPLETED' | 'PENDING' | 'FAILED';

export type AdminTransactionType =
  'RENTAL_RECEIVED' | 'RENTAL_PAID' | 'JAM3ETE_PAYOUT' | 'JAM3ETE_CONTRIBUTION';

export interface AdminTransactionListItem {
  id: string;
  title: string;
  user: {
    id: string;
    fullName: string;
    username: string;
  };
  module: AdminTransactionModule;
  direction: AdminTransactionDirection;
  amount: number;
  currencyCode: 'JOD';
  status: AdminTransactionStatus;
  sourceObjectId: string;
  sourceDisplayName: string;
  sourceKind: 'ASSOCIATION' | 'RENTAL';
  occurredAt: Date;
}

export interface AdminTransactionsListData {
  items: AdminTransactionListItem[];
  totalTransactions: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

export interface AdminTransactionsRepositoryInput {
  transactionId?: string;
  user?: string;
  types?: AdminTransactionType[];
  status?: AdminTransactionStatus;
  sourceObjectId?: string;
  from?: Date;
  toExclusive?: Date;
  page: number;
  pageSize: number;
}
