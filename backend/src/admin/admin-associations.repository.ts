import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type { Prisma } from '../generated/prisma/client';
import {
  ADMIN_ASSOCIATION_STATUSES,
  type AdminAssociationListItem,
  type AdminAssociationsListRepositoryInput,
} from './admin-associations.types';

const associationListSelect = {
  id: true,
  displayId: true,
  name: true,
  visibility: true,
  status: true,
  startDate: true,
  owner: {
    select: {
      id: true,
      fullName: true,
      username: true,
    },
  },
} satisfies Prisma.AssociationSelect;

@Injectable()
export class AdminAssociationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listAssociations(input: AdminAssociationsListRepositoryInput): Promise<{
    items: AdminAssociationListItem[];
    total: number;
    totalAssociations: number;
  }> {
    const search = input.search?.trim();

    const where: Prisma.AssociationWhereInput = {
      status: input.status
        ? input.status
        : {
            in: [...ADMIN_ASSOCIATION_STATUSES],
          },

      ...(input.visibility
        ? {
            visibility: input.visibility,
          }
        : {}),

      ...(input.startFrom || input.startTo
        ? {
            startDate: {
              ...(input.startFrom
                ? {
                    gte: input.startFrom,
                  }
                : {}),
              ...(input.startTo
                ? {
                    lte: input.startTo,
                  }
                : {}),
            },
          }
        : {}),

      ...(search
        ? {
            OR: [
              {
                name: {
                  contains: search,
                  mode: 'insensitive',
                },
              },
              {
                owner: {
                  is: {
                    fullName: {
                      contains: search,
                      mode: 'insensitive',
                    },
                  },
                },
              },
              {
                owner: {
                  is: {
                    username: {
                      contains: search,
                      mode: 'insensitive',
                    },
                  },
                },
              },
            ],
          }
        : {}),
    };

    const [items, total, totalAssociations] = await Promise.all([
      this.prisma.association.findMany({
        where,
        orderBy: [
          {
            createdAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        skip: (input.page - 1) * input.pageSize,
        take: input.pageSize,
        select: associationListSelect,
      }),

      this.prisma.association.count({
        where,
      }),

      this.prisma.association.count({
        where: {
          status: {
            in: [...ADMIN_ASSOCIATION_STATUSES],
          },
        },
      }),
    ]);

    return {
      items: items as AdminAssociationListItem[],
      total,
      totalAssociations,
    };
  }
}
