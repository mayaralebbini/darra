import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';

import { AssociationMembersRepository } from './association-members.repository';
import { AssociationMembersService } from './association-members.service';

describe('AssociationMembersService', () => {
  let service: AssociationMembersService;

  let repository: {
    getManagementMembers: jest.Mock;
    updateMemberShares: jest.Mock;
    removeMember: jest.Mock;
  };

  beforeEach(() => {
    repository = {
      getManagementMembers: jest.fn(),
      updateMemberShares: jest.fn(),
      removeMember: jest.fn(),
    };

    service = new AssociationMembersService(
      repository as unknown as AssociationMembersRepository,
    );
  });

  describe('getManagementMembers', () => {
    it('returns the approved member directory with editable permissions', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'LOADED',
        record: {
          associationId: 'association-1',
          actorRole: 'OWNER',
          displayId: 'DR-9921',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          totalMembers: 2,
          totalShares: 5,
          filledShares: 3,
          availableShares: 2,
          members: [
            {
              memberId: 'owner-member-1',
              fullName: 'Current User',
              role: 'OWNER',
              sharesCount: 1,
              receivingTurns: [1],
            },
            {
              memberId: 'member-1',
              fullName: 'Rana Khalil',
              role: 'MEMBER',
              sharesCount: 2,
              receivingTurns: [2],
            },
          ],
        },
      });

      await expect(
        service.getManagementMembers('association-1', 'owner-user-1'),
      ).resolves.toEqual({
        associationId: 'association-1',
        displayId: 'DR-9921',
        status: 'OPEN_FOR_JOINING',
        totalMembers: 2,
        totalShares: 5,
        filledShares: 3,
        availableShares: 2,
        permissions: {
          canManage: true,
          canManageMembers: true,
          canInviteMembers: true,
        },
        members: [
          {
            memberId: 'owner-member-1',
            fullName: 'Current User',
            avatarUrl: null,
            initials: 'CU',
            role: 'OWNER',
            sharesCount: 1,
            receivingTurns: [1],
            contributionStatus: 'NOT_STARTED',
            permissions: {
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: false,
            },
          },
          {
            memberId: 'member-1',
            fullName: 'Rana Khalil',
            avatarUrl: null,
            initials: 'RK',
            role: 'MEMBER',
            sharesCount: 2,
            receivingTurns: [2],
            contributionStatus: 'NOT_STARTED',
            permissions: {
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: true,
            },
          },
        ],
      });

      expect(repository.getManagementMembers).toHaveBeenCalledWith({
        associationId: 'association-1',
        actorUserId: 'owner-user-1',
      });
    });

    it('returns the members view without mutation actions for a member', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'LOADED',
        record: {
          associationId: 'association-1',
          actorRole: 'MEMBER',
          displayId: 'DR-9921',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          totalMembers: 1,
          totalShares: 5,
          filledShares: 1,
          availableShares: 4,
          members: [
            {
              memberId: 'member-1',
              fullName: 'Rana Khalil',
              role: 'MEMBER',
              sharesCount: 1,
              receivingTurns: [2],
            },
          ],
        },
      });

      const result = await service.getManagementMembers(
        'association-1',
        'member-user-1',
      );

      expect(result.permissions).toEqual({
        canManage: true,
        canManageMembers: true,
        canInviteMembers: false,
      });

      expect(result.members[0].permissions).toEqual({
        canAdjustShares: false,
        canAssignTurns: false,
        canRemoveMember: false,
      });
    });

    it('does not allow invitations from the members view for a public Jam3ete', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'LOADED',
        record: {
          associationId: 'association-public',
          actorRole: 'OWNER',
          displayId: 'DR-PUBLIC',
          visibility: 'PUBLIC',
          status: 'OPEN_FOR_JOINING',
          totalMembers: 1,
          totalShares: 5,
          filledShares: 1,
          availableShares: 4,
          members: [
            {
              memberId: 'owner-member-1',
              fullName: 'Current User',
              role: 'OWNER',
              sharesCount: 1,
              receivingTurns: [1],
            },
          ],
        },
      });

      const result = await service.getManagementMembers(
        'association-public',
        'owner-user-1',
      );

      expect(result.permissions.canInviteMembers).toBe(false);
    });

    it('returns member actions as read-only after lifecycle begins', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'LOADED',
        record: {
          associationId: 'association-1',
          actorRole: 'OWNER',
          displayId: 'DR-9921',
          visibility: 'PRIVATE',
          status: 'ACTIVE',
          totalMembers: 2,
          totalShares: 5,
          filledShares: 3,
          availableShares: 2,
          members: [
            {
              memberId: 'owner-member-1',
              fullName: 'Owner User',
              role: 'OWNER',
              sharesCount: 1,
              receivingTurns: [1],
            },
            {
              memberId: 'member-1',
              fullName: 'Member User',
              role: 'MEMBER',
              sharesCount: 2,
              receivingTurns: [2, 3],
            },
          ],
        },
      });

      const result = await service.getManagementMembers(
        'association-1',
        'owner-user-1',
      );

      expect(result.permissions).toEqual({
        canManage: true,
        canManageMembers: true,
        canInviteMembers: false,
      });

      expect(result.members[0].permissions).toEqual({
        canAdjustShares: false,
        canAssignTurns: false,
        canRemoveMember: false,
      });

      expect(result.members[1].permissions).toEqual({
        canAdjustShares: false,
        canAssignTurns: false,
        canRemoveMember: false,
      });
    });

    it('throws ASSOCIATION_NOT_FOUND when the Jam3ete does not exist', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'ASSOCIATION_NOT_FOUND',
      });

      try {
        await service.getManagementMembers('association-1', 'owner-user-1');

        fail('Expected getManagementMembers to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(NotFoundException);
        expect((error as NotFoundException).getResponse()).toEqual({
          code: 'ASSOCIATION_NOT_FOUND',
          message: 'The Jam3ete could not be found.',
          errors: [],
        });
      }
    });

    it('throws ASSOCIATION_MEMBERS_FORBIDDEN for a non-member', async () => {
      repository.getManagementMembers.mockResolvedValue({
        kind: 'ASSOCIATION_MEMBERS_FORBIDDEN',
      });

      try {
        await service.getManagementMembers('association-1', 'stranger-user-1');

        fail('Expected getManagementMembers to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(ForbiddenException);
        expect((error as ForbiddenException).getResponse()).toEqual({
          code: 'ASSOCIATION_MEMBERS_FORBIDDEN',
          message: 'You are not authorized to manage members for this Jam3ete.',
          errors: [],
        });
      }
    });
  });

  describe('updateMemberShares', () => {
    it('rejects a non-integer share count before repository mutation', async () => {
      try {
        await service.updateMemberShares(
          'association-1',
          'member-1',
          {
            sharesCount: 1.5,
          },
          'owner-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(BadRequestException);
        expect((error as BadRequestException).getResponse()).toEqual({
          code: 'INVALID_MEMBER_SHARE_COUNT',
          message: 'The member share count is invalid.',
          errors: [],
        });
      }

      expect(repository.updateMemberShares).not.toHaveBeenCalled();
    });

    it('rejects a non-number share count before repository mutation', async () => {
      try {
        await service.updateMemberShares(
          'association-1',
          'member-1',
          {
            sharesCount: '2',
          },
          'owner-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(BadRequestException);
      }

      expect(repository.updateMemberShares).not.toHaveBeenCalled();
    });

    it('returns authoritative counts after a successful share update', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'UPDATED',
        associationId: 'association-1',
        associationStatus: 'OPEN_FOR_JOINING',
        member: {
          memberId: 'member-1',
          fullName: 'Rana Khalil',
          role: 'MEMBER',
          sharesCount: 2,
          receivingTurns: [3],
        },
        totalMembers: 5,
        totalShares: 10,
        filledShares: 8,
        availableShares: 2,
      });

      await expect(
        service.updateMemberShares(
          'association-1',
          'member-1',
          {
            sharesCount: 2,
          },
          'owner-user-1',
        ),
      ).resolves.toEqual({
        associationId: 'association-1',
        member: {
          memberId: 'member-1',
          fullName: 'Rana Khalil',
          avatarUrl: null,
          initials: 'RK',
          role: 'MEMBER',
          sharesCount: 2,
          receivingTurns: [3],
          contributionStatus: 'NOT_STARTED',
          permissions: {
            canAdjustShares: true,
            canAssignTurns: true,
            canRemoveMember: true,
          },
        },
        totalMembers: 5,
        totalShares: 10,
        filledShares: 8,
        availableShares: 2,
      });

      expect(repository.updateMemberShares).toHaveBeenCalledWith({
        associationId: 'association-1',
        memberId: 'member-1',
        actorUserId: 'owner-user-1',
        sharesCount: 2,
      });
    });

    it('throws ASSOCIATION_MEMBER_NOT_FOUND', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
      });

      await expect(
        service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 2 },
          'owner-user-1',
        ),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('throws MEMBER_SHARE_UPDATE_FORBIDDEN', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'MEMBER_SHARE_UPDATE_FORBIDDEN',
      });

      try {
        await service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 2 },
          'member-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(ForbiddenException);
        expect((error as ForbiddenException).getResponse()).toEqual({
          code: 'MEMBER_SHARE_UPDATE_FORBIDDEN',
          message: 'You cannot modify shares for this member.',
          errors: [],
        });
      }
    });

    it('throws INVALID_MEMBER_SHARE_COUNT from authoritative validation', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'INVALID_MEMBER_SHARE_COUNT',
      });

      await expect(
        service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 0 },
          'owner-user-1',
        ),
      ).rejects.toBeInstanceOf(BadRequestException);
    });

    it('throws OWNER_MINIMUM_SHARE_REQUIRED', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'OWNER_MINIMUM_SHARE_REQUIRED',
      });

      try {
        await service.updateMemberShares(
          'association-1',
          'owner-member-1',
          { sharesCount: 0 },
          'owner-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(UnprocessableEntityException);
        expect((error as UnprocessableEntityException).getResponse()).toEqual({
          code: 'OWNER_MINIMUM_SHARE_REQUIRED',
          message: 'The Jam3ete owner must keep at least one share.',
          errors: [],
        });
      }
    });

    it('throws INSUFFICIENT_SHARE_CAPACITY', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'INSUFFICIENT_SHARE_CAPACITY',
      });

      try {
        await service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 5 },
          'owner-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(UnprocessableEntityException);
        expect((error as UnprocessableEntityException).getResponse()).toEqual({
          code: 'INSUFFICIENT_SHARE_CAPACITY',
          message: 'Requested shares exceed the current available capacity.',
          errors: [],
        });
      }
    });

    it('throws ASSOCIATION_LIFECYCLE_READ_ONLY', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
      });

      await expect(
        service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 2 },
          'owner-user-1',
        ),
      ).rejects.toBeInstanceOf(UnprocessableEntityException);
    });

    it('throws MEMBER_SHARE_UPDATE_CONFLICT', async () => {
      repository.updateMemberShares.mockResolvedValue({
        kind: 'MEMBER_SHARE_UPDATE_CONFLICT',
      });

      try {
        await service.updateMemberShares(
          'association-1',
          'member-1',
          { sharesCount: 1 },
          'owner-user-1',
        );

        fail('Expected updateMemberShares to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(ConflictException);
        expect((error as ConflictException).getResponse()).toEqual({
          code: 'MEMBER_SHARE_UPDATE_CONFLICT',
          message:
            'The share update conflicts with the current member or receiving schedule state.',
          errors: [],
        });
      }
    });
  });

  describe('removeMember', () => {
    it('returns released shares and receiving turns after removal', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'REMOVED',
        associationId: 'association-1',
        removedMemberId: 'member-1',
        releasedShares: 2,
        releasedReceivingTurns: [3, 6],
        totalMembers: 4,
        totalShares: 10,
        filledShares: 6,
        availableShares: 4,
      });

      await expect(
        service.removeMember('association-1', 'member-1', 'owner-user-1'),
      ).resolves.toEqual({
        associationId: 'association-1',
        removedMemberId: 'member-1',
        releasedShares: 2,
        releasedReceivingTurns: [3, 6],
        totalMembers: 4,
        totalShares: 10,
        filledShares: 6,
        availableShares: 4,
      });

      expect(repository.removeMember).toHaveBeenCalledWith({
        associationId: 'association-1',
        memberId: 'member-1',
        actorUserId: 'owner-user-1',
      });
    });

    it('throws ASSOCIATION_MEMBER_NOT_FOUND', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'ASSOCIATION_MEMBER_NOT_FOUND',
      });

      await expect(
        service.removeMember('association-1', 'member-1', 'owner-user-1'),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('throws MEMBER_REMOVAL_FORBIDDEN', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'MEMBER_REMOVAL_FORBIDDEN',
      });

      try {
        await service.removeMember(
          'association-1',
          'member-1',
          'member-user-1',
        );

        fail('Expected removeMember to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(ForbiddenException);
        expect((error as ForbiddenException).getResponse()).toEqual({
          code: 'MEMBER_REMOVAL_FORBIDDEN',
          message: 'You cannot remove this Jam3ete member.',
          errors: [],
        });
      }
    });

    it('throws OWNER_REMOVAL_FORBIDDEN', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'OWNER_REMOVAL_FORBIDDEN',
      });

      try {
        await service.removeMember(
          'association-1',
          'owner-member-1',
          'owner-user-1',
        );

        fail('Expected removeMember to throw.');
      } catch (error) {
        expect(error).toBeInstanceOf(ForbiddenException);
        expect((error as ForbiddenException).getResponse()).toEqual({
          code: 'OWNER_REMOVAL_FORBIDDEN',
          message: 'The Jam3ete owner cannot be removed.',
          errors: [],
        });
      }
    });

    it('throws ASSOCIATION_LIFECYCLE_READ_ONLY', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'ASSOCIATION_LIFECYCLE_READ_ONLY',
      });

      await expect(
        service.removeMember('association-1', 'member-1', 'owner-user-1'),
      ).rejects.toBeInstanceOf(UnprocessableEntityException);
    });

    it('throws MEMBER_REMOVAL_CONFLICT', async () => {
      repository.removeMember.mockResolvedValue({
        kind: 'MEMBER_REMOVAL_CONFLICT',
      });

      await expect(
        service.removeMember('association-1', 'member-1', 'owner-user-1'),
      ).rejects.toBeInstanceOf(ConflictException);
    });
  });
});
