import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

const FILLED_SHARE_STATUSES = new Set<string>([
  'RESERVED',
  'APPROVED',
  'ACTIVE',
  'COMPLETED',
]);

export type AssociationManagementVisibility = 'PUBLIC' | 'PRIVATE';

export interface AssociationManagementRecord {
  associationId: string;
  displayId: string;
  name: string;
  visibility: AssociationManagementVisibility;
  status: string;
  totalShares: number;
  filledShares: number;
  availableShares: number;
  activeMembersCount: number;
  pendingJoinRequestsCount: number;
  startDate: Date;
  hasUsablePrivateJoinCode: boolean;
}

export type GetAssociationManagementResult =
  | {
      kind: 'LOADED';
      record: AssociationManagementRecord;
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'ASSOCIATION_MANAGEMENT_FORBIDDEN';
    };

@Injectable()
export class AssociationManagementRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getManagement(input: {
    associationId: string;
    actorUserId: string;
  }): Promise<GetAssociationManagementResult> {
    const now = new Date();

    const association = await this.prisma.association.findUnique({
      where: {
        id: input.associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        name: true,
        visibility: true,
        status: true,
        totalShares: true,
        startDate: true,

        members: {
          where: {
            status: 'ACTIVE',
          },
          select: {
            id: true,
          },
        },

        shares: {
          select: {
            memberId: true,
            status: true,
          },
        },

        joinRequests: {
          where: {
            status: 'PENDING',
          },
          select: {
            id: true,
          },
        },

        joinCodes: {
          where: {
            usedAt: null,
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

    if (!association) {
      return {
        kind: 'ASSOCIATION_NOT_FOUND',
      };
    }

    if (association.ownerId !== input.actorUserId) {
      return {
        kind: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
      };
    }

    const filledShares = association.shares.filter(
      (share) =>
        share.memberId !== null && FILLED_SHARE_STATUSES.has(share.status),
    ).length;

    const availableShares = association.shares.filter(
      (share) => share.memberId === null && share.status === 'AVAILABLE',
    ).length;

    return {
      kind: 'LOADED',
      record: {
        associationId: association.id,
        displayId: association.displayId,
        name: association.name,
        visibility: association.visibility,
        status: association.status,

        totalShares: association.totalShares,
        filledShares,
        availableShares,

        activeMembersCount: association.members.length,
        pendingJoinRequestsCount: association.joinRequests.length,

        startDate: association.startDate,

        hasUsablePrivateJoinCode: association.joinCodes.length > 0,
      },
    };
  }
}
