import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type { Prisma } from '../generated/prisma/client';
import {
  RENTAL_ATTACHMENT_VIEW_SELECT,
  RentalAttachmentEditMode,
  resolveAttachmentEditMode,
} from './rental-contract-attachment.policy';
import { RENTAL_ATTACHMENT_MAX_COUNT } from './rental-attachment-image.validator';

type TransactionClient = Prisma.TransactionClient;

interface LockedAttachmentContract {
  id: string;
  landlordId: string;
  tenantId: string | null;
  status: string;
}

interface WorkingSet {
  mode: RentalAttachmentEditMode;
  /** Target revision for DRAFT_REVISION, null for staged uploads. */
  revisionId: string | null;
}

const ATTACHMENT_ROW_SELECT = {
  ...RENTAL_ATTACHMENT_VIEW_SELECT,
  contractId: true,
  revisionId: true,
  storageKey: true,
  sha256: true,
  uploadKeyHash: true,
  revision: {
    select: {
      revisionNumber: true,
    },
  },
} as const;

export type RentalAttachmentRow = Prisma.RentalContractAttachmentGetPayload<{
  select: typeof ATTACHMENT_ROW_SELECT;
}>;

type MutationFailureKind =
  'CONTRACT_NOT_FOUND' | 'FORBIDDEN' | 'LOCKED_FOR_REVIEW' | 'READ_ONLY';

export interface CreateRentalAttachmentInput {
  contractId: string;
  actorUserId: string;
  uploadKeyHash: string;
  storageKey: string;
  originalFilename: string;
  mimeType: string;
  sizeBytes: number;
  sha256: string;
  width: number;
  height: number;
  replaceAttachmentId: string | null;
}

export type CreateRentalAttachmentResult =
  | { kind: 'CREATED'; row: RentalAttachmentRow; releasedStorageKeys: string[] }
  | { kind: 'REPLAY'; row: RentalAttachmentRow }
  | { kind: MutationFailureKind }
  | { kind: 'IDEMPOTENCY_CONFLICT' }
  | { kind: 'LIMIT_REACHED' }
  | { kind: 'DUPLICATE' }
  | { kind: 'ATTACHMENT_NOT_FOUND' };

export type DeleteRentalAttachmentResult =
  | { kind: 'DELETED'; releasedStorageKeys: string[] }
  | { kind: MutationFailureKind }
  | { kind: 'ATTACHMENT_NOT_FOUND' };

export type ReorderRentalAttachmentsResult =
  | { kind: 'REORDERED' }
  | { kind: MutationFailureKind }
  | { kind: 'ORDER_MISMATCH' };

export interface RevisionAttachmentPlan {
  /** Rows of the previous revision to copy into the new revision. */
  carryOver: Array<{ sourceId: string; order: number }>;
  /** Staged rows to move into the new revision. */
  promote: Array<{ stagedId: string; order: number }>;
  /** Staged rows that were not selected and must be discarded. */
  discard: Array<{ stagedId: string; storageKey: string }>;
}

@Injectable()
export class RentalContractAttachmentsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findContractAccess(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: { id: contractId },
      select: {
        id: true,
        landlordId: true,
        tenantId: true,
        status: true,
        revisions: {
          orderBy: { revisionNumber: 'desc' },
          take: 1,
          select: {
            id: true,
            revisionNumber: true,
            tenantReview: { select: { id: true } },
          },
        },
      },
    });
  }

  findRevision(contractId: string, revisionNumber: number) {
    return this.prisma.rentalContractRevision.findUnique({
      where: {
        contractId_revisionNumber: { contractId, revisionNumber },
      },
      select: { id: true, revisionNumber: true },
    });
  }

  listRevisionAttachments(revisionId: string) {
    return this.prisma.rentalContractAttachment.findMany({
      where: { revisionId },
      orderBy: { displayOrder: 'asc' },
      select: RENTAL_ATTACHMENT_VIEW_SELECT,
    });
  }

  listStagedAttachments(contractId: string) {
    return this.prisma.rentalContractAttachment.findMany({
      where: { contractId, revisionId: null },
      orderBy: [{ displayOrder: 'asc' }, { createdAt: 'asc' }],
      select: RENTAL_ATTACHMENT_VIEW_SELECT,
    });
  }

  findAttachment(contractId: string, attachmentId: string) {
    return this.prisma.rentalContractAttachment.findFirst({
      where: { id: attachmentId, contractId },
      select: ATTACHMENT_ROW_SELECT,
    });
  }

  findByUploadKey(contractId: string, uploadKeyHash: string) {
    return this.prisma.rentalContractAttachment.findUnique({
      where: {
        contractId_uploadKeyHash: { contractId, uploadKeyHash },
      },
      select: ATTACHMENT_ROW_SELECT,
    });
  }

  /** Keys that no attachment row references any more and may be deleted. */
  async filterUnreferencedStorageKeys(keys: string[]): Promise<string[]> {
    if (keys.length === 0) {
      return [];
    }

    const referenced = await this.prisma.rentalContractAttachment.findMany({
      where: { storageKey: { in: keys } },
      select: { storageKey: true },
    });

    const inUse = new Set(referenced.map((row) => row.storageKey));

    return [...new Set(keys)].filter((key) => !inUse.has(key));
  }

  createAttachment(
    input: CreateRentalAttachmentInput,
  ): Promise<CreateRentalAttachmentResult> {
    return this.prisma.$transaction(async (tx) => {
      const contract = await this.lockContract(tx, input.contractId);

      if (contract === null) {
        return { kind: 'CONTRACT_NOT_FOUND' };
      }

      if (contract.landlordId !== input.actorUserId) {
        return { kind: 'FORBIDDEN' };
      }

      const existing = await tx.rentalContractAttachment.findUnique({
        where: {
          contractId_uploadKeyHash: {
            contractId: contract.id,
            uploadKeyHash: input.uploadKeyHash,
          },
        },
        select: ATTACHMENT_ROW_SELECT,
      });

      if (existing !== null) {
        return existing.sha256 === input.sha256
          ? { kind: 'REPLAY', row: existing }
          : { kind: 'IDEMPOTENCY_CONFLICT' };
      }

      const working = await this.resolveWorkingSet(tx, contract);

      const failure = this.editFailure(working.mode);

      if (failure !== null) {
        return { kind: failure };
      }

      const current = await tx.rentalContractAttachment.findMany({
        where: { contractId: contract.id, revisionId: working.revisionId },
        orderBy: [{ displayOrder: 'asc' }, { createdAt: 'asc' }],
        select: {
          id: true,
          displayOrder: true,
          sha256: true,
          storageKey: true,
        },
      });

      let displayOrder: number;

      const releasedStorageKeys: string[] = [];

      if (input.replaceAttachmentId !== null) {
        const target = current.find(
          (row) => row.id === input.replaceAttachmentId,
        );

        if (target === undefined) {
          return { kind: 'ATTACHMENT_NOT_FOUND' };
        }

        if (
          current.some(
            (row) => row.id !== target.id && row.sha256 === input.sha256,
          )
        ) {
          return { kind: 'DUPLICATE' };
        }

        await tx.rentalContractAttachment.delete({ where: { id: target.id } });

        releasedStorageKeys.push(target.storageKey);

        displayOrder = target.displayOrder;
      } else {
        if (current.length >= RENTAL_ATTACHMENT_MAX_COUNT) {
          return { kind: 'LIMIT_REACHED' };
        }

        if (current.some((row) => row.sha256 === input.sha256)) {
          return { kind: 'DUPLICATE' };
        }

        displayOrder =
          current.reduce((max, row) => Math.max(max, row.displayOrder), 0) + 1;
      }

      const row = await tx.rentalContractAttachment.create({
        data: {
          contractId: contract.id,
          revisionId: working.revisionId,
          uploadedByUserId: input.actorUserId,
          storageKey: input.storageKey,
          originalFilename: input.originalFilename,
          mimeType: input.mimeType,
          sizeBytes: input.sizeBytes,
          sha256: input.sha256,
          width: input.width,
          height: input.height,
          displayOrder,
          uploadKeyHash: input.uploadKeyHash,
          uploadedAt: new Date(),
        },
        select: ATTACHMENT_ROW_SELECT,
      });

      await tx.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action:
            input.replaceAttachmentId === null
              ? 'RENTAL_CONTRACT_ATTACHMENT_UPLOADED'
              : 'RENTAL_CONTRACT_ATTACHMENT_REPLACED',
          entityType: 'RentalContract',
          entityId: contract.id,
          metadata: {
            attachmentId: row.id,
            replacedAttachmentId: input.replaceAttachmentId,
            staged: working.revisionId === null,
            mimeType: input.mimeType,
            sizeBytes: input.sizeBytes,
          },
        },
      });

      return { kind: 'CREATED', row, releasedStorageKeys };
    });
  }

  deleteAttachment(
    contractId: string,
    actorUserId: string,
    attachmentId: string,
  ): Promise<DeleteRentalAttachmentResult> {
    return this.prisma.$transaction(async (tx) => {
      const contract = await this.lockContract(tx, contractId);

      if (contract === null) {
        return { kind: 'CONTRACT_NOT_FOUND' };
      }

      if (contract.landlordId !== actorUserId) {
        return { kind: 'FORBIDDEN' };
      }

      const target = await tx.rentalContractAttachment.findFirst({
        where: { id: attachmentId, contractId: contract.id },
        select: { id: true, revisionId: true, storageKey: true },
      });

      if (target === null) {
        return { kind: 'ATTACHMENT_NOT_FOUND' };
      }

      const working = await this.resolveWorkingSet(tx, contract);

      const failure = this.editFailure(working.mode);

      if (failure !== null) {
        return { kind: failure };
      }

      /*
       * Only pages of the current working set can be removed. Pages of a
       * previously submitted revision are history and stay untouched.
       */
      if (target.revisionId !== working.revisionId) {
        return { kind: 'READ_ONLY' };
      }

      await tx.rentalContractAttachment.delete({ where: { id: target.id } });

      const remaining = await tx.rentalContractAttachment.findMany({
        where: { contractId: contract.id, revisionId: working.revisionId },
        orderBy: [{ displayOrder: 'asc' }, { createdAt: 'asc' }],
        select: { id: true },
      });

      await this.renumber(
        tx,
        contract.id,
        working.revisionId,
        remaining.map((row) => row.id),
      );

      await tx.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId,
          action: 'RENTAL_CONTRACT_ATTACHMENT_REMOVED',
          entityType: 'RentalContract',
          entityId: contract.id,
          metadata: {
            attachmentId: target.id,
            staged: working.revisionId === null,
          },
        },
      });

      return { kind: 'DELETED', releasedStorageKeys: [target.storageKey] };
    });
  }

  reorderAttachments(
    contractId: string,
    actorUserId: string,
    attachmentIds: string[],
  ): Promise<ReorderRentalAttachmentsResult> {
    return this.prisma.$transaction(async (tx) => {
      const contract = await this.lockContract(tx, contractId);

      if (contract === null) {
        return { kind: 'CONTRACT_NOT_FOUND' };
      }

      if (contract.landlordId !== actorUserId) {
        return { kind: 'FORBIDDEN' };
      }

      const working = await this.resolveWorkingSet(tx, contract);

      const failure = this.editFailure(working.mode);

      if (failure !== null) {
        return { kind: failure };
      }

      const current = await tx.rentalContractAttachment.findMany({
        where: { contractId: contract.id, revisionId: working.revisionId },
        select: { id: true },
      });

      const currentIds = new Set(current.map((row) => row.id));

      if (
        attachmentIds.length !== currentIds.size ||
        new Set(attachmentIds).size !== attachmentIds.length ||
        attachmentIds.some((id) => !currentIds.has(id))
      ) {
        return { kind: 'ORDER_MISMATCH' };
      }

      await this.renumber(tx, contract.id, working.revisionId, attachmentIds);

      await tx.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId,
          action: 'RENTAL_CONTRACT_ATTACHMENTS_REORDERED',
          entityType: 'RentalContract',
          entityId: contract.id,
          metadata: { attachmentIds, staged: working.revisionId === null },
        },
      });

      return { kind: 'REORDERED' };
    });
  }

  /**
   * Builds the attachment set of a resubmitted revision. Must be called
   * inside the resubmit transaction after the contract row was locked.
   *
   * When `requestedIds` is undefined the pages of the previous revision
   * are carried over unchanged. Otherwise the list is the exact ordered
   * page set of the new revision and may reference pages of the previous
   * revision and/or the landlord's staged uploads.
   */
  async planRevisionAttachments(
    tx: TransactionClient,
    contractId: string,
    previousRevisionId: string,
    requestedIds: string[] | undefined,
  ): Promise<RevisionAttachmentPlan | null> {
    const [previous, staged] = await Promise.all([
      tx.rentalContractAttachment.findMany({
        where: { revisionId: previousRevisionId },
        orderBy: { displayOrder: 'asc' },
        select: { id: true, sha256: true },
      }),
      tx.rentalContractAttachment.findMany({
        where: { contractId, revisionId: null },
        select: { id: true, sha256: true, storageKey: true },
      }),
    ]);

    const ids = requestedIds ?? previous.map((row) => row.id);

    if (
      ids.length > RENTAL_ATTACHMENT_MAX_COUNT ||
      new Set(ids).size !== ids.length
    ) {
      return null;
    }

    const previousById = new Map(previous.map((row) => [row.id, row]));
    const stagedById = new Map(staged.map((row) => [row.id, row]));

    const plan: RevisionAttachmentPlan = {
      carryOver: [],
      promote: [],
      discard: [],
    };

    const hashes = new Set<string>();

    for (const [index, id] of ids.entries()) {
      const order = index + 1;
      const source = previousById.get(id) ?? stagedById.get(id);

      if (source === undefined || hashes.has(source.sha256)) {
        return null;
      }

      hashes.add(source.sha256);

      if (previousById.has(id)) {
        plan.carryOver.push({ sourceId: id, order });
      } else {
        plan.promote.push({ stagedId: id, order });
      }
    }

    const promoted = new Set(plan.promote.map((item) => item.stagedId));

    plan.discard = staged
      .filter((row) => !promoted.has(row.id))
      .map((row) => ({ stagedId: row.id, storageKey: row.storageKey }));

    return plan;
  }

  async applyRevisionAttachmentPlan(
    tx: TransactionClient,
    newRevisionId: string,
    plan: RevisionAttachmentPlan,
  ): Promise<void> {
    if (plan.carryOver.length > 0) {
      const sources = await tx.rentalContractAttachment.findMany({
        where: { id: { in: plan.carryOver.map((item) => item.sourceId) } },
      });

      const sourceById = new Map(sources.map((row) => [row.id, row]));

      await tx.rentalContractAttachment.createMany({
        data: plan.carryOver.map((item) => {
          const source = sourceById.get(item.sourceId)!;

          return {
            contractId: source.contractId,
            revisionId: newRevisionId,
            uploadedByUserId: source.uploadedByUserId,
            sourceAttachmentId: source.id,
            storageKey: source.storageKey,
            originalFilename: source.originalFilename,
            mimeType: source.mimeType,
            sizeBytes: source.sizeBytes,
            sha256: source.sha256,
            width: source.width,
            height: source.height,
            displayOrder: item.order,
            uploadKeyHash: null,
            uploadedAt: source.uploadedAt,
          };
        }),
      });
    }

    for (const item of plan.promote) {
      await tx.rentalContractAttachment.update({
        where: { id: item.stagedId },
        data: { revisionId: newRevisionId, displayOrder: item.order },
      });
    }

    if (plan.discard.length > 0) {
      await tx.rentalContractAttachment.deleteMany({
        where: { id: { in: plan.discard.map((item) => item.stagedId) } },
      });
    }
  }

  private async lockContract(
    tx: TransactionClient,
    contractId: string,
  ): Promise<LockedAttachmentContract | null> {
    const rows = await tx.$queryRaw<LockedAttachmentContract[]>`
      SELECT
        id,
        landlord_id AS "landlordId",
        tenant_id AS "tenantId",
        status::text AS status
      FROM rental_contracts
      WHERE id = ${contractId}::uuid
      FOR UPDATE
    `;

    return rows.length === 1 ? rows[0] : null;
  }

  private async resolveWorkingSet(
    tx: TransactionClient,
    contract: LockedAttachmentContract,
  ): Promise<WorkingSet> {
    const latest = await tx.rentalContractRevision.findFirst({
      where: { contractId: contract.id },
      orderBy: { revisionNumber: 'desc' },
      select: { id: true, tenantReview: { select: { id: true } } },
    });

    if (latest === null) {
      return { mode: 'READ_ONLY', revisionId: null };
    }

    const mode = resolveAttachmentEditMode(
      contract.status,
      latest.tenantReview !== null,
    );

    return {
      mode,
      revisionId: mode === 'DRAFT_REVISION' ? latest.id : null,
    };
  }

  private editFailure(
    mode: RentalAttachmentEditMode,
  ): 'LOCKED_FOR_REVIEW' | 'READ_ONLY' | null {
    if (mode === 'LOCKED_FOR_REVIEW') {
      return 'LOCKED_FOR_REVIEW';
    }

    if (mode === 'READ_ONLY') {
      return 'READ_ONLY';
    }

    return null;
  }

  /**
   * Two-phase renumbering so the (revision_id, display_order) unique
   * index is never violated mid-update.
   */
  private async renumber(
    tx: TransactionClient,
    contractId: string,
    revisionId: string | null,
    orderedIds: string[],
  ): Promise<void> {
    if (orderedIds.length === 0) {
      return;
    }

    await tx.rentalContractAttachment.updateMany({
      where: { contractId, revisionId, id: { in: orderedIds } },
      data: { displayOrder: { increment: 100 } },
    });

    for (const [index, id] of orderedIds.entries()) {
      await tx.rentalContractAttachment.update({
        where: { id },
        data: { displayOrder: index + 1 },
      });
    }
  }
}
