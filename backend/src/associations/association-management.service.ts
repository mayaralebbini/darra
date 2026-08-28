import {
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  AssociationManagementRepository,
  type AssociationManagementRecord,
} from './association-management.repository';

@Injectable()
export class AssociationManagementService {
  constructor(
    private readonly managementRepository: AssociationManagementRepository,
  ) {}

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
          message: 'Only the Jam3ete owner can access this management area.',
          errors: [],
        });

      case 'LOADED':
        return this.mapRecord(result.record);
    }
  }

  private mapRecord(record: AssociationManagementRecord) {
    this.validateRecord(record);

    const openForJoining = record.status === 'OPEN_FOR_JOINING';

    /*
     * ASC-11 exposes reviewable pending requests.
     *
     * We keep the persisted raw count in the repository record, but the
     * ASC-08 projection exposes only requests that the current lifecycle
     * allows the owner to review.
     */
    const pendingJoinRequestsCount = openForJoining
      ? record.pendingJoinRequestsCount
      : 0;

    return {
      associationId: record.associationId,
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

      privateAccess:
        record.visibility === 'PRIVATE'
          ? {
              joinCodeAvailable:
                openForJoining && record.hasUsablePrivateJoinCode,
              invitationsAvailable: openForJoining,
            }
          : null,

      permissions: {
        canManage: true,

        /*
         * Members and Schedule remain useful as authoritative read views
         * after the editable lifecycle has ended. Their own services
         * already enforce mutation read-only rules.
         */
        canManageMembers: true,
        canManageSchedule: true,

        canReviewJoinRequests: openForJoining,
        canInviteMembers: openForJoining,
      },

      insight: this.buildInsight({
        record,
        pendingJoinRequestsCount,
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
  }) {
    const { record, pendingJoinRequestsCount } = input;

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

    if (record.status === 'OPEN_FOR_JOINING' && record.availableShares > 0) {
      return {
        type: 'AVAILABLE_SHARES' as const,
        title: `${record.availableShares} shares are still available`,
        message:
          'Invite members to complete your Jam3ete before the planned start date.',
      };
    }

    /*
     * Important:
     *
     * We do NOT derive READY_TO_START from capacity.
     * This insight appears only when the persisted backend lifecycle
     * already says READY_TO_START.
     */
    if (record.status === 'READY_TO_START') {
      return {
        type: 'READY_TO_START' as const,
        title: 'All shares are filled',
        message:
          'Review the receiving schedule before activating your Jam3ete.',
      };
    }

    /*
     * ACTIVE_CYCLE is an approved wire type, but the exact authoritative
     * cycle-selection policy is not finalized in the current backend.
     * Returning NONE is safer than fabricating cycle state here.
     */
    return {
      type: 'NONE' as const,
      title: '',
      message: '',
    };
  }
}
