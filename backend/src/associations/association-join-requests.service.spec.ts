import { Test } from '@nestjs/testing';

import { AssociationJoinRequestsRepository } from './association-join-requests.repository';
import { AssociationJoinRequestsService } from './association-join-requests.service';
import { CreateJoinRequestDto } from './dto/create-join-request.dto';

type ManagementResult = Awaited<
  ReturnType<AssociationJoinRequestsRepository['findManagementJoinRequests']>
>;

describe('AssociationJoinRequestsService', () => {
  let service: AssociationJoinRequestsService;

  let repository: jest.Mocked<
    Pick<
      AssociationJoinRequestsRepository,
      | 'submitJoinRequest'
      | 'cancelJoinRequest'
      | 'findManagementJoinRequests'
      | 'approveJoinRequest'
      | 'rejectJoinRequest'
    >
  >;

  const associationId = '11111111-1111-4111-8111-111111111111';

  const requestId = '22222222-2222-4222-8222-222222222222';

  const applicantId = '33333333-3333-4333-8333-333333333333';

  const ownerId = '44444444-4444-4444-8444-444444444444';

  const memberId = '55555555-5555-4555-8555-555555555555';

  const createdAt = new Date('2026-08-27T18:00:00.000Z');

  function createDto(
    overrides: Partial<CreateJoinRequestDto> = {},
  ): CreateJoinRequestDto {
    return Object.assign(new CreateJoinRequestDto(), {
      requestedShares: 2,
      ...overrides,
    });
  }

  function managementResult(value: unknown): ManagementResult {
    return value as ManagementResult;
  }

  beforeEach(async () => {
    repository = {
      submitJoinRequest: jest.fn(),
      cancelJoinRequest: jest.fn(),
      findManagementJoinRequests: jest.fn(),
      approveJoinRequest: jest.fn(),
      rejectJoinRequest: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        AssociationJoinRequestsService,
        {
          provide: AssociationJoinRequestsRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(AssociationJoinRequestsService);
  });

  it('maps a public join request creation result', async () => {
    repository.submitJoinRequest.mockResolvedValue({
      kind: 'CREATED',
      request: {
        id: requestId,
        associationId,
        source: 'PUBLIC_LISTING',
        requestedShares: 2,
        status: 'PENDING',
        createdAt,
      },
    });

    await expect(
      service.submitJoinRequest(associationId, applicantId, createDto()),
    ).resolves.toEqual({
      associationId,
      requestId,
      requestStatus: 'PENDING',
      source: 'PUBLIC',
      requestedShares: 2,
      requestedAt: createdAt.toISOString(),
    });

    expect(repository.submitJoinRequest).toHaveBeenCalledWith({
      associationId,
      applicantId,
      requestedShares: 2,
      joinCode: null,
    });
  });

  it('passes a private join code to the repository', async () => {
    repository.submitJoinRequest.mockResolvedValue({
      kind: 'CREATED',
      request: {
        id: requestId,
        associationId,
        source: 'PRIVATE_CODE',
        requestedShares: 1,
        status: 'PENDING',
        createdAt,
      },
    });

    await expect(
      service.submitJoinRequest(
        associationId,
        applicantId,
        createDto({
          requestedShares: 1,
          joinCode: 'ABC123',
        }),
      ),
    ).resolves.toMatchObject({
      source: 'PRIVATE_CODE',
      requestedShares: 1,
    });

    expect(repository.submitJoinRequest).toHaveBeenCalledWith({
      associationId,
      applicantId,
      requestedShares: 1,
      joinCode: 'ABC123',
    });
  });

  it('maps insufficient submission capacity to 422', async () => {
    repository.submitJoinRequest.mockResolvedValue({
      kind: 'INSUFFICIENT_SHARE_CAPACITY',
    });

    await expect(
      service.submitJoinRequest(associationId, applicantId, createDto()),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'INSUFFICIENT_SHARE_CAPACITY',
        errors: [],
      },
    });
  });

  it('requires a join code for private submission', async () => {
    repository.submitJoinRequest.mockResolvedValue({
      kind: 'JOIN_CODE_REQUIRED',
    });

    await expect(
      service.submitJoinRequest(associationId, applicantId, createDto()),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'JOIN_CODE_REQUIRED',
        errors: [],
      },
    });
  });

  it('rejects duplicate pending requests', async () => {
    repository.submitJoinRequest.mockResolvedValue({
      kind: 'DUPLICATE_PENDING_REQUEST',
    });

    await expect(
      service.submitJoinRequest(associationId, applicantId, createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'JOIN_REQUEST_ALREADY_PENDING',
        errors: [],
      },
    });
  });

  it('maps successful cancellation', async () => {
    const cancelledAt = new Date('2026-08-27T18:30:00.000Z');

    repository.cancelJoinRequest.mockResolvedValue({
      kind: 'CANCELLED',
      request: {
        id: requestId,
        associationId,
        status: 'CANCELLED',
        cancelledAt,
      },
    });

    await expect(
      service.cancelJoinRequest(requestId, applicantId),
    ).resolves.toEqual({
      associationId,
      requestId,
      requestStatus: 'CANCELLED',
      cancelledAt: cancelledAt.toISOString(),
    });
  });

  it('prevents another user from cancelling a request', async () => {
    repository.cancelJoinRequest.mockResolvedValue({
      kind: 'JOIN_REQUEST_CANCEL_FORBIDDEN',
    });

    await expect(
      service.cancelJoinRequest(requestId, applicantId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'JOIN_REQUEST_CANCEL_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('rejects cancellation after request processing', async () => {
    repository.cancelJoinRequest.mockResolvedValue({
      kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
    });

    await expect(
      service.cancelJoinRequest(requestId, applicantId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'JOIN_REQUEST_ALREADY_PROCESSED',
        errors: [],
      },
    });
  });

  it('maps the owner pending-request management view', async () => {
    repository.findManagementJoinRequests.mockResolvedValue(
      managementResult({
        id: associationId,
        displayId: 'DR-6001',
        ownerId,
        name: 'Family Circle',
        status: 'OPEN_FOR_JOINING',
        totalShares: 5,

        shares: [
          {
            memberId: ownerId,
            status: 'ACTIVE',
          },
          {
            memberId,
            status: 'WITHDRAWN',
          },
          {
            memberId: null,
            status: 'AVAILABLE',
          },
          {
            memberId: null,
            status: 'AVAILABLE',
          },
          {
            memberId: null,
            status: 'AVAILABLE',
          },
        ],

        joinRequests: [
          {
            id: requestId,
            applicantId,
            source: 'PUBLIC_LISTING',
            requestedShares: 2,
            status: 'PENDING',
            createdAt,
            applicant: {
              username: 'farah.nasser',
              fullName: 'Farah Nasser',
            },
          },
        ],
      }),
    );

    await expect(
      service.getManagementJoinRequests(associationId, ownerId),
    ).resolves.toEqual({
      associationId,
      displayId: 'DR-6001',
      name: 'Family Circle',
      status: 'OPEN_FOR_JOINING',
      totalShares: 5,
      filledShares: 1,
      availableShares: 4,
      pendingRequestsCount: 1,

      permissions: {
        canManage: true,
        canReviewJoinRequests: true,
      },

      requests: [
        {
          requestId,
          userId: applicantId,
          username: 'farah.nasser',
          fullName: 'Farah Nasser',
          initials: 'FN',
          source: 'PUBLIC',
          requestedShares: 2,
          requestedAt: createdAt.toISOString(),
          status: 'PENDING',
        },
      ],
    });
  });

  it('blocks a non-owner from join-request management', async () => {
    repository.findManagementJoinRequests.mockResolvedValue(
      managementResult({
        id: associationId,
        displayId: 'DR-6001',
        ownerId,
        name: 'Family Circle',
        status: 'OPEN_FOR_JOINING',
        totalShares: 4,
        shares: [],
        joinRequests: [],
      }),
    );

    await expect(
      service.getManagementJoinRequests(associationId, applicantId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'JOIN_REQUESTS_MANAGEMENT_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('disables management outside the eligible lifecycle', async () => {
    repository.findManagementJoinRequests.mockResolvedValue(
      managementResult({
        id: associationId,
        displayId: 'DR-6001',
        ownerId,
        name: 'Family Circle',
        status: 'ACTIVE',
        totalShares: 4,
        shares: [],
        joinRequests: [],
      }),
    );

    await expect(
      service.getManagementJoinRequests(associationId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'JOIN_REQUESTS_MANAGEMENT_DISABLED',
        errors: [],
      },
    });
  });

  it('maps a successful approval response', async () => {
    repository.approveJoinRequest.mockResolvedValue({
      kind: 'APPROVED',
      associationId,
      requestId,
      member: {
        memberId,
        userId: applicantId,
        fullName: 'Farah Nasser',
        sharesCount: 2,
      },
      totalShares: 5,
      filledShares: 3,
      availableShares: 2,
      pendingRequestsCount: 1,
    });

    await expect(
      service.approveJoinRequest(requestId, ownerId),
    ).resolves.toEqual({
      associationId,
      requestId,
      requestStatus: 'APPROVED',

      member: {
        memberId,
        userId: applicantId,
        fullName: 'Farah Nasser',
        initials: 'FN',
        role: 'MEMBER',
        sharesCount: 2,
        receivingTurns: [],
      },

      totalShares: 5,
      filledShares: 3,
      availableShares: 2,
      pendingRequestsCount: 1,
    });
  });

  it('maps approval capacity races to 409', async () => {
    repository.approveJoinRequest.mockResolvedValue({
      kind: 'INSUFFICIENT_SHARE_CAPACITY',
    });

    await expect(
      service.approveJoinRequest(requestId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'INSUFFICIENT_SHARE_CAPACITY',
        errors: [],
      },
    });
  });

  it('blocks a non-owner approval', async () => {
    repository.approveJoinRequest.mockResolvedValue({
      kind: 'JOIN_REQUEST_APPROVAL_FORBIDDEN',
    });

    await expect(
      service.approveJoinRequest(requestId, applicantId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'JOIN_REQUEST_APPROVAL_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('maps a successful rejection without membership data', async () => {
    repository.rejectJoinRequest.mockResolvedValue({
      kind: 'REJECTED',
      associationId,
      requestId,
      filledShares: 2,
      availableShares: 3,
      pendingRequestsCount: 1,
    });

    await expect(
      service.rejectJoinRequest(requestId, ownerId),
    ).resolves.toEqual({
      associationId,
      requestId,
      requestStatus: 'REJECTED',
      filledShares: 2,
      availableShares: 3,
      pendingRequestsCount: 1,
    });
  });

  it('blocks a non-owner rejection', async () => {
    repository.rejectJoinRequest.mockResolvedValue({
      kind: 'JOIN_REQUEST_REJECTION_FORBIDDEN',
    });

    await expect(
      service.rejectJoinRequest(requestId, applicantId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'JOIN_REQUEST_REJECTION_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('rejects approval of an already processed request', async () => {
    repository.approveJoinRequest.mockResolvedValue({
      kind: 'JOIN_REQUEST_ALREADY_PROCESSED',
    });

    await expect(
      service.approveJoinRequest(requestId, ownerId),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'JOIN_REQUEST_ALREADY_PROCESSED',
        errors: [],
      },
    });
  });
});
