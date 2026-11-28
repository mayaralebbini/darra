import {
  RENTAL_ATTACHMENT_ALLOWED_MIME_TYPES,
  RENTAL_ATTACHMENT_MAX_COUNT,
  RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES,
} from './rental-attachment-image.validator';

/**
 * How the landlord may currently change contract images.
 *
 * - DRAFT_REVISION: the first revision has not been sent to a verified
 *   tenant yet; pages of that revision are edited in place.
 * - NEXT_REVISION_STAGING: the tenant returned the contract with notes;
 *   new pages are staged (landlord-only) and become part of the next
 *   revision when the landlord resubmits.
 * - LOCKED_FOR_REVIEW: the tenant is reviewing the submitted revision;
 *   its pages are frozen.
 * - READ_ONLY: approved or later lifecycle states (no amendment workflow
 *   exists), or a cancelled contract.
 */
export type RentalAttachmentEditMode =
  | 'DRAFT_REVISION'
  | 'NEXT_REVISION_STAGING'
  | 'LOCKED_FOR_REVIEW'
  | 'READ_ONLY';

const PRE_REVIEW_STATUSES = new Set([
  'DRAFT',
  'WAITING_FOR_TENANT_VERIFICATION',
  'TENANT_VERIFICATION_REJECTED',
]);

export function resolveAttachmentEditMode(
  contractStatus: string,
  latestRevisionHasTenantReview: boolean,
): RentalAttachmentEditMode {
  if (PRE_REVIEW_STATUSES.has(contractStatus)) {
    return latestRevisionHasTenantReview ? 'READ_ONLY' : 'DRAFT_REVISION';
  }

  if (contractStatus === 'RETURNED_WITH_NOTES') {
    return 'NEXT_REVISION_STAGING';
  }

  if (contractStatus === 'WAITING_FOR_TENANT_REVIEW') {
    return 'LOCKED_FOR_REVIEW';
  }

  return 'READ_ONLY';
}

export const RENTAL_ATTACHMENT_LIMITS = {
  maxCount: RENTAL_ATTACHMENT_MAX_COUNT,
  maxFileSizeBytes: RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES,
  allowedMimeTypes: [...RENTAL_ATTACHMENT_ALLOWED_MIME_TYPES],
};

/** Prisma select shared by every query that projects attachment metadata. */
export const RENTAL_ATTACHMENT_VIEW_SELECT = {
  id: true,
  displayOrder: true,
  originalFilename: true,
  mimeType: true,
  sizeBytes: true,
  width: true,
  height: true,
  uploadedAt: true,
} as const;

export interface RentalAttachmentViewRecord {
  id: string;
  displayOrder: number;
  originalFilename: string;
  mimeType: string;
  sizeBytes: number;
  width: number;
  height: number;
  uploadedAt: Date;
}

export interface RentalAttachmentView {
  attachmentId: string;
  revisionNumber: number | null;
  pageNumber: number;
  originalFilename: string;
  mimeType: string;
  sizeBytes: number;
  width: number;
  height: number;
  uploadedAt: string;
}

/**
 * Public metadata only: storage keys, hashes and uploader identifiers
 * are never returned to clients.
 */
export function toRentalAttachmentViews(
  records: readonly RentalAttachmentViewRecord[] | undefined | null,
  revisionNumber: number | null,
): RentalAttachmentView[] {
  if (!records) {
    return [];
  }

  return [...records]
    .sort((first, second) => first.displayOrder - second.displayOrder)
    .map((record, index) => ({
      attachmentId: record.id,
      revisionNumber,
      pageNumber: index + 1,
      originalFilename: record.originalFilename,
      mimeType: record.mimeType,
      sizeBytes: record.sizeBytes,
      width: record.width,
      height: record.height,
      uploadedAt: record.uploadedAt.toISOString(),
    }));
}
