import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type { Prisma } from '../generated/prisma/client';
import type { AdminTransactionsRepositoryInput } from './admin-transactions.types';

const transactionSelect = {
  id: true,
  title: true,
  type: true,
  status: true,
  sourceObjectId: true,
  sourceDisplayName: true,
  amount: true,
  currencyCode: true,
  occurredAt: true,
  user: {
    select: {
      id: true,
      fullName: true,
      username: true,
    },
  },
} satisfies Prisma.WalletTransactionSelect;

@Injectable()
export class AdminTransactionsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listTransactions(input: AdminTransactionsRepositoryInput) {
    const matchingTransactionIds = await this.resolvePartialTransactionIds(
      input.transactionId,
    );

    if (
      matchingTransactionIds !== null &&
      matchingTransactionIds.length === 0
    ) {
      return {
        items: [],
        total: 0,
        totalTransactions: await this.prisma.walletTransaction.count(),
      };
    }

    const where: Prisma.WalletTransactionWhereInput = {
      ...(matchingTransactionIds !== null
        ? {
            id: {
              in: matchingTransactionIds,
            },
          }
        : {}),

      ...(input.types
        ? {
            type: {
              in: input.types,
            },
          }
        : {}),

      ...(input.status
        ? {
            status: input.status,
          }
        : {}),

      ...(input.sourceObjectId
        ? {
            sourceObjectId: input.sourceObjectId,
          }
        : {}),

      ...(input.from || input.toExclusive
        ? {
            occurredAt: {
              ...(input.from
                ? {
                    gte: input.from,
                  }
                : {}),
              ...(input.toExclusive
                ? {
                    lt: input.toExclusive,
                  }
                : {}),
            },
          }
        : {}),

      ...(input.user
        ? {
            user: {
              is: this.buildUserFilter(input.user),
            },
          }
        : {}),
    };

    const [items, total, totalTransactions] = await Promise.all([
      this.prisma.walletTransaction.findMany({
        where,
        orderBy: [
          {
            occurredAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        skip: (input.page - 1) * input.pageSize,
        take: input.pageSize,
        select: transactionSelect,
      }),

      this.prisma.walletTransaction.count({
        where,
      }),

      this.prisma.walletTransaction.count(),
    ]);

    return {
      items,
      total,
      totalTransactions,
    };
  }

  private async resolvePartialTransactionIds(
    transactionId?: string,
  ): Promise<string[] | null> {
    const normalized = transactionId?.trim();

    if (!normalized) {
      return null;
    }

    const rows = await this.prisma.$queryRaw<Array<{ id: string }>>`
      SELECT id::text AS id
      FROM wallet_transactions
      WHERE id::text ILIKE ${`%${normalized}%`}
    `;

    return rows.map((row) => row.id);
  }

  private buildUserFilter(userSearch: string): Prisma.UserWhereInput {
    const normalized = userSearch.trim();

    if (this.isUuid(normalized)) {
      return {
        OR: [
          {
            id: normalized,
          },
          {
            username: {
              contains: normalized,
              mode: 'insensitive',
            },
          },
          {
            fullName: {
              contains: normalized,
              mode: 'insensitive',
            },
          },
        ],
      };
    }

    return {
      OR: [
        {
          username: {
            contains: normalized,
            mode: 'insensitive',
          },
        },
        {
          fullName: {
            contains: normalized,
            mode: 'insensitive',
          },
        },
      ],
    };
  }

  private isUuid(value: string): boolean {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
      value,
    );
  }
}
