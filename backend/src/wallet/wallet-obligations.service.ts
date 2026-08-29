import {
  ForbiddenException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';

import { WalletObligationsRepository } from './wallet-obligations.repository';
import { WalletRepository } from './wallet.repository';

type RentalSourceRecord = Awaited<
  ReturnType<WalletObligationsRepository['findRentalSources']>
>[number];

type Jam3eteSourceSnapshot = Awaited<
  ReturnType<WalletObligationsRepository['findJam3eteSources']>
>;

type Jam3eteSourceRecord = Jam3eteSourceSnapshot['associations'][number];

type Jam3etePaymentRecord = Jam3eteSourceSnapshot['payments'][number];

export interface SourcePaymentReference {
  paymentId: string;
  status: string;
  amount: number;
  dueDate: Date;
}

export interface RentalSourceObligation {
  sourceModule: 'RENTALS';

  contractId: string;
  sourceDisplayName: string;
  contractStatus: string;

  scheduleItemId: string;
  sequence: number;

  periodStart: Date;
  periodEnd: Date;
  dueDate: Date;

  amount: number;
  scheduleStatus: string;

  payment: SourcePaymentReference | null;
}

export interface Jam3eteSourceObligation {
  sourceModule: 'JAM3ETE';

  associationId: string;
  sourceDisplayName: string;
  associationStatus: string;

  shareId: string;
  shareNumber: number;

  cycleNumber: number;
  dueDate: Date;

  amount: number;

  payment: SourcePaymentReference | null;
}

export interface WalletSourceObligations {
  rental: RentalSourceObligation[];
  jam3ete: Jam3eteSourceObligation[];
}

@Injectable()
export class WalletObligationsService {
  constructor(
    private readonly walletRepository: WalletRepository,
    private readonly obligationsRepository: WalletObligationsRepository,
  ) {}

  async getSourceObligations(userId: string): Promise<WalletSourceObligations> {
    await this.assertActiveUser(userId);

    let rentalSources: RentalSourceRecord[];
    let jam3eteSnapshot: Jam3eteSourceSnapshot;

    try {
      [rentalSources, jam3eteSnapshot] = await Promise.all([
        this.obligationsRepository.findRentalSources(userId),
        this.obligationsRepository.findJam3eteSources(userId),
      ]);
    } catch {
      throw this.obligationsUnavailable();
    }

    return {
      rental: this.buildRentalObligations(rentalSources, userId),

      jam3ete: this.buildJam3eteObligations(jam3eteSnapshot, userId),
    };
  }

  private buildRentalObligations(
    contracts: RentalSourceRecord[],
    userId: string,
  ): RentalSourceObligation[] {
    const obligations: RentalSourceObligation[] = [];

    const scheduleItemIds = new Set<string>();

    for (const contract of contracts) {
      if (
        contract.id.trim().length === 0 ||
        contract.displayId.trim().length === 0 ||
        contract.tenantId !== userId ||
        contract.revisions.length !== 1
      ) {
        throw this.obligationsUnavailable();
      }

      const revision = contract.revisions[0];

      if (
        revision.id.trim().length === 0 ||
        revision.contractName.trim().length === 0 ||
        !Number.isInteger(revision.revisionNumber) ||
        revision.revisionNumber <= 0
      ) {
        throw this.obligationsUnavailable();
      }

      for (const item of revision.schedule) {
        if (
          item.id.trim().length === 0 ||
          item.revisionId !== revision.id ||
          !Number.isInteger(item.sequence) ||
          item.sequence <= 0 ||
          !this.isValidDate(item.periodStart) ||
          !this.isValidDate(item.periodEnd) ||
          !this.isValidDate(item.scheduledDate) ||
          item.periodEnd.getTime() < item.periodStart.getTime()
        ) {
          throw this.obligationsUnavailable();
        }

        if (scheduleItemIds.has(item.id)) {
          throw this.obligationsUnavailable();
        }

        scheduleItemIds.add(item.id);

        const amount = this.toPositiveMoney(item.amount);

        let payment: SourcePaymentReference | null = null;

        if (item.payment !== null) {
          const persistedPayment = item.payment;

          if (
            persistedPayment.id.trim().length === 0 ||
            persistedPayment.userId !== userId ||
            persistedPayment.rentalScheduleItemId !== item.id ||
            persistedPayment.sourceModule !== 'RENTALS' ||
            persistedPayment.sourceObjectId !== contract.id ||
            persistedPayment.currencyCode !== 'JOD' ||
            persistedPayment.jam3eteCycleNumber !== null ||
            persistedPayment.jam3eteShareNumber !== null ||
            persistedPayment.rentalPeriodStart === null ||
            persistedPayment.rentalPeriodEnd === null ||
            !this.isValidDate(persistedPayment.dueDate) ||
            !this.isValidDate(persistedPayment.rentalPeriodStart) ||
            !this.isValidDate(persistedPayment.rentalPeriodEnd) ||
            !this.sameDate(persistedPayment.dueDate, item.scheduledDate) ||
            !this.sameDate(
              persistedPayment.rentalPeriodStart,
              item.periodStart,
            ) ||
            !this.sameDate(persistedPayment.rentalPeriodEnd, item.periodEnd) ||
            !this.sameMoney(
              this.toPositiveMoney(persistedPayment.amount),
              amount,
            )
          ) {
            throw this.obligationsUnavailable();
          }

          if (persistedPayment.status === 'PAID') {
            throw this.obligationsUnavailable();
          }

          payment = {
            paymentId: persistedPayment.id,
            status: persistedPayment.status,
            amount: this.toPositiveMoney(persistedPayment.amount),
            dueDate: persistedPayment.dueDate,
          };
        }

        obligations.push({
          sourceModule: 'RENTALS',

          contractId: contract.id,
          sourceDisplayName: revision.contractName.trim(),
          contractStatus: contract.status,

          scheduleItemId: item.id,
          sequence: item.sequence,

          periodStart: item.periodStart,
          periodEnd: item.periodEnd,
          dueDate: item.scheduledDate,

          amount,
          scheduleStatus: item.status,

          payment,
        });
      }
    }

    return obligations;
  }

  private buildJam3eteObligations(
    snapshot: Jam3eteSourceSnapshot,
    userId: string,
  ): Jam3eteSourceObligation[] {
    const paymentsBySourceKey = this.indexJam3etePayments(
      snapshot.payments,
      userId,
    );

    const obligations: Jam3eteSourceObligation[] = [];

    for (const association of snapshot.associations) {
      this.validateJam3eteSource(association, userId);

      const member = association.members[0];

      if (member === undefined) {
        throw this.obligationsUnavailable();
      }

      const contributionAmount = this.toPositiveMoney(
        association.monthlyContributionPerShare,
      );

      for (const share of member.shares) {
        for (const turn of association.receivingTurns) {
          const sourceKey = this.jam3etePaymentKey(
            association.id,
            turn.turnNumber,
            share.shareNumber,
          );

          const persistedPayment = paymentsBySourceKey.get(sourceKey) ?? null;

          if (persistedPayment?.status === 'PAID') {
            continue;
          }

          let payment: SourcePaymentReference | null = null;

          if (persistedPayment !== null) {
            if (
              !this.sameMoney(
                this.toPositiveMoney(persistedPayment.amount),
                contributionAmount,
              ) ||
              !this.sameDate(persistedPayment.dueDate, turn.scheduledDate)
            ) {
              throw this.obligationsUnavailable();
            }

            payment = {
              paymentId: persistedPayment.id,
              status: persistedPayment.status,
              amount: this.toPositiveMoney(persistedPayment.amount),
              dueDate: persistedPayment.dueDate,
            };
          }

          obligations.push({
            sourceModule: 'JAM3ETE',

            associationId: association.id,
            sourceDisplayName: association.name.trim(),
            associationStatus: association.status,

            shareId: share.id,
            shareNumber: share.shareNumber,

            cycleNumber: turn.turnNumber,
            dueDate: turn.scheduledDate,

            amount: contributionAmount,

            payment,
          });
        }
      }
    }

    return obligations;
  }

  private validateJam3eteSource(
    association: Jam3eteSourceRecord,
    userId: string,
  ): void {
    if (
      association.id.trim().length === 0 ||
      association.name.trim().length === 0 ||
      !Number.isInteger(association.totalShares) ||
      association.totalShares <= 0 ||
      association.members.length !== 1
    ) {
      throw this.obligationsUnavailable();
    }

    const member = association.members[0];

    if (
      member.id.trim().length === 0 ||
      member.associationId !== association.id ||
      member.userId !== userId ||
      member.status !== 'ACTIVE' ||
      member.shares.length === 0
    ) {
      throw this.obligationsUnavailable();
    }

    if (association.receivingTurns.length !== association.totalShares) {
      throw this.obligationsUnavailable();
    }

    const turnNumbers = new Set<number>();
    const receivingShareIds = new Set<string>();

    for (let index = 0; index < association.receivingTurns.length; index += 1) {
      const turn = association.receivingTurns[index];

      const expectedTurnNumber = index + 1;

      if (
        turn.id.trim().length === 0 ||
        turn.associationId !== association.id ||
        turn.shareId === null ||
        turn.shareId.trim().length === 0 ||
        turn.turnNumber !== expectedTurnNumber ||
        !Number.isInteger(turn.turnNumber) ||
        turn.turnNumber <= 0 ||
        turn.turnNumber > association.totalShares ||
        !this.isValidDate(turn.scheduledDate)
      ) {
        throw this.obligationsUnavailable();
      }

      if (turnNumbers.has(turn.turnNumber)) {
        throw this.obligationsUnavailable();
      }

      turnNumbers.add(turn.turnNumber);

      if (receivingShareIds.has(turn.shareId)) {
        throw this.obligationsUnavailable();
      }

      receivingShareIds.add(turn.shareId);
    }

    const memberShareNumbers = new Set<number>();
    const memberShareIds = new Set<string>();

    for (const share of member.shares) {
      if (
        share.id.trim().length === 0 ||
        share.associationId !== association.id ||
        share.memberId !== member.id ||
        (share.status !== 'APPROVED' && share.status !== 'ACTIVE') ||
        !Number.isInteger(share.shareNumber) ||
        share.shareNumber <= 0 ||
        share.shareNumber > association.totalShares
      ) {
        throw this.obligationsUnavailable();
      }

      if (memberShareNumbers.has(share.shareNumber)) {
        throw this.obligationsUnavailable();
      }

      memberShareNumbers.add(share.shareNumber);

      if (memberShareIds.has(share.id)) {
        throw this.obligationsUnavailable();
      }

      memberShareIds.add(share.id);
    }

    this.toPositiveMoney(association.monthlyContributionPerShare);
  }

  private indexJam3etePayments(
    payments: Jam3etePaymentRecord[],
    userId: string,
  ): Map<string, Jam3etePaymentRecord> {
    const result = new Map<string, Jam3etePaymentRecord>();

    for (const payment of payments) {
      if (
        payment.id.trim().length === 0 ||
        payment.userId !== userId ||
        payment.sourceModule !== 'JAM3ETE' ||
        payment.sourceObjectId.trim().length === 0 ||
        payment.sourceDisplayName.trim().length === 0 ||
        payment.currencyCode !== 'JOD' ||
        payment.jam3eteCycleNumber === null ||
        payment.jam3eteShareNumber === null ||
        !Number.isInteger(payment.jam3eteCycleNumber) ||
        payment.jam3eteCycleNumber <= 0 ||
        !Number.isInteger(payment.jam3eteShareNumber) ||
        payment.jam3eteShareNumber <= 0 ||
        !this.isValidDate(payment.dueDate)
      ) {
        throw this.obligationsUnavailable();
      }

      this.toPositiveMoney(payment.amount);

      const key = this.jam3etePaymentKey(
        payment.sourceObjectId,
        payment.jam3eteCycleNumber,
        payment.jam3eteShareNumber,
      );

      if (result.has(key)) {
        throw this.obligationsUnavailable();
      }

      result.set(key, payment);
    }

    return result;
  }

  private async assertActiveUser(userId: string): Promise<void> {
    let user: Awaited<ReturnType<WalletRepository['findUserAccess']>>;

    try {
      user = await this.walletRepository.findUserAccess(userId);
    } catch {
      throw this.obligationsUnavailable();
    }

    if (user !== null && user.status === 'ACTIVE') {
      return;
    }

    throw new ForbiddenException({
      code: 'WALLET_OBLIGATIONS_FORBIDDEN',
      message: 'You are not allowed to access Wallet source obligations.',
      errors: [],
    });
  }

  private jam3etePaymentKey(
    associationId: string,
    cycleNumber: number,
    shareNumber: number,
  ): string {
    return `${associationId}:${cycleNumber}:${shareNumber}`;
  }

  private isValidDate(value: Date): boolean {
    return Number.isFinite(value.getTime());
  }

  private sameDate(left: Date, right: Date): boolean {
    return (
      left.getUTCFullYear() === right.getUTCFullYear() &&
      left.getUTCMonth() === right.getUTCMonth() &&
      left.getUTCDate() === right.getUTCDate()
    );
  }

  private toPositiveMoney(value: { toString(): string }): number {
    const numberValue = Number(value.toString());

    if (!Number.isFinite(numberValue) || numberValue <= 0) {
      throw this.obligationsUnavailable();
    }

    const cents = Math.round(numberValue * 100);

    if (!Number.isSafeInteger(cents) || cents <= 0) {
      throw this.obligationsUnavailable();
    }

    return cents / 100;
  }

  private sameMoney(left: number, right: number): boolean {
    return Math.round(left * 100) === Math.round(right * 100);
  }

  private obligationsUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
      message:
        'Wallet source obligation information is temporarily unavailable.',
      errors: [],
    });
  }
}
