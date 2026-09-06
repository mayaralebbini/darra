import {
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  AssociationManagementRepository,
  type AssociationManagementRecord,
} from './association-management.repository';
import { AssociationManagementService } from './association-management.service';

describe('AssociationManagementService', () => {
  let service: AssociationManagementService;

  let repository: {
    getManagement: jest.Mock;
  };

  beforeEach(() => {
    repository = {
      getManagement: jest.fn(),
    };

    service = new AssociationManagementService(
      repository as unknown as AssociationManagementRepository,
    );
  });

  function record(
    overrides: Partial<AssociationManagementRecord> = {},
  ): AssociationManagementRecord {
    return {
      associationId: 'association-1',
      actorRole: 'OWNER',
      displayId: 'DR-9921',
      name: 'Family Circle',
      visibility: 'PRIVATE',
      status: 'OPEN_FOR_JOINING',

      totalShares: 10,
      filledShares: 7,
      availableShares: 3,

      activeMembersCount: 5,
      pendingJoinRequestsCount: 3,

      startDate: new Date('2026-10-05T00:00:00.000Z'),

      hasUsablePrivateJoinCode: true,

      readiness: {
        isComplete: false,
        sharesAssigned: false,
        membersApproved: true,
        invitationsResolved: true,
        turnsAssigned: false,
        paymentCardsReady: false,
        missingItems: [
          'Assign all association shares.',
          'Assign every receiving turn.',
          'Ensure every active member has an active mock payment card.',
        ],
      },

      ownedShares: [],

      ...overrides,
    };
  }

  it('returns the approved authoritative private Jam3ete management projection', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record(),
    });

    await expect(
      service.getManagement('association-1', 'owner-user-1'),
    ).resolves.toEqual({
      associationId: 'association-1',
      actorRole: 'OWNER',
      displayId: 'DR-9921',
      name: 'Family Circle',

      visibility: 'PRIVATE',
      status: 'OPEN_FOR_JOINING',

      totalShares: 10,
      filledShares: 7,
      availableShares: 3,

      activeMembersCount: 5,
      pendingJoinRequestsCount: 3,

      startDate: '2026-10-05',
      receivingDay: 5,

      readiness: {
        isComplete: false,
        sharesAssigned: false,
        membersApproved: true,
        invitationsResolved: true,
        turnsAssigned: false,
        paymentCardsReady: false,
        missingItems: [
          'Assign all association shares.',
          'Assign every receiving turn.',
          'Ensure every active member has an active mock payment card.',
        ],
      },

      ownedShares: [],

      privateAccess: {
        joinCodeAvailable: true,
        invitationsAvailable: true,
      },

      permissions: {
        canManage: true,
        canManageMembers: true,
        canManageSchedule: true,
        canReviewJoinRequests: true,
        canInviteMembers: true,
        canWithdrawShares: false,
        canCancelAssociation: true,
      },

      insight: {
        type: 'PENDING_JOIN_REQUESTS',
        title: '3 join requests need your review',
        message:
          'Review them before the planned start date to keep your Jam3ete on schedule.',
      },
    });

    expect(repository.getManagement).toHaveBeenCalledWith({
      associationId: 'association-1',
      actorUserId: 'owner-user-1',
    });
  });

  it('does not expose invitation management for a Public Jam3ete', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        visibility: 'PUBLIC',
        hasUsablePrivateJoinCode: false,
      }),
    });

    const result = await service.getManagement('association-1', 'owner-user-1');

    expect(result.privateAccess).toBeNull();

    expect(result.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: true,
      canInviteMembers: false,
      canWithdrawShares: false,
      canCancelAssociation: true,
    });
  });

  it('returns management access without owner-only actions for a Jam3ete member', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        actorRole: 'MEMBER',
      }),
    });

    const result = await service.getManagement(
      'association-1',
      'member-user-1',
    );

    expect(result.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: false,
      canInviteMembers: false,
      canWithdrawShares: false,
      canCancelAssociation: false,
    });

    expect(result.pendingJoinRequestsCount).toBe(0);
    expect(result.privateAccess).toBeNull();
  });

  it('prioritizes available-share insight when there are no pending join requests', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        pendingJoinRequestsCount: 0,
      }),
    });

    const result = await service.getManagement('association-1', 'owner-user-1');

    expect(result.pendingJoinRequestsCount).toBe(0);

    expect(result.insight).toEqual({
      type: 'AVAILABLE_SHARES',
      title: '3 shares are still available',
      message:
        'Invite members to complete your Jam3ete before the planned start date.',
    });
  });

  it('does not expose an unavailable or expired private join code as available', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        hasUsablePrivateJoinCode: false,
      }),
    });

    const result = await service.getManagement('association-1', 'owner-user-1');

    expect(result.privateAccess).toEqual({
      joinCodeAvailable: false,
      invitationsAvailable: true,
    });
  });

  it('uses persisted READY_TO_START without deriving lifecycle from capacity', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        status: 'READY_TO_START',
        totalShares: 10,
        filledShares: 10,
        availableShares: 0,
        pendingJoinRequestsCount: 0,
        readiness: {
          isComplete: true,
          sharesAssigned: true,
          membersApproved: true,
          invitationsResolved: true,
          turnsAssigned: true,
          paymentCardsReady: true,
          missingItems: [],
        },
      }),
    });

    const result = await service.getManagement('association-1', 'owner-user-1');

    expect(result.status).toBe('READY_TO_START');

    expect(result.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: false,
      canInviteMembers: false,
      canWithdrawShares: false,
      canCancelAssociation: true,
    });

    expect(result.privateAccess).toEqual({
      joinCodeAvailable: false,
      invitationsAvailable: false,
    });

    expect(result.insight).toEqual({
      type: 'READY_TO_START',
      title: 'Ready to start',
      message:
        'All readiness requirements are complete. The backend will activate this Jam3ete on its official start date.',
    });
  });

  it('keeps historical management reads available while disabling joining actions after activation', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        status: 'ACTIVE',
        totalShares: 10,
        filledShares: 10,
        availableShares: 0,
        pendingJoinRequestsCount: 2,
      }),
    });

    const result = await service.getManagement('association-1', 'owner-user-1');

    expect(result.status).toBe('ACTIVE');

    expect(result.pendingJoinRequestsCount).toBe(0);

    expect(result.permissions).toEqual({
      canManage: true,
      canManageMembers: true,
      canManageSchedule: true,
      canReviewJoinRequests: false,
      canInviteMembers: false,
      canWithdrawShares: false,
      canCancelAssociation: false,
    });

    expect(result.insight).toEqual({
      type: 'NONE',
      title: '',
      message: '',
    });
  });

  it('throws ASSOCIATION_NOT_FOUND when the Jam3ete does not exist', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'ASSOCIATION_NOT_FOUND',
    });

    try {
      await service.getManagement('association-1', 'owner-user-1');

      fail('Expected getManagement to throw.');
    } catch (error) {
      expect(error).toBeInstanceOf(NotFoundException);

      expect((error as NotFoundException).getResponse()).toEqual({
        code: 'ASSOCIATION_NOT_FOUND',
        message: 'The Jam3ete could not be found.',
        errors: [],
      });
    }
  });

  it('throws ASSOCIATION_MANAGEMENT_FORBIDDEN for a non-member', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
    });

    try {
      await service.getManagement('association-1', 'stranger-user-1');

      fail('Expected getManagement to throw.');
    } catch (error) {
      expect(error).toBeInstanceOf(ForbiddenException);

      expect((error as ForbiddenException).getResponse()).toEqual({
        code: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
        message:
          'You are not authorized to access this Jam3ete management area.',
        errors: [],
      });
    }
  });

  it('throws ASSOCIATION_MANAGEMENT_UNAVAILABLE for inconsistent authoritative counts', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        totalShares: 10,
        filledShares: 8,
        availableShares: 4,
      }),
    });

    try {
      await service.getManagement('association-1', 'owner-user-1');

      fail('Expected getManagement to throw.');
    } catch (error) {
      expect(error).toBeInstanceOf(ServiceUnavailableException);

      expect((error as ServiceUnavailableException).getResponse()).toEqual({
        code: 'ASSOCIATION_MANAGEMENT_UNAVAILABLE',
        message: 'Management data is temporarily unavailable.',
        errors: [],
      });
    }
  });

  it('throws ASSOCIATION_MANAGEMENT_UNAVAILABLE for an invalid backend date', async () => {
    repository.getManagement.mockResolvedValue({
      kind: 'LOADED',
      record: record({
        startDate: new Date(Number.NaN),
      }),
    });

    await expect(
      service.getManagement('association-1', 'owner-user-1'),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });
});
