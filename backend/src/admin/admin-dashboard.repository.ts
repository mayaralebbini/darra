import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import {
  ADMIN_DASHBOARD_ASSOCIATION_STATUSES,
  ADMIN_DASHBOARD_PAYMENT_STATUSES,
  ADMIN_DASHBOARD_RENTAL_CATEGORIES,
  ADMIN_DASHBOARD_RENTAL_STAGE_BY_STATUS,
  ADMIN_DASHBOARD_TRANSACTION_TYPES,
  ADMIN_DASHBOARD_TREND_DAYS,
  type AdminDashboardAssociationCounts,
  type AdminDashboardPaymentCounts,
  type AdminDashboardRentalCategory,
  type AdminDashboardRentalCategoryItem,
  type AdminDashboardRentalCounts,
  type AdminDashboardRentalStatus,
  type AdminDashboardTransactionTrends,
  type AdminDashboardRecentActivitySources,
  type AdminDashboardTransactionCounts,
  type AdminDashboardUserCounts,
} from './admin-dashboard.types';

type TrendDayRawRow = {
  date: string;
  completed: number;
  pending: number;
  failed: number;
};

type PeriodTransactionRawRow = {
  currentTransactions: number;
  currentFailed: number;
  currentCompletedAmount: string | null;
  previousTransactions: number;
  previousFailed: number;
  previousCompletedAmount: string | null;
};

type RentalCategoryStatusRawRow = {
  category: string;
  status: string;
  count: number;
};

const DASHBOARD_TIME_ZONE = 'Asia/Amman';

function toAmount(value: string | null | undefined): string {
  const amount = Number(value ?? 0);

  return Number.isFinite(amount) ? amount.toFixed(2) : '0.00';
}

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

  async getTransactionTrends(): Promise<AdminDashboardTransactionTrends> {
    const now = new Date();
    const periodMs = ADMIN_DASHBOARD_TREND_DAYS * 24 * 60 * 60 * 1000;
    const currentStart = new Date(now.getTime() - periodMs);
    const previousStart = new Date(now.getTime() - 2 * periodMs);

    const [
      dayRows,
      typeGroups,
      periodRows,
      currentUsers,
      previousUsers,
      currentRentals,
      previousRentals,
    ] = await Promise.all([
      this.prisma.$queryRaw<TrendDayRawRow[]>`
        WITH days AS (
          SELECT generate_series(
            (now() AT TIME ZONE ${DASHBOARD_TIME_ZONE})::date
              - ${ADMIN_DASHBOARD_TREND_DAYS - 1}::int,
            (now() AT TIME ZONE ${DASHBOARD_TIME_ZONE})::date,
            interval '1 day'
          )::date AS day
        )

        SELECT
          to_char(days.day, 'YYYY-MM-DD') AS "date",
          (COUNT(wt.id) FILTER (WHERE wt.status = 'COMPLETED'))::int AS "completed",
          (COUNT(wt.id) FILTER (WHERE wt.status = 'PENDING'))::int AS "pending",
          (COUNT(wt.id) FILTER (WHERE wt.status = 'FAILED'))::int AS "failed"

        FROM days

        LEFT JOIN wallet_transactions wt
          ON (wt.occurred_at AT TIME ZONE ${DASHBOARD_TIME_ZONE})::date = days.day

        GROUP BY days.day

        ORDER BY days.day ASC
      `,

      this.prisma.walletTransaction.groupBy({
        by: ['type'],
        _count: {
          _all: true,
        },
        _sum: {
          amount: true,
        },
      }),

      this.prisma.$queryRaw<PeriodTransactionRawRow[]>`
        SELECT
          (COUNT(*) FILTER (WHERE occurred_at >= ${currentStart}))::int
            AS "currentTransactions",
          (COUNT(*) FILTER (
            WHERE occurred_at >= ${currentStart} AND status = 'FAILED'
          ))::int AS "currentFailed",
          (SUM(amount) FILTER (
            WHERE occurred_at >= ${currentStart} AND status = 'COMPLETED'
          ))::text AS "currentCompletedAmount",
          (COUNT(*) FILTER (WHERE occurred_at < ${currentStart}))::int
            AS "previousTransactions",
          (COUNT(*) FILTER (
            WHERE occurred_at < ${currentStart} AND status = 'FAILED'
          ))::int AS "previousFailed",
          (SUM(amount) FILTER (
            WHERE occurred_at < ${currentStart} AND status = 'COMPLETED'
          ))::text AS "previousCompletedAmount"

        FROM wallet_transactions

        WHERE occurred_at >= ${previousStart}
          AND occurred_at <= ${now}
      `,

      this.prisma.user.count({
        where: { role: 'USER', createdAt: { gte: currentStart, lte: now } },
      }),
      this.prisma.user.count({
        where: {
          role: 'USER',
          createdAt: { gte: previousStart, lt: currentStart },
        },
      }),
      this.prisma.rentalContract.count({
        where: { createdAt: { gte: currentStart, lte: now } },
      }),
      this.prisma.rentalContract.count({
        where: { createdAt: { gte: previousStart, lt: currentStart } },
      }),
    ]);

    const period = periodRows[0];

    return {
      periods: {
        current: {
          transactions: Number(period?.currentTransactions ?? 0),
          failedTransactions: Number(period?.currentFailed ?? 0),
          completedAmount: toAmount(period?.currentCompletedAmount),
          newUsers: currentUsers,
          newRentals: currentRentals,
        },
        previous: {
          transactions: Number(period?.previousTransactions ?? 0),
          failedTransactions: Number(period?.previousFailed ?? 0),
          completedAmount: toAmount(period?.previousCompletedAmount),
          newUsers: previousUsers,
          newRentals: previousRentals,
        },
      },

      days: dayRows.map((row) => ({
        date: row.date,
        completed: Number(row.completed),
        pending: Number(row.pending),
        failed: Number(row.failed),
      })),

      byType: ADMIN_DASHBOARD_TRANSACTION_TYPES.map((type) => {
        const group = typeGroups.find((item) => item.type === type);

        return {
          type,
          count: group?._count._all ?? 0,
          amount: group?._sum.amount?.toFixed(2) ?? '0.00',
        };
      }),
    };
  }

  async getRentalCounts(): Promise<AdminDashboardRentalCounts> {
    // The category lives on the property snapshot of the newest revision,
    // the same "latest revision" rule the admin rentals list uses.
    const rows = await this.prisma.$queryRaw<RentalCategoryStatusRawRow[]>`
      SELECT
        COALESCE(property.category::text, 'RESIDENTIAL') AS "category",
        rc.status::text AS "status",
        COUNT(*)::int AS "count"

      FROM rental_contracts rc

      LEFT JOIN LATERAL (
        SELECT revision.id

        FROM rental_contract_revisions revision

        WHERE revision.contract_id = rc.id

        ORDER BY
          revision.revision_number DESC,
          revision.created_at DESC,
          revision.id ASC

        LIMIT 1
      ) latest_revision
        ON TRUE

      LEFT JOIN rental_property_snapshots property
        ON property.revision_id = latest_revision.id

      GROUP BY 1, 2
    `;

    const byCategory = new Map<
      AdminDashboardRentalCategory,
      AdminDashboardRentalCategoryItem
    >(
      ADMIN_DASHBOARD_RENTAL_CATEGORIES.map((category) => [
        category,
        { category, total: 0, inSetup: 0, active: 0, ended: 0 },
      ]),
    );

    for (const row of rows) {
      const item = byCategory.get(row.category as AdminDashboardRentalCategory);
      const stage =
        ADMIN_DASHBOARD_RENTAL_STAGE_BY_STATUS[
          row.status as AdminDashboardRentalStatus
        ];

      if (item === undefined || stage === undefined) {
        continue;
      }

      const count = Number(row.count);

      item.total += count;
      item[stage] += count;
    }

    const categories = [...byCategory.values()];

    return {
      total: categories.reduce((sum, item) => sum + item.total, 0),
      inSetup: categories.reduce((sum, item) => sum + item.inSetup, 0),
      active: categories.reduce((sum, item) => sum + item.active, 0),
      ended: categories.reduce((sum, item) => sum + item.ended, 0),
      byCategory: categories,
    };
  }

  async getPaymentCounts(): Promise<AdminDashboardPaymentCounts> {
    const groups = await this.prisma.payment.groupBy({
      by: ['status'],
      _count: {
        _all: true,
      },
      _sum: {
        amount: true,
      },
    });

    const statuses = ADMIN_DASHBOARD_PAYMENT_STATUSES.map((status) => {
      const group = groups.find((item) => item.status === status);

      return {
        status,
        count: group?._count._all ?? 0,
        amount: group?._sum.amount?.toFixed(2) ?? '0.00',
      };
    });

    return {
      total: statuses.reduce((sum, item) => sum + item.count, 0),
      statuses,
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
