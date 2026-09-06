import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';

import { AssociationHomeRepository } from './association-home.repository';

@Injectable()
export class AssociationHomeService {
  constructor(private readonly repository: AssociationHomeRepository) {}

  async getHome(userId: string) {
    const result = await this.repository.getHome(userId);

    if (!result.user) {
      throw new NotFoundException({
        code: 'USER_NOT_FOUND',
        message: 'The authenticated user could not be found.',
        errors: [],
      });
    }

    if (result.user.status !== 'ACTIVE') {
      throw new ForbiddenException({
        code: 'ASSOCIATION_HOME_FORBIDDEN',
        message: 'You are not allowed to access Jam3ete information.',
        errors: [],
      });
    }

    return {
      createdGroups: result.createdGroups.map((association) =>
        this.mapGroup(association, 'OWNER'),
      ),
      joinedGroups: result.joinedGroups.map((association) =>
        this.mapGroup(association, 'MEMBER'),
      ),
      pendingGroups: result.pendingRequests.map((request) => ({
        ...this.mapGroup(request.association, 'REQUESTER'),
        status: 'PENDING',
        pendingRequestId: request.id,
        requestedShares: request.requestedShares,
      })),
      pendingActions: [
        ...result.pendingInvitations.map((invitation) => ({
          id: invitation.id,
          type: 'INVITATION' as const,
          associationId: invitation.association.id,
          title: invitation.association.name,
          description: `${invitation.invitedBy.fullName} invited you to join with ${this.sharesLabel(invitation.requestedShares)}.`,
        })),
        ...result.ownerPendingRequests.map((request) => ({
          id: request.id,
          type: 'JOIN_REQUEST' as const,
          associationId: request.association.id,
          title: request.association.name,
          description: `${request.applicant.fullName} requested ${this.sharesLabel(request.requestedShares)}.`,
        })),
      ],
    };
  }

  private mapGroup(
    association: {
      id: string;
      name: string;
      status: string;
      monthlyContributionPerShare: { toString(): string };
      totalShares: number;
      startDate: Date;
      shares: Array<{
        memberId: string | null;
        status: string;
      }>;
    },
    role: 'OWNER' | 'MEMBER' | 'REQUESTER',
  ) {
    const filledShares = this.countFilledShares(association.shares);

    return {
      id: association.id,
      name: association.name,
      role,
      status: association.status,
      monthlyContribution: Number(
        association.monthlyContributionPerShare.toString(),
      ),
      startDate: association.startDate,
      filledShares,
      totalShares: association.totalShares,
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

  private sharesLabel(value: number): string {
    return value === 1 ? '1 share' : `${value} shares`;
  }
}
