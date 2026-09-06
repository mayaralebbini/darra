import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import { AssociationScheduleRepository } from './association-schedule.repository';
import { AssociationScheduleService } from './association-schedule.service';

describe('AssociationScheduleService', () => {
  let service: AssociationScheduleService;

  let repository: {
    getManagementSchedule: jest.Mock;
    updateManagementSchedule: jest.Mock;
  };

  const ownerId = '11111111-1111-4111-8111-111111111111';

  const ownerMemberId = '22222222-2222-4222-8222-222222222222';

  const memberId = '33333333-3333-4333-8333-333333333333';

  beforeEach(() => {
    repository = {
      getManagementSchedule: jest.fn(),
      updateManagementSchedule: jest.fn(),
    };

    service = new AssociationScheduleService(
      repository as unknown as AssociationScheduleRepository,
    );
  });

  it('maps the authoritative schedule response', async () => {
    repository.getManagementSchedule.mockResolvedValue({
      kind: 'LOADED',
      record: {
        associationId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        actorRole: 'OWNER',
        displayId: 'DR-9921',
        status: 'OPEN_FOR_JOINING',
        totalShares: 3,
        startDate: new Date('2026-10-05T00:00:00.000Z'),
        ownerReceivingTurn: 1,
        version: 4,
        members: [
          {
            memberId: ownerMemberId,
            fullName: 'Current User',
            role: 'OWNER',
            sharesCount: 1,
            assignedTurnsCount: 1,
          },
          {
            memberId,
            fullName: 'Sami Jaber',
            role: 'MEMBER',
            sharesCount: 2,
            assignedTurnsCount: 1,
          },
        ],
        turns: [
          {
            turnNumber: 1,
            scheduledDate: new Date('2026-10-05T00:00:00.000Z'),
            ownerReserved: true,
            completedAt: null,
            memberId: ownerMemberId,
            memberName: 'Current User',
            memberRole: 'OWNER',
          },
          {
            turnNumber: 2,
            scheduledDate: new Date('2026-11-05T00:00:00.000Z'),
            ownerReserved: false,
            completedAt: null,
            memberId,
            memberName: 'Sami Jaber',
            memberRole: 'MEMBER',
          },
          {
            turnNumber: 3,
            scheduledDate: new Date('2026-12-05T00:00:00.000Z'),
            ownerReserved: false,
            completedAt: null,
            memberId: null,
            memberName: null,
            memberRole: null,
          },
        ],
      },
    });

    await expect(
      service.getManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        ownerId,
      ),
    ).resolves.toEqual({
      associationId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      displayId: 'DR-9921',
      status: 'OPEN_FOR_JOINING',
      totalShares: 3,
      startDate: '2026-10-05',
      receivingDay: 5,
      version: 4,
      permissions: {
        canManage: true,
        canManageSchedule: true,
        canEditSchedule: true,
      },
      turns: [
        {
          turnNumber: 1,
          scheduledDate: '2026-10-05',
          assignmentState: 'OWNER_RESERVED',
          timelineState: 'UPCOMING',
          memberId: ownerMemberId,
          memberName: 'Current User',
          memberInitials: 'CU',
          memberAvatarUrl: null,
          memberRole: 'OWNER',
        },
        {
          turnNumber: 2,
          scheduledDate: '2026-11-05',
          assignmentState: 'ASSIGNED',
          timelineState: 'UPCOMING',
          memberId,
          memberName: 'Sami Jaber',
          memberInitials: 'SJ',
          memberAvatarUrl: null,
          memberRole: 'MEMBER',
        },
        {
          turnNumber: 3,
          scheduledDate: '2026-12-05',
          assignmentState: 'UNASSIGNED',
          timelineState: 'UPCOMING',
          memberId: null,
          memberName: null,
          memberInitials: null,
          memberAvatarUrl: null,
          memberRole: null,
        },
      ],
      members: [
        {
          memberId: ownerMemberId,
          fullName: 'Current User',
          initials: 'CU',
          avatarUrl: null,
          role: 'OWNER',
          sharesCount: 1,
          assignedTurnsCount: 1,
        },
        {
          memberId,
          fullName: 'Sami Jaber',
          initials: 'SJ',
          avatarUrl: null,
          role: 'MEMBER',
          sharesCount: 2,
          assignedTurnsCount: 1,
        },
      ],
    });
  });

  it('maps a read-only schedule response for a member', async () => {
    repository.getManagementSchedule.mockResolvedValue({
      kind: 'LOADED',
      record: {
        associationId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        actorRole: 'MEMBER',
        displayId: 'DR-9921',
        status: 'OPEN_FOR_JOINING',
        totalShares: 2,
        startDate: new Date('2026-10-05T00:00:00.000Z'),
        ownerReceivingTurn: 1,
        version: 4,
        members: [
          {
            memberId: ownerMemberId,
            fullName: 'Current User',
            role: 'OWNER',
            sharesCount: 1,
            assignedTurnsCount: 1,
          },
          {
            memberId,
            fullName: 'Sami Jaber',
            role: 'MEMBER',
            sharesCount: 1,
            assignedTurnsCount: 0,
          },
        ],
        turns: [
          {
            turnNumber: 1,
            scheduledDate: new Date('2026-10-05T00:00:00.000Z'),
            ownerReserved: true,
            completedAt: null,
            memberId: ownerMemberId,
            memberName: 'Current User',
            memberRole: 'OWNER',
          },
          {
            turnNumber: 2,
            scheduledDate: new Date('2026-11-05T00:00:00.000Z'),
            ownerReserved: false,
            completedAt: null,
            memberId: null,
            memberName: null,
            memberRole: null,
          },
        ],
      },
    });

    const result = await service.getManagementSchedule(
      'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      memberId,
    );

    expect(result.permissions).toEqual({
      canManage: true,
      canManageSchedule: true,
      canEditSchedule: false,
    });
  });

  it('maps a missing Jam3ete to 404', async () => {
    repository.getManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_NOT_FOUND',
    });

    await expect(
      service.getManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        ownerId,
      ),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'ASSOCIATION_NOT_FOUND',
        errors: [],
      },
    });

    await expect(
      service.getManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        ownerId,
      ),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('blocks schedule read for a non-member', async () => {
    repository.getManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_SCHEDULE_FORBIDDEN',
    });

    await expect(
      service.getManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        '44444444-4444-4444-8444-444444444444',
      ),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('rejects an inconsistent persisted schedule', async () => {
    repository.getManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_SCHEDULE_INCONSISTENT',
    });

    await expect(
      service.getManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        ownerId,
      ),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('rejects malformed schedule input before repository mutation', async () => {
    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
            {
              turnNumber: 1,
              memberId,
            },
          ],
        },
        ownerId,
      ),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(repository.updateManagementSchedule).not.toHaveBeenCalled();
  });

  it('blocks schedule updates for a member', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN',
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
          ],
        },
        memberId,
      ),
    ).rejects.toBeInstanceOf(ForbiddenException);
  });

  it('returns the new authoritative version after save', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'UPDATED',
      associationId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      version: 2,
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
            {
              turnNumber: 2,
              memberId,
            },
          ],
        },
        ownerId,
      ),
    ).resolves.toEqual({
      associationId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      version: 2,
    });
  });

  it('maps stale schedule version to 409', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT',
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
          ],
        },
        ownerId,
      ),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT',
        errors: [],
      },
    });
  });

  it('protects the owner reserved turn', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'OWNER_RESERVED_TURN_REQUIRED',
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
          ],
        },
        ownerId,
      ),
    ).rejects.toBeInstanceOf(UnprocessableEntityException);
  });

  it('blocks assigning more turns than owned shares', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'MEMBER_TURN_CAPACITY_EXCEEDED',
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
            {
              turnNumber: 2,
              memberId,
            },
          ],
        },
        ownerId,
      ),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'MEMBER_TURN_CAPACITY_EXCEEDED',
        errors: [],
      },
    });
  });

  it('blocks schedule changes in a read-only lifecycle', async () => {
    repository.updateManagementSchedule.mockResolvedValue({
      kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
    });

    await expect(
      service.updateManagementSchedule(
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        {
          version: 1,
          assignments: [
            {
              turnNumber: 1,
              memberId: ownerMemberId,
            },
          ],
        },
        ownerId,
      ),
    ).rejects.toBeInstanceOf(UnprocessableEntityException);
  });
});
