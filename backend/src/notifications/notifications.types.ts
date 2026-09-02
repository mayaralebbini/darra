import type {
  NotificationModule,
  NotificationTargetType,
  NotificationType,
} from '../generated/prisma/enums';

export type NotificationVisibleModule = Exclude<NotificationModule, 'SYSTEM'>;

export interface NotificationCursor {
  createdAt: Date;
  id: string;
}

export interface ListNotificationsRepositoryInput {
  userId: string;
  module?: NotificationVisibleModule;
  limit: number;
  cursor: NotificationCursor | null;
}

export interface NotificationRepositoryTarget {
  type: NotificationTargetType;
  associationId: string | null;
  associationJoinRequestId: string | null;
  rentalContractId: string | null;
  rentalVerificationRequestId: string | null;
  rentalTerminationRequestId: string | null;
  paymentId: string | null;
  transactionId: string | null;
  available: boolean;
}

export interface NotificationRepositoryItem {
  id: string;
  module: NotificationModule;
  type: NotificationType;
  title: string;
  message: string;
  readAt: Date | null;
  createdAt: Date;
  target: NotificationRepositoryTarget | null;
}

export interface ListNotificationsRepositoryResult {
  items: NotificationRepositoryItem[];
  unreadCount: number;
  hasMore: boolean;
}

export type MarkNotificationReadRepositoryResult =
  | {
      kind: 'UPDATED' | 'UNCHANGED';
      notificationId: string;
      readAt: Date;
      unreadCount: number;
    }
  | {
      kind: 'NOT_FOUND';
    }
  | {
      kind: 'FORBIDDEN';
    };

export interface MarkAllNotificationsReadRepositoryResult {
  readAt: Date;
  unreadCount: number;
}
