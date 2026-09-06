import { Test } from '@nestjs/testing';

import {
  AssociationInvitationsRepository,
  type ManagementInvitationsRecord,
  type ReceivedAssociationInvitationRecord,
} from './association-invitations.repository';
import { AssociationInvitationsService } from './association-invitations.service';
import { CreateAssociationInvitationDto } from './dto/create-association-invitation.dto';

describe('AssociationInvitationsService', () => {
  let service: AssociationInvitationsService;

  let repository: jest.Mocked<
    Pick<
      AssociationInvitationsRepository,
      | 'findManagementInvitations'
      | 'findReceivedInvitations'
      | 'sendInvitation'
      | 'acceptInvitation'
      | 'declineInvitation'
      | 'cancelInvitation'
    >
  >;

  const associationId = '11111111-1111-4111-8111-111111111111';

  const ownerId = '22222222-2222-4222-8222-222222222222';

  const invitedUserId = '33333333-3333-4333-8333-333333333333';

  const invitationId = '44444444-4444-4444-8444-444444444444';

  const memberId = '55555555-5555-4555-8555-555555555555';

  const sentAt = new Date('2026-08-28T00:30:00.000Z');

  function createDto(
    overrides: Partial<CreateAssociationInvitationDto> = {},
  ): CreateAssociationInvitationDto {
    return Object.assign(new CreateAssociationInvitationDto(), {
      username: 'farah.nasser',
      requestedShares: 2,
      ...overrides,
    });
  }

  function managementRecord(
    overrides: Partial<ManagementInvitationsRecord> = {},
  ): ManagementInvitationsRecord {
    return {
      association: {
        id: associationId,
        displayId: 'DR-6001',
        ownerId,
        name: 'Family Circle',
        visibility: 'PUBLIC',
        status: 'OPEN_FOR_JOINING',
        totalShares: 5,
      },

      filledShares: 1,
      availableShares: 4,
      joinCode: null,

      invitations: [
        {
          id: invitationId,
          invitedUserId,
          requestedShares: 2,
          status: 'PENDING',
          sentAt,
          invitedUser: {
            id: invitedUserId,
            username: 'farah.nasser',
            fullName: 'Farah Nasser',
          },
        },
      ],

      ...overrides,
    };
  }

  function receivedRecord(
    overrides: Partial<ReceivedAssociationInvitationRecord> = {},
  ): ReceivedAssociationInvitationRecord {
    return {
      id: invitationId,
      associationId,
      displayId: 'DR-6001',
      associationName: 'Family Circle',
      inviterFullName: 'Omar Khaled',
      requestedShares: 2,
      monthlyContribution: '100.00',
      totalShares: 5,
      filledShares: 1,
      availableShares: 4,
      plannedStartDate: '2026-12-01',
      sentAt,
      expiresAt: null,
      status: 'PENDING',
      alreadyMember: false,
      associationStatus: 'OPEN_FOR_JOINING',
      ...overrides,
    };
  }

  beforeEach(async () => {
    repository = {
      findManagementInvitations: jest.fn(),
      findReceivedInvitations: jest.fn(),
      sendInvitation: jest.fn(),
      acceptInvitation: jest.fn(),
      declineInvitation: jest.fn(),
      cancelInvitation: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        AssociationInvitationsService,
        {
          provide: AssociationInvitationsRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(AssociationInvitationsService);
  });

  // ============================================================
  // OWNER MANAGEMENT
  // ============================================================

  it('maps the public owner invitation management view', async () => {
    repository.findManagementInvitations.mockResolvedValue(managementRecord());

    await expect(
      service.getManagementInvitations(associationId, ownerId),
    ).resolves.toEqual({
      associationId,
      displayId: 'DR-6001',
      name: 'Family Circle',
      visibility: 'PUBLIC',
      status: 'OPEN_FOR_JOINING',

      totalShares: 5,
      filledShares: 1,
      availableShares: 4,

      permissions: {
        canManage: true,
        canInviteMembers: false,
      },

      privateAccess: null,

      invitations: [
        {
          invitationId,
          userId: invitedUserId,
          username: 'farah.nasser',
          fullName: 'Farah Nasser',
          initials: 'FN',
          requestedShares: 2,
          sentAt: sentAt.toISOString(),
          status: 'PENDING',
        },
      ],
    });
  });

  it('returns usable private Join Code controls for a private Jam3ete', async () => {
    repository.findManagementInvitations.mockResolvedValue(
      managementRecord({
        association: {
          id: associationId,
          displayId: 'DR-6002',
          ownerId,
          name: 'Private Circle',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          totalShares: 5,
        },

        joinCode: {
          code: 'ABC123',
          usedAt: null,
          expiresAt: null,
        },
      }),
    );

    await expect(
      service.getManagementInvitations(associationId, ownerId),
    ).resolves.toMatchObject({
      visibility: 'PRIVATE',

      privateAccess: {
        joinCode: 'ABC123',
        canCopyCode: true,
        canShareCode: true,
      },
    });
  });

  it('disables private Join Code controls when the code has already been used', async () => {
    repository.findManagementInvitations.mockResolvedValue(
      managementRecord({
        association: {
          id: associationId,
          displayId: 'DR-6003',
          ownerId,
          name: 'Private Circle',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          totalShares: 5,
        },

        joinCode: {
          code: 'ABC123',
          usedAt: new Date('2026-08-27T23:00:00.000Z'),
          expiresAt: null,
        },
      }),
    );

    await expect(
      service.getManagementInvitations(associationId, ownerId),
    ).resolves.toMatchObject({
      privateAccess: {
        joinCode: 'ABC123',
        canCopyCode: false,
        canShareCode: false,
      },
    });
  });

  it('returns 404 when the managed Jam3ete does not exist', async () => {
    repository.findManagementInvitations.mockResolvedValue(null);

    await expect(
      service.getManagementInvitations(associationId, ownerId),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'ASSOCIATION_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('blocks a non-owner from invitation management', async () => {
    repository.findManagementInvitations.mockResolvedValue(managementRecord());

    await expect(
      service.getManagementInvitations(associationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'ASSOCIATION_MANAGEMENT_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('disables invitation management outside the eligible lifecycle', async () => {
    repository.findManagementInvitations.mockResolvedValue(
      managementRecord({
        association: {
          id: associationId,
          displayId: 'DR-6001',
          ownerId,
          name: 'Family Circle',
          visibility: 'PUBLIC',
          status: 'ACTIVE',
          totalShares: 5,
        },
      }),
    );

    await expect(
      service.getManagementInvitations(associationId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_MANAGEMENT_DISABLED',
        errors: [],
      },
    });
  });

  // ============================================================
  // RECEIVED INVITATIONS
  // ============================================================

  it('maps an actionable received pending invitation', async () => {
    repository.findReceivedInvitations.mockResolvedValue([receivedRecord()]);

    await expect(
      service.getReceivedInvitations(invitedUserId),
    ).resolves.toEqual({
      invitations: [
        {
          invitationId,
          associationId,
          displayId: 'DR-6001',
          associationName: 'Family Circle',

          inviter: {
            fullName: 'Omar Khaled',
            initials: 'OK',
          },

          requestedShares: 2,
          monthlyContribution: 100,

          totalShares: 5,
          filledShares: 1,
          availableShares: 4,

          plannedStartDate: '2026-12-01',

          sentAt: sentAt.toISOString(),
          expiresAt: null,

          status: 'PENDING',
          alreadyMember: false,

          permissions: {
            canViewDetails: true,
            canAccept: true,
            canDecline: true,
          },
        },
      ],
    });
  });

  it('returns an empty received invitation list', async () => {
    repository.findReceivedInvitations.mockResolvedValue([]);

    await expect(
      service.getReceivedInvitations(invitedUserId),
    ).resolves.toEqual({
      invitations: [],
    });
  });

  it('exposes an expired pending invitation as EXPIRED and non-actionable', async () => {
    repository.findReceivedInvitations.mockResolvedValue([
      receivedRecord({
        expiresAt: new Date('2020-01-01T00:00:00.000Z'),
      }),
    ]);

    const result = await service.getReceivedInvitations(invitedUserId);

    expect(result.invitations[0]).toMatchObject({
      status: 'EXPIRED',

      permissions: {
        canViewDetails: false,
        canAccept: false,
        canDecline: false,
      },
    });
  });

  it('disables acceptance when current capacity is insufficient while keeping decline available', async () => {
    repository.findReceivedInvitations.mockResolvedValue([
      receivedRecord({
        requestedShares: 3,
        availableShares: 2,
      }),
    ]);

    const result = await service.getReceivedInvitations(invitedUserId);

    expect(result.invitations[0].permissions).toEqual({
      canViewDetails: true,
      canAccept: false,
      canDecline: true,
    });
  });

  it('disables acceptance outside OPEN_FOR_JOINING while keeping decline available', async () => {
    repository.findReceivedInvitations.mockResolvedValue([
      receivedRecord({
        associationStatus: 'ACTIVE',
      }),
    ]);

    const result = await service.getReceivedInvitations(invitedUserId);

    expect(result.invitations[0].permissions).toEqual({
      canViewDetails: true,
      canAccept: false,
      canDecline: true,
    });
  });

  it('disables response actions when the invitee is already an active member', async () => {
    repository.findReceivedInvitations.mockResolvedValue([
      receivedRecord({
        alreadyMember: true,
      }),
    ]);

    const result = await service.getReceivedInvitations(invitedUserId);

    expect(result.invitations[0].permissions).toEqual({
      canViewDetails: true,
      canAccept: false,
      canDecline: false,
    });
  });

  // ============================================================
  // SEND INVITATION
  // ============================================================

  it('normalizes username and maps a successful invitation', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'SENT',
      associationId,
      availableShares: 4,

      invitation: {
        id: invitationId,
        invitedUserId,
        username: 'farah.nasser',
        fullName: 'Farah Nasser',
        requestedShares: 2,
        sentAt,
        status: 'PENDING',
      },
    });

    await expect(
      service.sendInvitation(
        associationId,
        ownerId,
        createDto({
          username: '  @farah.nasser  ',
        }),
      ),
    ).resolves.toEqual({
      associationId,
      availableShares: 4,

      invitation: {
        invitationId,
        userId: invitedUserId,
        username: 'farah.nasser',
        fullName: 'Farah Nasser',
        initials: 'FN',
        requestedShares: 2,
        sentAt: sentAt.toISOString(),
        status: 'PENDING',
      },
    });

    expect(repository.sendInvitation).toHaveBeenCalledWith({
      associationId,
      inviterId: ownerId,
      username: 'farah.nasser',
      requestedShares: 2,
    });
  });

  it('returns 404 when the invited username does not exist', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'INVITED_USER_NOT_FOUND',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'INVITED_USER_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('prevents inviting an existing active member', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'USER_ALREADY_ASSOCIATION_MEMBER',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'USER_ALREADY_ASSOCIATION_MEMBER',
        errors: [],
      },
    });
  });

  it('prevents duplicate pending invitations', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'DUPLICATE_PENDING_INVITATION',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'DUPLICATE_PENDING_INVITATION',
        errors: [],
      },
    });
  });

  it('maps insufficient invitation capacity to 422', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'INSUFFICIENT_SHARE_CAPACITY',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'INSUFFICIENT_SHARE_CAPACITY',
        errors: [],
      },
    });
  });

  it('blocks invitation creation by a non-owner', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'INVITATION_CREATION_FORBIDDEN',
    });

    await expect(
      service.sendInvitation(associationId, invitedUserId, createDto()),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'INVITATION_CREATION_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('blocks invitation creation for a public Jam3ete', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_INVITATIONS_PRIVATE_ONLY',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_INVITATIONS_PRIVATE_ONLY',
        errors: [],
      },
    });
  });

  it('blocks invitation creation outside the eligible lifecycle', async () => {
    repository.sendInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
    });

    await expect(
      service.sendInvitation(associationId, ownerId, createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        errors: [],
      },
    });
  });

  it('rejects invalid invitation input before calling the repository', async () => {
    await expect(
      service.sendInvitation(
        associationId,
        ownerId,
        createDto({
          username: '   @   ',
          requestedShares: 0,
        }),
      ),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_INVITATION_REQUEST',
        errors: [],
      },
    });

    expect(repository.sendInvitation).not.toHaveBeenCalled();
  });

  // ============================================================
  // ACCEPT INVITATION
  // ============================================================

  it('maps a successful invitation acceptance', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'ACCEPTED',
      associationId,
      invitationId,
      memberId,
      requestedShares: 2,
      totalShares: 5,
      filledShares: 3,
      availableShares: 2,
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).resolves.toEqual({
      associationId,
      invitationId,
      invitationStatus: 'ACCEPTED',

      member: {
        memberId,
        role: 'MEMBER',
        sharesCount: 2,
        receivingTurns: [],
      },

      totalShares: 5,
      filledShares: 3,
      availableShares: 2,
    });

    expect(repository.acceptInvitation).toHaveBeenCalledWith({
      invitationId,
      actorUserId: invitedUserId,
    });
  });

  it('returns 404 when accepting an unknown invitation', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'ASSOCIATION_INVITATION_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('blocks invitation acceptance by another user', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'INVITATION_RESPONSE_FORBIDDEN',
    });

    await expect(
      service.acceptInvitation(invitationId, ownerId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'INVITATION_RESPONSE_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('rejects acceptance after invitation processing', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'INVITATION_ALREADY_PROCESSED',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INVITATION_ALREADY_PROCESSED',
        errors: [],
      },
    });
  });

  it('rejects an expired invitation acceptance', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'INVITATION_EXPIRED',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INVITATION_EXPIRED',
        errors: [],
      },
    });
  });

  it('rejects acceptance when the invitee is already a member', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'USER_ALREADY_ASSOCIATION_MEMBER',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'USER_ALREADY_ASSOCIATION_MEMBER',
        errors: [],
      },
    });
  });

  it('maps acceptance capacity races to 409', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'INSUFFICIENT_SHARE_CAPACITY',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INSUFFICIENT_SHARE_CAPACITY',
        errors: [],
      },
    });
  });

  it('blocks acceptance outside the eligible lifecycle', async () => {
    repository.acceptInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
    });

    await expect(
      service.acceptInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        errors: [],
      },
    });
  });

  // ============================================================
  // DECLINE INVITATION
  // ============================================================

  it('maps a successful invitation decline', async () => {
    repository.declineInvitation.mockResolvedValue({
      kind: 'DECLINED',
      associationId,
      invitationId,
      filledShares: 1,
      availableShares: 4,
    });

    await expect(
      service.declineInvitation(invitationId, invitedUserId),
    ).resolves.toEqual({
      associationId,
      invitationId,
      invitationStatus: 'DECLINED',
      filledShares: 1,
      availableShares: 4,
    });

    expect(repository.declineInvitation).toHaveBeenCalledWith({
      invitationId,
      actorUserId: invitedUserId,
    });
  });

  it('returns 404 when declining an unknown invitation', async () => {
    repository.declineInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
    });

    await expect(
      service.declineInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'ASSOCIATION_INVITATION_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('blocks invitation decline by another user', async () => {
    repository.declineInvitation.mockResolvedValue({
      kind: 'INVITATION_RESPONSE_FORBIDDEN',
    });

    await expect(
      service.declineInvitation(invitationId, ownerId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'INVITATION_RESPONSE_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('rejects decline after invitation processing', async () => {
    repository.declineInvitation.mockResolvedValue({
      kind: 'INVITATION_ALREADY_PROCESSED',
    });

    await expect(
      service.declineInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INVITATION_ALREADY_PROCESSED',
        errors: [],
      },
    });
  });

  it('rejects decline of an expired invitation', async () => {
    repository.declineInvitation.mockResolvedValue({
      kind: 'INVITATION_EXPIRED',
    });

    await expect(
      service.declineInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INVITATION_EXPIRED',
        errors: [],
      },
    });
  });

  // ============================================================
  // OWNER CANCELLATION
  // ============================================================

  it('maps successful owner cancellation', async () => {
    repository.cancelInvitation.mockResolvedValue({
      kind: 'CANCELLED',
      associationId,
      invitationId,
      availableShares: 4,
      cancelledAt: new Date('2026-08-28T00:45:00.000Z'),
    });

    await expect(
      service.cancelInvitation(invitationId, ownerId),
    ).resolves.toEqual({
      associationId,
      invitationId,
      status: 'CANCELLED',
      availableShares: 4,
    });

    expect(repository.cancelInvitation).toHaveBeenCalledWith({
      invitationId,
      actorUserId: ownerId,
    });
  });

  it('returns 404 when cancelling an unknown invitation', async () => {
    repository.cancelInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_INVITATION_NOT_FOUND',
    });

    await expect(
      service.cancelInvitation(invitationId, ownerId),
    ).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'ASSOCIATION_INVITATION_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('blocks cancellation by a non-owner', async () => {
    repository.cancelInvitation.mockResolvedValue({
      kind: 'INVITATION_CANCELLATION_FORBIDDEN',
    });

    await expect(
      service.cancelInvitation(invitationId, invitedUserId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'INVITATION_CANCELLATION_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('rejects cancellation after invitation processing', async () => {
    repository.cancelInvitation.mockResolvedValue({
      kind: 'INVITATION_ALREADY_PROCESSED',
    });

    await expect(
      service.cancelInvitation(invitationId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INVITATION_ALREADY_PROCESSED',
        errors: [],
      },
    });
  });

  it('blocks cancellation when the Jam3ete lifecycle is no longer eligible', async () => {
    repository.cancelInvitation.mockResolvedValue({
      kind: 'ASSOCIATION_LIFECYCLE_CONFLICT',
    });

    await expect(
      service.cancelInvitation(invitationId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'ASSOCIATION_LIFECYCLE_CONFLICT',
        errors: [],
      },
    });
  });
});
