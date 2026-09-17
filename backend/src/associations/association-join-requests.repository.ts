import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export type SubmitJoinRequestResult =
  | {
      kind: 'CREATED';
      request: {
        id: string;
        associationId: string;
        source: 'PUBLIC_LISTING' | 'PRIVATE_CODE';
        requestedShares: number;
        status: 'PENDING';
        createdAt: Date;
      };
    }
  | {
      kind: 'ASSOCIATION_NOT_FOUND';
    }
  | {
      kind: 'JOIN_REQUEST_FORBIDDEN';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT';
    }
  | {
      kind: 'ALREADY_MEMBER';
    }
  | {
      kind: 'DUPLICATE_PENDING_REQUEST';
    }
  | {
      kind: 'INSUFFICIENT_SHARE_CAPACITY';
    }
  | {
      kind: 'JOIN_CODE_REQUIRED';
    }
  | {
      kind: 'JOIN_CODE_NOT_ALLOWED';
    }
  | {
      kind: 'JOIN_CODE_NOT_FOUND';
    }
  | {
      kind: 'JOIN_CODE_ALREADY_USED';
    }
  | {
      kind: 'JOIN_CODE_EXPIRED';
    }
  | {
      kind: 'JOIN_CODE_ASSOCIATION_MISMATCH';
    };

export type CancelJoinRequestResult =
  | {
      kind: 'CANCELLED';
      request: {
        id: string;
        associationId: string;
        status: 'CANCELLED';
        cancelledAt: Date;
      };
    }
  | {
      kind: 'JOIN_REQUEST_NOT_FOUND';
    }
  | {
      kind: 'JOIN_REQUEST_CANCEL_FORBIDDEN';
    }
  | {
      kind: 'JOIN_REQUEST_ALREADY_PROCESSED';
    };

export type ApproveJoinRequestResult =
  | {
      kind: 'APPROVED';
      associationId: string;
      requestId: string;
      member: {
        memberId: string;
        userId: string;
        fullName: string;
        sharesCount: number;
      };
      totalShares: number;
      filledShares: number;
      availableShares: number;
      pendingRequestsCount: number;
    }
  | {
      kind: 'JOIN_REQUEST_NOT_FOUND';
    }
  | {
      kind: 'JOIN_REQUEST_APPROVAL_FORBIDDEN';
    }
  | {
      kind: 'JOIN_REQUEST_ALREADY_PROCESSED';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT';
    }
  | {
      kind: 'INSUFFICIENT_SHARE_CAPACITY';
    };

export type RejectJoinRequestResult =
  | {
      kind: 'REJECTED';
      associationId: string;
      requestId: string;
      filledShares: number;
      availableShares: number;
      pendingRequestsCount: number;
    }
  | {
      kind: 'JOIN_REQUEST_NOT_FOUND';
    }
  | {
      kind: 'JOIN_REQUEST_REJECTION_FORBIDDEN';
    }
  | {
      kind: 'JOIN_REQUEST_ALREADY_PROCESSED';
    }
  | {
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT';
    };

interface LockedAssociation {
  id: string;
  ownerId: string;
  name: string;
  visibility: 'PUBLIC' | 'PRIVATE';
  status: string;
}

interface LockedJoinCode {
  id: string;
  associationId: string;
  expiresAt: Date | null;
  usedAt: Date | null;
}

interface LockedJoinRequest {
  id: string;
  associationId: string;
  applicantId: string;
  status: string;
}

interface LockedDecisionJoinRequest {
  id: string;
  associationId: string;
  applicantId: string;
  requestedShares: number;
  status: string;
}

interface LockedDecisionAssociation {
  id: string;
  ownerId: string;
  name: string;
  status: string;
  totalShares: number;
}

interface LockedAvailableShare {
  id: string;
}

@Injectable()
export class AssociationJoinRequestsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async submitJoinRequest(input: {
    associationId: string;
    applicantId: string;
    requestedShares: number;
    joinCode: string | null;
  }): Promise<SubmitJoinRequestResult> {
    return this.prisma.$transaction(async (transaction) => {
      const associations = await transaction.$queryRaw<LockedAssociation[]>`
        SELECT
          id,
          owner_id AS "ownerId",
          name,
          visibility::text AS visibility,
          status::text AS status
        FROM associations
        WHERE id = ${input.associationId}::uuid
        FOR UPDATE
      `;

      if (associations.length !== 1) {
        return {
          kind: 'ASSOCIATION_NOT_FOUND',
        };
      }

      const association = associations[0];

      if (association.ownerId === input.applicantId) {
        return {
          kind: 'JOIN_REQUEST_FORBIDDEN',
        };
      }

      if (association.status !== 'OPEN_FOR_JOINING') {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        };
      }

      const existingMembership = await transaction.associationMember.findFirst({
        where: {
          associationId: input.associationId,
          userId: input.applicantId,
          status: 'ACTIVE',
        },
        select: {
          id: true,
        },
      });

      if (existingMembership) {
        return {
          kind: 'ALREADY_MEMBER',
        };
      }

      const existingPendingRequest =
        await transaction.associationJoinRequest.findFirst({
          where: {
            associationId: input.associationId,
            applicantId: input.applicantId,
            status: 'PENDING',
          },
          select: {
            id: true,
          },
        });

      if (existingPendingRequest) {
        return {
          kind: 'DUPLICATE_PENDING_REQUEST',
        };
      }

      const availableShares = await transaction.associationShare.count({
        where: {
          associationId: input.associationId,
          memberId: null,
          status: 'AVAILABLE',
        },
      });

      if (input.requestedShares > availableShares) {
        return {
          kind: 'INSUFFICIENT_SHARE_CAPACITY',
        };
      }

      let source: 'PUBLIC_LISTING' | 'PRIVATE_CODE';
      let joinCodeId: string | null = null;

      if (association.visibility === 'PUBLIC') {
        if (input.joinCode !== null) {
          return {
            kind: 'JOIN_CODE_NOT_ALLOWED',
          };
        }

        source = 'PUBLIC_LISTING';
      } else {
        if (input.joinCode === null) {
          return {
            kind: 'JOIN_CODE_REQUIRED',
          };
        }

        const joinCodes = await transaction.$queryRaw<LockedJoinCode[]>`
          SELECT
            id,
            association_id AS "associationId",
            expires_at AS "expiresAt",
            used_at AS "usedAt"
          FROM association_join_codes
          WHERE code = ${input.joinCode}
          FOR UPDATE
        `;

        if (joinCodes.length !== 1) {
          return {
            kind: 'JOIN_CODE_NOT_FOUND',
          };
        }

        const joinCode = joinCodes[0];

        if (joinCode.associationId !== input.associationId) {
          return {
            kind: 'JOIN_CODE_ASSOCIATION_MISMATCH',
          };
        }

        if (joinCode.usedAt !== null) {
          return {
            kind: 'JOIN_CODE_ALREADY_USED',
          };
        }

        if (joinCode.expiresAt !== null && joinCode.expiresAt <= new Date()) {
          return {
            kind: 'JOIN_CODE_EXPIRED',
          };
        }

        source = 'PRIVATE_CODE';
        joinCodeId = joinCode.id;
      }

      const now = new Date();

      const request = await transaction.associationJoinRequest.create({
        data: {
          associationId: input.associationId,
          applicantId: input.applicantId,
          joinCodeId,
          source,
          requestedShares: input.requestedShares,
          status: 'PENDING',
        },
        select: {
          id: true,
          associationId: true,
          source: true,
          requestedShares: true,
          status: true,
          createdAt: true,
        },
      });

      if (joinCodeId !== null) {
        await transaction.associationJoinCode.update({
          where: {
            id: joinCodeId,
          },
          data: {
            usedAt: now,
          },
        });
      }

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.applicantId,
          action: 'ASSOCIATION_JOIN_REQUEST_CREATED',
          entityType: 'AssociationJoinRequest',
          entityId: request.id,
          metadata: {
            associationId: input.associationId,
            source,
            requestedShares: input.requestedShares,
          },
        },
      });

      const notification = await transaction.notification.create({
        data: {
          userId: association.ownerId,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_JOIN_REQUEST',
          title: 'New Jam3ete join request',
          message: `A new join request was submitted for ${association.name}.`,
        },
        select: {
          id: true,
        },
      });

      await transaction.notificationTarget.create({
        data: {
          notificationId: notification.id,
          type: 'ASSOCIATION_JOIN_REQUEST',
          associationId: association.id,
          associationJoinRequestId: request.id,
        },
      });

      return {
        kind: 'CREATED',
        request: {
          id: request.id,
          associationId: request.associationId,
          source: request.source,
          requestedShares: request.requestedShares,
          status: 'PENDING',
          createdAt: request.createdAt,
        },
      };
    });
  }

  async cancelJoinRequest(input: {
    requestId: string;
    applicantId: string;
  }): Promise<CancelJoinRequestResult> {
    return this.prisma.$transaction(async (transaction) => {
      const requests = await transaction.$queryRaw<LockedJoinRequest[]>`
        SELECT
          id,
          association_id AS "associationId",
          applicant_id AS "applicantId",
          status::text AS status
        FROM association_join_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (requests.length !== 1) {
        return {
          kind: 'JOIN_REQUEST_NOT_FOUND',
        };
      }

      const request = requests[0];

      if (request.applicantId !== input.applicantId) {
        return {
          kind: 'JOIN_REQUEST_CANCEL_FORBIDDEN',
        };
      }

      if (request.status !== 'PENDING') {
        return {
          kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
        };
      }

      const cancelledAt = new Date();

      const updated = await transaction.associationJoinRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'CANCELLED',
          cancelledAt,
        },
        select: {
          id: true,
          associationId: true,
          status: true,
          cancelledAt: true,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.applicantId,
          action: 'ASSOCIATION_JOIN_REQUEST_CANCELLED',
          entityType: 'AssociationJoinRequest',
          entityId: request.id,
          metadata: {
            associationId: request.associationId,
          },
        },
      });

      return {
        kind: 'CANCELLED',
        request: {
          id: updated.id,
          associationId: updated.associationId,
          status: 'CANCELLED',
          cancelledAt: updated.cancelledAt ?? cancelledAt,
        },
      };
    });
  }

  findManagementJoinRequests(associationId: string) {
    return this.prisma.association.findUnique({
      where: {
        id: associationId,
      },
      select: {
        id: true,
        displayId: true,
        ownerId: true,
        name: true,
        status: true,
        totalShares: true,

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
          orderBy: {
            createdAt: 'desc',
          },
          select: {
            id: true,
            applicantId: true,
            source: true,
            requestedShares: true,
            status: true,
            createdAt: true,

            applicant: {
              select: {
                username: true,
                fullName: true,
              },
            },
          },
        },
      },
    });
  }

  async approveJoinRequest(input: {
    requestId: string;
    decisionByUserId: string;
  }): Promise<ApproveJoinRequestResult> {
    return this.prisma.$transaction(async (transaction) => {
      const requests = await transaction.$queryRaw<LockedDecisionJoinRequest[]>`
        SELECT
          id,
          association_id AS "associationId",
          applicant_id AS "applicantId",
          requested_shares AS "requestedShares",
          status::text AS status
        FROM association_join_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (requests.length !== 1) {
        return {
          kind: 'JOIN_REQUEST_NOT_FOUND',
        };
      }

      const request = requests[0];

      if (request.status !== 'PENDING') {
        return {
          kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
        };
      }

      const associations = await transaction.$queryRaw<
        LockedDecisionAssociation[]
      >`
        SELECT
          id,
          owner_id AS "ownerId",
          name,
          status::text AS status,
          total_shares AS "totalShares"
        FROM associations
        WHERE id = ${request.associationId}::uuid
        FOR UPDATE
      `;

      if (associations.length !== 1) {
        return {
          kind: 'JOIN_REQUEST_NOT_FOUND',
        };
      }

      const association = associations[0];

      if (association.ownerId !== input.decisionByUserId) {
        return {
          kind: 'JOIN_REQUEST_APPROVAL_FORBIDDEN',
        };
      }

      if (association.status !== 'OPEN_FOR_JOINING') {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        };
      }

      const availableShares = await transaction.$queryRaw<
        LockedAvailableShare[]
      >`
          SELECT id
          FROM association_shares
          WHERE association_id = ${association.id}::uuid
            AND member_id IS NULL
            AND status = 'AVAILABLE'
          ORDER BY share_number ASC
          LIMIT ${request.requestedShares}
          FOR UPDATE
        `;

      if (availableShares.length < request.requestedShares) {
        return {
          kind: 'INSUFFICIENT_SHARE_CAPACITY',
        };
      }

      const existingMember = await transaction.associationMember.findFirst({
        where: {
          associationId: association.id,
          userId: request.applicantId,
        },
        select: {
          id: true,
          status: true,
        },
      });

      if (existingMember?.status === 'ACTIVE') {
        return {
          kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
        };
      }

      const now = new Date();

      const member = existingMember
        ? await transaction.associationMember.update({
            where: {
              id: existingMember.id,
            },
            data: {
              role: 'MEMBER',
              status: 'ACTIVE',
              joinedAt: now,
              withdrawnAt: null,
              removedAt: null,
            },
            select: {
              id: true,
              userId: true,
            },
          })
        : await transaction.associationMember.create({
            data: {
              associationId: association.id,
              userId: request.applicantId,
              role: 'MEMBER',
              status: 'ACTIVE',
              joinedAt: now,
            },
            select: {
              id: true,
              userId: true,
            },
          });

      const shareIds = availableShares.map((share) => share.id);

      const shareUpdate = await transaction.associationShare.updateMany({
        where: {
          id: {
            in: shareIds,
          },
          associationId: association.id,
          memberId: null,
          status: 'AVAILABLE',
        },
        data: {
          memberId: member.id,
          status: 'APPROVED',
          assignedAt: now,
          releasedAt: null,
        },
      });

      if (shareUpdate.count !== request.requestedShares) {
        throw new Error(
          'Association share allocation changed during approval.',
        );
      }

      await transaction.associationJoinRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'APPROVED',
          decisionByUserId: input.decisionByUserId,
          decisionReason: null,
          decidedAt: now,
        },
      });

      const applicant = await transaction.user.findUniqueOrThrow({
        where: {
          id: request.applicantId,
        },
        select: {
          fullName: true,
        },
      });

      const filledShares = await transaction.associationShare.count({
        where: {
          associationId: association.id,
          memberId: {
            not: null,
          },
          status: {
            in: ['RESERVED', 'APPROVED', 'ACTIVE', 'COMPLETED'],
          },
        },
      });

      const availableShareCount = Math.max(
        association.totalShares - filledShares,
        0,
      );

      const pendingRequestsCount =
        await transaction.associationJoinRequest.count({
          where: {
            associationId: association.id,
            status: 'PENDING',
          },
        });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.decisionByUserId,
          action: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
          entityType: 'AssociationJoinRequest',
          entityId: request.id,
          metadata: {
            associationId: association.id,
            applicantId: request.applicantId,
            memberId: member.id,
            requestedShares: request.requestedShares,
            assignedShareIds: shareIds,
          },
        },
      });

      const notification = await transaction.notification.create({
        data: {
          userId: request.applicantId,
          module: 'JAM3ETE',
          type: 'ASSOCIATION_JOIN_REQUEST_APPROVED',
          title: 'Jam3ete join request approved',
          message: `Your join request for ${association.name} was approved.`,
        },
        select: {
          id: true,
        },
      });

      await transaction.notificationTarget.create({
        data: {
          notificationId: notification.id,
          type: 'ASSOCIATION_JOIN_REQUEST',
          associationId: association.id,
          associationJoinRequestId: request.id,
        },
      });

      return {
        kind: 'APPROVED',
        associationId: association.id,
        requestId: request.id,
        member: {
          memberId: member.id,
          userId: member.userId,
          fullName: applicant.fullName,
          sharesCount: request.requestedShares,
        },
        totalShares: association.totalShares,
        filledShares,
        availableShares: availableShareCount,
        pendingRequestsCount,
      };
    });
  }

  async rejectJoinRequest(input: {
    requestId: string;
    decisionByUserId: string;
  }): Promise<RejectJoinRequestResult> {
    return this.prisma.$transaction(async (transaction) => {
      const requests = await transaction.$queryRaw<LockedDecisionJoinRequest[]>`
        SELECT
          id,
          association_id AS "associationId",
          applicant_id AS "applicantId",
          requested_shares AS "requestedShares",
          status::text AS status
        FROM association_join_requests
        WHERE id = ${input.requestId}::uuid
        FOR UPDATE
      `;

      if (requests.length !== 1) {
        return {
          kind: 'JOIN_REQUEST_NOT_FOUND',
        };
      }

      const request = requests[0];

      if (request.status !== 'PENDING') {
        return {
          kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
        };
      }

      const associations = await transaction.$queryRaw<
        LockedDecisionAssociation[]
      >`
        SELECT
          id,
          owner_id AS "ownerId",
          name,
          status::text AS status,
          total_shares AS "totalShares"
        FROM associations
        WHERE id = ${request.associationId}::uuid
        FOR UPDATE
      `;

      if (associations.length !== 1) {
        return {
          kind: 'JOIN_REQUEST_NOT_FOUND',
        };
      }

      const association = associations[0];

      if (association.ownerId !== input.decisionByUserId) {
        return {
          kind: 'JOIN_REQUEST_REJECTION_FORBIDDEN',
        };
      }

      if (association.status !== 'OPEN_FOR_JOINING') {
        return {
          kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        };
      }

      const decidedAt = new Date();

      await transaction.associationJoinRequest.update({
        where: {
          id: request.id,
        },
        data: {
          status: 'REJECTED',
          decisionByUserId: input.decisionByUserId,
          decisionReason: null,
          decidedAt,
        },
      });

      const filledShares = await transaction.associationShare.count({
        where: {
          associationId: association.id,
          memberId: {
            not: null,
          },
          status: {
            in: ['RESERVED', 'APPROVED', 'ACTIVE', 'COMPLETED'],
          },
        },
      });

      const availableShares = Math.max(
        association.totalShares - filledShares,
        0,
      );

      const pendingRequestsCount =
        await transaction.associationJoinRequest.count({
          where: {
            associationId: association.id,
            status: 'PENDING',
          },
        });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.decisionByUserId,
          action: 'ASSOCIATION_JOIN_REQUEST_REJECTED',
          entityType: 'AssociationJoinRequest',
          entityId: request.id,
          metadata: {
            associationId: association.id,
            applicantId: request.applicantId,
            requestedShares: request.requestedShares,
          },
        },
      });

      return {
        kind: 'REJECTED',
        associationId: association.id,
        requestId: request.id,
        filledShares,
        availableShares,
        pendingRequestsCount,
      };
    });
  }
}
