export const ADMIN_ASSOCIATION_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
  'COMPLETED',
  'SUSPENDED',
  'CANCELLED',
] as const;

export type AdminAssociationStatus =
  (typeof ADMIN_ASSOCIATION_STATUSES)[number];

export type AdminAssociationVisibility = 'PUBLIC' | 'PRIVATE';

export interface AdminAssociationListItem {
  id: string;
  displayId: string;
  name: string;
  owner: {
    id: string;
    fullName: string;
    username: string;
  };
  visibility: AdminAssociationVisibility;
  status: AdminAssociationStatus;
  startDate: Date;
}

export interface AdminAssociationsListData {
  items: AdminAssociationListItem[];
  totalAssociations: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

export interface AdminAssociationsListRepositoryInput {
  search?: string;
  visibility?: AdminAssociationVisibility;
  status?: AdminAssociationStatus;
  startFrom?: Date;
  startTo?: Date;
  page: number;
  pageSize: number;
}

export type AdminAssociationMemberStatus = 'ACTIVE' | 'WITHDRAWN' | 'REMOVED';

export type AdminAssociationShareStatus =
  'AVAILABLE' | 'RESERVED' | 'APPROVED' | 'ACTIVE' | 'WITHDRAWN' | 'COMPLETED';

export interface AdminAssociationMemberDetail {
  id: string;
  userId: string;
  fullName: string;
  username: string;
  role: 'OWNER' | 'MEMBER';
  status: AdminAssociationMemberStatus;
  shares: Array<{
    shareNumber: number;
    status: AdminAssociationShareStatus;
  }>;
}

export interface AdminAssociationScheduleItem {
  id: string;
  turnNumber: number;
  scheduledDate: Date;
  receiver: {
    userId: string;
    fullName: string;
    username: string;
  } | null;
  shareNumber: number | null;
  status: 'UNASSIGNED' | 'READY' | 'COMPLETED';
}

export interface AdminAssociationReadiness {
  shareCapacity: {
    complete: boolean;
    assignedShares: number;
    totalShares: number;
  };
  receivingSchedule: {
    complete: boolean;
    preparedTurns: number;
    totalTurns: number;
  };
  startDate: {
    configured: boolean;
    date: Date;
  };
  readyToStart: boolean;
}

export interface AdminAssociationTransactionSummary {
  total: number;
  completed: number;
  failed: number;
}

export interface AdminAssociationOversightActions {
  canSuspend: boolean;
  canCancel: boolean;
}

export interface AdminAssociationDetailsData {
  id: string;
  displayId: string;
  name: string;
  visibility: AdminAssociationVisibility;
  status: AdminAssociationStatus;
  owner: {
    id: string;
    fullName: string;
    username: string;
  };
  monthlyReceivingAmount: number;
  monthlyContributionPerShare: number;
  totalShares: number;
  startDate: Date;
  ownerReceivingTurn: number;
  description: string;
  conditions: string;
  suspendedAt: Date | null;
  cancelledAt: Date | null;
  completedAt: Date | null;
  createdAt: Date;
  members: AdminAssociationMemberDetail[];
  schedule: AdminAssociationScheduleItem[];
  readiness: AdminAssociationReadiness;
  transactions: AdminAssociationTransactionSummary;
  actions: AdminAssociationOversightActions;
}

export interface AdminAssociationStatusMutationData {
  id: string;
  status: AdminAssociationStatus;
  suspendedAt: Date | null;
  cancelledAt: Date | null;
  actions: AdminAssociationOversightActions;
}

export type AdminAssociationStatusMutationResult =
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'UNCHANGED';
      id: string;
      status: AdminAssociationStatus;
      startDate: Date;
      suspendedAt: Date | null;
      cancelledAt: Date | null;
    }
  | {
      kind: 'BLOCKED';
      id: string;
      status: AdminAssociationStatus;
      startDate: Date;
    }
  | {
      kind: 'UPDATED';
      id: string;
      status: AdminAssociationStatus;
      startDate: Date;
      suspendedAt: Date | null;
      cancelledAt: Date | null;
    };
