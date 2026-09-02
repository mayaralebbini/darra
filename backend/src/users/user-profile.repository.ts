import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

@Injectable()
export class UserProfileRepository {
  constructor(private readonly prisma: PrismaService) {}

  async getParticipationCounts(userId: string) {
    const [jam3eteCount, rentalContractsCount] = await Promise.all([
      this.prisma.associationMember.count({
        where: {
          userId,
          status: 'ACTIVE',
        },
      }),

      this.prisma.rentalContract.count({
        where: {
          OR: [
            {
              landlordId: userId,
            },
            {
              tenantId: userId,
            },
          ],
        },
      }),
    ]);

    return {
      jam3eteCount,
      rentalContractsCount,
    };
  }
}
