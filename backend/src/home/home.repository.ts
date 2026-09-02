import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface HomeSummaryRepositoryRecord {
  user: {
    id: string;
    fullName: string;
    status: string;
  } | null;

  activeJam3eteCycles: number;
  rentalPaymentsDue: number;
  unreadNotifications: number;
}

@Injectable()
export class HomeRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getSummary(userId: string): Promise<HomeSummaryRepositoryRecord> {
    const [user, activeJam3eteCycles, rentalPaymentsDue, unreadNotifications] =
      await Promise.all([
        this.prisma.user.findUnique({
          where: {
            id: userId,
          },
          select: {
            id: true,
            fullName: true,
            status: true,
          },
        }),

        this.prisma.associationMember.count({
          where: {
            userId,
            status: 'ACTIVE',
            association: {
              status: 'ACTIVE',
            },
          },
        }),

        this.prisma.payment.count({
          where: {
            userId,
            sourceModule: 'RENTALS',
            status: 'DUE',
          },
        }),

        this.prisma.notification.count({
          where: {
            userId,
            readAt: null,
          },
        }),
      ]);

    return {
      user,
      activeJam3eteCycles,
      rentalPaymentsDue,
      unreadNotifications,
    };
  }
}
