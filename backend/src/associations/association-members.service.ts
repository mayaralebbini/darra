import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import {
  AssociationMemberRecord,
  AssociationMembersRepository,
} from './association-members.repository';
import { UpdateAssociationMemberSharesDto } from './dto/update-association-member-shares.dto';

@Injectable()
export class AssociationMembersService {
  constructor(
    private readonly membersRepository: AssociationMembersRepository,
  ) {}

  async getManagementMembers(associationId: string, actorUserId: string) {
    const result = await this.membersRepository.getManagementMembers({
      associationId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'ASSOCIATION_MEMBERS_FORBIDDEN':
        throw new ForbiddenException({
          code: 'ASSOCIATION_MEMBERS_FORBIDDEN',
          message: 'You are not authorized to manage members for this Jam3ete.',
          errors: [],
        });

      case 'LOADED': {
        const isOwner = result.record.actorRole === 'OWNER';

        const editable =
          isOwner && this.isMemberMutationLifecycle(result.record.status);

        return {
          associationId: result.record.associationId,
          displayId: result.record.displayId,
          status: result.record.status,
          totalMembers: result.record.totalMembers,
          totalShares: result.record.totalShares,
          filledShares: result.record.filledShares,
          availableShares: result.record.availableShares,
          permissions: {
            canManage: true,
            canManageMembers: true,
            canInviteMembers:
              isOwner &&
              result.record.visibility === 'PRIVATE' &&
              result.record.status === 'OPEN_FOR_JOINING',
          },
          members: result.record.members.map((member) =>
            this.mapMember(member, editable),
          ),
        };
      }
    }
  }

  async updateMemberShares(
    associationId: string,
    memberId: string,
    dto: UpdateAssociationMemberSharesDto,
    actorUserId: string,
  ) {
    const sharesCount = this.parseSharesCount(dto.sharesCount);

    const result = await this.membersRepository.updateMemberShares({
      associationId,
      memberId,
      actorUserId,
      sharesCount,
    });

    switch (result.kind) {
      case 'ASSOCIATION_MEMBER_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_MEMBER_NOT_FOUND',
          message: 'The Jam3ete member could not be found.',
          errors: [],
        });

      case 'MEMBER_SHARE_UPDATE_FORBIDDEN':
        throw new ForbiddenException({
          code: 'MEMBER_SHARE_UPDATE_FORBIDDEN',
          message: 'You cannot modify shares for this member.',
          errors: [],
        });

      case 'INVALID_MEMBER_SHARE_COUNT':
        throw new BadRequestException({
          code: 'INVALID_MEMBER_SHARE_COUNT',
          message: 'The member share count is invalid.',
          errors: [],
        });

      case 'OWNER_MINIMUM_SHARE_REQUIRED':
        throw new UnprocessableEntityException({
          code: 'OWNER_MINIMUM_SHARE_REQUIRED',
          message: 'The Jam3ete owner must keep at least one share.',
          errors: [],
        });

      case 'INSUFFICIENT_SHARE_CAPACITY':
        throw new UnprocessableEntityException({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message: 'Requested shares exceed the current available capacity.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
        throw new UnprocessableEntityException({
          code: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
          message:
            'The current Jam3ete lifecycle does not allow member changes.',
          errors: [],
        });

      case 'MEMBER_SHARE_UPDATE_CONFLICT':
        throw new ConflictException({
          code: 'MEMBER_SHARE_UPDATE_CONFLICT',
          message:
            'The share update conflicts with the current member or receiving schedule state.',
          errors: [],
        });

      case 'UPDATED': {
        const editable = this.isMemberMutationLifecycle(
          result.associationStatus,
        );

        return {
          associationId: result.associationId,
          member: this.mapMember(result.member, editable),
          totalMembers: result.totalMembers,
          totalShares: result.totalShares,
          filledShares: result.filledShares,
          availableShares: result.availableShares,
        };
      }
    }
  }

  async removeMember(
    associationId: string,
    memberId: string,
    actorUserId: string,
  ) {
    const result = await this.membersRepository.removeMember({
      associationId,
      memberId,
      actorUserId,
    });

    switch (result.kind) {
      case 'ASSOCIATION_MEMBER_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_MEMBER_NOT_FOUND',
          message: 'The Jam3ete member could not be found.',
          errors: [],
        });

      case 'MEMBER_REMOVAL_FORBIDDEN':
        throw new ForbiddenException({
          code: 'MEMBER_REMOVAL_FORBIDDEN',
          message: 'You cannot remove this Jam3ete member.',
          errors: [],
        });

      case 'OWNER_REMOVAL_FORBIDDEN':
        throw new ForbiddenException({
          code: 'OWNER_REMOVAL_FORBIDDEN',
          message: 'The Jam3ete owner cannot be removed.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
        throw new UnprocessableEntityException({
          code: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
          message:
            'The current Jam3ete lifecycle does not allow member removal.',
          errors: [],
        });

      case 'MEMBER_REMOVAL_CONFLICT':
        throw new ConflictException({
          code: 'MEMBER_REMOVAL_CONFLICT',
          message:
            'The member removal conflicts with the latest Jam3ete state.',
          errors: [],
        });

      case 'REMOVED':
        return {
          associationId: result.associationId,
          removedMemberId: result.removedMemberId,
          releasedShares: result.releasedShares,
          releasedReceivingTurns: result.releasedReceivingTurns,
          totalMembers: result.totalMembers,
          totalShares: result.totalShares,
          filledShares: result.filledShares,
          availableShares: result.availableShares,
        };
    }
  }

  private parseSharesCount(value: unknown): number {
    if (
      typeof value !== 'number' ||
      !Number.isFinite(value) ||
      !Number.isInteger(value)
    ) {
      throw new BadRequestException({
        code: 'INVALID_MEMBER_SHARE_COUNT',
        message: 'The member share count is invalid.',
        errors: [],
      });
    }

    return value;
  }

  private mapMember(member: AssociationMemberRecord, editable: boolean) {
    return {
      memberId: member.memberId,
      fullName: member.fullName,
      avatarUrl: null,
      initials: this.initials(member.fullName),
      role: member.role,
      sharesCount: member.sharesCount,
      receivingTurns: member.receivingTurns,
      contributionStatus: 'NOT_STARTED',
      permissions: {
        canAdjustShares: editable,
        canAssignTurns: editable,
        canRemoveMember: editable && member.role !== 'OWNER',
      },
    };
  }

  private isMemberMutationLifecycle(status: string): boolean {
    return (
      status === 'DRAFT' ||
      status === 'OPEN_FOR_JOINING' ||
      status === 'FULL' ||
      status === 'READY_TO_START'
    );
  }

  private initials(fullName: string): string {
    const parts = fullName
      .trim()
      .split(/\s+/)
      .filter((part) => part.length > 0);

    if (parts.length === 0) {
      return '';
    }

    return parts
      .slice(0, 2)
      .map((part) => part.charAt(0).toUpperCase())
      .join('');
  }
}
