import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import { Prisma } from '../generated/prisma/client';
import {
  type AdminRentalCategory,
  ADMIN_RENTAL_TRANSACTION_TYPES,
  type AdminRentalDetailsRepositoryResult,
  type AdminRentalListItem,
  type AdminRentalsListRepositoryInput,
  type AdminRentalTransactionType,
} from './admin-rentals.types';
import {
  type RentalAttributes,
  type RentalPricingUnitCode,
  type RentalSubtypeCode,
  effectiveSubtype,
} from '../rentals/rental-category.registry';

interface RentalListRawRow {
  id: string;
  displayId: string;
  status: string;

  landlordId: string;
  landlordFullName: string;
  landlordUsername: string;

  tenantId: string | null;
  tenantFullName: string | null;
  tenantUsername: string | null;

  revisionNumber: number;
  contractName: string;
  startDate: Date;
  endDate: Date;
  monthlyRent: unknown;
  paymentFrequencyMonths: number | null;
  pricingUnit: string;
  unitPrice: unknown;
  billingEveryUnits: number | null;

  propertyName: string | null;
  propertyType: string | null;
  propertyCategory: string | null;
  propertySubtype: string | null;
  governorate: string | null;
  cityArea: string | null;
}

interface CountRawRow {
  count: number;
}

@Injectable()
export class AdminRentalsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async listRentals(input: AdminRentalsListRepositoryInput): Promise<{
    items: AdminRentalListItem[];
    total: number;
    totalContracts: number;
  }> {
    const normalizedSearch = input.search?.trim();

    const searchPattern = normalizedSearch
      ? `%${normalizedSearch}%`
      : undefined;

    const searchFilter =
      searchPattern === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND (
              rc.display_id ILIKE ${searchPattern}
              OR latest_revision.contract_name ILIKE ${searchPattern}
              OR landlord.full_name ILIKE ${searchPattern}
              OR landlord.username ILIKE ${searchPattern}
              OR tenant.full_name ILIKE ${searchPattern}
              OR tenant.username ILIKE ${searchPattern}
            )
          `;

    const statusFilter =
      input.status === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND rc.status::text = ${input.status}
          `;

    const propertyTypeFilter =
      input.propertyType === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND property.type::text = ${input.propertyType}
          `;

    const categoryFilter =
      input.category === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND property.category::text = ${input.category}
          `;

    const startFromFilter =
      input.startFrom === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND latest_revision.start_date >= ${input.startFrom}
          `;

    const startToFilter =
      input.startTo === undefined
        ? Prisma.empty
        : Prisma.sql`
            AND latest_revision.start_date <= ${input.startTo}
          `;

    const filteredWhere = Prisma.sql`
      WHERE 1 = 1
      ${searchFilter}
      ${statusFilter}
      ${propertyTypeFilter}
      ${categoryFilter}
      ${startFromFilter}
      ${startToFilter}
    `;

    const offset = (input.page - 1) * input.pageSize;

    const [rows, filteredCountRows, totalContracts] = await Promise.all([
      this.prisma.$queryRaw<RentalListRawRow[]>`
        SELECT
          rc.id AS "id",
          rc.display_id AS "displayId",
          rc.status::text AS "status",

          landlord.id AS "landlordId",
          landlord.full_name AS "landlordFullName",
          landlord.username AS "landlordUsername",

          tenant.id AS "tenantId",
          tenant.full_name AS "tenantFullName",
          tenant.username AS "tenantUsername",

          latest_revision.revision_number AS "revisionNumber",
          latest_revision.contract_name AS "contractName",
          latest_revision.start_date AS "startDate",
          latest_revision.end_date AS "endDate",
          latest_revision.monthly_rent AS "monthlyRent",
          latest_revision.payment_frequency_months
            AS "paymentFrequencyMonths",
          latest_revision.pricing_unit::text AS "pricingUnit",
          COALESCE(latest_revision.unit_price, latest_revision.monthly_rent)
            AS "unitPrice",
          COALESCE(
            latest_revision.billing_every_units,
            latest_revision.payment_frequency_months
          ) AS "billingEveryUnits",

          property.name AS "propertyName",
          property.type::text AS "propertyType",
          property.category::text AS "propertyCategory",
          COALESCE(property.subtype::text, property.type::text)
            AS "propertySubtype",
          property.governorate AS "governorate",
          property.city_area AS "cityArea"

        FROM rental_contracts rc

        INNER JOIN users landlord
          ON landlord.id = rc.landlord_id

        LEFT JOIN users tenant
          ON tenant.id = rc.tenant_id

        INNER JOIN LATERAL (
          SELECT
            revision.id,
            revision.revision_number,
            revision.contract_name,
            revision.start_date,
            revision.end_date,
            revision.monthly_rent,
            revision.payment_frequency_months,
            revision.pricing_unit,
            revision.unit_price,
            revision.billing_every_units,
            revision.created_at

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

        ${filteredWhere}

        ORDER BY
          rc.created_at DESC,
          rc.id DESC

        LIMIT ${input.pageSize}
        OFFSET ${offset}
      `,

      this.prisma.$queryRaw<CountRawRow[]>`
        SELECT COUNT(*)::int AS "count"

        FROM rental_contracts rc

        INNER JOIN users landlord
          ON landlord.id = rc.landlord_id

        LEFT JOIN users tenant
          ON tenant.id = rc.tenant_id

        INNER JOIN LATERAL (
          SELECT
            revision.id,
            revision.revision_number,
            revision.contract_name,
            revision.start_date,
            revision.end_date,
            revision.monthly_rent,
            revision.payment_frequency_months,
            revision.pricing_unit,
            revision.unit_price,
            revision.billing_every_units,
            revision.created_at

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

        ${filteredWhere}
      `,

      this.prisma.rentalContract.count(),
    ]);

    const total = filteredCountRows[0]?.count ?? 0;

    return {
      items: rows.map((row) => this.mapListRow(row)),
      total,
      totalContracts,
    };
  }

  async findRentalDetailsById(
    contractId: string,
  ): Promise<AdminRentalDetailsRepositoryResult> {
    const contract = await this.prisma.rentalContract.findUnique({
      where: {
        id: contractId,
      },
      select: {
        id: true,
        displayId: true,
        status: true,

        tenantLinkedAt: true,
        approvedAt: true,
        readyToStartAt: true,
        activatedAt: true,
        expiredAt: true,
        terminatedAt: true,
        cancelledAt: true,
        createdAt: true,
        updatedAt: true,

        landlord: {
          select: {
            id: true,
            fullName: true,
            username: true,
          },
        },

        tenant: {
          select: {
            id: true,
            fullName: true,
            username: true,
          },
        },

        revisions: {
          orderBy: [
            {
              revisionNumber: 'desc',
            },
            {
              createdAt: 'desc',
            },
            {
              id: 'asc',
            },
          ],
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
            createdAt: true,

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
              orderBy: [
                {
                  sequence: 'asc',
                },
                {
                  id: 'asc',
                },
              ],
              select: {
                id: true,
                sequence: true,
                periodStart: true,
                periodEnd: true,
                scheduledDate: true,
                amount: true,
                status: true,

                payment: {
                  select: {
                    id: true,
                    paymentNumber: true,
                    status: true,
                    paidAt: true,
                  },
                },
              },
            },
          },
        },

        terminationRequests: {
          orderBy: [
            {
              requestedAt: 'desc',
            },
            {
              id: 'desc',
            },
          ],
          select: {
            id: true,
            requesterRole: true,
            reason: true,
            status: true,
            decisionNote: true,
            requestedAt: true,
            decidedAt: true,
            effectiveAt: true,

            requester: {
              select: {
                id: true,
                fullName: true,
                username: true,
              },
            },

            decisionBy: {
              select: {
                id: true,
                fullName: true,
                username: true,
              },
            },
          },
        },

        historyEvents: {
          orderBy: [
            {
              occurredAt: 'desc',
            },
            {
              id: 'desc',
            },
          ],
          select: {
            id: true,
            kind: true,
            title: true,
            description: true,
            revisionNumber: true,
            occurredAt: true,
          },
        },
      },
    });

    if (contract === null) {
      return {
        kind: 'NOT_FOUND',
      };
    }

    const latestRevision = contract.revisions[0];

    if (latestRevision === undefined) {
      return {
        kind: 'INCONSISTENT',
      };
    }

    const [
      transactionTotal,
      transactions,
      revisionIdentityRows,
      scheduleIdentityRows,
      paymentIdentityRows,
      codeIdentityRows,
      linkRequestIdentityRows,
      tenantReviewIdentityRows,
    ] = await Promise.all([
      this.prisma.walletTransaction.count({
        where: {
          sourceObjectId: contract.id,
          type: {
            in: [...ADMIN_RENTAL_TRANSACTION_TYPES],
          },
        },
      }),

      this.prisma.walletTransaction.findMany({
        where: {
          sourceObjectId: contract.id,
          type: {
            in: [...ADMIN_RENTAL_TRANSACTION_TYPES],
          },
        },
        orderBy: [
          {
            occurredAt: 'desc',
          },
          {
            id: 'desc',
          },
        ],
        take: 6,
        select: {
          id: true,
          type: true,
          status: true,
          title: true,
          amount: true,
          currencyCode: true,
          occurredAt: true,

          user: {
            select: {
              id: true,
              fullName: true,
              username: true,
            },
          },
        },
      }),

      this.prisma.rentalContractRevision.findMany({
        where: {
          contractId: contract.id,
        },
        select: {
          id: true,
        },
      }),

      this.prisma.rentalScheduleItem.findMany({
        where: {
          revision: {
            is: {
              contractId: contract.id,
            },
          },
        },
        select: {
          id: true,
        },
      }),

      this.prisma.payment.findMany({
        where: {
          sourceModule: 'RENTALS',
          sourceObjectId: contract.id,
        },
        select: {
          id: true,
        },
      }),

      this.prisma.rentalContractCode.findMany({
        where: {
          contractId: contract.id,
        },
        select: {
          id: true,
        },
      }),

      this.prisma.rentalLinkRequest.findMany({
        where: {
          contractId: contract.id,
        },
        select: {
          id: true,
        },
      }),

      this.prisma.rentalTenantReview.findMany({
        where: {
          revision: {
            is: {
              contractId: contract.id,
            },
          },
        },
        select: {
          id: true,
        },
      }),
    ]);

    const auditWhere: Prisma.AuditEventWhereInput[] = [
      {
        entityType: 'RentalContract',
        entityId: contract.id,
      },
    ];

    this.addEntityAuditFilter(
      auditWhere,
      'RentalContractRevision',
      revisionIdentityRows.map((row) => row.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'RentalContractCode',
      codeIdentityRows.map((row) => row.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'RentalLinkRequest',
      linkRequestIdentityRows.map((row) => row.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'RentalTenantReview',
      tenantReviewIdentityRows.map((row) => row.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'RentalTerminationRequest',
      contract.terminationRequests.map((request) => request.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'RentalScheduleItem',
      scheduleIdentityRows.map((row) => row.id),
    );

    this.addEntityAuditFilter(
      auditWhere,
      'Payment',
      paymentIdentityRows.map((row) => row.id),
    );

    const auditEvents = await this.prisma.auditEvent.findMany({
      where: {
        OR: auditWhere,
      },
      orderBy: [
        {
          createdAt: 'desc',
        },
        {
          id: 'desc',
        },
      ],
      take: 50,
      select: {
        id: true,
        actorType: true,
        action: true,
        entityType: true,
        entityId: true,
        createdAt: true,

        actorUser: {
          select: {
            id: true,
            fullName: true,
            username: true,
          },
        },
      },
    });

    return {
      kind: 'FOUND',
      data: {
        id: contract.id,
        displayId: contract.displayId,
        status: contract.status,

        landlord: {
          id: contract.landlord.id,
          fullName: contract.landlord.fullName,
          username: contract.landlord.username,
        },

        tenant:
          contract.tenant === null
            ? null
            : {
                id: contract.tenant.id,
                fullName: contract.tenant.fullName,
                username: contract.tenant.username,
              },

        tenantLinkedAt: this.toIsoOrNull(contract.tenantLinkedAt),
        approvedAt: this.toIsoOrNull(contract.approvedAt),
        readyToStartAt: this.toIsoOrNull(contract.readyToStartAt),
        activatedAt: this.toIsoOrNull(contract.activatedAt),
        expiredAt: this.toIsoOrNull(contract.expiredAt),
        terminatedAt: this.toIsoOrNull(contract.terminatedAt),
        cancelledAt: this.toIsoOrNull(contract.cancelledAt),

        createdAt: contract.createdAt.toISOString(),
        updatedAt: contract.updatedAt.toISOString(),

        latestRevision: {
          id: latestRevision.id,
          revisionNumber: latestRevision.revisionNumber,
          contractName: latestRevision.contractName,
          startDate: this.toDateOnly(latestRevision.startDate),
          endDate: this.toDateOnly(latestRevision.endDate),
          monthlyRent:
            latestRevision.monthlyRent === null
              ? null
              : this.toNumber(latestRevision.monthlyRent),
          paymentFrequencyMonths: latestRevision.paymentFrequencyMonths,
          scheduledPaymentAmount: this.toNumber(
            latestRevision.scheduledPaymentAmount,
          ),
          pricingUnit: latestRevision.pricingUnit,
          unitPrice: this.toNumber(
            latestRevision.unitPrice ?? latestRevision.monthlyRent ?? 0,
          ),
          billingEveryUnits:
            latestRevision.billingEveryUnits ??
            latestRevision.paymentFrequencyMonths,
          securityDepositAmount: this.toNumber(
            latestRevision.securityDepositAmount,
          ),
          description: latestRevision.description,
          terms: latestRevision.terms,
          notes: latestRevision.notes,
          upfrontReceived: latestRevision.upfrontReceived,
          upfrontAmount: this.toNumber(latestRevision.upfrontAmount),
          upfrontFullMonthsCovered: latestRevision.upfrontFullMonthsCovered,
          upfrontRemainderAmount: this.toNumber(
            latestRevision.upfrontRemainderAmount,
          ),
          firstDeductionDate:
            latestRevision.firstDeductionDate === null
              ? null
              : this.toDateOnly(latestRevision.firstDeductionDate),
          createdAt: latestRevision.createdAt.toISOString(),

          property:
            latestRevision.property === null
              ? null
              : {
                  name: latestRevision.property.name,
                  type: latestRevision.property.type,
                  category: latestRevision.property.category,
                  subtype: effectiveSubtype(latestRevision.property),
                  attributes: this.toAttributes(
                    latestRevision.property.attributes,
                  ),
                  governorate: latestRevision.property.governorate,
                  cityArea: latestRevision.property.cityArea,
                  detailedAddress: latestRevision.property.detailedAddress,
                  buildingNumber: latestRevision.property.buildingNumber,
                  floorNumber: latestRevision.property.floorNumber,
                  unitNumber: latestRevision.property.unitNumber,
                  rooms: latestRevision.property.rooms,
                  bathrooms: latestRevision.property.bathrooms,
                  approximateAreaSqM:
                    latestRevision.property.approximateAreaSqM === null
                      ? null
                      : this.toNumber(
                          latestRevision.property.approximateAreaSqM,
                        ),
                  furnished: latestRevision.property.furnished,
                  description: latestRevision.property.description,
                },

          schedule: latestRevision.schedule.map((item) => ({
            id: item.id,
            sequence: item.sequence,
            periodStart: this.toDateOnly(item.periodStart),
            periodEnd: this.toDateOnly(item.periodEnd),
            scheduledDate: this.toDateOnly(item.scheduledDate),
            amount: this.toNumber(item.amount),
            status: item.status,

            payment:
              item.payment === null
                ? null
                : {
                    id: item.payment.id,
                    paymentNumber: item.payment.paymentNumber,
                    status: item.payment.status,
                    paidAt: this.toIsoOrNull(item.payment.paidAt),
                  },
          })),
        },

        transactions: {
          total: transactionTotal,

          items: transactions.map((transaction) => ({
            id: transaction.id,

            user: {
              id: transaction.user.id,
              fullName: transaction.user.fullName,
              username: transaction.user.username,
            },

            type: transaction.type as AdminRentalTransactionType,

            status: transaction.status,

            title: transaction.title,

            amount: this.toNumber(transaction.amount),

            currencyCode: 'JOD',

            occurredAt: transaction.occurredAt.toISOString(),
          })),
        },

        terminationRequests: contract.terminationRequests.map((request) => ({
          id: request.id,

          requester: {
            id: request.requester.id,
            fullName: request.requester.fullName,
            username: request.requester.username,
          },

          requesterRole: request.requesterRole,
          reason: request.reason,
          status: request.status,

          decisionBy:
            request.decisionBy === null
              ? null
              : {
                  id: request.decisionBy.id,
                  fullName: request.decisionBy.fullName,
                  username: request.decisionBy.username,
                },

          decisionNote: request.decisionNote,

          requestedAt: request.requestedAt.toISOString(),
          decidedAt: this.toIsoOrNull(request.decidedAt),
          effectiveAt: this.toIsoOrNull(request.effectiveAt),
        })),

        historyEvents: contract.historyEvents.map((event) => ({
          id: event.id,
          kind: event.kind,
          title: event.title,
          description: event.description,
          revisionNumber: event.revisionNumber,
          occurredAt: event.occurredAt.toISOString(),
        })),

        auditEvents: auditEvents.map((event) => ({
          id: event.id,
          actorType: event.actorType,

          actor:
            event.actorUser === null
              ? null
              : {
                  id: event.actorUser.id,
                  fullName: event.actorUser.fullName,
                  username: event.actorUser.username,
                },

          action: event.action,
          entityType: event.entityType,
          entityId: event.entityId,
          createdAt: event.createdAt.toISOString(),
        })),
      },
    };
  }

  private mapListRow(row: RentalListRawRow): AdminRentalListItem {
    return {
      id: row.id,
      displayId: row.displayId,
      revisionNumber: row.revisionNumber,
      contractName: row.contractName,

      landlord: {
        id: row.landlordId,
        fullName: row.landlordFullName,
        username: row.landlordUsername,
      },

      tenant:
        row.tenantId === null ||
        row.tenantFullName === null ||
        row.tenantUsername === null
          ? null
          : {
              id: row.tenantId,
              fullName: row.tenantFullName,
              username: row.tenantUsername,
            },

      status: row.status as AdminRentalListItem['status'],

      property:
        row.propertyName === null ||
        row.propertyCategory === null ||
        row.governorate === null ||
        row.cityArea === null
          ? null
          : {
              name: row.propertyName,

              type: row.propertyType as NonNullable<
                AdminRentalListItem['property']
              >['type'],

              category: row.propertyCategory as AdminRentalCategory,

              subtype: row.propertySubtype as RentalSubtypeCode | null,

              governorate: row.governorate,
              cityArea: row.cityArea,
            },

      monthlyRent:
        row.monthlyRent === null ? null : this.toNumber(row.monthlyRent),
      paymentFrequencyMonths: row.paymentFrequencyMonths,
      pricingUnit: row.pricingUnit as RentalPricingUnitCode,
      unitPrice: this.toNumber(row.unitPrice),
      billingEveryUnits: row.billingEveryUnits,
      startDate: this.toDateOnly(row.startDate),
      endDate: this.toDateOnly(row.endDate),
    };
  }

  private toAttributes(value: unknown): RentalAttributes {
    return typeof value === 'object' && value !== null && !Array.isArray(value)
      ? (value as RentalAttributes)
      : {};
  }

  private addEntityAuditFilter(
    target: Prisma.AuditEventWhereInput[],
    entityType: string,
    ids: string[],
  ): void {
    if (ids.length === 0) {
      return;
    }

    target.push({
      entityType,

      entityId: {
        in: ids,
      },
    });
  }

  private toDateOnly(value: Date): string {
    return value.toISOString().slice(0, 10);
  }

  private toIsoOrNull(value: Date | null): string | null {
    return value === null ? null : value.toISOString();
  }

  private toNumber(value: unknown): number {
    if (typeof value === 'number') {
      return value;
    }

    if (typeof value === 'bigint') {
      return Number(value);
    }

    if (typeof value === 'string') {
      return Number(value);
    }

    if (typeof value === 'object' && value !== null && 'toNumber' in value) {
      const candidate = value as {
        toNumber?: unknown;
      };

      if (typeof candidate.toNumber === 'function') {
        return (candidate.toNumber as () => number)();
      }
    }

    return Number.NaN;
  }
}
