export const ADMIN_DASHBOARD_ASSOCIATION_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
  'COMPLETED',
  'SUSPENDED',
  'CANCELLED',
] as const;

export type AdminDashboardAssociationStatus =
  (typeof ADMIN_DASHBOARD_ASSOCIATION_STATUSES)[number];

export type AdminDashboardSection =
  | 'USERS'
  | 'ASSOCIATIONS'
  | 'TRANSACTIONS'
  | 'TRANSACTION_TRENDS'
  | 'RENTALS'
  | 'PAYMENTS'
  | 'RECENT_ACTIVITY';

// Number of calendar days (Asia/Amman) covered by the transaction trend.
export const ADMIN_DASHBOARD_TREND_DAYS = 30;

export const ADMIN_DASHBOARD_TRANSACTION_TYPES = [
  'RENTAL_RECEIVED',
  'RENTAL_PAID',
  'JAM3ETE_PAYOUT',
  'JAM3ETE_CONTRIBUTION',
] as const;

export type AdminDashboardTransactionType =
  (typeof ADMIN_DASHBOARD_TRANSACTION_TYPES)[number];

export const ADMIN_DASHBOARD_RENTAL_CATEGORIES = [
  'RESIDENTIAL',
  'COMMERCIAL',
  'VEHICLE',
  'MACHINERY',
] as const;

export type AdminDashboardRentalCategory =
  (typeof ADMIN_DASHBOARD_RENTAL_CATEGORIES)[number];

// Rental contract statuses grouped into three lifecycle stages so the
// dashboard chart stays readable.
export const ADMIN_DASHBOARD_RENTAL_STAGE_BY_STATUS = {
  DRAFT: 'inSetup',
  WAITING_FOR_TENANT_VERIFICATION: 'inSetup',
  TENANT_VERIFICATION_REJECTED: 'inSetup',
  WAITING_FOR_TENANT_REVIEW: 'inSetup',
  RETURNED_WITH_NOTES: 'inSetup',
  APPROVED: 'inSetup',
  READY_TO_START: 'inSetup',
  ACTIVE: 'active',
  TERMINATION_REQUESTED: 'active',
  TERMINATION_REJECTED: 'active',
  EXPIRED: 'ended',
  TERMINATED: 'ended',
  CANCELLED: 'ended',
} as const;

export type AdminDashboardRentalStatus =
  keyof typeof ADMIN_DASHBOARD_RENTAL_STAGE_BY_STATUS;

export type AdminDashboardRentalStage =
  (typeof ADMIN_DASHBOARD_RENTAL_STAGE_BY_STATUS)[AdminDashboardRentalStatus];

export const ADMIN_DASHBOARD_PAYMENT_STATUSES = [
  'SCHEDULED',
  'DUE',
  'PROCESSING',
  'PAID',
  'RETRYING',
  'OVERDUE',
  'FAILED',
] as const;

export type AdminDashboardPaymentStatus =
  (typeof ADMIN_DASHBOARD_PAYMENT_STATUSES)[number];

export interface AdminDashboardUserCounts {
  total: number;
  active: number;
  inactive: number;
}

export interface AdminDashboardAssociationCounts {
  total: number;
  byStatus: Record<AdminDashboardAssociationStatus, number>;
}

export interface AdminDashboardTransactionCounts {
  total: number;
  completed: number;
  pending: number;
  failed: number;
}

export interface AdminDashboardTransactionTrendDay {
  // Calendar date (YYYY-MM-DD) in Asia/Amman.
  date: string;
  completed: number;
  pending: number;
  failed: number;
}

export interface AdminDashboardTransactionTypeItem {
  type: AdminDashboardTransactionType;
  count: number;
  // Sum of amounts in JOD, as a fixed two-decimal string.
  amount: string;
}

// Totals for one rolling window of ADMIN_DASHBOARD_TREND_DAYS x 24h.
export interface AdminDashboardPeriodSummary {
  transactions: number;
  failedTransactions: number;
  // Sum of COMPLETED transaction amounts in JOD, fixed two decimals.
  completedAmount: string;
  newUsers: number;
  newRentals: number;
}

export interface AdminDashboardTransactionTrends {
  days: AdminDashboardTransactionTrendDay[];
  byType: AdminDashboardTransactionTypeItem[];
  // The last window and the window before it, for "vs previous" deltas.
  periods: {
    current: AdminDashboardPeriodSummary;
    previous: AdminDashboardPeriodSummary;
  };
}

export interface AdminDashboardRentalCategoryItem {
  category: AdminDashboardRentalCategory;
  total: number;
  inSetup: number;
  active: number;
  ended: number;
}

export interface AdminDashboardRentalCounts {
  total: number;
  inSetup: number;
  active: number;
  ended: number;
  byCategory: AdminDashboardRentalCategoryItem[];
}

export interface AdminDashboardPaymentStatusItem {
  status: AdminDashboardPaymentStatus;
  count: number;
  // Sum of amounts in JOD, fixed two decimals.
  amount: string;
}

export interface AdminDashboardPaymentCounts {
  total: number;
  statuses: AdminDashboardPaymentStatusItem[];
}

export interface AdminDashboardRecentUserSource {
  id: string;
  fullName: string;
  username: string;
  createdAt: Date;
}

export interface AdminDashboardRecentAssociationSource {
  id: string;
  name: string;
  createdAt: Date;
}

export interface AdminDashboardRecentTransactionSource {
  id: string;
  status: 'COMPLETED' | 'PENDING' | 'FAILED';
  title: string;
  sourceDisplayName: string;
  occurredAt: Date;
}

export interface AdminDashboardRecentActivitySources {
  users: AdminDashboardRecentUserSource[];
  associations: AdminDashboardRecentAssociationSource[];
  transactions: AdminDashboardRecentTransactionSource[];
}

export type AdminDashboardActivityKind =
  | 'USER_REGISTERED'
  | 'ASSOCIATION_CREATED'
  | 'TRANSACTION'
  | 'FAILED_TRANSACTION';

export type AdminDashboardActivityTargetType =
  'USER' | 'ASSOCIATION' | 'TRANSACTION';

export interface AdminDashboardActivityItem {
  id: string;
  kind: AdminDashboardActivityKind;
  title: string;
  context: string;
  occurredAt: Date;
  target: {
    type: AdminDashboardActivityTargetType;
    id: string;
  };
}

export interface AdminDashboardAssociationStatusItem {
  status: AdminDashboardAssociationStatus;
  count: number;
}

export interface AdminDashboardData {
  generatedAt: Date;
  partial: boolean;
  unavailableSections: AdminDashboardSection[];

  users: AdminDashboardUserCounts | null;

  associations: {
    total: number;
    statuses: AdminDashboardAssociationStatusItem[];
  } | null;

  transactions: AdminDashboardTransactionCounts | null;

  transactionTrends: AdminDashboardTransactionTrends | null;

  rentals: AdminDashboardRentalCounts | null;

  payments: AdminDashboardPaymentCounts | null;

  recentActivity: AdminDashboardActivityItem[] | null;
}
