import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  OnModuleDestroy,
  OnModuleInit,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  AssociationManagementRepository,
  type AssociationManagementRecord,
} from './association-management.repository';
import type { WithdrawAssociationSharesDto } from './dto/withdraw-association-shares.dto';

@Injectable()
export class AssociationManagementService
  implements OnModuleInit, OnModuleDestroy
{
  private lifecycleTimer: NodeJS.Timeout | null = null;

  constructor(
    private readonly managementRepository: AssociationManagementRepository,
  ) {}

  onModuleInit(): void {
    this.lifecycleTimer = setInterval(() => {
      void this.reconcileDueAssociations();
    }, 60_000);

    this.lifecycleTimer.unref();
  }

  onModuleDestroy(): void {
    if (this.lifecycleTimer !== null) {
      clearInterval(this.lifecycleTimer);
      this.lifecycleTimer = null;
    }
  }

  async getManagement(associationId: string, actorUserId: string) {
    const result = await this.managementRepository.getManagement({
      associationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'ASSOCIATION_MANAGEMENT_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
          message:
            'You are not authorized to access this Jam3ete management area.',
          errors: [],
        });

      case 'LOADED':
        return this.mapRecord(result.record);
    }
  }

  async withdrawShares(
    associationId: string,
    dto: WithdrawAssociationSharesDto,
    actorUserId: string,
  ) {
    const shareIds = this.normalizeShareIds(dto.shareIds);

    const result = await this.managementRepository.withdrawShares({
      associationId,
      actorUserId,
      shareIds,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'ASSOCIATION_WITHDRAWAL_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_WITHDRAWAL_FORBIDDEN',
          message:
            'You do not have permission to withdraw shares from this Jam3ete.',
          errors: [],
        });

      case 'ASSOCIATION_WITHDRAWAL_NOT_ALLOWED':
        throw new ConflictException({
          code: 'ASSOCIATION_WITHDRAWAL_NOT_ALLOWED',
          message:
            'Withdrawal is allowed only before the official Jam3ete start date.',
          errors: [],
        });

      case 'ASSOCIATION_SHARE_NOT_OWNED':
        throw new ConflictException({
          code: 'ASSOCIATION_SHARE_NOT_OWNED',
          message:
            'One or more selected shares are no longer owned by this member.',
          errors: [],
        });

      case 'ASSOCIATION_WITHDRAWAL_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_WITHDRAWAL_CONFLICT',
          message:
            'The Jam3ete changed while the withdrawal was being processed. Refresh and try again.',
          errors: [],
        });

      case 'WITHDRAWN':
        return {
          associationId: result.associationId,
          status: result.associationStatus,
          releasedShareIds: result.releasedShareIds,
          releasedShareNumbers: result.releasedShareNumbers,
          releasedReceivingTurns: result.releasedReceivingTurns,
          remainingShares: result.remainingShares,
          membershipStatus: result.membershipStatus,
        };
    }
  }

  async cancelAssociation(associationId: string, actorUserId: string) {
    const result = await this.managementRepository.cancelAssociation({
      associationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'ASSOCIATION_CANCELLATION_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_CANCELLATION_FORBIDDEN',
          message: 'Only the Jam3ete owner can cancel this association.',
          errors: [],
        });

      case 'ASSOCIATION_CANCELLATION_NOT_ALLOWED':
        throw new ConflictException({
          code: 'ASSOCIATION_CANCELLATION_NOT_ALLOWED',
          message:
            'This association can be cancelled only before its official start date.',
          errors: [],
        });

      case 'ASSOCIATION_CANCELLATION_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_CANCELLATION_CONFLICT',
          message:
            'The Jam3ete status changed while cancellation was being processed. Refresh and try again.',
          errors: [],
        });

      case 'CANCELLED':
        return {
          associationId: result.associationId,
          status: result.status,
          cancelledAt: result.cancelledAt.toISOString(),
        };
    }
  }

  private mapRecord(record: AssociationManagementRecord) {
    this.validateRecord(record);

    const openForJoining = record.status === 'OPEN_FOR_JOINING';

    const isOwner = record.actorRole === 'OWNER';
    const isMember = record.actorRole === 'MEMBER';

    const pendingJoinRequestsCount =
      isOwner && openForJoining ? record.pendingJoinRequestsCount : 0;

    const beforeStart =
      this.startOfUtcDay(new Date()) < this.startOfUtcDay(record.startDate);

    const editableLifecycle = [
      'DRAFT',
      'OPEN_FOR_JOINING',
      'FULL',
      'READY_TO_START',
    ].includes(record.status);

    return {
      associationId: record.associationId,
      actorRole: record.actorRole,
      displayId: record.displayId,
      name: record.name,

      visibility: record.visibility,
      status: record.status,

      totalShares: record.totalShares,
      filledShares: record.filledShares,
      availableShares: record.availableShares,

      activeMembersCount: record.activeMembersCount,
      pendingJoinRequestsCount,

      startDate: record.startDate.toISOString().slice(0, 10),

      receivingDay: record.startDate.getUTCDate(),

      readiness: record.readiness,

      ownedShares: record.ownedShares,

      privateAccess:
        isOwner && record.visibility === 'PRIVATE'
          ? {
              joinCodeAvailable:
                openForJoining && record.hasUsablePrivateJoinCode,
              invitationsAvailable: openForJoining,
            }
          : null,

      permissions: {
        canManage: true,
        canManageMembers: true,
        canManageSchedule: true,

        canReviewJoinRequests: isOwner && openForJoining,

        canInviteMembers:
          isOwner && record.visibility === 'PRIVATE' && openForJoining,

        canWithdrawShares:
          isMember &&
          beforeStart &&
          editableLifecycle &&
          record.ownedShares.length > 0,

        canCancelAssociation: isOwner && beforeStart && editableLifecycle,
      },

      insight: this.buildInsight({
        record,
        pendingJoinRequestsCount,
        isOwner,
      }),
    };
  }

  private validateRecord(record: AssociationManagementRecord): void {
    const invalidIdentity =
      record.associationId.trim().length === 0 ||
      record.displayId.trim().length === 0 ||
      record.name.trim().length === 0;

    const invalidCounts =
      !Number.isInteger(record.totalShares) ||
      !Number.isInteger(record.filledShares) ||
      !Number.isInteger(record.availableShares) ||
      !Number.isInteger(record.activeMembersCount) ||
      !Number.isInteger(record.pendingJoinRequestsCount) ||
      record.totalShares < 0 ||
      record.filledShares < 0 ||
      record.availableShares < 0 ||
      record.activeMembersCount < 0 ||
      record.pendingJoinRequestsCount < 0 ||
      record.filledShares > record.totalShares ||
      record.availableShares > record.totalShares ||
      record.filledShares + record.availableShares > record.totalShares;

    const invalidDate = Number.isNaN(record.startDate.getTime());

    if (invalidIdentity || invalidCounts || invalidDate) {
      throw new ServiceUnavailableException({
        code: 'ASSOCIATION_MANAGEMENT_UNAVAILABLE',
        message: 'Management data is temporarily unavailable.',
        errors: [],
      });
    }
  }

  private buildInsight(input: {
    record: AssociationManagementRecord;
    pendingJoinRequestsCount: number;
    isOwner: boolean;
  }) {
    const { record, pendingJoinRequestsCount, isOwner } = input;

    const startReached =
      this.startOfUtcDay(new Date()) >= this.startOfUtcDay(record.startDate);

    if (
      startReached &&
      record.status !== 'ACTIVE' &&
      record.status !== 'COMPLETED' &&
      record.status !== 'SUSPENDED' &&
      record.status !== 'CANCELLED' &&
      !record.readiness.isComplete
    ) {
      return {
        type: 'READINESS_INCOMPLETE' as const,
        title: 'Readiness incomplete',
        message:
          'This association cannot start until all readiness items are complete.',
      };
    }

    if (record.status === 'OPEN_FOR_JOINING' && pendingJoinRequestsCount > 0) {
      const plural = pendingJoinRequestsCount === 1 ? '' : 's';

      const verb = pendingJoinRequestsCount === 1 ? 'needs' : 'need';

      return {
        type: 'PENDING_JOIN_REQUESTS' as const,
        title:
          `${pendingJoinRequestsCount} join request${plural} ` +
          `${verb} your review`,
        message:
          'Review them before the planned start date to keep your Jam3ete on schedule.',
      };
    }

    if (
      isOwner &&
      record.status === 'OPEN_FOR_JOINING' &&
      record.availableShares > 0
    ) {
      return {
        type: 'AVAILABLE_SHARES' as const,
        title: `${record.availableShares} shares are still available`,
        message:
          'Invite members to complete your Jam3ete before the planned start date.',
      };
    }

    if (record.status === 'READY_TO_START') {
      return {
        type: 'READY_TO_START' as const,
        title: 'Ready to start',
        message:
          'All readiness requirements are complete. The backend will activate this Jam3ete on its official start date.',
      };
    }

    return {
      type: 'NONE' as const,
      title: '',
      message: '',
    };
  }

  private normalizeShareIds(value: unknown): string[] {
    if (!Array.isArray(value) || value.length === 0) {
      throw this.invalidWithdrawalSelection();
    }

    const shareIds = value.map((item) => {
      if (typeof item !== 'string' || !this.isUuid(item)) {
        throw this.invalidWithdrawalSelection();
      }

      return item.toLowerCase();
    });

    if (new Set(shareIds).size !== shareIds.length) {
      throw this.invalidWithdrawalSelection();
    }

    return shareIds;
  }

  private isUuid(value: string): boolean {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
      value.trim(),
    );
  }

  private invalidWithdrawalSelection(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_ASSOCIATION_WITHDRAWAL_SELECTION',
      message: 'Select one or more valid owned shares to withdraw.',
      errors: [],
    });
  }

  private startOfUtcDay(value: Date): number {
    return Date.UTC(
      value.getUTCFullYear(),
      value.getUTCMonth(),
      value.getUTCDate(),
    );
  }

  private async reconcileDueAssociations(): Promise<void> {
    try {
      const associationIds =
        await this.managementRepository.findDueAssociationIds();

      for (const associationId of associationIds) {
        try {
          await this.managementRepository.reconcileLifecycle(associationId);
        } catch {
          // One failed association must not stop lifecycle reconciliation
          // for the remaining training records.
        }
      }
    } catch {
      // The next scheduled cycle retries.
    }
  }
}
