import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  InternalServerErrorException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { NotificationsRepository } from './notifications.repository';
import type {
  NotificationRepositoryItem,
  NotificationRepositoryTarget,
  NotificationVisibleModule,
} from './notifications.types';

interface CursorPayload {
  v: 1;
  userId: string;
  module: NotificationVisibleModule | null;
  createdAt: string;
  id: string;
}

@Injectable()
export class NotificationsService {
  static readonly pageSize = 20;

  constructor(private readonly repository: NotificationsRepository) {}

  async listNotifications(userId: string, rawQuery: unknown) {
    const query = this.parseQuery(userId, rawQuery);

    let result: Awaited<
      ReturnType<NotificationsRepository['listNotifications']>
    >;

    try {
      result = await this.repository.listNotifications({
        userId,
        module: query.module,
        limit: NotificationsService.pageSize,
        cursor: query.cursor,
      });
    } catch {
      throw this.notificationsUnavailable();
    }

    this.validateRepositoryPage(result.items, result.unreadCount);

    if (result.hasMore && result.items.length === 0) {
      throw this.notificationsServerError();
    }

    const notifications = result.items.map((item) =>
      this.projectNotification(item),
    );

    const lastItem =
      result.hasMore && result.items.length > 0
        ? result.items[result.items.length - 1]
        : null;

    return {
      notifications,
      unreadCount: result.unreadCount,
      hasMore: result.hasMore,
      nextCursor:
        lastItem === null
          ? null
          : this.encodeCursor({
              v: 1,
              userId,
              module: query.module ?? null,
              createdAt: lastItem.createdAt.toISOString(),
              id: lastItem.id,
            }),
    };
  }

  async markNotificationRead(userId: string, rawNotificationId: string) {
    const notificationId = this.validateNotificationId(rawNotificationId);

    let result: Awaited<
      ReturnType<NotificationsRepository['markNotificationRead']>
    >;

    try {
      result = await this.repository.markNotificationRead(
        userId,
        notificationId,
      );
    } catch {
      throw this.notificationReadUnavailable();
    }

    if (result.kind === 'FORBIDDEN') {
      throw new ForbiddenException({
        code: 'NOTIFICATION_READ_FORBIDDEN',
        message: 'You are not allowed to update this notification.',
        errors: [],
      });
    }

    if (result.kind === 'NOT_FOUND') {
      throw new NotFoundException({
        code: 'NOTIFICATION_NOT_FOUND',
        message: 'The notification could not be found.',
        errors: [],
      });
    }

    if (result.unreadCount < 0 || result.notificationId !== notificationId) {
      throw this.notificationsServerError();
    }

    return {
      notificationId: result.notificationId,
      readAt: result.readAt.toISOString(),
      unreadCount: result.unreadCount,
    };
  }

  async markAllRead(userId: string) {
    let result: Awaited<ReturnType<NotificationsRepository['markAllRead']>>;

    try {
      result = await this.repository.markAllRead(userId);
    } catch {
      throw new ServiceUnavailableException({
        code: 'NOTIFICATIONS_READ_ALL_UNAVAILABLE',
        message: 'Notification read state could not be updated.',
        errors: [],
      });
    }

    if (result.unreadCount < 0) {
      throw this.notificationsServerError();
    }

    return {
      readAt: result.readAt.toISOString(),
      unreadCount: result.unreadCount,
    };
  }

  private parseQuery(
    userId: string,
    rawQuery: unknown,
  ): {
    module?: NotificationVisibleModule;
    cursor: {
      createdAt: Date;
      id: string;
    } | null;
  } {
    if (
      typeof rawQuery !== 'object' ||
      rawQuery === null ||
      Array.isArray(rawQuery)
    ) {
      throw this.invalidQuery();
    }

    const query = rawQuery as Record<string, unknown>;
    const allowedKeys = new Set(['module', 'limit', 'cursor']);

    if (Object.keys(query).some((key) => !allowedKeys.has(key))) {
      throw this.invalidQuery();
    }

    let module: NotificationVisibleModule | undefined;

    if (query.module !== undefined) {
      if (
        typeof query.module !== 'string' ||
        !['JAM3ETE', 'RENTALS', 'WALLET'].includes(query.module)
      ) {
        throw this.invalidQuery();
      }

      module = query.module as NotificationVisibleModule;
    }

    if (
      query.limit !== undefined &&
      query.limit !== String(NotificationsService.pageSize)
    ) {
      throw this.invalidQuery();
    }

    let cursor: {
      createdAt: Date;
      id: string;
    } | null = null;

    if (query.cursor !== undefined) {
      if (
        typeof query.cursor !== 'string' ||
        query.cursor.trim().length === 0 ||
        query.cursor.length > 2048
      ) {
        throw this.invalidQuery();
      }

      const decoded = this.decodeCursor(query.cursor.trim());

      if (decoded.userId !== userId || decoded.module !== (module ?? null)) {
        throw this.invalidQuery();
      }

      cursor = {
        createdAt: new Date(decoded.createdAt),
        id: decoded.id,
      };
    }

    return {
      module,
      cursor,
    };
  }

  private projectNotification(item: NotificationRepositoryItem) {
    return {
      notificationId: item.id,
      module: item.module,
      type: item.type,
      title: item.title.trim(),
      message: item.message.trim(),
      createdAt: item.createdAt.toISOString(),
      readAt: this.projectReadAt(item)?.toISOString() ?? null,
      target: this.projectTarget(item.target),
    };
  }

  /**
   * A stored read timestamp earlier than the creation timestamp (for example
   * rows written while the database session clock was in a different time
   * zone than the application) still means "read". Clamp it to createdAt so
   * one skewed row never makes the whole inbox fail and the public contract
   * (readAt >= createdAt) holds.
   */
  private projectReadAt(item: NotificationRepositoryItem): Date | null {
    if (item.readAt === null) {
      return null;
    }

    return item.readAt < item.createdAt ? item.createdAt : item.readAt;
  }

  private projectTarget(
    target: NotificationRepositoryTarget | null,
  ): Record<string, unknown> | null {
    if (target === null) {
      return null;
    }

    switch (target.type) {
      case 'ASSOCIATION_INVITATIONS':
        return {
          type: target.type,
          available: target.available,
        };

      case 'ASSOCIATION_DETAILS':
        if (!target.associationId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          associationId: target.associationId,
        };

      case 'ASSOCIATION_JOIN_REQUEST':
        if (!target.associationId || !target.associationJoinRequestId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          associationId: target.associationId,
          requestId: target.associationJoinRequestId,
        };

      case 'RENTAL_DETAILS':
      case 'RENTAL_TENANT_REVIEW':
        if (!target.rentalContractId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          contractId: target.rentalContractId,
        };

      case 'RENTAL_VERIFICATION_REQUEST':
        if (!target.rentalVerificationRequestId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          requestId: target.rentalVerificationRequestId,
        };

      case 'RENTAL_TERMINATION_REVIEW':
        if (!target.rentalContractId || !target.rentalTerminationRequestId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          contractId: target.rentalContractId,
          requestId: target.rentalTerminationRequestId,
        };

      case 'PAYMENT_DETAILS':
        if (!target.paymentId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          paymentId: target.paymentId,
        };

      case 'TRANSACTION_DETAILS':
        if (!target.transactionId) {
          return null;
        }

        return {
          type: target.type,
          available: target.available,
          transactionId: target.transactionId,
        };
    }
  }

  private validateRepositoryPage(
    items: NotificationRepositoryItem[],
    unreadCount: number,
  ): void {
    if (unreadCount < 0 || items.length > NotificationsService.pageSize) {
      throw this.notificationsServerError();
    }

    const ids = new Set<string>();

    for (let index = 0; index < items.length; index++) {
      const item = items[index];

      if (
        !this.isUuidV4(item.id) ||
        item.title.trim().length === 0 ||
        item.message.trim().length === 0 ||
        !ids.add(item.id)
      ) {
        throw this.notificationsServerError();
      }

      if (index === 0) {
        continue;
      }

      const previous = items[index - 1];

      if (
        item.createdAt > previous.createdAt ||
        (item.createdAt.getTime() === previous.createdAt.getTime() &&
          item.id.localeCompare(previous.id) > 0)
      ) {
        throw this.notificationsServerError();
      }
    }
  }

  private validateNotificationId(value: string): string {
    const normalized = typeof value === 'string' ? value.trim() : '';

    if (!this.isUuidV4(normalized)) {
      throw new BadRequestException({
        code: 'INVALID_NOTIFICATION_ID',
        message: 'A valid notification identifier is required.',
        errors: [],
      });
    }

    return normalized;
  }

  private encodeCursor(payload: CursorPayload): string {
    return Buffer.from(JSON.stringify(payload), 'utf8').toString('base64url');
  }

  private decodeCursor(cursor: string): CursorPayload {
    try {
      const raw = Buffer.from(cursor, 'base64url').toString('utf8');

      const parsed: unknown = JSON.parse(raw);

      if (
        typeof parsed !== 'object' ||
        parsed === null ||
        Array.isArray(parsed)
      ) {
        throw new Error();
      }

      const payload = parsed as Record<string, unknown>;

      const keys = Object.keys(payload).sort();

      if (
        JSON.stringify(keys) !==
        JSON.stringify(['createdAt', 'id', 'module', 'userId', 'v'].sort())
      ) {
        throw new Error();
      }

      if (
        payload.v !== 1 ||
        typeof payload.userId !== 'string' ||
        !this.isUuidV4(payload.userId) ||
        typeof payload.id !== 'string' ||
        !this.isUuidV4(payload.id) ||
        typeof payload.createdAt !== 'string'
      ) {
        throw new Error();
      }

      const module = payload.module;

      if (
        module !== null &&
        module !== 'JAM3ETE' &&
        module !== 'RENTALS' &&
        module !== 'WALLET'
      ) {
        throw new Error();
      }

      const createdAt = new Date(payload.createdAt);

      if (
        Number.isNaN(createdAt.getTime()) ||
        createdAt.toISOString() !== payload.createdAt
      ) {
        throw new Error();
      }

      return {
        v: 1,
        userId: payload.userId,
        module,
        createdAt: payload.createdAt,
        id: payload.id,
      };
    } catch {
      throw this.invalidQuery();
    }
  }

  private isUuidV4(value: string): boolean {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
      value,
    );
  }

  private invalidQuery(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_NOTIFICATION_QUERY',
      message: 'The notification query is invalid.',
      errors: [],
    });
  }

  private notificationsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'NOTIFICATIONS_UNAVAILABLE',
      message: 'Notifications are temporarily unavailable.',
      errors: [],
    });
  }

  private notificationReadUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'NOTIFICATION_READ_UNAVAILABLE',
      message: 'Notification read state could not be updated.',
      errors: [],
    });
  }

  private notificationsServerError(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'NOTIFICATIONS_SERVER_ERROR',
      message: 'Notification data could not be processed.',
      errors: [],
    });
  }
}
