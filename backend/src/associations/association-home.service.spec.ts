import { Test } from '@nestjs/testing';

import { AssociationHomeRepository } from './association-home.repository';
import { AssociationHomeService } from './association-home.service';

describe('AssociationHomeService', () => {
  let service: AssociationHomeService;
  let repository: jest.Mocked<Pick<AssociationHomeRepository, 'getHome'>>;

  const userId = '11111111-1111-4111-8111-111111111111';

  const decimal = (value: string) => ({
    toString: () => value,
  });

  beforeEach(async () => {
    repository = {
      getHome: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        AssociationHomeService,
        {
          provide: AssociationHomeRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(AssociationHomeService);
  });

  it('projects created, joined, pending, and attention data', async () => {
    repository.getHome.mockResolvedValue({
      user: {
        id: userId,
        status: 'ACTIVE',
      },
      createdGroups: [
        {
          id: '22222222-2222-4222-8222-222222222222',
          name: 'Owner Circle',
          status: 'OPEN_FOR_JOINING',
          monthlyContributionPerShare: decimal('125.00') as never,
          totalShares: 4,
          startDate: new Date('2026-11-01T00:00:00.000Z'),
          shares: [
            { memberId: userId, status: 'APPROVED' },
            { memberId: null, status: 'AVAILABLE' },
            { memberId: null, status: 'AVAILABLE' },
            { memberId: null, status: 'AVAILABLE' },
          ],
        },
      ],
      joinedGroups: [
        {
          id: '33333333-3333-4333-8333-333333333333',
          name: 'Member Circle',
          status: 'ACTIVE',
          monthlyContributionPerShare: decimal('200.00') as never,
          totalShares: 5,
          startDate: new Date('2026-08-01T00:00:00.000Z'),
          shares: [
            { memberId: userId, status: 'ACTIVE' },
            { memberId: userId, status: 'WITHDRAWN' },
          ],
        },
      ],
      pendingRequests: [
        {
          id: '44444444-4444-4444-8444-444444444444',
          requestedShares: 2,
          createdAt: new Date('2026-09-01T00:00:00.000Z'),
          association: {
            id: '55555555-5555-4555-8555-555555555555',
            name: 'Pending Circle',
            status: 'OPEN_FOR_JOINING',
            monthlyContributionPerShare: decimal('75.00') as never,
            totalShares: 6,
            startDate: new Date('2026-12-01T00:00:00.000Z'),
            shares: [],
          },
        },
      ],
      pendingInvitations: [
        {
          id: '66666666-6666-4666-8666-666666666666',
          requestedShares: 1,
          invitedBy: {
            fullName: 'Rana Khalil',
          },
          association: {
            id: '77777777-7777-4777-8777-777777777777',
            name: 'Private Circle',
          },
        },
      ],
      ownerPendingRequests: [
        {
          id: '88888888-8888-4888-8888-888888888888',
          requestedShares: 2,
          applicant: {
            fullName: 'Omar Saleh',
          },
          association: {
            id: '22222222-2222-4222-8222-222222222222',
            name: 'Owner Circle',
          },
        },
      ],
    } as Awaited<ReturnType<AssociationHomeRepository['getHome']>>);

    await expect(service.getHome(userId)).resolves.toMatchObject({
      createdGroups: [
        {
          name: 'Owner Circle',
          role: 'OWNER',
          status: 'OPEN_FOR_JOINING',
          monthlyContribution: 125,
          filledShares: 1,
          totalShares: 4,
        },
      ],
      joinedGroups: [
        {
          name: 'Member Circle',
          role: 'MEMBER',
          status: 'ACTIVE',
          filledShares: 1,
        },
      ],
      pendingGroups: [
        {
          name: 'Pending Circle',
          role: 'REQUESTER',
          status: 'PENDING',
          pendingRequestId: '44444444-4444-4444-8444-444444444444',
          requestedShares: 2,
        },
      ],
      pendingActions: [
        {
          type: 'INVITATION',
          title: 'Private Circle',
        },
        {
          type: 'JOIN_REQUEST',
          title: 'Owner Circle',
        },
      ],
    });
  });

  it('returns empty collections for an active user without Jam3ete data', async () => {
    repository.getHome.mockResolvedValue({
      user: {
        id: userId,
        status: 'ACTIVE',
      },
      createdGroups: [],
      joinedGroups: [],
      pendingRequests: [],
      pendingInvitations: [],
      ownerPendingRequests: [],
    });

    await expect(service.getHome(userId)).resolves.toEqual({
      createdGroups: [],
      joinedGroups: [],
      pendingGroups: [],
      pendingActions: [],
    });
  });

  it('rejects a missing authenticated user', async () => {
    repository.getHome.mockResolvedValue({
      user: null,
      createdGroups: [],
      joinedGroups: [],
      pendingRequests: [],
      pendingInvitations: [],
      ownerPendingRequests: [],
    });

    await expect(service.getHome(userId)).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'USER_NOT_FOUND',
      },
    });
  });

  it('rejects an inactive authenticated user', async () => {
    repository.getHome.mockResolvedValue({
      user: {
        id: userId,
        status: 'INACTIVE',
      },
      createdGroups: [],
      joinedGroups: [],
      pendingRequests: [],
      pendingInvitations: [],
      ownerPendingRequests: [],
    } as Awaited<ReturnType<AssociationHomeRepository['getHome']>>);

    await expect(service.getHome(userId)).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'ASSOCIATION_HOME_FORBIDDEN',
      },
    });
  });
});
