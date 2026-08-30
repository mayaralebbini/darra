import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import {
  ADMIN_DASHBOARD_ASSOCIATION_STATUSES,
  type AdminDashboardAssociationCounts,
  type AdminDashboardRecentActivitySources,
  type AdminDashboardTransactionCounts,
  type AdminDashboardUserCounts,
} from './admin-dashboard.types';

@Injectable()
export class AdminDashboardRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getUserCounts(): Promise<AdminDashboardUserCounts> {
    const [total, active, inactive] = await Promise.all([
      this.prisma.user.count({
        where: {
          role: 'USER',
        },
      }),
      this.prisma.user.count({
        where: {
          role: 'USER',
          status: 'ACTIVE',
        },
      }),
      this.prisma.user.count({
        where: {
          role: 'USER',
          status: 'INACTIVE',
        },
      }),
    ]);

    return {
      total,
      active,
      inactive,
    };
  }

  async getAssociationCounts(): Promise<AdminDashboardAssociationCounts> {
    const [
      openForJoining,
      full,
      readyToStart,
      active,
      completed,
      suspended,
      cancelled,
    ] = await Promise.all([
      this.prisma.association.count({
        where: {
          status: 'OPEN_FOR_JOINING',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'FULL',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'READY_TO_START',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'ACTIVE',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'COMPLETED',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'SUSPENDED',
        },
      }),
      this.prisma.association.count({
        where: {
          status: 'CANCELLED',
        },
      }),
    ]);

    const byStatus: AdminDashboardAssociationCounts['byStatus'] = {
      OPEN_FOR_JOINING: openForJoining,
      FULL: full,
      READY_TO_START: readyToStart,
      ACTIVE: active,
      COMPLETED: completed,
      SUSPENDED: suspended,
      CANCELLED: cancelled,
    };

    const total = ADMIN_DASHBOARD_ASSOCIATION_STATUSES.reduce(
      (sum, status) => sum + byStatus[status],
      0,
    );

    return {
      total,
      byStatus,
    };
  }

  async getTransactionCounts(): Promise<AdminDashboardTransactionCounts> {
    const [total, completed, pending, failed] = await Promise.all([
      this.prisma.walletTransaction.count(),
      this.prisma.walletTransaction.count({
        where: {
          status: 'COMPLETED',
        },
      }),
      this.prisma.walletTransaction.count({
        where: {
          status: 'PENDING',
        },
      }),
      this.prisma.walletTransaction.count({
        where: {
          status: 'FAILED',
        },
      }),
    ]);

    return {
      total,
      completed,
      pending,
      failed,
    };
  }

  async getRecentActivitySources(): Promise<AdminDashboardRecentActivitySources> {
    const [users, associations, transactions] = await Promise.all([
      this.prisma.user.findMany({
        where: {
          role: 'USER',
        },
        orderBy: [
          {
            createdAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        take: 4,
        select: {
          id: true,
          fullName: true,
          username: true,
          createdAt: true,
        },
      }),

      this.prisma.association.findMany({
        where: {
          status: {
            in: [...ADMIN_DASHBOARD_ASSOCIATION_STATUSES],
          },
        },
        orderBy: [
          {
            createdAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        take: 4,
        select: {
          id: true,
          name: true,
          createdAt: true,
        },
      }),

      this.prisma.walletTransaction.findMany({
        orderBy: [
          {
            occurredAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        take: 4,
        select: {
          id: true,
          status: true,
          title: true,
          sourceDisplayName: true,
          occurredAt: true,
        },
      }),
    ]);

    return {
      users,
      associations,
      transactions,
    };
  }
}
