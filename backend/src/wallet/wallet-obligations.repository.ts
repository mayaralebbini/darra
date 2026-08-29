import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

@Injectable()
export class WalletObligationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findRentalSources(userId: string) {
    return this.prisma.rentalContract.findMany({
      where: {
        tenantId: userId,

        status: {
          in: [
            'APPROVED',
            'READY_TO_START',
            'ACTIVE',
            'TERMINATION_REQUESTED',
            'TERMINATION_REJECTED',
          ],
        },
      },

      orderBy: [
        {
          createdAt: 'asc',
        },
        {
          id: 'asc',
        },
      ],

      select: {
        id: true,
        displayId: true,
        tenantId: true,
        status: true,

        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,

          select: {
            id: true,
            revisionNumber: true,
            contractName: true,

            schedule: {
              where: {
                status: {
                  not: 'PAID',
                },
              },

              orderBy: {
                sequence: 'asc',
              },

              select: {
                id: true,
                revisionId: true,
                sequence: true,
                periodStart: true,
                periodEnd: true,
                scheduledDate: true,
                amount: true,
                status: true,

                payment: {
                  select: {
                    id: true,
                    userId: true,
                    rentalScheduleItemId: true,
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
                  },
                },
              },
            },
          },
        },
      },
    });
  }

  async findJam3eteSources(userId: string) {
    const associations = await this.prisma.association.findMany({
      where: {
        status: {
          in: ['READY_TO_START', 'ACTIVE', 'SUSPENDED'],
        },

        members: {
          some: {
            userId,
            status: 'ACTIVE',
          },
        },
      },

      orderBy: [
        {
          startDate: 'asc',
        },
        {
          id: 'asc',
        },
      ],

      select: {
        id: true,
        name: true,
        status: true,
        totalShares: true,
        monthlyContributionPerShare: true,

        members: {
          where: {
            userId,
            status: 'ACTIVE',
          },
          take: 1,

          select: {
            id: true,
            associationId: true,
            userId: true,
            status: true,

            shares: {
              where: {
                status: {
                  in: ['APPROVED', 'ACTIVE'],
                },
              },

              orderBy: {
                shareNumber: 'asc',
              },

              select: {
                id: true,
                associationId: true,
                memberId: true,
                shareNumber: true,
                status: true,
              },
            },
          },
        },

        receivingTurns: {
          orderBy: {
            turnNumber: 'asc',
          },

          select: {
            id: true,
            associationId: true,
            shareId: true,
            turnNumber: true,
            scheduledDate: true,
            completedAt: true,
          },
        },
      },
    });

    const associationIds = associations.map((association) => association.id);

    if (associationIds.length === 0) {
      return {
        associations,
        payments: [],
      };
    }

    const payments = await this.prisma.payment.findMany({
      where: {
        userId,
        sourceModule: 'JAM3ETE',

        sourceObjectId: {
          in: associationIds,
        },
      },

      orderBy: [
        {
          sourceObjectId: 'asc',
        },
        {
          jam3eteCycleNumber: 'asc',
        },
        {
          jam3eteShareNumber: 'asc',
        },
        {
          createdAt: 'asc',
        },
      ],

      select: {
        id: true,
        userId: true,
        sourceModule: true,
        sourceObjectId: true,
        sourceDisplayName: true,
        amount: true,
        currencyCode: true,
        status: true,
        dueDate: true,
        jam3eteCycleNumber: true,
        jam3eteShareNumber: true,
      },
    });

    return {
      associations,
      payments,
    };
  }
}
