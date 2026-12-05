import { HttpException } from '@nestjs/common';

import { AdminDashboardRepository } from './admin-dashboard.repository';
import { AdminDashboardService } from './admin-dashboard.service';

type RepositoryMock = jest.Mocked<
  Pick<
    AdminDashboardRepository,
    | 'getUserCounts'
    | 'getAssociationCounts'
    | 'getTransactionCounts'
    | 'getTransactionTrends'
    | 'getRentalCounts'
    | 'getPaymentCounts'
    | 'getRecentActivitySources'
  >
>;

const trends = {
  days: [
    { date: '2026-08-29', completed: 2, pending: 0, failed: 1 },
    { date: '2026-08-30', completed: 6, pending: 2, failed: 1 },
  ],
  byType: [
    { type: 'RENTAL_RECEIVED' as const, count: 3, amount: '1050.00' },
    { type: 'RENTAL_PAID' as const, count: 3, amount: '1050.00' },
    { type: 'JAM3ETE_PAYOUT' as const, count: 1, amount: '500.00' },
    { type: 'JAM3ETE_CONTRIBUTION' as const, count: 5, amount: '250.00' },
  ],
  periods: {
    current: {
      transactions: 12,
      failedTransactions: 2,
      completedAmount: '2850.00',
      newUsers: 3,
      newRentals: 2,
    },
    previous: {
      transactions: 8,
      failedTransactions: 1,
      completedAmount: '1900.00',
      newUsers: 1,
      newRentals: 1,
    },
  },
};

const rentals = {
  total: 5,
  inSetup: 2,
  active: 2,
  ended: 1,
  byCategory: [
    {
      category: 'RESIDENTIAL' as const,
      total: 3,
      inSetup: 1,
      active: 1,
      ended: 1,
    },
    {
      category: 'COMMERCIAL' as const,
      total: 1,
      inSetup: 0,
      active: 1,
      ended: 0,
    },
    { category: 'VEHICLE' as const, total: 1, inSetup: 1, active: 0, ended: 0 },
    {
      category: 'MACHINERY' as const,
      total: 0,
      inSetup: 0,
      active: 0,
      ended: 0,
    },
  ],
};

const payments = {
  total: 4,
  statuses: [
    { status: 'SCHEDULED' as const, count: 1, amount: '350.00' },
    { status: 'DUE' as const, count: 0, amount: '0.00' },
    { status: 'PROCESSING' as const, count: 0, amount: '0.00' },
    { status: 'PAID' as const, count: 2, amount: '700.00' },
    { status: 'RETRYING' as const, count: 0, amount: '0.00' },
    { status: 'OVERDUE' as const, count: 0, amount: '0.00' },
    { status: 'FAILED' as const, count: 1, amount: '350.00' },
  ],
};

describe('AdminDashboardService', () => {
  let repository: RepositoryMock;
  let service: AdminDashboardService;

  beforeEach(() => {
    repository = {
      getUserCounts: jest.fn(),
      getAssociationCounts: jest.fn(),
      getTransactionCounts: jest.fn(),
      getTransactionTrends: jest.fn(),
      getRentalCounts: jest.fn(),
      getPaymentCounts: jest.fn(),
      getRecentActivitySources: jest.fn(),
    };

    repository.getTransactionTrends.mockResolvedValue(trends);
    repository.getRentalCounts.mockResolvedValue(rentals);
    repository.getPaymentCounts.mockResolvedValue(payments);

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

    expect(result.transactionTrends).toEqual(trends);
    expect(result.rentals).toEqual(rentals);
    expect(result.payments).toEqual(payments);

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

  it('keeps the basic totals when the chart sections are unavailable', async () => {
    repository.getUserCounts.mockResolvedValue({
      total: 1,
      active: 1,
      inactive: 0,
    });
    repository.getAssociationCounts.mockRejectedValue(new Error('a'));
    repository.getTransactionCounts.mockRejectedValue(new Error('t'));
    repository.getTransactionTrends.mockRejectedValue(new Error('trends'));
    repository.getRentalCounts.mockRejectedValue(new Error('rentals'));
    repository.getPaymentCounts.mockRejectedValue(new Error('payments'));
    repository.getRecentActivitySources.mockRejectedValue(new Error('r'));

    const result = await service.getDashboard();

    expect(result.partial).toBe(true);
    expect(result.unavailableSections).toEqual([
      'ASSOCIATIONS',
      'TRANSACTIONS',
      'TRANSACTION_TRENDS',
      'RENTALS',
      'PAYMENTS',
      'RECENT_ACTIVITY',
    ]);
    expect(result.users).not.toBeNull();
    expect(result.transactionTrends).toBeNull();
    expect(result.rentals).toBeNull();
    expect(result.payments).toBeNull();
  });

  it('returns the stable dashboard unavailable error when every section fails', async () => {
    repository.getUserCounts.mockRejectedValue(new Error('users'));
    repository.getAssociationCounts.mockRejectedValue(
      new Error('associations'),
    );
    repository.getTransactionCounts.mockRejectedValue(
      new Error('transactions'),
    );
    repository.getTransactionTrends.mockRejectedValue(new Error('trends'));
    repository.getRentalCounts.mockRejectedValue(new Error('rentals'));
    repository.getPaymentCounts.mockRejectedValue(new Error('payments'));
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
