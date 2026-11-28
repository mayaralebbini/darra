import { createHash, randomUUID } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  HttpException,
  HttpStatus,
  Injectable,
  Logger,
  NotFoundException,
  PayloadTooLargeException,
  ServiceUnavailableException,
  UnprocessableEntityException,
} from '@nestjs/common';

import { ObjectStorageService } from '../storage/object-storage.service';
import {
  ObjectNotFoundError,
  ObjectStorageUnavailableError,
} from '../storage/object-storage.types';
import {
  RENTAL_ATTACHMENT_LIMITS,
  RentalAttachmentEditMode,
  RentalAttachmentView,
  resolveAttachmentEditMode,
  toRentalAttachmentViews,
} from './rental-contract-attachment.policy';
import {
  CreateRentalAttachmentResult,
  DeleteRentalAttachmentResult,
  RentalAttachmentRow,
  RentalContractAttachmentsRepository,
  ReorderRentalAttachmentsResult,
} from './rental-contract-attachments.repository';
import {
  sanitizeAttachmentFilename,
  validateRentalAttachmentImage,
} from './rental-attachment-image.validator';
import { stripImageMetadata } from './rental-attachment-metadata.sanitizer';

const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export interface UploadedAttachmentFile {
  buffer: Buffer;
  originalname?: string;
  size: number;
}

export interface RentalAttachmentContent {
  body: Buffer;
  mimeType: string;
  filename: string;
}

type ContractAccess = NonNullable<
  Awaited<ReturnType<RentalContractAttachmentsRepository['findContractAccess']>>
>;

@Injectable()
export class RentalContractAttachmentsService {
  private readonly logger = new Logger(RentalContractAttachmentsService.name);

  constructor(
    private readonly repository: RentalContractAttachmentsRepository,
    private readonly storage: ObjectStorageService,
  ) {}

  async list(
    contractId: string,
    actorUserId: string,
    revisionNumberQuery: string | undefined,
  ) {
    const access = await this.requireAccess(contractId, actorUserId);

    const latest = access.revisions[0];

    if (latest === undefined) {
      throw this.attachmentsUnavailable();
    }

    let revision: { id: string; revisionNumber: number } = latest;

    if (revisionNumberQuery !== undefined) {
      const requested = this.parseRevisionNumber(revisionNumberQuery);

      if (requested !== latest.revisionNumber) {
        const found = await this.repository.findRevision(contractId, requested);

        if (found === null) {
          throw new NotFoundException({
            code: 'RENTAL_REVISION_NOT_FOUND',
            message: 'This contract revision could not be found.',
            errors: [],
          });
        }

        revision = found;
      }
    }

    const isLandlord = access.role === 'LANDLORD';

    const editMode: RentalAttachmentEditMode = isLandlord
      ? resolveAttachmentEditMode(access.status, latest.tenantReview !== null)
      : 'READ_ONLY';

    const attachments = toRentalAttachmentViews(
      await this.repository.listRevisionAttachments(revision.id),
      revision.revisionNumber,
    );

    /*
     * Staged uploads for the next revision are landlord-only drafts and
     * are never shown to the tenant.
     */
    const stagedAttachments =
      isLandlord && editMode === 'NEXT_REVISION_STAGING'
        ? toRentalAttachmentViews(
            await this.repository.listStagedAttachments(contractId),
            null,
          )
        : [];

    return {
      contractId,
      revisionNumber: revision.revisionNumber,
      latestRevisionNumber: latest.revisionNumber,
      role: access.role,
      editMode,
      limits: RENTAL_ATTACHMENT_LIMITS,
      attachments,
      stagedAttachments,
    };
  }

  async upload(
    contractId: string,
    actorUserId: string,
    file: UploadedAttachmentFile | undefined,
    idempotencyKey: string | undefined,
    replaceAttachmentIdInput: unknown,
  ): Promise<RentalAttachmentView> {
    const keyValue = this.requireIdempotencyKey(idempotencyKey);

    const replaceAttachmentId = this.optionalUuid(replaceAttachmentIdInput);

    if (!file || !Buffer.isBuffer(file.buffer)) {
      throw new BadRequestException({
        code: 'RENTAL_ATTACHMENT_FILE_REQUIRED',
        message: 'Select a contract image to upload.',
        errors: [],
      });
    }

    const validation = validateRentalAttachmentImage(file.buffer);

    if (!validation.ok) {
      throw this.validationError(validation.reason);
    }

    /*
     * Strip EXIF (incl. GPS location), XMP, IPTC, comments and embedded
     * secondary images before anything is hashed or stored. The cleaned
     * image is validated again so only well-formed images are persisted.
     */
    const cleaned = stripImageMetadata(file.buffer, validation.image.mimeType);

    const revalidation =
      cleaned === null ? null : validateRentalAttachmentImage(cleaned);

    if (
      cleaned === null ||
      revalidation === null ||
      !revalidation.ok ||
      revalidation.image.mimeType !== validation.image.mimeType
    ) {
      throw this.validationError('MALFORMED');
    }

    const image = revalidation.image;

    const sha256 = createHash('sha256').update(cleaned).digest('hex');

    const uploadKeyHash = createHash('sha256').update(keyValue).digest('hex');

    /*
     * Fast authorization and state checks before touching storage. The
     * same checks are repeated inside the locking transaction.
     */
    const access = await this.requireAccess(contractId, actorUserId);

    if (access.role !== 'LANDLORD') {
      throw this.uploadForbidden();
    }

    const replay = await this.repository.findByUploadKey(
      contractId,
      uploadKeyHash,
    );

    if (replay !== null) {
      if (replay.sha256 !== sha256) {
        throw this.idempotencyConflict();
      }

      return this.toView(replay);
    }

    this.assertEditable(
      resolveAttachmentEditMode(
        access.status,
        access.revisions[0]?.tenantReview != null,
      ),
    );

    const storageKey = `rental-contracts/${contractId}/${randomUUID()}.${image.extension}`;

    try {
      await this.storage.putObject(storageKey, cleaned, image.mimeType);
    } catch (error) {
      this.logStorageFailure('store', error);
      throw this.storageUnavailable();
    }

    let result: CreateRentalAttachmentResult;

    try {
      result = await this.repository.createAttachment({
        contractId,
        actorUserId,
        uploadKeyHash,
        storageKey,
        originalFilename: sanitizeAttachmentFilename(
          file.originalname,
          image.extension,
        ),
        mimeType: image.mimeType,
        sizeBytes: cleaned.length,
        sha256,
        width: image.width,
        height: image.height,
        replaceAttachmentId,
      });
    } catch {
      await this.deleteStoredObjects([storageKey]);
      throw this.attachmentsUnavailable();
    }

    if (result.kind !== 'CREATED') {
      // Nothing references the object we just wrote: remove it.
      await this.deleteStoredObjects([storageKey]);
    }

    switch (result.kind) {
      case 'CREATED':
        await this.releaseStorageKeys(result.releasedStorageKeys);
        return this.toView(result.row);

      case 'REPLAY':
        return this.toView(result.row);

      case 'IDEMPOTENCY_CONFLICT':
        throw this.idempotencyConflict();

      case 'LIMIT_REACHED':
        throw new ConflictException({
          code: 'RENTAL_ATTACHMENT_LIMIT_REACHED',
          message: `Maximum number of contract images reached (${RENTAL_ATTACHMENT_LIMITS.maxCount}).`,
          errors: [],
        });

      case 'DUPLICATE':
        throw new ConflictException({
          code: 'RENTAL_ATTACHMENT_DUPLICATE',
          message: 'This image is already attached to the contract.',
          errors: [],
        });

      case 'ATTACHMENT_NOT_FOUND':
        throw this.attachmentNotFound();

      default:
        throw this.mutationFailure(result.kind);
    }
  }

  async remove(contractId: string, actorUserId: string, attachmentId: string) {
    let result: DeleteRentalAttachmentResult;

    try {
      result = await this.repository.deleteAttachment(
        contractId,
        actorUserId,
        attachmentId,
      );
    } catch {
      throw this.attachmentsUnavailable();
    }

    switch (result.kind) {
      case 'DELETED':
        await this.releaseStorageKeys(result.releasedStorageKeys);
        return { contractId, attachmentId, removed: true };

      case 'ATTACHMENT_NOT_FOUND':
        throw this.attachmentNotFound();

      default:
        throw this.mutationFailure(result.kind);
    }
  }

  async reorder(contractId: string, actorUserId: string, input: unknown) {
    const attachmentIds = this.requireUuidList(input);

    let result: ReorderRentalAttachmentsResult;

    try {
      result = await this.repository.reorderAttachments(
        contractId,
        actorUserId,
        attachmentIds,
      );
    } catch {
      throw this.attachmentsUnavailable();
    }

    switch (result.kind) {
      case 'REORDERED':
        return this.list(contractId, actorUserId, undefined);

      case 'ORDER_MISMATCH':
        throw new ConflictException({
          code: 'RENTAL_ATTACHMENT_ORDER_MISMATCH',
          message:
            'The page order does not match the current contract images. Refresh and try again.',
          errors: [],
        });

      default:
        throw this.mutationFailure(result.kind);
    }
  }

  async getContent(
    contractId: string,
    actorUserId: string,
    attachmentId: string,
  ): Promise<RentalAttachmentContent> {
    const access = await this.requireAccess(contractId, actorUserId, true);

    const row = await this.repository.findAttachment(contractId, attachmentId);

    /*
     * A tenant may only open pages that belong to a submitted revision.
     * Staged landlord drafts are reported as not found.
     */
    if (row === null || (access.role === 'TENANT' && row.revisionId === null)) {
      throw this.attachmentNotFound();
    }

    let body: Buffer;

    try {
      body = await this.storage.getObject(row.storageKey);
    } catch (error) {
      if (error instanceof ObjectNotFoundError) {
        this.logger.error(`Stored object missing for attachment ${row.id}`);
      } else {
        this.logStorageFailure('read', error);
      }

      throw this.storageUnavailable();
    }

    return {
      body,
      mimeType: row.mimeType,
      filename: row.originalFilename,
    };
  }

  /** Best-effort removal of objects that are no longer referenced. */
  async releaseStorageKeys(keys: string[]): Promise<void> {
    if (keys.length === 0) {
      return;
    }

    try {
      const unreferenced =
        await this.repository.filterUnreferencedStorageKeys(keys);

      await this.deleteStoredObjects(unreferenced);
    } catch (error) {
      this.logStorageFailure('cleanup', error);
    }
  }

  private async deleteStoredObjects(keys: string[]): Promise<void> {
    for (const key of keys) {
      try {
        await this.storage.deleteObject(key);
      } catch (error) {
        this.logStorageFailure('delete', error);
      }
    }
  }

  private async requireAccess(
    contractId: string,
    actorUserId: string,
    viewingAttachment = false,
  ): Promise<ContractAccess & { role: 'LANDLORD' | 'TENANT' }> {
    let access: ContractAccess | null;

    try {
      access = await this.repository.findContractAccess(contractId);
    } catch {
      throw this.attachmentsUnavailable();
    }

    if (access === null) {
      throw new NotFoundException({
        code: 'RENTAL_CONTRACT_NOT_FOUND',
        message: 'This rental contract could not be found.',
        errors: [],
      });
    }

    if (access.landlordId === actorUserId) {
      return { ...access, role: 'LANDLORD' };
    }

    /*
     * tenantId is only set after the landlord approved the tenant's
     * username verification, so knowing the Contract Code alone never
     * grants access.
     */
    if (access.tenantId !== null && access.tenantId === actorUserId) {
      return { ...access, role: 'TENANT' };
    }

    throw new ForbiddenException({
      code: 'RENTAL_ATTACHMENT_FORBIDDEN',
      message: viewingAttachment
        ? 'You do not have permission to view this attachment.'
        : 'You do not have permission to access these contract attachments.',
      errors: [],
    });
  }

  private assertEditable(mode: RentalAttachmentEditMode): void {
    if (mode === 'LOCKED_FOR_REVIEW') {
      throw this.mutationFailure('LOCKED_FOR_REVIEW');
    }

    if (mode === 'READ_ONLY') {
      throw this.mutationFailure('READ_ONLY');
    }
  }

  private mutationFailure(
    kind:
      'CONTRACT_NOT_FOUND' | 'FORBIDDEN' | 'LOCKED_FOR_REVIEW' | 'READ_ONLY',
  ): HttpException {
    switch (kind) {
      case 'CONTRACT_NOT_FOUND':
        return new NotFoundException({
          code: 'RENTAL_CONTRACT_NOT_FOUND',
          message: 'This rental contract could not be found.',
          errors: [],
        });

      case 'FORBIDDEN':
        return this.uploadForbidden();

      case 'LOCKED_FOR_REVIEW':
        return new ConflictException({
          code: 'RENTAL_ATTACHMENTS_LOCKED_FOR_REVIEW',
          message:
            'Contract images cannot be changed while the tenant is reviewing this revision.',
          errors: [],
        });

      case 'READ_ONLY':
        return new ConflictException({
          code: 'RENTAL_ATTACHMENTS_READ_ONLY',
          message:
            'Contract attachments are read-only in the current contract state.',
          errors: [],
        });
    }
  }

  private validationError(
    reason: 'EMPTY' | 'TOO_LARGE' | 'UNSUPPORTED' | 'HEIC' | 'MALFORMED',
  ): HttpException {
    switch (reason) {
      case 'TOO_LARGE':
        return this.fileTooLarge();

      case 'HEIC':
        return new HttpException(
          {
            code: 'RENTAL_ATTACHMENT_HEIC_UNSUPPORTED',
            message:
              'HEIC images are not supported. Convert the photo to JPEG and try again.',
            errors: [],
          },
          HttpStatus.UNSUPPORTED_MEDIA_TYPE,
        );

      case 'UNSUPPORTED':
        return new HttpException(
          {
            code: 'RENTAL_ATTACHMENT_UNSUPPORTED_TYPE',
            message: 'Unsupported image format. Use JPEG, PNG or WebP.',
            errors: [],
          },
          HttpStatus.UNSUPPORTED_MEDIA_TYPE,
        );

      case 'EMPTY':
      case 'MALFORMED':
        return new UnprocessableEntityException({
          code: 'RENTAL_ATTACHMENT_INVALID_IMAGE',
          message: 'The selected file is not a valid image.',
          errors: [],
        });
    }
  }

  fileTooLarge(): PayloadTooLargeException {
    return new PayloadTooLargeException({
      code: 'RENTAL_ATTACHMENT_TOO_LARGE',
      message: 'The selected image is too large. The maximum size is 5 MB.',
      errors: [],
    });
  }

  private uploadForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_ATTACHMENT_FORBIDDEN',
      message: 'Only the landlord can change contract attachments.',
      errors: [],
    });
  }

  private attachmentNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_ATTACHMENT_NOT_FOUND',
      message: 'This contract image could not be found.',
      errors: [],
    });
  }

  private idempotencyConflict(): ConflictException {
    return new ConflictException({
      code: 'IDEMPOTENCY_CONFLICT',
      message: 'This Idempotency-Key was already used for a different image.',
      errors: [],
    });
  }

  private storageUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_ATTACHMENT_STORAGE_UNAVAILABLE',
      message: 'Contract image storage is temporarily unavailable.',
      errors: [],
    });
  }

  private attachmentsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_ATTACHMENTS_UNAVAILABLE',
      message: 'Contract attachments are temporarily unavailable.',
      errors: [],
    });
  }

  private requireIdempotencyKey(value: string | undefined): string {
    const normalized = typeof value === 'string' ? value.trim() : '';

    if (normalized.length === 0 || normalized.length > 200) {
      throw new BadRequestException({
        code: 'IDEMPOTENCY_KEY_REQUIRED',
        message: 'A valid Idempotency-Key header is required.',
        errors: [],
      });
    }

    return normalized;
  }

  private optionalUuid(value: unknown): string | null {
    if (value === undefined || value === null || value === '') {
      return null;
    }

    if (typeof value !== 'string' || !UUID_PATTERN.test(value)) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_ATTACHMENT_REQUEST',
        message: 'The image to replace is invalid.',
        errors: [],
      });
    }

    return value.toLowerCase();
  }

  private requireUuidList(value: unknown): string[] {
    if (
      !Array.isArray(value) ||
      value.length === 0 ||
      value.length > RENTAL_ATTACHMENT_LIMITS.maxCount ||
      value.some((item) => typeof item !== 'string' || !UUID_PATTERN.test(item))
    ) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_ATTACHMENT_REQUEST',
        message: 'The page order is invalid.',
        errors: [],
      });
    }

    return (value as string[]).map((item) => item.toLowerCase());
  }

  private parseRevisionNumber(value: string): number {
    if (!/^[1-9][0-9]{0,5}$/.test(value)) {
      throw new BadRequestException({
        code: 'INVALID_RENTAL_CONTRACT_REVISION',
        message: 'Revision number is invalid.',
        errors: [],
      });
    }

    return Number(value);
  }

  private toView(row: RentalAttachmentRow): RentalAttachmentView {
    return toRentalAttachmentViews(
      [row],
      row.revision?.revisionNumber ?? null,
    ).map((view) => ({ ...view, pageNumber: row.displayOrder }))[0];
  }

  private logStorageFailure(operation: string, error: unknown): void {
    const reason =
      error instanceof ObjectStorageUnavailableError
        ? error.message
        : error instanceof Error
          ? error.name
          : 'unknown';

    // Never log keys, credentials or file contents.
    this.logger.error(`Attachment storage ${operation} failed: ${reason}`);
  }
}
