import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

@Injectable()
export class AssociationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findPublicAssociations() {
    return this.prisma.association.findMany({
      where: {
        visibility: 'PUBLIC',
        status: {
          in: ['OPEN_FOR_JOINING', 'FULL', 'READY_TO_START', 'ACTIVE'],
        },
      },
      orderBy: [
        {
          startDate: 'asc',
        },
        {
          createdAt: 'desc',
        },
      ],
      select: {
        id: true,
        name: true,
        visibility: true,
        status: true,
        monthlyContributionPerShare: true,
        totalShares: true,
        startDate: true,

        owner: {
          select: {
            fullName: true,
          },
        },

        shares: {
          select: {
            memberId: true,
            status: true,
          },
        },
      },
    });
  }

  findAssociationDetails(associationId: string, userId: string) {
    return this.prisma.association.findUnique({
      where: {
        id: associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        name: true,
        visibility: true,
        status: true,
        monthlyReceivingAmount: true,
        monthlyContributionPerShare: true,
        totalShares: true,
        startDate: true,
        ownerReceivingTurn: true,
        description: true,
        conditions: true,
        scheduleVersion: true,
        createdAt: true,
        updatedAt: true,

        _count: {
          select: {
            members: {
              where: {
                status: 'ACTIVE',
              },
            },
          },
        },

        owner: {
          select: {
            id: true,
            fullName: true,
          },
        },

        members: {
          where: {
            userId,
            status: 'ACTIVE',
          },
          select: {
            id: true,
            role: true,
            status: true,
            joinedAt: true,

            shares: {
              where: {
                memberId: {
                  not: null,
                },
                status: {
                  in: ['RESERVED', 'APPROVED', 'ACTIVE', 'COMPLETED'],
                },
              },
              select: {
                id: true,
                shareNumber: true,
                status: true,
              },
            },
          },
          take: 1,
        },

        shares: {
          select: {
            id: true,
            memberId: true,
            status: true,
          },
        },

        joinRequests: {
          where: {
            applicantId: userId,
            status: 'PENDING',
          },
          orderBy: {
            createdAt: 'desc',
          },
          select: {
            id: true,
            requestedShares: true,
            source: true,
            status: true,
            createdAt: true,
          },
          take: 1,
        },

        invitations: {
          where: {
            invitedUserId: userId,
            status: 'PENDING',
          },
          orderBy: {
            createdAt: 'desc',
          },
          select: {
            id: true,
            requestedShares: true,
            status: true,
            sentAt: true,
            expiresAt: true,
          },
          take: 1,
        },
      },
    });
  }

  findJoinCode(code: string) {
    return this.prisma.associationJoinCode.findUnique({
      where: {
        code,
      },
      select: {
        id: true,
        code: true,
        expiresAt: true,
        usedAt: true,

        association: {
          select: {
            id: true,
            name: true,
            visibility: true,
            status: true,
            monthlyContributionPerShare: true,
            totalShares: true,
            startDate: true,

            owner: {
              select: {
                fullName: true,
              },
            },

            shares: {
              select: {
                memberId: true,
                status: true,
              },
            },
          },
        },
      },
    });
  }
}
