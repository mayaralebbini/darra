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
