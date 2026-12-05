import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import { RENTAL_ATTACHMENT_VIEW_SELECT } from './rental-contract-attachment.policy';

@Injectable()
export class RentalContractDetailsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findContractDetails(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        displayId: true,
        landlordId: true,
        tenantId: true,
        status: true,

        landlord: {
          select: {
            id: true,
            fullName: true,
          },
        },

        tenant: {
          select: {
            id: true,
            fullName: true,
          },
        },

        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          select: {
            id: true,
            revisionNumber: true,
            contractName: true,

            startDate: true,
            endDate: true,

            monthlyRent: true,
            paymentFrequencyMonths: true,
            scheduledPaymentAmount: true,
            pricingUnit: true,
            unitPrice: true,
            billingEveryUnits: true,
            securityDepositAmount: true,

            description: true,
            terms: true,
            notes: true,

            upfrontReceived: true,
            upfrontAmount: true,
            upfrontFullMonthsCovered: true,
            upfrontRemainderAmount: true,
            firstDeductionDate: true,

            property: {
              select: {
                name: true,
                type: true,
                category: true,
                subtype: true,
                attributes: true,
                governorate: true,
                cityArea: true,
                detailedAddress: true,

                buildingNumber: true,
                floorNumber: true,
                unitNumber: true,

                rooms: true,
                bathrooms: true,
                approximateAreaSqM: true,

                furnished: true,
                description: true,
              },
            },

            schedule: {
              orderBy: {
                sequence: 'asc',
              },
              select: {
                sequence: true,
                periodStart: true,
                periodEnd: true,
                scheduledDate: true,
                amount: true,
                status: true,
              },
            },

            tenantReview: {
              select: {
                tenantId: true,
                status: true,
              },
            },

            attachments: {
              orderBy: {
                displayOrder: 'asc',
              },
              select: RENTAL_ATTACHMENT_VIEW_SELECT,
            },
          },
        },

        terminationRequests: {
          where: {
            status: 'PENDING',
          },
          orderBy: {
            requestedAt: 'desc',
          },
          take: 1,
          select: {
            id: true,
            requesterUserId: true,
            requesterRole: true,
            status: true,
            requestedAt: true,
          },
        },
      },
    });
  }

  findContractAccess(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        landlordId: true,
        tenantId: true,
        status: true,
      },
    });
  }

  findLatestPayments(contractId: string) {
    return this.prisma.payment.findMany({
      where: {
        sourceModule: 'RENTALS',
        sourceObjectId: contractId,
      },
      orderBy: [
        {
          dueDate: 'desc',
        },
        {
          createdAt: 'desc',
        },
        {
          id: 'asc',
        },
      ],
      take: 6,
      select: {
        id: true,
        paymentNumber: true,

        amount: true,
        currencyCode: true,
        status: true,
        dueDate: true,

        rentalPeriodStart: true,
        rentalPeriodEnd: true,

        paidAt: true,

        transaction: {
          select: {
            id: true,
          },
        },

        rentalScheduleItem: {
          select: {
            sequence: true,
            periodStart: true,
            periodEnd: true,
            scheduledDate: true,
            amount: true,

            revision: {
              select: {
                contractId: true,
              },
            },
          },
        },
      },
    });
  }

  findContractHistory(contractId: string) {
    return this.prisma.rentalContractHistoryEvent.findMany({
      where: {
        contractId,
      },
      orderBy: [
        {
          occurredAt: 'desc',
        },
        {
          createdAt: 'desc',
        },
        {
          id: 'asc',
        },
      ],
      select: {
        kind: true,
        title: true,
        description: true,
        revisionNumber: true,
        occurredAt: true,
      },
    });
  }
}
