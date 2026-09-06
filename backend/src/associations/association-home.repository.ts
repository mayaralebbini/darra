import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

const CURRENT_HOME_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
  'SUSPENDED',
] as const;

const homeAssociationSelect = {
  id: true,
  name: true,
  status: true,
  monthlyContributionPerShare: true,
  totalShares: true,
  startDate: true,
  shares: {
    select: {
      memberId: true,
      status: true,
    },
  },
} as const;

@Injectable()
export class AssociationHomeRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getHome(userId: string) {
    const now = new Date();

    const [
      user,
      createdGroups,
      joinedMemberships,
      pendingRequests,
      pendingInvitations,
      ownerPendingRequests,
    ] = await Promise.all([
      this.prisma.user.findUnique({
        where: {
          id: userId,
        },
        select: {
          id: true,
          status: true,
        },
      }),

      this.prisma.association.findMany({
        where: {
          ownerId: userId,
          status: {
            in: [...CURRENT_HOME_STATUSES],
          },
        },
        orderBy: [{ startDate: 'asc' }, { createdAt: 'desc' }],
        select: homeAssociationSelect,
      }),

      this.prisma.associationMember.findMany({
        where: {
          userId,
          role: 'MEMBER',
          status: 'ACTIVE',
          association: {
            status: {
              in: [...CURRENT_HOME_STATUSES],
            },
          },
        },
        orderBy: {
          joinedAt: 'desc',
        },
        select: {
          association: {
            select: homeAssociationSelect,
          },
        },
      }),

      this.prisma.associationJoinRequest.findMany({
        where: {
          applicantId: userId,
          status: 'PENDING',
          association: {
            status: {
              in: ['OPEN_FOR_JOINING', 'FULL', 'READY_TO_START'],
            },
          },
        },
        orderBy: {
          createdAt: 'desc',
        },
        select: {
          id: true,
          requestedShares: true,
          createdAt: true,
          association: {
            select: homeAssociationSelect,
          },
        },
      }),

      this.prisma.associationInvitation.findMany({
        where: {
          invitedUserId: userId,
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
          association: {
            status: 'OPEN_FOR_JOINING',
          },
        },
        orderBy: {
          sentAt: 'desc',
        },
        select: {
          id: true,
          requestedShares: true,
          invitedBy: {
            select: {
              fullName: true,
            },
          },
          association: {
            select: {
              id: true,
              name: true,
            },
          },
        },
      }),

      this.prisma.associationJoinRequest.findMany({
        where: {
          status: 'PENDING',
          association: {
            ownerId: userId,
            status: {
              in: ['OPEN_FOR_JOINING', 'FULL', 'READY_TO_START'],
            },
          },
        },
        orderBy: {
          createdAt: 'desc',
        },
        select: {
          id: true,
          requestedShares: true,
          applicant: {
            select: {
              fullName: true,
            },
          },
          association: {
            select: {
              id: true,
              name: true,
            },
          },
        },
      }),
    ]);

    return {
      user,
      createdGroups,
      joinedGroups: joinedMemberships.map(
        (membership) => membership.association,
      ),
      pendingRequests,
      pendingInvitations,
      ownerPendingRequests,
    };
  }
}
