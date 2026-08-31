import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { AdminAssociationsRepository } from './admin-associations.repository';
import {
  type AdminAssociationDetailsData,
  type AdminAssociationOversightActions,
  type AdminAssociationShareStatus,
  type AdminAssociationStatus,
  type AdminAssociationStatusMutationData,
  type AdminAssociationsListData,
} from './admin-associations.types';
import type { AdminAssociationStatusDto } from './dto/admin-association-status.dto';
import type { AdminAssociationsQueryDto } from './dto/admin-associations-query.dto';

const DEFAULT_PAGE_SIZE = 6;
const MAX_PAGE_SIZE = 50;

const FILLED_SHARE_STATUSES: readonly AdminAssociationShareStatus[] = [
  'RESERVED',
  'APPROVED',
  'ACTIVE',
  'COMPLETED',
];

const SUSPENDABLE_STATUSES: readonly AdminAssociationStatus[] = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
];

const CANCELLABLE_STATUSES: readonly AdminAssociationStatus[] = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
];

@Injectable()
export class AdminAssociationsService {
  constructor(private readonly repository: AdminAssociationsRepository) {}

  async listAssociations(
    query: AdminAssociationsQueryDto,
  ): Promise<AdminAssociationsListData> {
    const page = this.parsePositiveInteger(query.page, 1, 'page');
    const pageSize = this.parsePositiveInteger(
      query.pageSize,
      DEFAULT_PAGE_SIZE,
      'pageSize',
    );

    if (pageSize > MAX_PAGE_SIZE) {
      throw new BadRequestException({
        code: 'ADMIN_ASSOCIATIONS_PAGE_SIZE_INVALID',
        message: `pageSize must not exceed ${MAX_PAGE_SIZE}.`,
        errors: [],
      });
    }

    const startFrom = query.startFrom
      ? this.parseDateOnly(query.startFrom, 'startFrom')
      : undefined;

    const startTo = query.startTo
      ? this.parseDateOnly(query.startTo, 'startTo')
      : undefined;

    if (startFrom && startTo && startFrom.getTime() > startTo.getTime()) {
      throw new BadRequestException({
        code: 'ADMIN_ASSOCIATIONS_DATE_RANGE_INVALID',
        message: 'Start from date cannot be after start to date.',
        errors: [],
      });
    }

    const result = await this.repository.listAssociations({
      search: this.normalizeSearch(query.search),
      visibility: query.visibility,
      status: query.status,
      startFrom,
      startTo,
      page,
      pageSize,
    });

    return {
      items: result.items,
      totalAssociations: result.totalAssociations,
      pagination: {
        page,
        pageSize,
        total: result.total,
        totalPages: result.total === 0 ? 0 : Math.ceil(result.total / pageSize),
      },
    };
  }

  async getAssociation(
    associationId: string,
  ): Promise<AdminAssociationDetailsData> {
    const association =
      await this.repository.findAssociationDetails(associationId);

    if (!association) {
      throw this.associationNotFound();
    }

    const transactions = await this.repository.getAssociationTransactionSummary(
      association.id,
    );

    const assignedShares = association.shares.filter(
      (share) =>
        share.memberId !== null && FILLED_SHARE_STATUSES.includes(share.status),
    ).length;

    const preparedTurns = association.receivingTurns.filter(
      (turn) => turn.shareId !== null,
    ).length;

    const shareCapacityComplete = assignedShares === association.totalShares;

    const receivingScheduleComplete =
      association.receivingTurns.length === association.totalShares &&
      preparedTurns === association.totalShares;

    const status = association.status as AdminAssociationStatus;

    return {
      id: association.id,
      displayId: association.displayId,
      name: association.name,
      visibility: association.visibility,
      status,
      owner: association.owner,
      monthlyReceivingAmount: Number(
        association.monthlyReceivingAmount.toString(),
      ),
      monthlyContributionPerShare: Number(
        association.monthlyContributionPerShare.toString(),
      ),
      totalShares: association.totalShares,
      startDate: association.startDate,
      ownerReceivingTurn: association.ownerReceivingTurn,
      description: association.description,
      conditions: association.conditions,
      suspendedAt: association.suspendedAt,
      cancelledAt: association.cancelledAt,
      completedAt: association.completedAt,
      createdAt: association.createdAt,

      members: association.members.map((member) => ({
        id: member.id,
        userId: member.user.id,
        fullName: member.user.fullName,
        username: member.user.username,
        role: member.role,
        status: member.status,
        shares: member.shares.map((share) => ({
          shareNumber: share.shareNumber,
          status: share.status,
        })),
      })),

      schedule: association.receivingTurns.map((turn) => ({
        id: turn.id,
        turnNumber: turn.turnNumber,
        scheduledDate: turn.scheduledDate,
        receiver: turn.share?.member?.user
          ? {
              userId: turn.share.member.user.id,
              fullName: turn.share.member.user.fullName,
              username: turn.share.member.user.username,
            }
          : turn.ownerReserved
            ? {
                userId: association.owner.id,
                fullName: association.owner.fullName,
                username: association.owner.username,
              }
            : null,
        shareNumber: turn.share?.shareNumber ?? null,
        status:
          turn.completedAt !== null
            ? 'COMPLETED'
            : turn.shareId !== null
              ? 'READY'
              : 'UNASSIGNED',
      })),

      readiness: {
        shareCapacity: {
          complete: shareCapacityComplete,
          assignedShares,
          totalShares: association.totalShares,
        },
        receivingSchedule: {
          complete: receivingScheduleComplete,
          preparedTurns,
          totalTurns: association.totalShares,
        },
        startDate: {
          configured: true,
          date: association.startDate,
        },
        readyToStart: shareCapacityComplete && receivingScheduleComplete,
      },

      transactions,

      actions: this.buildActions(status, association.startDate, new Date()),
    };
  }

  async updateAssociationStatus(input: {
    actorAdminId: string;
    associationId: string;
    body: AdminAssociationStatusDto;
  }): Promise<AdminAssociationStatusMutationData> {
    const actorAdminId = input.actorAdminId.trim();

    if (!actorAdminId) {
      throw new BadRequestException({
        code: 'ADMIN_ACTOR_REQUIRED',
        message: 'Administrator identity is required.',
        errors: [],
      });
    }

    const result = await this.repository.changeAssociationStatus({
      actorAdminId,
      associationId: input.associationId,
      nextStatus: input.body.status,
      now: new Date(),
    });

    if (result.kind === 'NOT_FOUND') {
      throw this.associationNotFound();
    }

    if (result.kind === 'BLOCKED') {
      throw new ConflictException({
        code: 'ADMIN_ASSOCIATION_STATUS_CONFLICT',
        message:
          'This action is not allowed for the current association status.',
        errors: [],
      });
    }

    return {
      id: result.id,
      status: result.status,
      suspendedAt: result.suspendedAt,
      cancelledAt: result.cancelledAt,
      actions: this.buildActions(result.status, result.startDate, new Date()),
    };
  }

  private buildActions(
    status: AdminAssociationStatus,
    startDate: Date,
    now: Date,
  ): AdminAssociationOversightActions {
    const canSuspend = SUSPENDABLE_STATUSES.includes(status);

    const canCancel =
      CANCELLABLE_STATUSES.includes(status) &&
      this.startOfUtcDay(now).getTime() <
        this.startOfUtcDay(startDate).getTime();

    return {
      canSuspend,
      canCancel,
    };
  }

  private normalizeSearch(value?: string): string | undefined {
    const normalized = value?.trim();

    return normalized && normalized.length > 0 ? normalized : undefined;
  }

  private parsePositiveInteger(
    value: string | undefined,
    fallback: number,
    field: string,
  ): number {
    if (value === undefined) {
      return fallback;
    }

    const parsed = Number(value);

    if (!Number.isInteger(parsed) || parsed < 1) {
      throw new BadRequestException({
        code: 'ADMIN_ASSOCIATIONS_PAGINATION_INVALID',
        message: `${field} must be a positive integer.`,
        errors: [],
      });
    }

    return parsed;
  }

  private parseDateOnly(value: string, field: string): Date {
    const parts = value.split('-');

    if (parts.length !== 3) {
      throw this.invalidDate(field);
    }

    const [yearValue, monthValue, dayValue] = parts;
    const year = Number(yearValue);
    const month = Number(monthValue);
    const day = Number(dayValue);

    const date = new Date(Date.UTC(year, month - 1, day));

    if (
      Number.isNaN(date.getTime()) ||
      date.toISOString().slice(0, 10) !== value
    ) {
      throw this.invalidDate(field);
    }

    return date;
  }

  private invalidDate(field: string): BadRequestException {
    return new BadRequestException({
      code: 'ADMIN_ASSOCIATIONS_DATE_INVALID',
      message: `${field} must be a valid date in YYYY-MM-DD format.`,
      errors: [],
    });
  }

  private associationNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'ADMIN_ASSOCIATION_NOT_FOUND',
      message: 'Association not found.',
      errors: [],
    });
  }

  private startOfUtcDay(value: Date): Date {
    return new Date(
      Date.UTC(value.getUTCFullYear(), value.getUTCMonth(), value.getUTCDate()),
    );
  }
}
