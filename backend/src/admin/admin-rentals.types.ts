import {
  RENTAL_CATEGORIES,
  type RentalAttributes,
  type RentalCategoryCode,
  type RentalPricingUnitCode,
  type RentalSubtypeCode,
} from '../rentals/rental-category.registry';

export const ADMIN_RENTAL_STATUSES = [
  'DRAFT',
  'WAITING_FOR_TENANT_VERIFICATION',
  'TENANT_VERIFICATION_REJECTED',
  'WAITING_FOR_TENANT_REVIEW',
  'RETURNED_WITH_NOTES',
  'APPROVED',
  'READY_TO_START',
  'ACTIVE',
  'EXPIRED',
  'TERMINATION_REQUESTED',
  'TERMINATION_REJECTED',
  'TERMINATED',
  'CANCELLED',
] as const;

export type AdminRentalStatus = (typeof ADMIN_RENTAL_STATUSES)[number];

export const ADMIN_RENTAL_PROPERTY_TYPES = [
  'APARTMENT',
  'STUDIO',
  'HOUSE',
  'VILLA',
  'OTHER',
] as const;

export type AdminRentalPropertyType =
  (typeof ADMIN_RENTAL_PROPERTY_TYPES)[number];

export const ADMIN_RENTAL_CATEGORIES = RENTAL_CATEGORIES;

export type AdminRentalCategory = RentalCategoryCode;

export const ADMIN_RENTAL_PAYMENT_STATUSES = [
  'SCHEDULED',
  'DUE',
  'PROCESSING',
  'PAID',
  'FAILED',
  'RETRYING',
  'OVERDUE',
] as const;

export type AdminRentalPaymentStatus =
  (typeof ADMIN_RENTAL_PAYMENT_STATUSES)[number];

export const ADMIN_RENTAL_TRANSACTION_TYPES = [
  'RENTAL_PAID',
  'RENTAL_RECEIVED',
] as const;

export type AdminRentalTransactionType =
  (typeof ADMIN_RENTAL_TRANSACTION_TYPES)[number];

export type AdminRentalTransactionStatus = 'COMPLETED' | 'PENDING' | 'FAILED';

export type AdminRentalTerminationStatus = 'PENDING' | 'APPROVED' | 'REJECTED';

export type AdminRentalPartyRole = 'LANDLORD' | 'TENANT';

export type AdminRentalHistoryKind =
  | 'CONTRACT_CREATED'
  | 'TENANT_LINK'
  | 'TENANT_REVIEW'
  | 'REVISION'
  | 'STATUS_CHANGE'
  | 'TERMINATION'
  | 'PAYMENT_STATUS'
  | 'OTHER';

export type AdminRentalAuditActorType = 'USER' | 'ADMIN' | 'SYSTEM';

export interface AdminRentalParty {
  id: string;
  fullName: string;
  username: string;
}

export interface AdminRentalPropertySummary {
  name: string;
  /** Legacy residential type; null for non-residential categories. */
  type: AdminRentalPropertyType | null;
  category: AdminRentalCategory;
  subtype: RentalSubtypeCode | null;
  governorate: string;
  cityArea: string;
}

export interface AdminRentalListItem {
  id: string;
  displayId: string;
  revisionNumber: number;
  contractName: string;
  landlord: AdminRentalParty;
  tenant: AdminRentalParty | null;
  status: AdminRentalStatus;
  property: AdminRentalPropertySummary | null;
  /** Legacy monthly fields: null for DAY / WEEK contracts. */
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  pricingUnit: RentalPricingUnitCode;
  unitPrice: number;
  billingEveryUnits: number | null;
  startDate: string;
  endDate: string;
}

export interface AdminRentalsListData {
  items: AdminRentalListItem[];
  totalContracts: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
}

export interface AdminRentalsListRepositoryInput {
  search?: string;
  status?: AdminRentalStatus;
  propertyType?: AdminRentalPropertyType;
  category?: AdminRentalCategory;
  startFrom?: Date;
  startTo?: Date;
  page: number;
  pageSize: number;
}

export interface AdminRentalPropertyDetails extends AdminRentalPropertySummary {
  detailedAddress: string;
  buildingNumber: string | null;
  floorNumber: string | null;
  unitNumber: string | null;
  rooms: number | null;
  bathrooms: number | null;
  approximateAreaSqM: number | null;
  furnished: boolean;
  description: string | null;
  attributes: RentalAttributes;
}

export interface AdminRentalSchedulePayment {
  id: string;
  paymentNumber: string;
  status: AdminRentalPaymentStatus;
  paidAt: string | null;
}

export interface AdminRentalScheduleItem {
  id: string;
  sequence: number;
  periodStart: string;
  periodEnd: string;
  scheduledDate: string;
  amount: number;
  status: AdminRentalPaymentStatus;
  payment: AdminRentalSchedulePayment | null;
}

export interface AdminRentalRevisionDetails {
  id: string;
  revisionNumber: number;
  contractName: string;
  startDate: string;
  endDate: string;
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  scheduledPaymentAmount: number;
  pricingUnit: RentalPricingUnitCode;
  unitPrice: number;
  billingEveryUnits: number | null;
  securityDepositAmount: number;
  description: string;
  terms: string;
  notes: string;
  upfrontReceived: boolean;
  upfrontAmount: number;
  upfrontFullMonthsCovered: number;
  upfrontRemainderAmount: number;
  firstDeductionDate: string | null;
  createdAt: string;
  property: AdminRentalPropertyDetails | null;
  schedule: AdminRentalScheduleItem[];
}

export interface AdminRentalTransactionItem {
  id: string;
  user: AdminRentalParty;
  type: AdminRentalTransactionType;
  status: AdminRentalTransactionStatus;
  title: string;
  amount: number;
  currencyCode: 'JOD';
  occurredAt: string;
}

export interface AdminRentalTransactionsSummary {
  total: number;
  items: AdminRentalTransactionItem[];
}

export interface AdminRentalTerminationItem {
  id: string;
  requester: AdminRentalParty;
  requesterRole: AdminRentalPartyRole;
  reason: string;
  status: AdminRentalTerminationStatus;
  decisionBy: AdminRentalParty | null;
  decisionNote: string | null;
  requestedAt: string;
  decidedAt: string | null;
  effectiveAt: string | null;
}

export interface AdminRentalHistoryItem {
  id: string;
  kind: AdminRentalHistoryKind;
  title: string;
  description: string;
  revisionNumber: number | null;
  occurredAt: string;
}

export interface AdminRentalAuditItem {
  id: string;
  actorType: AdminRentalAuditActorType;
  actor: AdminRentalParty | null;
  action: string;
  entityType: string;
  entityId: string | null;
  createdAt: string;
}

export interface AdminRentalDetailsData {
  id: string;
  displayId: string;
  status: AdminRentalStatus;

  landlord: AdminRentalParty;
  tenant: AdminRentalParty | null;

  tenantLinkedAt: string | null;
  approvedAt: string | null;
  readyToStartAt: string | null;
  activatedAt: string | null;
  expiredAt: string | null;
  terminatedAt: string | null;
  cancelledAt: string | null;

  createdAt: string;
  updatedAt: string;

  latestRevision: AdminRentalRevisionDetails;

  transactions: AdminRentalTransactionsSummary;
  terminationRequests: AdminRentalTerminationItem[];
  historyEvents: AdminRentalHistoryItem[];
  auditEvents: AdminRentalAuditItem[];
}

export type AdminRentalDetailsRepositoryResult =
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'INCONSISTENT';
    }
  | {
      kind: 'FOUND';
      data: AdminRentalDetailsData;
    };
