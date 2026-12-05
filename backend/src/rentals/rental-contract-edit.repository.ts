import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import { RENTAL_ATTACHMENT_VIEW_SELECT } from './rental-contract-attachment.policy';

@Injectable()
export class RentalContractEditRepository {
  constructor(private readonly prisma: PrismaService) {}

  findContractForEdit(contractId: string) {
    return this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        displayId: true,
        landlordId: true,
        status: true,

        revisions: {
          orderBy: {
            revisionNumber: 'desc',
          },
          take: 1,
          select: {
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

            tenantReview: {
              select: {
                tenantId: true,
                status: true,
                notes: true,
                decidedAt: true,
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

        attachments: {
          where: {
            revisionId: null,
          },
          orderBy: [{ displayOrder: 'asc' }, { createdAt: 'asc' }],
          select: RENTAL_ATTACHMENT_VIEW_SELECT,
        },
      },
    });
  }
}
