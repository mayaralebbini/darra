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
