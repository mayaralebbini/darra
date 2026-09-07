import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type {
  ListNotificationsRepositoryInput,
  ListNotificationsRepositoryResult,
  MarkAllNotificationsReadRepositoryResult,
  MarkNotificationReadRepositoryResult,
  NotificationRepositoryItem,
  NotificationRepositoryTarget,
} from './notifications.types';

@Injectable()
export class NotificationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listNotifications(
    input: ListNotificationsRepositoryInput,
  ): Promise<ListNotificationsRepositoryResult> {
    const cursorWhere =
      input.cursor === null
        ? {}
        : {
            OR: [
              {
                createdAt: {
                  lt: input.cursor.createdAt,
                },
              },
              {
                createdAt: input.cursor.createdAt,
                id: {
                  lt: input.cursor.id,
                },
              },
            ],
          };

    const [rows, unreadCount] = await Promise.all([
      this.prisma.notification.findMany({
        where: {
          userId: input.userId,
          ...(input.module === undefined
            ? {}
            : {
                module: input.module,
              }),
          ...cursorWhere,
        },
        orderBy: [
          {
            createdAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        take: input.limit + 1,
        select: {
          id: true,
          module: true,
          type: true,
          title: true,
          message: true,
          readAt: true,
          createdAt: true,
          target: {
            select: {
              type: true,
              associationId: true,
              associationJoinRequestId: true,
              rentalContractId: true,
              rentalVerificationRequestId: true,
              rentalTerminationRequestId: true,
              paymentId: true,
              transactionId: true,
            },
          },
        },
      }),

      this.prisma.notification.count({
        where: {
          userId: input.userId,
          readAt: null,
        },
      }),
    ]);

    const hasMore = rows.length > input.limit;
    const visibleRows = rows.slice(0, input.limit);

    const availability = await this.resolveTargetAvailability(
      input.userId,
      visibleRows,
    );

    const items: NotificationRepositoryItem[] = visibleRows.map((row) => {
      const target: NotificationRepositoryTarget | null =
        row.target === null
          ? null
          : {
              ...row.target,
              available: availability.get(row.id) ?? false,
            };

      return {
        id: row.id,
        module: row.module,
        type: row.type,
        title: row.title,
        message: row.message,
        readAt: row.readAt,
        createdAt: row.createdAt,
        target,
      };
    });

    return {
      items,
      unreadCount,
      hasMore,
    };
  }

  async markNotificationRead(
    userId: string,
    notificationId: string,
  ): Promise<MarkNotificationReadRepositoryResult> {
    return this.prisma.$transaction(async (transaction) => {
      const rows = await transaction.$queryRaw<
        Array<{
          id: string;
          userId: string;
          readAt: Date | null;
          createdAt: Date;
        }>
      >`
        SELECT
          id,
          user_id AS "userId",
          read_at AS "readAt",
          created_at AS "createdAt"
        FROM notifications
        WHERE id = ${notificationId}::uuid
        FOR NO KEY UPDATE
      `;

      if (rows.length === 0) {
        return {
          kind: 'NOT_FOUND' as const,
        };
      }

      const current = rows[0];

      if (current.userId !== userId) {
        return {
          kind: 'FORBIDDEN' as const,
        };
      }

      if (current.readAt !== null) {
        const unreadCount = await transaction.notification.count({
          where: {
            userId,
            readAt: null,
          },
        });

        return {
          kind: 'UNCHANGED' as const,
          notificationId: current.id,
          readAt: current.readAt,
          unreadCount,
        };
      }

      const now = new Date();

      const readAt = now < current.createdAt ? current.createdAt : now;

      await transaction.notification.update({
        where: {
          id: current.id,
        },
        data: {
          readAt,
        },
      });

      const unreadCount = await transaction.notification.count({
        where: {
          userId,
          readAt: null,
        },
      });

      return {
        kind: 'UPDATED' as const,
        notificationId: current.id,
        readAt,
        unreadCount,
      };
    });
  }

  async markAllRead(
    userId: string,
  ): Promise<MarkAllNotificationsReadRepositoryResult> {
    return this.prisma.$transaction(async (transaction) => {
      const readAt = new Date();

      await transaction.notification.updateMany({
        where: {
          userId,
          readAt: null,
        },
        data: {
          readAt,
        },
      });

      const unreadCount = await transaction.notification.count({
        where: {
          userId,
          readAt: null,
        },
      });

      return {
        readAt,
        unreadCount,
      };
    });
  }

  private async resolveTargetAvailability(
    userId: string,
    rows: Array<{
      id: string;
      type: string;
      target: {
        type: string;
        associationId: string | null;
        associationJoinRequestId: string | null;
        rentalContractId: string | null;
        rentalVerificationRequestId: string | null;
        rentalTerminationRequestId: string | null;
        paymentId: string | null;
        transactionId: string | null;
      } | null;
    }>,
  ): Promise<Map<string, boolean>> {
    const associationIds = new Set<string>();
    const joinRequestIds = new Set<string>();
    const rentalDetailIds = new Set<string>();
    const tenantReviewContractIds = new Set<string>();
    const verificationRequestIds = new Set<string>();
    const terminationRequestIds = new Set<string>();
    const paymentIds = new Set<string>();
    const transactionIds = new Set<string>();

    for (const row of rows) {
      const target = row.target;

      if (target === null) {
        continue;
      }

      switch (target.type) {
        case 'ASSOCIATION_DETAILS':
          if (target.associationId) {
            associationIds.add(target.associationId);
          }
          break;

        case 'ASSOCIATION_JOIN_REQUEST':
          if (target.associationJoinRequestId) {
            joinRequestIds.add(target.associationJoinRequestId);
          }
          break;

        case 'RENTAL_DETAILS':
          if (target.rentalContractId) {
            rentalDetailIds.add(target.rentalContractId);
          }
          break;

        case 'RENTAL_TENANT_REVIEW':
          if (target.rentalContractId) {
            tenantReviewContractIds.add(target.rentalContractId);
          }
          break;

        case 'RENTAL_VERIFICATION_REQUEST':
          if (target.rentalVerificationRequestId) {
            verificationRequestIds.add(target.rentalVerificationRequestId);
          }
          break;

        case 'RENTAL_TERMINATION_REVIEW':
          if (target.rentalTerminationRequestId) {
            terminationRequestIds.add(target.rentalTerminationRequestId);
          }
          break;

        case 'PAYMENT_DETAILS':
          if (target.paymentId) {
            paymentIds.add(target.paymentId);
          }
          break;

        case 'TRANSACTION_DETAILS':
          if (target.transactionId) {
            transactionIds.add(target.transactionId);
          }
          break;

        case 'ASSOCIATION_INVITATIONS':
          break;
      }
    }

    const [
      associations,
      joinRequests,
      rentalDetails,
      tenantReviewContracts,
      verificationRequests,
      terminationRequests,
      payments,
      transactions,
    ] = await Promise.all([
      associationIds.size === 0
        ? Promise.resolve([])
        : this.prisma.association.findMany({
            where: {
              id: {
                in: [...associationIds],
              },
              OR: [
                {
                  visibility: 'PUBLIC',
                },
                {
                  ownerId: userId,
                },
                {
                  members: {
                    some: {
                      userId,
                      status: 'ACTIVE',
                    },
                  },
                },
              ],
            },
            select: {
              id: true,
            },
          }),

      joinRequestIds.size === 0
        ? Promise.resolve([])
        : this.prisma.associationJoinRequest.findMany({
            where: {
              id: {
                in: [...joinRequestIds],
              },
              OR: [
                {
                  applicantId: userId,
                },
                {
                  association: {
                    ownerId: userId,
                  },
                },
              ],
            },
            select: {
              id: true,
              associationId: true,
              applicantId: true,
              status: true,
              association: {
                select: {
                  ownerId: true,
                },
              },
            },
          }),

      rentalDetailIds.size === 0
        ? Promise.resolve([])
        : this.prisma.rentalContract.findMany({
            where: {
              id: {
                in: [...rentalDetailIds],
              },
              OR: [
                {
                  landlordId: userId,
                },
                {
                  tenantId: userId,
                },
              ],
            },
            select: {
              id: true,
            },
          }),

      tenantReviewContractIds.size === 0
        ? Promise.resolve([])
        : this.prisma.rentalContract.findMany({
            where: {
              id: {
                in: [...tenantReviewContractIds],
              },
              tenantId: userId,
            },
            select: {
              id: true,
            },
          }),

      verificationRequestIds.size === 0
        ? Promise.resolve([])
        : this.prisma.rentalLinkRequest.findMany({
            where: {
              id: {
                in: [...verificationRequestIds],
              },
              OR: [
                {
                  requesterUserId: userId,
                },
                {
                  contract: {
                    landlordId: userId,
                  },
                },
                {
                  contract: {
                    tenantId: userId,
                  },
                },
              ],
            },
            select: {
              id: true,
            },
          }),

      terminationRequestIds.size === 0
        ? Promise.resolve([])
        : this.prisma.rentalTerminationRequest.findMany({
            where: {
              id: {
                in: [...terminationRequestIds],
              },
              OR: [
                {
                  requesterUserId: userId,
                },
                {
                  contract: {
                    landlordId: userId,
                  },
                },
                {
                  contract: {
                    tenantId: userId,
                  },
                },
              ],
            },
            select: {
              id: true,
              contractId: true,
            },
          }),

      paymentIds.size === 0
        ? Promise.resolve([])
        : this.prisma.payment.findMany({
            where: {
              id: {
                in: [...paymentIds],
              },
              userId,
            },
            select: {
              id: true,
            },
          }),

      transactionIds.size === 0
        ? Promise.resolve([])
        : this.prisma.walletTransaction.findMany({
            where: {
              id: {
                in: [...transactionIds],
              },
              userId,
            },
            select: {
              id: true,
            },
          }),
    ]);

    const accessibleAssociationIds = new Set(associations.map((row) => row.id));

    const accessibleJoinRequests = new Map(
      joinRequests.map((row) => [row.id, row]),
    );

    const accessibleRentalIds = new Set(rentalDetails.map((row) => row.id));

    const accessibleTenantReviewIds = new Set(
      tenantReviewContracts.map((row) => row.id),
    );

    const accessibleVerificationIds = new Set(
      verificationRequests.map((row) => row.id),
    );

    const accessibleTerminationPairs = new Set(
      terminationRequests.map((row) => `${row.id}:${row.contractId}`),
    );

    const accessiblePaymentIds = new Set(payments.map((row) => row.id));

    const accessibleTransactionIds = new Set(transactions.map((row) => row.id));

    const result = new Map<string, boolean>();

    for (const row of rows) {
      const target = row.target;

      if (target === null) {
        continue;
      }

      let available = false;

      switch (target.type) {
        case 'ASSOCIATION_INVITATIONS':
          available = true;
          break;

        case 'ASSOCIATION_DETAILS':
          available =
            target.associationId !== null &&
            accessibleAssociationIds.has(target.associationId);
          break;

        case 'ASSOCIATION_JOIN_REQUEST': {
          if (
            target.associationJoinRequestId === null ||
            target.associationId === null
          ) {
            break;
          }

          const joinRequest = accessibleJoinRequests.get(
            target.associationJoinRequestId,
          );

          if (
            joinRequest === undefined ||
            joinRequest.associationId !== target.associationId
          ) {
            break;
          }

          if (row.type === 'ASSOCIATION_JOIN_REQUEST') {
            available = joinRequest.association.ownerId === userId;
            break;
          }

          if (row.type === 'ASSOCIATION_JOIN_REQUEST_APPROVED') {
            available =
              joinRequest.applicantId === userId &&
              joinRequest.status === 'APPROVED';
          }

          break;
        }

        case 'RENTAL_DETAILS':
          available =
            target.rentalContractId !== null &&
            accessibleRentalIds.has(target.rentalContractId);
          break;

        case 'RENTAL_TENANT_REVIEW':
          available =
            target.rentalContractId !== null &&
            accessibleTenantReviewIds.has(target.rentalContractId);
          break;

        case 'RENTAL_VERIFICATION_REQUEST':
          available =
            target.rentalVerificationRequestId !== null &&
            accessibleVerificationIds.has(target.rentalVerificationRequestId);
          break;

        case 'RENTAL_TERMINATION_REVIEW':
          available =
            target.rentalTerminationRequestId !== null &&
            target.rentalContractId !== null &&
            accessibleTerminationPairs.has(
              `${target.rentalTerminationRequestId}:${target.rentalContractId}`,
            );
          break;

        case 'PAYMENT_DETAILS':
          available =
            target.paymentId !== null &&
            accessiblePaymentIds.has(target.paymentId);
          break;

        case 'TRANSACTION_DETAILS':
          available =
            target.transactionId !== null &&
            accessibleTransactionIds.has(target.transactionId);
          break;
      }

      result.set(row.id, available);
    }

    return result;
  }
}
