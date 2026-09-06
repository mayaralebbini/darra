import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { AssociationsRepository } from './associations.repository';

@Injectable()
export class AssociationsService {
  constructor(
    private readonly associationsRepository: AssociationsRepository,
  ) {}

  async getPublicAssociations() {
    const associations =
      await this.associationsRepository.findPublicAssociations();

    return {
      associations: associations.map((association) => {
        const filledShares = this.countFilledShares(association.shares);

        return {
          id: association.id,
          name: association.name,
          ownerName: association.owner.fullName,
          visibility: association.visibility,
          status: association.status,
          monthlyContribution: Number(
            association.monthlyContributionPerShare.toString(),
          ),
          startDate: association.startDate,
          totalShares: association.totalShares,
          filledShares,
          availableShares: Math.max(association.totalShares - filledShares, 0),
        };
      }),
    };
  }

  async getAssociationDetails(associationId: string, userId: string) {
    const association =
      await this.associationsRepository.findAssociationDetails(
        associationId,
        userId,
      );

    if (!association) {
      throw new NotFoundException({
        code: 'ASSOCIATION_NOT_FOUND',
        message: 'The Jam3ete could not be found.',
        errors: [],
      });
    }

    const membership = association.members[0] ?? null;
    const pendingRequest = association.joinRequests[0] ?? null;

    const invitationCandidate = association.invitations[0] ?? null;

    const invitation =
      invitationCandidate &&
      (invitationCandidate.expiresAt === null ||
        invitationCandidate.expiresAt > new Date())
        ? invitationCandidate
        : null;

    const isOwner = association.ownerId === userId;
    const isMember = membership !== null;

    const mayReadPrivateDetails =
      association.visibility === 'PUBLIC' ||
      isOwner ||
      isMember ||
      pendingRequest !== null ||
      invitation !== null;

    if (!mayReadPrivateDetails) {
      throw new ForbiddenException({
        code: 'ASSOCIATION_DETAILS_FORBIDDEN',
        message: 'You do not have access to this Jam3ete.',
        errors: [],
      });
    }

    const filledShares = this.countFilledShares(association.shares);

    const availableShares = Math.max(association.totalShares - filledShares, 0);

    const isJoinableLifecycle = association.status === 'OPEN_FOR_JOINING';

    const canRequestToJoin =
      !isOwner &&
      !isMember &&
      pendingRequest === null &&
      invitation === null &&
      availableShares > 0 &&
      isJoinableLifecycle &&
      association.visibility === 'PUBLIC';

    const canCancelJoinRequest = pendingRequest !== null;

    const canOpenManagement = isOwner;

    const canAcceptInvitation =
      invitation !== null &&
      !isOwner &&
      !isMember &&
      availableShares >= invitation.requestedShares &&
      isJoinableLifecycle;

    const canRejectInvitation = invitation !== null && !isOwner && !isMember;

    return {
      id: association.id,
      displayId: association.displayId,
      name: association.name,
      visibility: association.visibility,
      status: association.status,

      owner: {
        id: association.owner.id,
        fullName: association.owner.fullName,
      },

      monthlyReceivingAmount: Number(
        association.monthlyReceivingAmount.toString(),
      ),
      monthlyContribution: Number(
        association.monthlyContributionPerShare.toString(),
      ),

      totalShares: association.totalShares,
      filledShares,
      availableShares,
      approvedMembers: association._count.members,
      monthlyCycles: association.totalShares,

      startDate: association.startDate,
      ownerReceivingTurn: association.ownerReceivingTurn,
      description: association.description,
      conditions: association.conditions,

      relationship: isOwner
        ? 'OWNER'
        : isMember
          ? 'MEMBER'
          : pendingRequest
            ? 'PENDING_REQUESTER'
            : invitation
              ? 'INVITED'
              : 'GUEST',

      membership: membership
        ? {
            memberId: membership.id,
            role: membership.role,
            status: membership.status,
            joinedAt: membership.joinedAt,
            ownedShares: membership.shares.map((share) => ({
              shareId: share.id,
              shareNumber: share.shareNumber,
              status: share.status,
            })),
          }
        : null,

      pendingJoinRequest: pendingRequest
        ? {
            requestId: pendingRequest.id,
            requestedShares: pendingRequest.requestedShares,
            source: pendingRequest.source,
            status: pendingRequest.status,
            createdAt: pendingRequest.createdAt,
          }
        : null,

      invitation: invitation
        ? {
            invitationId: invitation.id,
            requestedShares: invitation.requestedShares,
            status: invitation.status,
            sentAt: invitation.sentAt,
            expiresAt: invitation.expiresAt,
          }
        : null,

      permissions: {
        canRequestToJoin,
        canCancelJoinRequest,
        canOpenManagement,
        canAcceptInvitation,
        canRejectInvitation,
      },

      createdAt: association.createdAt,
      updatedAt: association.updatedAt,
    };
  }

  async validateJoinCode(code: string) {
    const joinCode = await this.associationsRepository.findJoinCode(code);

    if (!joinCode) {
      throw new NotFoundException({
        code: 'JOIN_CODE_NOT_FOUND',
        message: 'The Jam3ete code was not found.',
        errors: [],
      });
    }

    if (joinCode.usedAt !== null) {
      throw new ConflictException({
        code: 'JOIN_CODE_ALREADY_USED',
        message: 'This Jam3ete code has already been used.',
        errors: [],
      });
    }

    if (joinCode.expiresAt !== null && joinCode.expiresAt <= new Date()) {
      throw new ConflictException({
        code: 'JOIN_CODE_EXPIRED',
        message: 'This Jam3ete code has expired.',
        errors: [],
      });
    }

    const association = joinCode.association;

    if (
      association.visibility !== 'PRIVATE' ||
      association.status !== 'OPEN_FOR_JOINING'
    ) {
      throw new ConflictException({
        code: 'JOIN_CODE_UNAVAILABLE',
        message: 'This Jam3ete code cannot currently be used.',
        errors: [],
      });
    }

    const filledShares = this.countFilledShares(association.shares);

    const availableShares = Math.max(association.totalShares - filledShares, 0);

    if (availableShares === 0) {
      throw new ConflictException({
        code: 'JOIN_CODE_UNAVAILABLE',
        message: 'This Jam3ete code cannot currently be used.',
        errors: [],
      });
    }

    return {
      codeStatus: 'VALID',
      associationId: association.id,
      name: association.name,
      ownerName: association.owner.fullName,
      monthlyContribution: Number(
        association.monthlyContributionPerShare.toString(),
      ),
      totalShares: association.totalShares,
      filledShares,
      availableShares,
      startDate: association.startDate,
    };
  }

  private countFilledShares(
    shares: Array<{
      memberId: string | null;
      status: string;
    }>,
  ): number {
    return shares.reduce((count, share) => {
      const occupiesCapacity =
        share.memberId !== null &&
        share.status !== 'AVAILABLE' &&
        share.status !== 'WITHDRAWN';

      return occupiesCapacity ? count + 1 : count;
    }, 0);
  }
}
