import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import { AssociationJoinRequestsRepository } from './association-join-requests.repository';
import { CreateJoinRequestDto } from './dto/create-join-request.dto';

@Injectable()
export class AssociationJoinRequestsService {
  constructor(private readonly repository: AssociationJoinRequestsRepository) {}

  async submitJoinRequest(
    associationId: string,
    applicantId: string,
    dto: CreateJoinRequestDto,
  ) {
    const result = await this.repository.submitJoinRequest({
      associationId,
      applicantId,
      requestedShares: dto.requestedShares,
      joinCode: dto.joinCode ?? null,
    });

    switch (result.kind) {
      case 'CREATED':
        return {
          associationId: result.request.associationId,
          requestId: result.request.id,
          requestStatus: 'PENDING',
          source: this.mapSource(result.request.source),
          requestedShares: result.request.requestedShares,
          requestedAt: result.request.createdAt.toISOString(),
        };

      case 'ASSOCIATION_NOT_FOUND':
        throw new NotFoundException({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });

      case 'JOIN_REQUEST_FORBIDDEN':
        throw new ForbiddenException({
          code: 'JOIN_REQUEST_FORBIDDEN',
          message:
            'You are not permitted to request membership in this Jam3ete.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message:
            'The current Jam3ete lifecycle does not allow new join requests.',
          errors: [],
        });

      case 'ALREADY_MEMBER':
        throw new ConflictException({
          code: 'ALREADY_ASSOCIATION_MEMBER',
          message: 'You are already a member of this Jam3ete.',
          errors: [],
        });

      case 'DUPLICATE_PENDING_REQUEST':
        throw new ConflictException({
          code: 'JOIN_REQUEST_ALREADY_PENDING',
          message: 'You already have a pending join request for this Jam3ete.',
          errors: [],
        });

      case 'INSUFFICIENT_SHARE_CAPACITY':
        throw new UnprocessableEntityException({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message:
            'The requested number of shares exceeds the current available capacity.',
          errors: [],
        });

      case 'JOIN_CODE_REQUIRED':
        throw new BadRequestException({
          code: 'JOIN_CODE_REQUIRED',
          message: 'A valid Join Code is required for this private Jam3ete.',
          errors: [],
        });

      case 'JOIN_CODE_NOT_ALLOWED':
        throw new BadRequestException({
          code: 'JOIN_CODE_NOT_ALLOWED',
          message: 'A Join Code must not be supplied for a public Jam3ete.',
          errors: [],
        });

      case 'JOIN_CODE_NOT_FOUND':
        throw new NotFoundException({
          code: 'JOIN_CODE_NOT_FOUND',
          message: 'The Jam3ete code was not found.',
          errors: [],
        });

      case 'JOIN_CODE_ALREADY_USED':
        throw new ConflictException({
          code: 'JOIN_CODE_ALREADY_USED',
          message: 'This Jam3ete code has already been used.',
          errors: [],
        });

      case 'JOIN_CODE_EXPIRED':
        throw new ConflictException({
          code: 'JOIN_CODE_EXPIRED',
          message: 'This Jam3ete code has expired.',
          errors: [],
        });

      case 'JOIN_CODE_ASSOCIATION_MISMATCH':
        throw new ConflictException({
          code: 'JOIN_CODE_ASSOCIATION_MISMATCH',
          message: 'This Join Code does not belong to the selected Jam3ete.',
          errors: [],
        });
    }
  }

  async cancelJoinRequest(requestId: string, applicantId: string) {
    const result = await this.repository.cancelJoinRequest({
      requestId,
      applicantId,
    });

    switch (result.kind) {
      case 'CANCELLED':
        return {
          associationId: result.request.associationId,
          requestId: result.request.id,
          requestStatus: 'CANCELLED',
          cancelledAt: result.request.cancelledAt.toISOString(),
        };

      case 'JOIN_REQUEST_NOT_FOUND':
        throw new NotFoundException({
          code: 'JOIN_REQUEST_NOT_FOUND',
          message: 'The join request could not be found.',
          errors: [],
        });

      case 'JOIN_REQUEST_CANCEL_FORBIDDEN':
        throw new ForbiddenException({
          code: 'JOIN_REQUEST_CANCEL_FORBIDDEN',
          message: 'You are not permitted to cancel this join request.',
          errors: [],
        });

      case 'JOIN_REQUEST_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'JOIN_REQUEST_ALREADY_PROCESSED',
          message: 'This join request is no longer pending.',
          errors: [],
        });
    }
  }

  async getManagementJoinRequests(associationId: string, userId: string) {
    const association =
      await this.repository.findManagementJoinRequests(associationId);

    if (!association) {
      throw new NotFoundException({
        code: 'ASSOCIATION_NOT_FOUND',
        message: 'The Jam3ete could not be found.',
        errors: [],
      });
    }

    if (association.ownerId !== userId) {
      throw new ForbiddenException({
        code: 'JOIN_REQUESTS_MANAGEMENT_FORBIDDEN',
        message:
          'You are not permitted to review join requests for this Jam3ete.',
        errors: [],
      });
    }

    if (association.status !== 'OPEN_FOR_JOINING') {
      throw new ConflictException({
        code: 'JOIN_REQUESTS_MANAGEMENT_DISABLED',
        message:
          'Join-request management is not available in the current Jam3ete lifecycle.',
        errors: [],
      });
    }

    const filledShares = this.countFilledShares(association.shares);

    const availableShares = Math.max(association.totalShares - filledShares, 0);

    return {
      associationId: association.id,
      displayId: association.displayId,
      name: association.name,
      status: association.status,

      totalShares: association.totalShares,
      filledShares,
      availableShares,

      pendingRequestsCount: association.joinRequests.length,

      permissions: {
        canManage: true,
        canReviewJoinRequests: true,
      },

      requests: association.joinRequests.map((request) => ({
        requestId: request.id,
        userId: request.applicantId,
        username: request.applicant.username,
        fullName: request.applicant.fullName,
        initials: this.initials(request.applicant.fullName),
        source: this.mapSource(request.source),
        requestedShares: request.requestedShares,
        requestedAt: request.createdAt.toISOString(),
        status: request.status,
      })),
    };
  }

  async approveJoinRequest(requestId: string, decisionByUserId: string) {
    const result = await this.repository.approveJoinRequest({
      requestId,
      decisionByUserId,
    });

    switch (result.kind) {
      case 'APPROVED':
        return {
          associationId: result.associationId,
          requestId: result.requestId,
          requestStatus: 'APPROVED',

          member: {
            memberId: result.member.memberId,
            userId: result.member.userId,
            fullName: result.member.fullName,
            initials: this.initials(result.member.fullName),
            role: 'MEMBER',
            sharesCount: result.member.sharesCount,
            receivingTurns: [],
          },

          totalShares: result.totalShares,
          filledShares: result.filledShares,
          availableShares: result.availableShares,
          pendingRequestsCount: result.pendingRequestsCount,
        };

      case 'JOIN_REQUEST_NOT_FOUND':
        throw new NotFoundException({
          code: 'JOIN_REQUEST_NOT_FOUND',
          message: 'The join request could not be found.',
          errors: [],
        });

      case 'JOIN_REQUEST_APPROVAL_FORBIDDEN':
        throw new ForbiddenException({
          code: 'JOIN_REQUEST_APPROVAL_FORBIDDEN',
          message: 'You are not permitted to approve this join request.',
          errors: [],
        });

      case 'JOIN_REQUEST_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'JOIN_REQUEST_ALREADY_PROCESSED',
          message: 'This join request is no longer pending.',
          errors: [],
        });

      case 'INSUFFICIENT_SHARE_CAPACITY':
        throw new ConflictException({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message:
            'There are not enough available shares to approve this request.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message:
            'The current Jam3ete lifecycle does not allow this join request to be approved.',
          errors: [],
        });
    }
  }

  async rejectJoinRequest(requestId: string, decisionByUserId: string) {
    const result = await this.repository.rejectJoinRequest({
      requestId,
      decisionByUserId,
    });

    switch (result.kind) {
      case 'REJECTED':
        return {
          associationId: result.associationId,
          requestId: result.requestId,
          requestStatus: 'REJECTED',
          filledShares: result.filledShares,
          availableShares: result.availableShares,
          pendingRequestsCount: result.pendingRequestsCount,
        };

      case 'JOIN_REQUEST_NOT_FOUND':
        throw new NotFoundException({
          code: 'JOIN_REQUEST_NOT_FOUND',
          message: 'The join request could not be found.',
          errors: [],
        });

      case 'JOIN_REQUEST_REJECTION_FORBIDDEN':
        throw new ForbiddenException({
          code: 'JOIN_REQUEST_REJECTION_FORBIDDEN',
          message: 'You are not permitted to reject this join request.',
          errors: [],
        });

      case 'JOIN_REQUEST_ALREADY_PROCESSED':
        throw new ConflictException({
          code: 'JOIN_REQUEST_ALREADY_PROCESSED',
          message: 'This join request is no longer pending.',
          errors: [],
        });

      case 'ASSOCIATION_LIFECYCLE_CONFLICT':
        throw new ConflictException({
          code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
          message:
            'The current Jam3ete lifecycle does not allow this join request to be rejected.',
          errors: [],
        });
    }
  }

  private mapSource(
    source: 'PUBLIC_LISTING' | 'PRIVATE_CODE',
  ): 'PUBLIC' | 'PRIVATE_CODE' {
    return source === 'PUBLIC_LISTING' ? 'PUBLIC' : 'PRIVATE_CODE';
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

  private initials(fullName: string): string {
    const parts = fullName
      .trim()
      .split(/\s+/)
      .filter((part) => part.length > 0);

    if (parts.length === 0) {
      return '?';
    }

    return parts
      .slice(0, 2)
      .map((part) => part.charAt(0).toUpperCase())
      .join('');
  }
}
