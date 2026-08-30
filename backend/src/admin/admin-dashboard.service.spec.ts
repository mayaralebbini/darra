import { HttpException } from '@nestjs/common';

import { AdminDashboardRepository } from './admin-dashboard.repository';
import { AdminDashboardService } from './admin-dashboard.service';

type RepositoryMock = jest.Mocked<
  Pick<
    AdminDashboardRepository,
    | 'getUserCounts'
    | 'getAssociationCounts'
    | 'getTransactionCounts'
    | 'getRecentActivitySources'
  >
>;

describe('AdminDashboardService', () => {
  let repository: RepositoryMock;
  let service: AdminDashboardService;

  beforeEach(() => {
    repository = {
      getUserCounts: jest.fn(),
      getAssociationCounts: jest.fn(),
      getTransactionCounts: jest.fn(),
      getRecentActivitySources: jest.fn(),
    };

    service = new AdminDashboardService(
      repository as unknown as AdminDashboardRepository,
    );
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('returns complete basic metrics and the newest four merged activity items', async () => {
    repository.getUserCounts.mockResolvedValue({
      total: 8,
      active: 6,
      inactive: 2,
    });

    repository.getAssociationCounts.mockResolvedValue({
      total: 7,
      byStatus: {
        OPEN_FOR_JOINING: 1,
        FULL: 1,
        READY_TO_START: 1,
        ACTIVE: 1,
        COMPLETED: 1,
        SUSPENDED: 1,
        CANCELLED: 1,
      },
    });

    repository.getTransactionCounts.mockResolvedValue({
      total: 12,
      completed: 8,
      pending: 2,
      failed: 2,
    });

    repository.getRecentActivitySources.mockResolvedValue({
      users: [
        {
          id: '11111111-1111-4111-8111-111111111111',
          fullName: 'Newest User',
          username: 'newest_user',
          createdAt: new Date('2026-08-30T12:00:00.000Z'),
        },
        {
          id: '22222222-2222-4222-8222-222222222222',
          fullName: 'Older User',
          username: 'older_user',
          createdAt: new Date('2026-08-30T08:00:00.000Z'),
        },
      ],
      associations: [
        {
          id: '33333333-3333-4333-8333-333333333333',
          name: 'Family Circle',
          createdAt: new Date('2026-08-30T11:00:00.000Z'),
        },
        {
          id: '44444444-4444-4444-8444-444444444444',
          name: 'Older Circle',
          createdAt: new Date('2026-08-30T07:00:00.000Z'),
        },
      ],
      transactions: [
        {
          id: '55555555-5555-4555-8555-555555555555',
          status: 'FAILED',
          title: 'Rental payment failed',
          sourceDisplayName: 'Synthetic Rental',
          occurredAt: new Date('2026-08-30T10:00:00.000Z'),
        },
        {
          id: '66666666-6666-4666-8666-666666666666',
          status: 'COMPLETED',
          title: 'Jam3ete contribution completed',
          sourceDisplayName: 'Savings Circle',
          occurredAt: new Date('2026-08-30T09:00:00.000Z'),
        },
      ],
    });

    const result = await service.getDashboard();

    expect(result.partial).toBe(false);
    expect(result.unavailableSections).toEqual([]);

    expect(result.users).toEqual({
      total: 8,
      active: 6,
      inactive: 2,
    });

    expect(result.associations).toEqual({
      total: 7,
      statuses: [
        { status: 'OPEN_FOR_JOINING', count: 1 },
        { status: 'FULL', count: 1 },
        { status: 'READY_TO_START', count: 1 },
        { status: 'ACTIVE', count: 1 },
        { status: 'COMPLETED', count: 1 },
        { status: 'SUSPENDED', count: 1 },
        { status: 'CANCELLED', count: 1 },
      ],
    });

    expect(result.transactions).toEqual({
      total: 12,
      completed: 8,
      pending: 2,
      failed: 2,
    });

    expect(result.recentActivity).toHaveLength(4);
    expect(
      result.recentActivity?.map((item) => item.occurredAt.toISOString()),
    ).toEqual([
      '2026-08-30T12:00:00.000Z',
      '2026-08-30T11:00:00.000Z',
      '2026-08-30T10:00:00.000Z',
      '2026-08-30T09:00:00.000Z',
    ]);

    expect(result.recentActivity?.[2]).toMatchObject({
      kind: 'FAILED_TRANSACTION',
      title: 'Simulated transaction failed',
      target: {
        type: 'TRANSACTION',
        id: '55555555-5555-4555-8555-555555555555',
      },
    });

    expect(result.generatedAt).toBeInstanceOf(Date);
  });

  it('returns a partial dashboard when one section is temporarily unavailable', async () => {
    repository.getUserCounts.mockResolvedValue({
      total: 4,
      active: 4,
      inactive: 0,
    });

    repository.getAssociationCounts.mockRejectedValue(
      new Error('Association query failed.'),
    );

    repository.getTransactionCounts.mockResolvedValue({
      total: 5,
      completed: 3,
      pending: 1,
      failed: 1,
    });

    repository.getRecentActivitySources.mockResolvedValue({
      users: [],
      associations: [],
      transactions: [],
    });

    const result = await service.getDashboard();

    expect(result.partial).toBe(true);
    expect(result.unavailableSections).toEqual(['ASSOCIATIONS']);
    expect(result.users).not.toBeNull();
    expect(result.associations).toBeNull();
    expect(result.transactions).not.toBeNull();
    expect(result.recentActivity).toEqual([]);
  });

  it('returns the stable dashboard unavailable error when every section fails', async () => {
    repository.getUserCounts.mockRejectedValue(new Error('users'));
    repository.getAssociationCounts.mockRejectedValue(
      new Error('associations'),
    );
    repository.getTransactionCounts.mockRejectedValue(
      new Error('transactions'),
    );
    repository.getRecentActivitySources.mockRejectedValue(
      new Error('activity'),
    );

    try {
      await service.getDashboard();
      throw new Error('Expected dashboard loading to fail.');
    } catch (error) {
      expect(error).toBeInstanceOf(HttpException);

      const httpError = error as HttpException;

      expect(httpError.getStatus()).toBe(503);
      expect(httpError.getResponse()).toMatchObject({
        code: 'ADMIN_DASHBOARD_UNAVAILABLE',
        message: 'We could not load the administration dashboard.',
        errors: [],
      });
    }
  });
});
