import { randomUUID } from 'node:crypto';

import { Test } from '@nestjs/testing';

import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';

type PublicAssociationRows = Awaited<
  ReturnType<AssociationsRepository['findPublicAssociations']>
>;

type AssociationDetails = Awaited<
  ReturnType<AssociationsRepository['findAssociationDetails']>
>;

type JoinCodeDetails = Awaited<
  ReturnType<AssociationsRepository['findJoinCode']>
>;

describe('AssociationsService batch 6A', () => {
  let service: AssociationsService;

  let repository: jest.Mocked<
    Pick<
      AssociationsRepository,
      'findPublicAssociations' | 'findAssociationDetails' | 'findJoinCode'
    >
  >;

  const ownerId = randomUUID();
  const userId = randomUUID();
  const associationId = randomUUID();
  const memberId = randomUUID();
  const now = new Date();

  const decimal = (value: string) => ({
    toString: () => value,
  });

  function publicRows(value: unknown): PublicAssociationRows {
    return value as PublicAssociationRows;
  }

  function associationDetails(value: unknown): AssociationDetails {
    return value as AssociationDetails;
  }

  function joinCodeDetails(value: unknown): JoinCodeDetails {
    return value as JoinCodeDetails;
  }

  function baseAssociationDetails(overrides: Record<string, unknown> = {}) {
    return {
      id: associationId,
      displayId: 'DR-6001',
      ownerId,
      name: 'Batch Six Jam3ete',
      visibility: 'PUBLIC',
      status: 'OPEN_FOR_JOINING',
      monthlyReceivingAmount: decimal('1000'),
      monthlyContributionPerShare: decimal('250'),
      totalShares: 4,
      startDate: new Date('2026-10-01T00:00:00.000Z'),
      ownerReceivingTurn: 1,
      description: 'Synthetic Jam3ete for tests.',
      conditions: 'Synthetic conditions.',
      scheduleVersion: 1,
      createdAt: now,
      updatedAt: now,
      _count: {
        members: 1,
      },
      owner: {
        id: ownerId,
        fullName: 'Synthetic Owner',
      },
      members: [],
      shares: [
        {
          id: randomUUID(),
          memberId: null,
          status: 'AVAILABLE',
        },
        {
          id: randomUUID(),
          memberId: null,
          status: 'AVAILABLE',
        },
        {
          id: randomUUID(),
          memberId: null,
          status: 'AVAILABLE',
        },
        {
          id: randomUUID(),
          memberId: null,
          status: 'AVAILABLE',
        },
      ],
      joinRequests: [],
      invitations: [],
      ...overrides,
    };
  }

  beforeEach(async () => {
    repository = {
      findPublicAssociations: jest.fn(),
      findAssociationDetails: jest.fn(),
      findJoinCode: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        AssociationsService,
        {
          provide: AssociationsRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(AssociationsService);
  });

  it('projects public associations with authoritative capacity', async () => {
    repository.findPublicAssociations.mockResolvedValue(
      publicRows([
        {
          id: associationId,
          name: 'Public Circle',
          visibility: 'PUBLIC',
          status: 'OPEN_FOR_JOINING',
          monthlyContributionPerShare: decimal('125'),
          totalShares: 5,
          startDate: new Date('2026-10-05T00:00:00.000Z'),
          owner: {
            fullName: 'Synthetic Owner',
          },
          shares: [
            {
              memberId: memberId,
              status: 'ACTIVE',
            },
            {
              memberId,
              status: 'WITHDRAWN',
            },
            {
              memberId,
              status: 'COMPLETED',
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
        },
      ]),
    );

    await expect(service.getPublicAssociations()).resolves.toEqual({
      associations: [
        {
          id: associationId,
          name: 'Public Circle',
          ownerName: 'Synthetic Owner',
          visibility: 'PUBLIC',
          status: 'OPEN_FOR_JOINING',
          monthlyContribution: 125,
          startDate: new Date('2026-10-05T00:00:00.000Z'),
          totalShares: 5,
          filledShares: 2,
          availableShares: 3,
        },
      ],
    });
  });

  it('allows a public guest and returns backend-calculated join permissions', async () => {
    repository.findAssociationDetails.mockResolvedValue(
      associationDetails(baseAssociationDetails()),
    );

    const result = await service.getAssociationDetails(associationId, userId);

    expect(result.relationship).toBe('GUEST');
    expect(result.filledShares).toBe(0);
    expect(result.availableShares).toBe(4);
    expect(result.permissions).toEqual({
      canRequestToJoin: true,
      canCancelJoinRequest: false,
      canOpenManagement: false,
      canAcceptInvitation: false,
      canRejectInvitation: false,
    });
  });

  it('blocks an unrelated user from private Jam3ete full details', async () => {
    repository.findAssociationDetails.mockResolvedValue(
      associationDetails(
        baseAssociationDetails({
          visibility: 'PRIVATE',
        }),
      ),
    );

    await expect(
      service.getAssociationDetails(associationId, userId),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'ASSOCIATION_DETAILS_FORBIDDEN',
        message: 'You do not have access to this Jam3ete.',
        errors: [],
      },
    });
  });

  it('returns active-member relationship and owned shares only', async () => {
    repository.findAssociationDetails.mockResolvedValue(
      associationDetails(
        baseAssociationDetails({
          visibility: 'PRIVATE',
          members: [
            {
              id: memberId,
              role: 'MEMBER',
              status: 'ACTIVE',
              joinedAt: now,
              shares: [
                {
                  id: randomUUID(),
                  shareNumber: 1,
                  status: 'APPROVED',
                },
              ],
            },
          ],
          shares: [
            {
              id: randomUUID(),
              memberId,
              status: 'APPROVED',
            },
            {
              id: randomUUID(),
              memberId,
              status: 'WITHDRAWN',
            },
            {
              id: randomUUID(),
              memberId: null,
              status: 'AVAILABLE',
            },
            {
              id: randomUUID(),
              memberId: null,
              status: 'AVAILABLE',
            },
          ],
        }),
      ),
    );

    const result = await service.getAssociationDetails(associationId, userId);

    expect(result.relationship).toBe('MEMBER');
    expect(result.filledShares).toBe(1);
    expect(result.availableShares).toBe(3);

    expect(result.membership).toMatchObject({
      memberId,
      role: 'MEMBER',
      status: 'ACTIVE',
    });

    expect(result.membership?.ownedShares).toHaveLength(1);
    expect(result.permissions.canOpenManagement).toBe(false);
    expect(result.permissions.canRequestToJoin).toBe(false);
  });

  it('recognizes an existing pending requester', async () => {
    repository.findAssociationDetails.mockResolvedValue(
      associationDetails(
        baseAssociationDetails({
          visibility: 'PRIVATE',
          joinRequests: [
            {
              id: randomUUID(),
              requestedShares: 2,
              source: 'PRIVATE_CODE',
              status: 'PENDING',
              createdAt: now,
            },
          ],
        }),
      ),
    );

    const result = await service.getAssociationDetails(associationId, userId);

    expect(result.relationship).toBe('PENDING_REQUESTER');
    expect(result.pendingJoinRequest).not.toBeNull();
    expect(result.permissions.canCancelJoinRequest).toBe(true);
    expect(result.permissions.canRequestToJoin).toBe(false);
  });

  it('returns a valid limited private-code preview', async () => {
    repository.findJoinCode.mockResolvedValue(
      joinCodeDetails({
        id: randomUUID(),
        code: 'ABC123',
        expiresAt: new Date(Date.now() + 60_000),
        usedAt: null,
        association: {
          id: associationId,
          name: 'Private Circle',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          monthlyContributionPerShare: decimal('200'),
          totalShares: 4,
          startDate: new Date('2026-10-05T00:00:00.000Z'),
          owner: {
            fullName: 'Synthetic Owner',
          },
          shares: [
            {
              memberId,
              status: 'ACTIVE',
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
        },
      }),
    );

    await expect(service.validateJoinCode('ABC123')).resolves.toEqual({
      codeStatus: 'VALID',
      associationId,
      name: 'Private Circle',
      ownerName: 'Synthetic Owner',
      monthlyContribution: 200,
      totalShares: 4,
      filledShares: 1,
      availableShares: 3,
      startDate: new Date('2026-10-05T00:00:00.000Z'),
    });
  });

  it('rejects a valid-looking join code when no capacity remains', async () => {
    repository.findJoinCode.mockResolvedValue(
      joinCodeDetails({
        id: randomUUID(),
        code: 'FULL12',
        expiresAt: null,
        usedAt: null,
        association: {
          id: associationId,
          name: 'Full Private Circle',
          visibility: 'PRIVATE',
          status: 'OPEN_FOR_JOINING',
          monthlyContributionPerShare: decimal('500'),
          totalShares: 2,
          startDate: new Date('2026-10-05T00:00:00.000Z'),
          owner: {
            fullName: 'Synthetic Owner',
          },
          shares: [
            {
              memberId,
              status: 'ACTIVE',
            },
            {
              memberId,
              status: 'APPROVED',
            },
          ],
        },
      }),
    );

    await expect(service.validateJoinCode('FULL12')).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'JOIN_CODE_UNAVAILABLE',
        message: 'This Jam3ete code cannot currently be used.',
        errors: [],
      },
    });
  });
});
