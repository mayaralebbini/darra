import { Injectable, ServiceUnavailableException } from '@nestjs/common';

import { AdminDashboardRepository } from './admin-dashboard.repository';
import {
  ADMIN_DASHBOARD_ASSOCIATION_STATUSES,
  type AdminDashboardActivityItem,
  type AdminDashboardData,
  type AdminDashboardRecentActivitySources,
  type AdminDashboardSection,
} from './admin-dashboard.types';

@Injectable()
export class AdminDashboardService {
  constructor(private readonly repository: AdminDashboardRepository) {}

  async getDashboard(): Promise<AdminDashboardData> {
    const [usersResult, associationsResult, transactionsResult, recentResult] =
      await Promise.allSettled([
        this.repository.getUserCounts(),
        this.repository.getAssociationCounts(),
        this.repository.getTransactionCounts(),
        this.repository.getRecentActivitySources(),
      ]);

    const users = usersResult.status === 'fulfilled' ? usersResult.value : null;

    const associationCounts =
      associationsResult.status === 'fulfilled'
        ? associationsResult.value
        : null;

    const transactions =
      transactionsResult.status === 'fulfilled'
        ? transactionsResult.value
        : null;

    const recentSources =
      recentResult.status === 'fulfilled' ? recentResult.value : null;

    if (
      users === null &&
      associationCounts === null &&
      transactions === null &&
      recentSources === null
    ) {
      throw this.dashboardUnavailable();
    }

    const unavailableSections: AdminDashboardSection[] = [];

    if (users === null) {
      unavailableSections.push('USERS');
    }

    if (associationCounts === null) {
      unavailableSections.push('ASSOCIATIONS');
    }

    if (transactions === null) {
      unavailableSections.push('TRANSACTIONS');
    }

    if (recentSources === null) {
      unavailableSections.push('RECENT_ACTIVITY');
    }

    return {
      generatedAt: new Date(),
      partial: unavailableSections.length > 0,
      unavailableSections,

      users,

      associations:
        associationCounts === null
          ? null
          : {
              total: associationCounts.total,
              statuses: ADMIN_DASHBOARD_ASSOCIATION_STATUSES.map((status) => ({
                status,
                count: associationCounts.byStatus[status],
              })),
            },

      transactions,

      recentActivity:
        recentSources === null ? null : this.buildRecentActivity(recentSources),
    };
  }

  private buildRecentActivity(
    sources: AdminDashboardRecentActivitySources,
  ): AdminDashboardActivityItem[] {
    const items: AdminDashboardActivityItem[] = [
      ...sources.users.map<AdminDashboardActivityItem>((user) => ({
        id: `USER:${user.id}`,
        kind: 'USER_REGISTERED',
        title: 'New user registered',
        context: `${user.fullName.trim()} registered as @${user.username.trim()}.`,
        occurredAt: user.createdAt,
        target: {
          type: 'USER',
          id: user.id,
        },
      })),

      ...sources.associations.map<AdminDashboardActivityItem>(
        (association) => ({
          id: `ASSOCIATION:${association.id}`,
          kind: 'ASSOCIATION_CREATED',
          title: 'Association created',
          context: `${association.name.trim()} was created.`,
          occurredAt: association.createdAt,
          target: {
            type: 'ASSOCIATION',
            id: association.id,
          },
        }),
      ),

      ...sources.transactions.map<AdminDashboardActivityItem>(
        (transaction) => ({
          id: `TRANSACTION:${transaction.id}`,
          kind:
            transaction.status === 'FAILED'
              ? 'FAILED_TRANSACTION'
              : 'TRANSACTION',
          title:
            transaction.status === 'FAILED'
              ? 'Simulated transaction failed'
              : `Simulated transaction ${transaction.status.toLowerCase()}`,
          context: `${transaction.title.trim()} · ${transaction.sourceDisplayName.trim()}`,
          occurredAt: transaction.occurredAt,
          target: {
            type: 'TRANSACTION',
            id: transaction.id,
          },
        }),
      ),
    ];

    return items
      .sort((left, right) => {
        const timestampDifference =
          right.occurredAt.getTime() - left.occurredAt.getTime();

        if (timestampDifference !== 0) {
          return timestampDifference;
        }

        return left.id.localeCompare(right.id);
      })
      .slice(0, 4);
  }

  private dashboardUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'ADMIN_DASHBOARD_UNAVAILABLE',
      message: 'We could not load the administration dashboard.',
      errors: [],
    });
  }
}
