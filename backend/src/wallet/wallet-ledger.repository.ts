import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type {
  WalletTransactionRepositoryQuery,
  WalletTransactionTypeValue,
} from './wallet-ledger.types';

@Injectable()
export class WalletLedgerRepository {
  constructor(private readonly prisma: PrismaService) {}

  findUserStatus(userId: string) {
    return this.prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: {
        id: true,
        status: true,
      },
    });
  }

  findTransactionSourceRows(userId: string) {
    return this.prisma.walletTransaction.findMany({
      where: {
        userId,
      },
      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      select: {
        id: true,
        type: true,
        sourceObjectId: true,
        sourceDisplayName: true,
        occurredAt: true,
      },
    });
  }

  findSourceInUserHistory(
    userId: string,
    sourceObjectId: string,
    types: WalletTransactionTypeValue[],
  ) {
    return this.prisma.walletTransaction.findFirst({
      where: {
        userId,
        sourceObjectId,
        type: {
          in: types,
        },
      },
      select: {
        id: true,
      },
    });
  }

  findTransactions(input: WalletTransactionRepositoryQuery) {
    const occurredAt =
      input.from !== null || input.toExclusive !== null
        ? {
            ...(input.from !== null
              ? {
                  gte: input.from,
                }
              : {}),
            ...(input.toExclusive !== null
              ? {
                  lt: input.toExclusive,
                }
              : {}),
          }
        : undefined;

    const cursorFilter =
      input.cursor === null
        ? undefined
        : {
            OR: [
              {
                occurredAt: {
                  lt: input.cursor.occurredAt,
                },
              },
              {
                occurredAt: input.cursor.occurredAt,
                id: {
                  lt: input.cursor.transactionId,
                },
              },
            ],
          };

    return this.prisma.walletTransaction.findMany({
      where: {
        userId: input.userId,

        ...(input.types !== null
          ? {
              type: {
                in: input.types,
              },
            }
          : {}),

        ...(input.status !== null
          ? {
              status: input.status,
            }
          : {}),

        ...(input.sourceObjectId !== null
          ? {
              sourceObjectId: input.sourceObjectId,
            }
          : {}),

        ...(occurredAt !== undefined
          ? {
              occurredAt,
            }
          : {}),

        ...(cursorFilter !== undefined
          ? {
              AND: [cursorFilter],
            }
          : {}),
      },

      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],

      take: input.take,

      select: {
        id: true,
        userId: true,
        paymentId: true,
        type: true,
        status: true,
        title: true,
        sourceObjectId: true,
        sourceDisplayName: true,
        amount: true,
        currencyCode: true,
        occurredAt: true,
      },
    });
  }

  findTransactionById(transactionId: string) {
    return this.prisma.walletTransaction.findUnique({
      where: {
        id: transactionId,
      },
      select: {
        id: true,
        userId: true,
        paymentId: true,
        type: true,
        status: true,
        title: true,
        sourceObjectId: true,
        sourceDisplayName: true,
        amount: true,
        currencyCode: true,
        occurredAt: true,
      },
    });
  }

  findPaymentById(paymentId: string) {
    return this.prisma.payment.findUnique({
      where: {
        id: paymentId,
      },
      select: {
        id: true,
        userId: true,
        rentalScheduleItemId: true,
        paymentNumber: true,
        sourceModule: true,
        sourceObjectId: true,
        sourceDisplayName: true,
        amount: true,
        currencyCode: true,
        status: true,
        dueDate: true,
        rentalPeriodStart: true,
        rentalPeriodEnd: true,
        jam3eteCycleNumber: true,
        jam3eteShareNumber: true,
        paidAt: true,

        transaction: {
          select: {
            id: true,
            userId: true,
            paymentId: true,
            type: true,
            status: true,
            title: true,
            sourceObjectId: true,
            sourceDisplayName: true,
            amount: true,
            currencyCode: true,
            occurredAt: true,
          },
        },

        timelineEvents: {
          orderBy: [
            {
              occurredAt: 'asc',
            },
            {
              id: 'asc',
            },
          ],
          select: {
            id: true,
            status: true,
            occurredAt: true,
          },
        },
      },
    });
  }

  findRentalSourceAccess(sourceObjectId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: sourceObjectId,
      },
      select: {
        id: true,
        landlordId: true,
        tenantId: true,
      },
    });
  }

  findJam3eteSourceAccess(sourceObjectId: string, actorUserId: string) {
    const now = new Date();

    return this.prisma.association.findUnique({
      where: {
        id: sourceObjectId,
      },
      select: {
        id: true,
        visibility: true,
        ownerId: true,

        members: {
          where: {
            userId: actorUserId,
            status: 'ACTIVE',
          },
          select: {
            id: true,
          },
          take: 1,
        },

        joinRequests: {
          where: {
            applicantId: actorUserId,
            status: 'PENDING',
          },
          select: {
            id: true,
          },
          take: 1,
        },

        invitations: {
          where: {
            invitedUserId: actorUserId,
            status: 'PENDING',
            OR: [
              {
                expiresAt: null,
              },
              {
                expiresAt: {
                  gt: now,
                },
              },
            ],
          },
          select: {
            id: true,
          },
          take: 1,
        },
      },
    });
  }
}
