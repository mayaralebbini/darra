import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export type ManagementInvitationStatus =
  'PENDING' | 'ACCEPTED' | 'DECLINED' | 'CANCELLED';

export interface ManagementInvitationsRecord {
  association: {
    id: string;
    displayId: string;
    ownerId: string;
    name: string;
    visibility: 'PUBLIC' | 'PRIVATE';
    status: string;
    totalShares: number;
  };
  filledShares: number;
  availableShares: number;
  joinCode: {
    code: string;
    usedAt: Date | null;
    expiresAt: Date | null;
  } | null;
  invitations: Array<{
    id: string;
    invitedUserId: string;
    requestedShares: number;
    status: ManagementInvitationStatus;
    sentAt: Date;
    invitedUser: {
      id: string;
      username: string;
      fullName: string;
    };
  }>;
}

export type SendAssociationInvitationResult =
  | {
      kind: 'SENT';
      associationId: string;
      availableShares: number;
      invitation: {
        id: string;
        invitedUserId: string;
        username: string;
        fullName: string;
        requestedShares: number;
        sentAt: Date;
        status: 'PENDING';
      };
    }
  | { kind: 'ASSOCIATION_NOT_FOUND' }
  | { kind: 'INVITATION_CREATION_FORBIDDEN' }
  | { kind: 'ASSOCIATION_LIFECYCLE_CONFLICT' }
  | { kind: 'INVITED_USER_NOT_FOUND' }
  | { kind: 'USER_ALREADY_ASSOCIATION_MEMBER' }
  | { kind: 'DUPLICATE_PENDING_INVITATION' }
  | { kind: 'INSUFFICIENT_SHARE_CAPACITY' };

export type CancelAssociationInvitationResult =
  | {
      kind: 'CANCELLED';
      associationId: string;
      invitationId: string;
      availableShares: number;
      cancelledAt: Date;
    }
  | { kind: 'ASSOCIATION_INVITATION_NOT_FOUND' }
  | { kind: 'INVITATION_CANCELLATION_FORBIDDEN' }
  | { kind: 'INVITATION_ALREADY_PROCESSED' }
  | { kind: 'ASSOCIATION_LIFECYCLE_CONFLICT' };

interface LockedInvitationAssociation {
  id: string;
  ownerId: string;
  name: string;
  status: string;
  ownerName: string;
}

interface LockedAssociationOwner {
  id: string;
  ownerId: string;
  status: string;
}

interface LockedInvitation {
  id: string;
  associationId: string;
  status: string;
}

@Injectable()
export class AssociationInvitationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async findManagementInvitations(
    associationId: string,
  ): Promise<ManagementInvitationsRecord | null> {
    const association = await this.prisma.association.findUnique({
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
        totalShares: true,
      },
    });

    if (!association) {
      return null;
    }

    const [filledShares, availableShares, joinCode, invitations] =
      await Promise.all([
        this.prisma.associationShare.count({
          where: {
            associationId,
            memberId: {
              not: null,
            },
            status: {
              notIn: ['AVAILABLE', 'WITHDRAWN'],
            },
          },
        }),

        this.prisma.associationShare.count({
          where: {
            associationId,
            memberId: null,
            status: 'AVAILABLE',
          },
        }),

        this.prisma.associationJoinCode.findFirst({
          where: {
            associationId,
          },
          orderBy: {
            createdAt: 'desc',
          },
          select: {
            code: true,
            usedAt: true,
            expiresAt: true,
          },
        }),

        this.prisma.associationInvitation.findMany({
          where: {
            associationId,
            status: {
              in: ['PENDING', 'ACCEPTED', 'DECLINED', 'CANCELLED'],
            },
          },
          orderBy: {
            sentAt: 'desc',
          },
          select: {
            id: true,
            invitedUserId: true,
            requestedShares: true,
            status: true,
            sentAt: true,
            invitedUser: {
              select: {
                id: true,
                username: true,
                fullName: true,
              },
            },
          },
        }),
      ]);

    return {
      association: {
        id: association.id,
        displayId: association.displayId,
        ownerId: association.ownerId,
        name: association.name,
        visibility: association.visibility,
        status: association.status,
        totalShares: association.totalShares,
      },
      filledShares,
      availableShares,
      joinCode,
      invitations: invitations.map((invitation) => ({
        ...invitation,
        status: invitation.status as ManagementInvitationStatus,
      })),
    };
  }

  async sendInvitation(input: {
    associationId: string;
    inviterId: string;
    username: string;
    requestedShares: number;
  }): Promise<SendAssociationInvitationResult> {
    return this.prisma.$transaction(async (transaction) => {
      const associations = await transaction.$queryRaw<
        LockedInvitationAssociation[]
      >`
        SELECT
          a.id,
          a.owner_id AS "ownerId",
          a.name,
          a.status::text AS status,
          u.full_name AS "ownerName"
        FROM associations a
        JOIN users u
          ON u.id = a.owner_id
        WHERE a.id = ${input.associationId}::uuid
        FOR UPDATE OF a
      `;

      if (associations.length !== 1) {
        return {
          kind: 'ASSOCIATION_NOT_FOUND',
        };
      }

      const association = associations[0];

      if (association.ownerId !== input.inviterId) {
        return {
          kind: 'INVITATION_CREATION_FORBIDDEN',
        };
      }

      if (association.status !== 'OPEN_FOR_JOINING') {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        };
      }

      const availableShares = await transaction.associationShare.count({
        where: {
          associationId: association.id,
          memberId: null,
          status: 'AVAILABLE',
        },
      });

      if (input.requestedShares > availableShares) {
        return {
          kind: 'INSUFFICIENT_SHARE_CAPACITY',
        };
      }

      const invitedUser = await transaction.user.findUnique({
        where: {
          username: input.username,
        },
        select: {
          id: true,
          username: true,
          fullName: true,
        },
      });

      if (!invitedUser) {
        return {
          kind: 'INVITED_USER_NOT_FOUND',
        };
      }

      const existingMembership = await transaction.associationMember.findFirst({
        where: {
          associationId: association.id,
          userId: invitedUser.id,
          status: 'ACTIVE',
        },
        select: {
          id: true,
        },
      });

      if (existingMembership) {
        return {
          kind: 'USER_ALREADY_ASSOCIATION_MEMBER',
        };
      }

      const pendingInvitation =
        await transaction.associationInvitation.findFirst({
          where: {
            associationId: association.id,
            invitedUserId: invitedUser.id,
            status: 'PENDING',
          },
          select: {
            id: true,
          },
        });

      if (pendingInvitation) {
        return {
          kind: 'DUPLICATE_PENDING_INVITATION',
        };
      }

      const invitation = await transaction.associationInvitation.create({
        data: {
          associationId: association.id,
          invitedUserId: invitedUser.id,
          invitedById: input.inviterId,
          requestedShares: input.requestedShares,
        },
        select: {
          id: true,
          invitedUserId: true,
          requestedShares: true,
          sentAt: true,
        },
      });

      await transaction.notification.create({
        data: {
          userId: invitedUser.id,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_INVITATION',
          title: 'New Jam3ete Invitation',
          message: `${association.ownerName} invited you to ${association.name}.`,
          target: {
            create: {
              type: 'ASSOCIATION_INVITATIONS',
            },
          },
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.inviterId,
          action: 'ASSOCIATION_INVITATION_CREATED',
          entityType: 'AssociationInvitation',
          entityId: invitation.id,
          metadata: {
            associationId: association.id,
            invitedUserId: invitedUser.id,
            requestedShares: input.requestedShares,
          },
        },
      });

      return {
        kind: 'SENT',
        associationId: association.id,
        availableShares,
        invitation: {
          id: invitation.id,
          invitedUserId: invitation.invitedUserId,
          username: invitedUser.username,
          fullName: invitedUser.fullName,
          requestedShares: invitation.requestedShares,
          sentAt: invitation.sentAt,
          status: 'PENDING',
        },
      };
    });
  }

  async cancelInvitation(input: {
    invitationId: string;
    actorUserId: string;
  }): Promise<CancelAssociationInvitationResult> {
    const existing = await this.prisma.associationInvitation.findUnique({
      where: {
        id: input.invitationId,
      },
      select: {
        id: true,
        associationId: true,
      },
    });

    if (!existing) {
      return {
        kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
      };
    }

    return this.prisma.$transaction(async (transaction) => {
      const associations = await transaction.$queryRaw<
        LockedAssociationOwner[]
      >`
        SELECT
          id,
          owner_id AS "ownerId",
          status::text AS status
        FROM associations
        WHERE id = ${existing.associationId}::uuid
        FOR UPDATE
      `;

      if (associations.length !== 1) {
        return {
          kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
        };
      }

      const association = associations[0];

      const invitations = await transaction.$queryRaw<LockedInvitation[]>`
        SELECT
          id,
          association_id AS "associationId",
          status::text AS status
        FROM association_invitations
        WHERE id = ${input.invitationId}::uuid
        FOR UPDATE
      `;

      if (
        invitations.length !== 1 ||
        invitations[0].associationId !== association.id
      ) {
        return {
          kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
        };
      }

      const invitation = invitations[0];

      if (association.ownerId !== input.actorUserId) {
        return {
          kind: 'INVITATION_CANCELLATION_FORBIDDEN',
        };
      }

      if (invitation.status !== 'PENDING') {
        return {
          kind: 'INVITATION_ALREADY_PROCESSED',
        };
      }

      if (association.status !== 'OPEN_FOR_JOINING') {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        };
      }

      const cancelledAt = new Date();

      await transaction.associationInvitation.update({
        where: {
          id: invitation.id,
        },
        data: {
          status: 'CANCELLED',
          cancelledAt,
        },
      });

      const availableShares = await transaction.associationShare.count({
        where: {
          associationId: association.id,
          memberId: null,
          status: 'AVAILABLE',
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.actorUserId,
          action: 'ASSOCIATION_INVITATION_CANCELLED',
          entityType: 'AssociationInvitation',
          entityId: invitation.id,
          metadata: {
            associationId: association.id,
          },
        },
      });

      return {
        kind: 'CANCELLED',
        associationId: association.id,
        invitationId: invitation.id,
        availableShares,
        cancelledAt,
      };
    });
  }
}
