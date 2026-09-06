import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import {
  AssociationScheduleAssignmentInput,
  AssociationScheduleRepository,
  AssociationScheduleTurnRecord,
} from './association-schedule.repository';
import { UpdateAssociationScheduleDto } from './dto/update-association-schedule.dto';

@Injectable()
export class AssociationScheduleService {
  constructor(private readonly repository: AssociationScheduleRepository) {}

  async getManagementSchedule(associationId: string, actorUserId: string) {
    const result = await this.repository.getManagementSchedule({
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

      case 'ASSOCIATION_SCHEDULE_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_SCHEDULE_FORBIDDEN',
          message: 'You are not authorized to manage this receiving schedule.',
          errors: [],
        });

      case 'ASSOCIATION_SCHEDULE_INCONSISTENT':
        throw new ConflictException({
          code: 'ASSOCIATION_SCHEDULE_INCONSISTENT',
          message:
            'The receiving schedule could not be verified against the latest member and share data.',
          errors: [],
        });

      case 'LOADED': {
        const currentTurnNumber = this.findCurrentTurnNumber(
          result.record.status,
          result.record.turns,
        );

        return {
          associationId: result.record.associationId,
          displayId: result.record.displayId,
          status: result.record.status,
          totalShares: result.record.totalShares,
          startDate: this.formatDateOnly(result.record.startDate),
          receivingDay: result.record.startDate.getUTCDate(),
          version: result.record.version,

          permissions: {
            canManage: true,
            canManageSchedule: true,
            canEditSchedule: result.record.actorRole === 'OWNER',
          },

          turns: result.record.turns.map((turn) => ({
            turnNumber: turn.turnNumber,
            scheduledDate: this.formatDateOnly(turn.scheduledDate),
            assignmentState: turn.ownerReserved
              ? 'OWNER_RESERVED'
              : turn.memberId !== null
                ? 'ASSIGNED'
                : 'UNASSIGNED',
            timelineState:
              turn.completedAt !== null
                ? 'COMPLETED'
                : turn.turnNumber === currentTurnNumber
                  ? 'CURRENT'
                  : 'UPCOMING',
            memberId: turn.memberId,
            memberName: turn.memberName,
            memberInitials:
              turn.memberName === null ? null : this.initials(turn.memberName),
            memberAvatarUrl: null,
            memberRole: turn.memberRole,
          })),

          members: result.record.members.map((member) => ({
            memberId: member.memberId,
            fullName: member.fullName,
            initials: this.initials(member.fullName),
            avatarUrl: null,
            role: member.role,
            sharesCount: member.sharesCount,
            assignedTurnsCount: member.assignedTurnsCount,
          })),
        };
      }
    }
  }

  async updateManagementSchedule(
    associationId: string,
    dto: UpdateAssociationScheduleDto,
    actorUserId: string,
  ) {
    const parsed = this.parseUpdateRequest(dto);

    const result = await this.repository.updateManagementSchedule({
      associationId,
      actorUserId,
      version: parsed.version,
      assignments: parsed.assignments,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN',
          message: 'You are not authorized to update this receiving schedule.',
          errors: [],
        });

      case 'INVALID_ASSOCIATION_SCHEDULE':
        throw this.invalidSchedule();

      case 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT',
          message:
            'The receiving schedule has changed. Reload it and try again.',
          errors: [],
        });

      case 'ASSOCIATION_SCHEDULE_STATE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_SCHEDULE_STATE_CONFLICT',
          message:
            'The latest member or share state conflicts with this receiving schedule.',
          errors: [],
        });

      case 'OWNER_RESERVED_TURN_REQUIRED':
        throw new UnprocessableEntityException({
          code: 'OWNER_RESERVED_TURN_REQUIRED',
          message:
            'The owner reserved receiving turn must remain assigned to the owner.',
          errors: [],
        });

      case 'MEMBER_TURN_CAPACITY_EXCEEDED':
        throw new UnprocessableEntityException({
          code: 'MEMBER_TURN_CAPACITY_EXCEEDED',
          message:
            'A member cannot receive more turns than their owned shares.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
        throw new UnprocessableEntityException({
          code: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
          message:
            'The current Jam3ete lifecycle does not allow receiving-schedule changes.',
          errors: [],
        });

      case 'UPDATED':
        return {
          associationId: result.associationId,
          version: result.version,
        };
    }
  }

  private parseUpdateRequest(dto: UpdateAssociationScheduleDto): {
    version: number;
    assignments: AssociationScheduleAssignmentInput[];
  } {
    if (
      typeof dto.version !== 'number' ||
      !Number.isInteger(dto.version) ||
      dto.version < 1 ||
      !Array.isArray(dto.assignments)
    ) {
      throw this.invalidSchedule();
    }

    const seenTurns = new Set<number>();

    const assignments: AssociationScheduleAssignmentInput[] =
      dto.assignments.map((value) => {
        if (!this.isPlainRecord(value)) {
          throw this.invalidSchedule();
        }

        const keys = Object.keys(value);

        if (
          keys.some((key) => key !== 'turnNumber' && key !== 'memberId') ||
          !Object.prototype.hasOwnProperty.call(value, 'turnNumber') ||
          !Object.prototype.hasOwnProperty.call(value, 'memberId')
        ) {
          throw this.invalidSchedule();
        }

        const turnNumber = value.turnNumber;
        const memberId = value.memberId;

        if (
          typeof turnNumber !== 'number' ||
          !Number.isInteger(turnNumber) ||
          turnNumber < 1 ||
          seenTurns.has(turnNumber)
        ) {
          throw this.invalidSchedule();
        }

        if (
          memberId !== null &&
          (typeof memberId !== 'string' || !this.isUuid(memberId))
        ) {
          throw this.invalidSchedule();
        }

        seenTurns.add(turnNumber);

        return {
          turnNumber,
          memberId: memberId === null ? null : memberId.toLowerCase(),
        };
      });

    return {
      version: dto.version,
      assignments,
    };
  }

  private findCurrentTurnNumber(
    status: string,
    turns: AssociationScheduleTurnRecord[],
  ): number | null {
    if (status !== 'ACTIVE') {
      return null;
    }

    const today = this.startOfUtcDay(new Date());

    const current = turns
      .filter(
        (turn) =>
          turn.completedAt === null &&
          this.startOfUtcDay(turn.scheduledDate) <= today,
      )
      .sort((left, right) => left.turnNumber - right.turnNumber)[0];

    return current?.turnNumber ?? null;
  }

  private startOfUtcDay(value: Date): number {
    return Date.UTC(
      value.getUTCFullYear(),
      value.getUTCMonth(),
      value.getUTCDate(),
    );
  }

  private formatDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private initials(fullName: string): string {
    const parts = fullName
      .trim()
      .split(/\s+/)
      .filter((part) => part.length > 0);

    if (parts.length === 0) {
      return '?';
    }

    if (parts.length === 1) {
      const value = parts[0];

      return value.length === 1
        ? value.toUpperCase()
        : value.slice(0, 2).toUpperCase();
    }

    return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
  }

  private isPlainRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === 'object' && value !== null && !Array.isArray(value);
  }

  private isUuid(value: string): boolean {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
      value.trim(),
    );
  }

  private invalidSchedule(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_ASSOCIATION_SCHEDULE',
      message: 'The receiving schedule is invalid.',
      errors: [],
    });
  }
}
