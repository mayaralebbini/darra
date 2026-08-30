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
  'USERS' | 'ASSOCIATIONS' | 'TRANSACTIONS' | 'RECENT_ACTIVITY';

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

  recentActivity: AdminDashboardActivityItem[] | null;
}
