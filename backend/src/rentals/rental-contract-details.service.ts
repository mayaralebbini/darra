import {
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { toRentalAttachmentViews } from './rental-contract-attachment.policy';
import { RentalContractDetailsRepository } from './rental-contract-details.repository';
import {
  ResolvedPropertyAsset,
  ResolvedRevisionPricing,
  decimalToNumber,
  propertyColumnsAreConsistent,
  resolvePropertyAsset,
  resolveRevisionPricing,
  scheduleAmountsAreConsistent,
} from './rental-revision-pricing';

type RentalContractDetailsRecord = NonNullable<
  Awaited<ReturnType<RentalContractDetailsRepository['findContractDetails']>>
>;

type RentalContractDetailsRevision =
  RentalContractDetailsRecord['revisions'][number];

type RentalPaymentRecord = Awaited<
  ReturnType<RentalContractDetailsRepository['findLatestPayments']>
>[number];

type RentalHistoryRecord = Awaited<
  ReturnType<RentalContractDetailsRepository['findContractHistory']>
>[number];

type RentalContractRoleValue = 'LANDLORD' | 'TENANT';

@Injectable()
export class RentalContractDetailsService {
  constructor(private readonly repository: RentalContractDetailsRepository) {}

  async getContractDetails(contractId: string, actorUserId: string) {
    const record = await this.repository.findContractDetails(contractId);

    if (record === null) {
      throw this.contractNotFound();
    }

    const role = this.resolveRole(record, actorUserId);

    this.validateContractRelationship(record);

    if (record.revisions.length !== 1) {
      throw this.contractUnavailable();
    }

    const revision = record.revisions[0];

    if (revision.property === null) {
      throw this.contractUnavailable();
    }

    const { asset, pricing } = this.validateRevisionIntegrity(revision);

    const pendingTermination = record.terminationRequests[0];

    this.validateLifecycleIntegrity(record, pendingTermination);

    const permissions = {
      canEdit: role === 'LANDLORD' && record.status === 'RETURNED_WITH_NOTES',

      canRequestTermination:
        record.tenantId !== null &&
        record.status === 'ACTIVE' &&
        pendingTermination === undefined,

      canReviewTermination:
        record.status === 'TERMINATION_REQUESTED' &&
        pendingTermination !== undefined &&
        pendingTermination.requesterUserId !== actorUserId,
    };

    const property = revision.property;

    const baseResponse = {
      contractId: record.id,
      displayId: record.displayId,
      contractName: revision.contractName,

      role,
      status: record.status,
      revisionNumber: revision.revisionNumber,

      landlord: {
        userId: record.landlord.id,
        fullName: record.landlord.fullName.trim(),
      },

      tenant:
        record.tenant === null
          ? null
          : {
              userId: record.tenant.id,
              fullName: record.tenant.fullName.trim(),
            },

      category: asset.category,

      property: {
        name: property.name,
        type: property.type,
        category: asset.category,
        subtype: asset.subtype,
        attributes: asset.attributes,
        governorate: property.governorate,
        cityArea: property.cityArea,
        detailedAddress: property.detailedAddress,

        buildingNumber: property.buildingNumber,
        floorNumber: property.floorNumber,
        unitNumber: property.unitNumber,

        rooms: property.rooms,
        bathrooms: property.bathrooms,
        approximateAreaSqM: decimalToNumber(property.approximateAreaSqM),

        furnished: property.furnished,
        description: property.description,
      },

      startDate: this.formatDateOnly(revision.startDate),
      endDate: this.formatDateOnly(revision.endDate),

      description: revision.description,
      terms: revision.terms,
      notes: revision.notes,

      attachments: toRentalAttachmentViews(
        revision.attachments,
        revision.revisionNumber,
      ),

      termination:
        pendingTermination === undefined
          ? null
          : {
              requestId: pendingTermination.id,
              status: pendingTermination.status,
              requestedAt: pendingTermination.requestedAt.toISOString(),
              requestedByRole: pendingTermination.requesterRole,
            },

      permissions,
    };

    if (!this.hasPersistedPaymentConfiguration(record.status)) {
      return baseResponse;
    }

    return {
      ...baseResponse,

      monthlyRent: pricing.monthlyRent,
      paymentFrequencyMonths: pricing.paymentFrequencyMonths,
      scheduledPaymentAmount: pricing.scheduledPaymentAmount,

      pricingUnit: pricing.pricingUnit,
      unitPrice: pricing.unitPrice,
      billingEveryUnits: pricing.billingEveryUnits,
      securityDepositAmount: pricing.securityDepositAmount,

      upfront: {
        received: revision.upfrontReceived,
        amount: this.toNumber(revision.upfrontAmount),
        fullMonthsCovered: revision.upfrontFullMonthsCovered,
        remainderAmount: this.toNumber(revision.upfrontRemainderAmount),
        firstDeductionDate:
          revision.firstDeductionDate === null
            ? null
            : this.formatDateOnly(revision.firstDeductionDate),
      },

      schedule: revision.schedule.map((item) => {
        return {
          sequence: item.sequence,
          periodStart: this.formatDateOnly(item.periodStart),
          periodEnd: this.formatDateOnly(item.periodEnd),
          scheduledDate: this.formatDateOnly(item.scheduledDate),
          amount: this.toNumber(item.amount),
          status: item.status,
        };
      }),
    };
  }

  async getLatestPayments(contractId: string, actorUserId: string) {
    const access = await this.repository.findContractAccess(contractId);

    if (access === null) {
      throw this.contractNotFound();
    }

    this.resolveRole(access, actorUserId);

    if (!this.hasPersistedPaymentConfiguration(access.status)) {
      return {
        contractId: access.id,
        payments: [],
      };
    }

    const records = await this.repository.findLatestPayments(contractId);

    this.validatePaymentRecords(records, contractId);

    return {
      contractId: access.id,

      payments: records.map((payment) => {
        const scheduleItem = payment.rentalScheduleItem;

        if (
          scheduleItem === null ||
          payment.rentalPeriodStart === null ||
          payment.rentalPeriodEnd === null
        ) {
          throw this.contractUnavailable();
        }

        return {
          paymentId: payment.id,
          paymentNumber: payment.paymentNumber.trim(),
          sequence: scheduleItem.sequence,

          periodStart: this.formatDateOnly(payment.rentalPeriodStart),
          periodEnd: this.formatDateOnly(payment.rentalPeriodEnd),
          scheduledDate: this.formatDateOnly(payment.dueDate),

          amount: this.toNumber(payment.amount),
          status: payment.status,

          transactionId: payment.transaction?.id ?? null,

          paidAt: payment.paidAt === null ? null : payment.paidAt.toISOString(),
        };
      }),
    };
  }

  async getContractHistory(contractId: string, actorUserId: string) {
    const access = await this.repository.findContractAccess(contractId);

    if (access === null) {
      throw this.contractNotFound();
    }

    this.resolveRole(access, actorUserId);

    const records = await this.repository.findContractHistory(contractId);

    this.validateHistoryRecords(records);

    return {
      contractId: access.id,

      items: records.map((event) => {
        return {
          kind: event.kind,
          title: event.title.trim(),
          description: event.description.trim(),
          revisionNumber: event.revisionNumber,
          occurredAt: event.occurredAt.toISOString(),
        };
      }),
    };
  }

  private resolveRole(
    record: {
      landlordId: string;
      tenantId: string | null;
    },
    actorUserId: string,
  ): RentalContractRoleValue {
    if (record.landlordId === actorUserId) {
      return 'LANDLORD';
    }

    if (record.tenantId === actorUserId) {
      return 'TENANT';
    }

    throw this.contractForbidden();
  }

  private validateContractRelationship(
    record: RentalContractDetailsRecord,
  ): void {
    if (
      record.displayId.trim().length === 0 ||
      record.landlord.id !== record.landlordId ||
      record.landlord.fullName.trim().length === 0
    ) {
      throw this.contractUnavailable();
    }

    if (record.tenantId === null) {
      if (record.tenant !== null) {
        throw this.contractUnavailable();
      }

      return;
    }

    if (
      record.tenant === null ||
      record.tenant.id !== record.tenantId ||
      record.tenant.fullName.trim().length === 0
    ) {
      throw this.contractUnavailable();
    }
  }

  private validateLifecycleIntegrity(
    record: RentalContractDetailsRecord,
    pendingTermination:
      RentalContractDetailsRecord['terminationRequests'][number] | undefined,
  ): void {
    const revision = record.revisions[0];

    if (revision === undefined) {
      throw this.contractUnavailable();
    }

    const tenantReview = revision.tenantReview;

    if (
      record.status === 'WAITING_FOR_TENANT_VERIFICATION' ||
      record.status === 'TENANT_VERIFICATION_REJECTED'
    ) {
      if (record.tenantId !== null) {
        throw this.contractUnavailable();
      }
    }

    if (record.status === 'WAITING_FOR_TENANT_REVIEW') {
      if (
        record.tenantId === null ||
        tenantReview === null ||
        tenantReview.tenantId !== record.tenantId ||
        tenantReview.status !== 'PENDING'
      ) {
        throw this.contractUnavailable();
      }
    }

    if (record.status === 'RETURNED_WITH_NOTES') {
      if (
        record.tenantId === null ||
        tenantReview === null ||
        tenantReview.tenantId !== record.tenantId ||
        tenantReview.status !== 'RETURNED_WITH_NOTES'
      ) {
        throw this.contractUnavailable();
      }
    }

    if (
      this.requiresApprovedTenantReview(record.status) &&
      (record.tenantId === null ||
        tenantReview === null ||
        tenantReview.tenantId !== record.tenantId ||
        tenantReview.status !== 'APPROVED')
    ) {
      throw this.contractUnavailable();
    }

    if (
      tenantReview?.status === 'PENDING' &&
      record.status !== 'WAITING_FOR_TENANT_REVIEW'
    ) {
      throw this.contractUnavailable();
    }

    if (record.status === 'TERMINATION_REQUESTED') {
      if (record.tenantId === null || pendingTermination === undefined) {
        throw this.contractUnavailable();
      }
    } else if (pendingTermination !== undefined) {
      throw this.contractUnavailable();
    }

    if (pendingTermination === undefined) {
      return;
    }

    if (
      pendingTermination.status !== 'PENDING' ||
      (pendingTermination.requesterUserId !== record.landlordId &&
        pendingTermination.requesterUserId !== record.tenantId)
    ) {
      throw this.contractUnavailable();
    }

    const expectedRequesterRole =
      pendingTermination.requesterUserId === record.landlordId
        ? 'LANDLORD'
        : 'TENANT';

    if (pendingTermination.requesterRole !== expectedRequesterRole) {
      throw this.contractUnavailable();
    }
  }

  private validateRevisionIntegrity(revision: RentalContractDetailsRevision): {
    asset: ResolvedPropertyAsset;
    pricing: ResolvedRevisionPricing;
  } {
    if (
      !Number.isInteger(revision.revisionNumber) ||
      revision.revisionNumber <= 0 ||
      revision.contractName.trim().length === 0
    ) {
      throw this.contractUnavailable();
    }

    if (
      !Number.isFinite(revision.startDate.getTime()) ||
      !Number.isFinite(revision.endDate.getTime()) ||
      revision.endDate.getTime() < revision.startDate.getTime() ||
      // Only a one-day DAY contract may start and end on the same date.
      (revision.pricingUnit !== 'DAY' &&
        revision.endDate.getTime() === revision.startDate.getTime())
    ) {
      throw this.contractUnavailable();
    }

    if (revision.property === null) {
      throw this.contractUnavailable();
    }

    const asset = resolvePropertyAsset(revision.property);

    if (asset === null) {
      throw this.contractUnavailable();
    }

    const pricing = resolveRevisionPricing(revision, asset.category);

    if (pricing === null) {
      throw this.contractUnavailable();
    }

    const upfrontAmount = this.toNumber(revision.upfrontAmount);

    const upfrontRemainderAmount = this.toNumber(
      revision.upfrontRemainderAmount,
    );

    if (
      upfrontAmount < 0 ||
      upfrontRemainderAmount < 0 ||
      !Number.isInteger(revision.upfrontFullMonthsCovered) ||
      revision.upfrontFullMonthsCovered < 0
    ) {
      throw this.contractUnavailable();
    }

    if (
      !revision.upfrontReceived &&
      (!this.sameMoney(upfrontAmount, 0) ||
        revision.upfrontFullMonthsCovered !== 0 ||
        !this.sameMoney(upfrontRemainderAmount, 0))
    ) {
      throw this.contractUnavailable();
    }

    if (revision.upfrontReceived && upfrontAmount <= 0) {
      throw this.contractUnavailable();
    }

    if (
      revision.firstDeductionDate !== null &&
      (!Number.isFinite(revision.firstDeductionDate.getTime()) ||
        revision.firstDeductionDate.getTime() < revision.startDate.getTime() ||
        revision.firstDeductionDate.getTime() > revision.endDate.getTime())
    ) {
      throw this.contractUnavailable();
    }

    this.validateProperty(revision, asset);

    const seenSequences = new Set<number>();

    for (const item of revision.schedule) {
      if (
        !Number.isInteger(item.sequence) ||
        item.sequence <= 0 ||
        seenSequences.has(item.sequence)
      ) {
        throw this.contractUnavailable();
      }

      seenSequences.add(item.sequence);

      if (
        !Number.isFinite(item.periodStart.getTime()) ||
        !Number.isFinite(item.periodEnd.getTime()) ||
        !Number.isFinite(item.scheduledDate.getTime()) ||
        item.periodEnd.getTime() < item.periodStart.getTime()
      ) {
        throw this.contractUnavailable();
      }

      if (
        item.periodStart.getTime() < revision.startDate.getTime() ||
        item.periodEnd.getTime() > revision.endDate.getTime() ||
        item.scheduledDate.getTime() < revision.startDate.getTime() ||
        item.scheduledDate.getTime() > revision.endDate.getTime()
      ) {
        throw this.contractUnavailable();
      }
    }

    if (
      !scheduleAmountsAreConsistent(
        pricing,
        revision.schedule.map((item) => this.toNumber(item.amount)),
      )
    ) {
      throw this.contractUnavailable();
    }

    return { asset, pricing };
  }

  private validateProperty(
    revision: RentalContractDetailsRevision,
    asset: ResolvedPropertyAsset,
  ): void {
    const property = revision.property;

    if (property === null) {
      throw this.contractUnavailable();
    }

    if (
      property.name.trim().length === 0 ||
      property.governorate.trim().length === 0 ||
      property.cityArea.trim().length === 0 ||
      property.detailedAddress.trim().length === 0 ||
      !propertyColumnsAreConsistent(property, asset, 1)
    ) {
      throw this.contractUnavailable();
    }
  }

  private validatePaymentRecords(
    records: RentalPaymentRecord[],
    contractId: string,
  ): void {
    if (records.length > 6) {
      throw this.contractUnavailable();
    }

    const seenPaymentIds = new Set<string>();
    const seenSequences = new Set<number>();

    let previousDueDate: Date | null = null;

    for (const payment of records) {
      if (
        payment.id.trim().length === 0 ||
        payment.paymentNumber.trim().length === 0 ||
        seenPaymentIds.has(payment.id)
      ) {
        throw this.contractUnavailable();
      }

      seenPaymentIds.add(payment.id);

      if (
        payment.currencyCode !== 'JOD' ||
        !Number.isFinite(payment.dueDate.getTime())
      ) {
        throw this.contractUnavailable();
      }

      if (
        previousDueDate !== null &&
        payment.dueDate.getTime() > previousDueDate.getTime()
      ) {
        throw this.contractUnavailable();
      }

      previousDueDate = payment.dueDate;

      const scheduleItem = payment.rentalScheduleItem;

      if (
        scheduleItem === null ||
        scheduleItem.revision.contractId !== contractId ||
        !Number.isInteger(scheduleItem.sequence) ||
        scheduleItem.sequence <= 0 ||
        seenSequences.has(scheduleItem.sequence)
      ) {
        throw this.contractUnavailable();
      }

      seenSequences.add(scheduleItem.sequence);

      if (
        payment.rentalPeriodStart === null ||
        payment.rentalPeriodEnd === null ||
        !Number.isFinite(payment.rentalPeriodStart.getTime()) ||
        !Number.isFinite(payment.rentalPeriodEnd.getTime()) ||
        payment.rentalPeriodEnd.getTime() < payment.rentalPeriodStart.getTime()
      ) {
        throw this.contractUnavailable();
      }

      if (
        !this.sameDateOnly(
          payment.rentalPeriodStart,
          scheduleItem.periodStart,
        ) ||
        !this.sameDateOnly(payment.rentalPeriodEnd, scheduleItem.periodEnd) ||
        !this.sameDateOnly(payment.dueDate, scheduleItem.scheduledDate)
      ) {
        throw this.contractUnavailable();
      }

      const paymentAmount = this.toNumber(payment.amount);

      const scheduledAmount = this.toNumber(scheduleItem.amount);

      if (
        paymentAmount <= 0 ||
        scheduledAmount <= 0 ||
        !this.sameMoney(paymentAmount, scheduledAmount)
      ) {
        throw this.contractUnavailable();
      }

      if (payment.paidAt !== null && payment.status !== 'PAID') {
        throw this.contractUnavailable();
      }

      if (
        payment.paidAt !== null &&
        !Number.isFinite(payment.paidAt.getTime())
      ) {
        throw this.contractUnavailable();
      }

      if (
        payment.transaction !== null &&
        payment.transaction.id.trim().length === 0
      ) {
        throw this.contractUnavailable();
      }
    }
  }

  private validateHistoryRecords(records: RentalHistoryRecord[]): void {
    let previousOccurredAt: Date | null = null;

    for (const event of records) {
      if (
        event.title.trim().length === 0 ||
        event.description.trim().length === 0 ||
        !Number.isFinite(event.occurredAt.getTime())
      ) {
        throw this.contractUnavailable();
      }

      if (
        event.revisionNumber !== null &&
        (!Number.isInteger(event.revisionNumber) || event.revisionNumber <= 0)
      ) {
        throw this.contractUnavailable();
      }

      if (
        previousOccurredAt !== null &&
        event.occurredAt.getTime() > previousOccurredAt.getTime()
      ) {
        throw this.contractUnavailable();
      }

      previousOccurredAt = event.occurredAt;
    }
  }

  private hasPersistedPaymentConfiguration(status: string): boolean {
    return (
      status === 'APPROVED' ||
      status === 'READY_TO_START' ||
      status === 'ACTIVE' ||
      status === 'EXPIRED' ||
      status === 'TERMINATION_REQUESTED' ||
      status === 'TERMINATION_REJECTED' ||
      status === 'TERMINATED'
    );
  }

  private requiresApprovedTenantReview(status: string): boolean {
    return this.hasPersistedPaymentConfiguration(status);
  }

  private sameMoney(left: number, right: number): boolean {
    return Math.abs(left - right) < 0.000001;
  }

  private sameDateOnly(left: Date, right: Date): boolean {
    return this.formatDateOnly(left) === this.formatDateOnly(right);
  }

  private toNumber(value: { toString(): string }): number {
    const result = Number(value.toString());

    if (!Number.isFinite(result)) {
      throw this.contractUnavailable();
    }

    return result;
  }

  private formatDateOnly(value: Date): string {
    if (!Number.isFinite(value.getTime())) {
      throw this.contractUnavailable();
    }

    return value.toISOString().slice(0, 10);
  }

  private contractNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'The rental contract could not be found.',
      errors: [],
    });
  }

  private contractForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'RENTAL_CONTRACT_FORBIDDEN',
      message: 'You are not authorized to access this rental contract.',
      errors: [],
    });
  }

  private contractUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'RENTAL_CONTRACT_UNAVAILABLE',
      message: 'Rental contract data is temporarily unavailable.',
      errors: [],
    });
  }
}
