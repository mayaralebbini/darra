import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

@Injectable()
export class WalletRepository {
  constructor(private readonly prisma: PrismaService) {}

  findUserAccess(userId: string) {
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

  findCompletedTransactions(userId: string) {
    return this.prisma.walletTransaction.findMany({
      where: {
        userId,
        status: 'COMPLETED',
      },
      select: {
        id: true,
        type: true,
        status: true,
        amount: true,
        currencyCode: true,
        occurredAt: true,
      },
    });
  }

  findRecentTransactions(userId: string, limit: number) {
    return this.prisma.walletTransaction.findMany({
      where: {
        userId,
      },
      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          createdAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      take: limit,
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

  async findOpenableSources(
    userId: string,
    input: {
      jam3eteSourceIds: string[];
      rentalSourceIds: string[];
    },
  ) {
    const [associations, rentalContracts] = await Promise.all([
      input.jam3eteSourceIds.length === 0
        ? Promise.resolve([])
        : this.prisma.association.findMany({
            where: {
              id: {
                in: input.jam3eteSourceIds,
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

      input.rentalSourceIds.length === 0
        ? Promise.resolve([])
        : this.prisma.rentalContract.findMany({
            where: {
              id: {
                in: input.rentalSourceIds,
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
    ]);

    return {
      jam3eteSourceIds: associations.map((association) => association.id),
      rentalSourceIds: rentalContracts.map((contract) => contract.id),
    };
  }
}
