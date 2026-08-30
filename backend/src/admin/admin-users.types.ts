export type AdminManagedUserStatus = 'ACTIVE' | 'INACTIVE';

export interface AdminManagedUser {
  id: string;
  fullName: string;
  username: string;
  email: string;
  mobileNumber: string;
  status: AdminManagedUserStatus;
  createdAt: Date;
}

export interface AdminUsersListData {
  items: AdminManagedUser[];
  totalRegisteredUsers: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

export interface AdminUsersListRepositoryInput {
  search?: string;
  status?: AdminManagedUserStatus;
  createdFrom?: Date;
  createdToExclusive?: Date;
  page: number;
  pageSize: number;
}

export type AdminUserStatusMutationResult =
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'UNCHANGED';
      user: AdminManagedUser;
    }
  | {
      kind: 'UPDATED';
      user: AdminManagedUser;
    };

export type AdminUserAssociationStatus =
  | 'DRAFT'
  | 'OPEN_FOR_JOINING'
  | 'FULL'
  | 'READY_TO_START'
  | 'ACTIVE'
  | 'COMPLETED'
  | 'SUSPENDED'
  | 'CANCELLED';

export type AdminUserAssociationRole = 'OWNER' | 'MEMBER';

export interface AdminUserAssociationItem {
  id: string;
  displayId: string;
  name: string;
  role: AdminUserAssociationRole;
  shares: number;
  status: AdminUserAssociationStatus;
}

export interface AdminUserAssociationsSummary {
  totalAssociations: number;
  totalShares: number;
  items: AdminUserAssociationItem[];
}

export interface AdminUserMockCardSummary {
  last4: string;
  expiryMonth: number;
  expiryYear: number;
  status: 'ACTIVE';
}

export interface AdminUserTransactionSummary {
  total: number;
  completed: number;
  failed: number;
}

export type AdminUserSummarySection =
  'ASSOCIATIONS' | 'MOCK_CARD' | 'TRANSACTIONS';

export interface AdminUserSummaryData {
  partial: boolean;
  unavailableSections: AdminUserSummarySection[];
  associations: AdminUserAssociationsSummary | null;
  mockCard: AdminUserMockCardSummary | null;
  transactions: AdminUserTransactionSummary | null;
}
