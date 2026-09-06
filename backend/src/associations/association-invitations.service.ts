import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import {
  AssociationInvitationsRepository,
  type ManagementInvitationsRecord,
} from './association-invitations.repository';
import { CreateAssociationInvitationDto } from './dto/create-association-invitation.dto';

@Injectable()
export class AssociationInvitationsService {
  constructor(
    private readonly invitationsRepository: AssociationInvitationsRepository,
  ) {}

  async getManagementInvitations(associationId: string, actorUserId: string) {
    const record =
      await this.invitationsRepository.findManagementInvitations(associationId);

    if (!record) {
      throw new NotFoundException({
        code: 'ASSOCIATION_NOT_FOUND',
        message: 'The Jam3ete could not be found.',
        errors: [],
      });
    }

    if (record.association.ownerId !== actorUserId) {
      throw new ForbiddenException({
        code: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
        message: 'Only the Jam3ete owner can access this management area.',
        errors: [],
      });
    }

    if (record.association.status !== 'OPEN_FOR_JOINING') {
      throw new ConflictException({
        code: 'ASSOCIATION_MANAGEMENT_DISABLED',
        message:
          'Jam3ete management is not available in the current lifecycle.',
        errors: [],
      });
    }

    return {
      associationId: record.association.id,
      displayId: record.association.displayId,
      name: record.association.name,
      visibility: record.association.visibility,
      status: record.association.status,
      totalShares: record.association.totalShares,
      filledShares: record.filledShares,
      availableShares: record.availableShares,

      permissions: {
        canManage: true,
        canInviteMembers: record.association.visibility === 'PRIVATE',
      },

      privateAccess: this.buildPrivateAccess(record),

      invitations: record.invitations.map((invitation) => ({
        invitationId: invitation.id,
        userId: invitation.invitedUser.id,
        username: invitation.invitedUser.username,
        fullName: invitation.invitedUser.fullName,
        initials: this.initials(invitation.invitedUser.fullName),
        requestedShares: invitation.requestedShares,
        sentAt: invitation.sentAt.toISOString(),
        status: invitation.status,
      })),
    };
  }

  async getReceivedInvitations(userId: string) {
    const records =
      await this.invitationsRepository.findReceivedInvitations(userId);

    const now = new Date();

    return {
      invitations: records.map((record) => {
        const expired =
          record.status === 'PENDING' &&
          record.expiresAt !== null &&
          record.expiresAt <= now;

        const status = expired ? ('EXPIRED' as const) : record.status;

        const pendingActionable = status === 'PENDING' && !record.alreadyMember;

        const lifecycleAllowsAcceptance =
          record.associationStatus === 'OPEN_FOR_JOINING';

        const capacityAllowsAcceptance =
          record.requestedShares <= record.availableShares;

        return {
          invitationId: record.id,
          associationId: record.associationId,
          displayId: record.displayId,
          associationName: record.associationName,

          inviter: {
            fullName: record.inviterFullName,
            initials: this.initials(record.inviterFullName),
          },

          requestedShares: record.requestedShares,

          monthlyContribution: Number(record.monthlyContribution),

          totalShares: record.totalShares,
          filledShares: record.filledShares,
          availableShares: record.availableShares,

          plannedStartDate: record.plannedStartDate,

          sentAt: record.sentAt.toISOString(),

          expiresAt: record.expiresAt?.toISOString() ?? null,

          status,

          alreadyMember: record.alreadyMember,

          permissions: {
            canViewDetails: status === 'PENDING' || record.alreadyMember,

            canAccept:
              pendingActionable &&
              lifecycleAllowsAcceptance &&
              capacityAllowsAcceptance,

            canDecline: pendingActionable,
          },
        };
      }),
    };
  }

  async sendInvitation(
    associationId: string,
    actorUserId: string,
    dto: CreateAssociationInvitationDto,
  ) {
    const username =
      typeof dto.username === 'string'
        ? this.normalizeUsername(dto.username)
        : '';

    if (
      username.length === 0 ||
      username.length > 30 ||
      !Number.isInteger(dto.requestedShares) ||
      dto.requestedShares < 1 ||
      dto.requestedShares > 50
    ) {
      throw new BadRequestException({
        code: 'INVALID_INVITATION_REQUEST',
        message: 'Invitation request is invalid.',
        errors: [],
      });
    }

    const result = await this.invitationsRepository.sendInvitation({
      associationId,
      inviterId: actorUserId,
      username,
      requestedShares: dto.requestedShares,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'INVITATION_CREATION_FORBIDDEN':
        throw new ForbiddenException({
          code: 'INVITATION_CREATION_FORBIDDEN',
          message: 'You cannot send invitations for this Jam3ete.',
          errors: [],
        });

      case 'ASSOCIATION_INVITATIONS_PRIVATE_ONLY':
        throw new ConflictException({
          code: 'ASSOCIATION_INVITATIONS_PRIVATE_ONLY',
          message: 'Invitations are available only for private Jam3ete groups.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message:
            'Invitations are not available in the current Jam3ete lifecycle.',
          errors: [],
        });

      case 'INVITED_USER_NOT_FOUND':
        throw new NotFoundException({
          code: 'INVITED_USER_NOT_FOUND',
          message: 'The invited user could not be found.',
          errors: [],
        });

      case 'USER_ALREADY_ASSOCIATION_MEMBER':
        throw new ConflictException({
          code: 'USER_ALREADY_ASSOCIATION_MEMBER',
          message: 'The selected user is already a Jam3ete member.',
          errors: [],
        });

      case 'DUPLICATE_PENDING_INVITATION':
        throw new ConflictException({
          code: 'DUPLICATE_PENDING_INVITATION',
          message: 'A pending invitation already exists for this user.',
          errors: [],
        });

      case 'INSUFFICIENT_SHARE_CAPACITY':
        throw new UnprocessableEntityException({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message: 'Requested shares exceed the current available capacity.',
          errors: [],
        });

      case 'SENT':
        return {
          associationId: result.associationId,
          availableShares: result.availableShares,

          invitation: {
            invitationId: result.invitation.id,
            userId: result.invitation.invitedUserId,
            username: result.invitation.username,
            fullName: result.invitation.fullName,
            initials: this.initials(result.invitation.fullName),
            requestedShares: result.invitation.requestedShares,
            sentAt: result.invitation.sentAt.toISOString(),
            status: result.invitation.status,
          },
        };
    }
  }

  async acceptInvitation(invitationId: string, actorUserId: string) {
    const result = await this.invitationsRepository.acceptInvitation({
      invitationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_INVITATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_INVITATION_NOT_FOUND',
          message: 'The invitation could not be found.',
          errors: [],
        });

      case 'INVITATION_RESPONSE_FORBIDDEN':
        throw new ForbiddenException({
          code: 'INVITATION_RESPONSE_FORBIDDEN',
          message: 'You cannot respond to this invitation.',
          errors: [],
        });

      case 'INVITATION_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'INVITATION_ALREADY_PROCESSED',
          message: 'The invitation is no longer pending.',
          errors: [],
        });

      case 'INVITATION_EXPIRED':
        throw new ConflictException({
          code: 'INVITATION_EXPIRED',
          message: 'The invitation is no longer actionable.',
          errors: [],
        });

      case 'USER_ALREADY_ASSOCIATION_MEMBER':
        throw new ConflictException({
          code: 'USER_ALREADY_ASSOCIATION_MEMBER',
          message: 'You are already a Jam3ete member.',
          errors: [],
        });

      case 'INSUFFICIENT_SHARE_CAPACITY':
        throw new ConflictException({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message: 'Current capacity cannot satisfy the requested shares.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message:
            'The current Jam3ete lifecycle blocks invitation acceptance.',
          errors: [],
        });

      case 'ACCEPTED':
        return {
          associationId: result.associationId,
          invitationId: result.invitationId,
          invitationStatus: 'ACCEPTED',

          member: {
            memberId: result.memberId,
            role: 'MEMBER',
            sharesCount: result.requestedShares,
            receivingTurns: [],
          },

          totalShares: result.totalShares,
          filledShares: result.filledShares,
          availableShares: result.availableShares,
        };
    }
  }

  async declineInvitation(invitationId: string, actorUserId: string) {
    const result = await this.invitationsRepository.declineInvitation({
      invitationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_INVITATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_INVITATION_NOT_FOUND',
          message: 'The invitation could not be found.',
          errors: [],
        });

      case 'INVITATION_RESPONSE_FORBIDDEN':
        throw new ForbiddenException({
          code: 'INVITATION_RESPONSE_FORBIDDEN',
          message: 'You cannot respond to this invitation.',
          errors: [],
        });

      case 'INVITATION_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'INVITATION_ALREADY_PROCESSED',
          message: 'The invitation is no longer pending.',
          errors: [],
        });

      case 'INVITATION_EXPIRED':
        throw new ConflictException({
          code: 'INVITATION_EXPIRED',
          message: 'The invitation is no longer actionable.',
          errors: [],
        });

      case 'DECLINED':
        return {
          associationId: result.associationId,
          invitationId: result.invitationId,
          invitationStatus: 'DECLINED',
          filledShares: result.filledShares,
          availableShares: result.availableShares,
        };
    }
  }

  async cancelInvitation(invitationId: string, actorUserId: string) {
    const result = await this.invitationsRepository.cancelInvitation({
      invitationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_INVITATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_INVITATION_NOT_FOUND',
          message: 'The invitation could not be found.',
          errors: [],
        });

      case 'INVITATION_CANCELLATION_FORBIDDEN':
        throw new ForbiddenException({
          code: 'INVITATION_CANCELLATION_FORBIDDEN',
          message: 'You cannot cancel this invitation.',
          errors: [],
        });

      case 'INVITATION_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'INVITATION_ALREADY_PROCESSED',
          message: 'The invitation is no longer pending.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message: 'The current Jam3ete lifecycle blocks this action.',
          errors: [],
        });

      case 'CANCELLED':
        return {
          associationId: result.associationId,
          invitationId: result.invitationId,
          status: 'CANCELLED',
          availableShares: result.availableShares,
        };
    }
  }

  private buildPrivateAccess(record: ManagementInvitationsRecord) {
    if (record.association.visibility !== 'PRIVATE') {
      return null;
    }

    const joinCode = record.joinCode;

    if (!joinCode) {
      return null;
    }

    const now = new Date();

    const available =
      joinCode.usedAt === null &&
      (joinCode.expiresAt === null || joinCode.expiresAt > now);

    return {
      joinCode: joinCode.code,
      canCopyCode: available,
      canShareCode: available,
    };
  }

  private normalizeUsername(value: string): string {
    const trimmed = value.trim();

    return trimmed.startsWith('@') ? trimmed.slice(1).trim() : trimmed;
  }

  private initials(fullName: string): string {
    const parts = fullName.trim().split(/\s+/).filter(Boolean);

    if (parts.length === 0) {
      return '';
    }

    return parts
      .slice(0, 2)
      .map((part) => part.charAt(0).toUpperCase())
      .join('');
  }
}
