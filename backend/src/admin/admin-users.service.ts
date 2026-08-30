import {
  BadRequestException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import type { AdminUsersQueryDto } from './dto/admin-users-query.dto';
import { AdminUsersRepository } from './admin-users.repository';
import type {
  AdminManagedUser,
  AdminManagedUserStatus,
  AdminUsersListData,
} from './admin-users.types';

const DEFAULT_PAGE_SIZE = 6;
const MAX_PAGE_SIZE = 50;
const DAY_IN_MS = 24 * 60 * 60 * 1000;

@Injectable()
export class AdminUsersService {
  constructor(private readonly repository: AdminUsersRepository) {}

  async listUsers(query: AdminUsersQueryDto): Promise<AdminUsersListData> {
    const page = this.parsePositiveInteger(query.page, 1, 'page');
    const pageSize = this.parsePositiveInteger(
      query.pageSize,
      DEFAULT_PAGE_SIZE,
      'pageSize',
    );

    if (pageSize > MAX_PAGE_SIZE) {
      throw new BadRequestException({
        code: 'ADMIN_USERS_PAGE_SIZE_INVALID',
        message: `pageSize must not exceed ${MAX_PAGE_SIZE}.`,
        errors: [],
      });
    }

    const createdFrom = query.createdFrom
      ? this.parseDateOnly(query.createdFrom, 'createdFrom')
      : undefined;

    const createdTo = query.createdTo
      ? this.parseDateOnly(query.createdTo, 'createdTo')
      : undefined;

    if (
      createdFrom &&
      createdTo &&
      createdFrom.getTime() > createdTo.getTime()
    ) {
      throw new BadRequestException({
        code: 'ADMIN_USERS_DATE_RANGE_INVALID',
        message: 'Created from date cannot be after created to date.',
        errors: [],
      });
    }

    const createdToExclusive = createdTo
      ? new Date(createdTo.getTime() + DAY_IN_MS)
      : undefined;

    const result = await this.repository.listUsers({
      search: this.normalizeSearch(query.search),
      status: query.status,
      createdFrom,
      createdToExclusive,
      page,
      pageSize,
    });

    return {
      items: result.items,
      totalRegisteredUsers: result.totalRegisteredUsers,
      pagination: {
        page,
        pageSize,
        total: result.total,
        totalPages: result.total === 0 ? 0 : Math.ceil(result.total / pageSize),
      },
    };
  }

  async updateUserStatus(input: {
    actorAdminId: string;
    targetUserId: string;
    nextStatus: AdminManagedUserStatus;
  }): Promise<AdminManagedUser> {
    const actorAdminId = input.actorAdminId.trim();

    if (!actorAdminId) {
      throw new BadRequestException({
        code: 'ADMIN_ACTOR_REQUIRED',
        message: 'Administrator identity is required.',
        errors: [],
      });
    }

    const result = await this.repository.changeUserStatus({
      actorAdminId,
      targetUserId: input.targetUserId,
      nextStatus: input.nextStatus,
    });

    if (result.kind === 'NOT_FOUND') {
      throw new NotFoundException({
        code: 'ADMIN_USER_NOT_FOUND',
        message: 'User account was not found.',
        errors: [],
      });
    }

    return result.user;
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
        code: 'ADMIN_USERS_PAGINATION_INVALID',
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
      code: 'ADMIN_USERS_DATE_INVALID',
      message: `${field} must be a valid date in YYYY-MM-DD format.`,
      errors: [],
    });
  }
}
