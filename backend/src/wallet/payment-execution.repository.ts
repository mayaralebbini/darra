import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';
import type {
  Jam3etePaymentExecutionRepositoryInput,
  OverdueReconciliationResult,
  PaymentExecutionData,
  PaymentExecutionFailureReason,
  PaymentExecutionRepositoryResult,
  PaymentRetryTarget,
  RentalPaymentExecutionRepositoryInput,
} from './payment-execution.types';

const ACTIVE_RENTAL_PAYMENT_STATUSES = [
  'ACTIVE',
  'TERMINATION_REQUESTED',
  'TERMINATION_REJECTED',
] as const;

@Injectable()
export class PaymentExecutionRepository {
  constructor(private readonly prisma: PrismaService) {}

  findRetryTarget(paymentId: string): Promise<PaymentRetryTarget | null> {
    return this.prisma.payment
      .findUnique({
        where: {
          id: paymentId,
        },
        select: {
          id: true,
          userId: true,
          sourceModule: true,
          sourceObjectId: true,
          rentalScheduleItemId: true,
          jam3eteCycleNumber: true,
          jam3eteShareNumber: true,
        },
      })
      .then((payment) => {
        if (payment === null) {
          return null;
        }

        return {
          paymentId: payment.id,
          userId: payment.userId,
          sourceModule: payment.sourceModule,
          sourceObjectId: payment.sourceObjectId,
          rentalScheduleItemId: payment.rentalScheduleItemId,
          jam3eteCycleNumber: payment.jam3eteCycleNumber,
          jam3eteShareNumber: payment.jam3eteShareNumber,
        };
      });
  }

  async executeRentalPayment(
    input: RentalPaymentExecutionRepositoryInput,
  ): Promise<PaymentExecutionRepositoryResult> {
    return this.prisma.$transaction(async (transaction) => {
      const preliminary = await transaction.rentalScheduleItem.findUnique({
        where: {
          id: input.scheduleItemId,
        },
        select: {
          revision: {
            select: {
              contractId: true,
            },
          },
        },
      });

      if (preliminary === null) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      const contractLocks = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_contracts
        WHERE id = ${preliminary.revision.contractId}::uuid
        FOR UPDATE
      `;

      if (contractLocks.length !== 1) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      const scheduleLocks = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM rental_schedule_items
        WHERE id = ${input.scheduleItemId}::uuid
        FOR UPDATE
      `;

      if (scheduleLocks.length !== 1) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      const scheduleItem = await transaction.rentalScheduleItem.findUnique({
        where: {
          id: input.scheduleItemId,
        },
        select: {
          id: true,
          revisionId: true,
          sequence: true,
          periodStart: true,
          periodEnd: true,
          scheduledDate: true,
          amount: true,
          status: true,

          payment: {
            select: {
              id: true,
              userId: true,
              rentalScheduleItemId: true,
              paymentNumber: true,
              sourceModule: true,
              sourceObjectId: true,
              sourceDisplayName: true,
              amount: true,
              currencyCode: true,
              status: true,
              dueDate: true,
              rentalPeriodStart: true,
              rentalPeriodEnd: true,
              jam3eteCycleNumber: true,
              jam3eteShareNumber: true,
              paidAt: true,
              transaction: {
                select: {
                  id: true,
                  userId: true,
                  type: true,
                  status: true,
                  amount: true,
                  currencyCode: true,
                  sourceObjectId: true,
                },
              },
            },
          },

          revision: {
            select: {
              id: true,
              revisionNumber: true,
              contractName: true,
              contract: {
                select: {
                  id: true,
                  landlordId: true,
                  tenantId: true,
                  status: true,
                },
              },
            },
          },
        },
      });

      if (scheduleItem === null) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      const contract = scheduleItem.revision.contract;

      if (
        contract.id !== preliminary.revision.contractId ||
        contract.tenantId === null ||
        !ACTIVE_RENTAL_PAYMENT_STATUSES.includes(
          contract.status as (typeof ACTIVE_RENTAL_PAYMENT_STATUSES)[number],
        )
      ) {
        return {
          kind: 'SOURCE_STATE_CONFLICT',
        };
      }

      const latestRevision = await transaction.rentalContractRevision.findFirst(
        {
          where: {
            contractId: contract.id,
          },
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
          select: {
            id: true,
          },
        },
      );

      if (
        latestRevision === null ||
        latestRevision.id !== scheduleItem.revisionId ||
        scheduleItem.periodEnd.getTime() < scheduleItem.periodStart.getTime() ||
        !this.isPositiveMoney(scheduleItem.amount)
      ) {
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      if (
        this.startOfUtcDay(scheduleItem.scheduledDate) >
        this.startOfUtcDay(input.now)
      ) {
        return {
          kind: 'NOT_DUE',
        };
      }

      const userLocks = await transaction.$queryRaw<
        Array<{
          id: string;
          status: string;
        }>
      >`
        SELECT id, status::text AS status
        FROM users
        WHERE id = ${contract.tenantId}::uuid
        FOR NO KEY UPDATE
      `;

      if (userLocks.length !== 1 || userLocks[0].status !== 'ACTIVE') {
        return {
          kind: 'USER_FORBIDDEN',
        };
      }

      const idempotencyClaim = await transaction.idempotencyRecord.createMany({
        data: {
          userId: contract.tenantId,
          scope: input.idempotencyScope,
          keyHash: input.idempotencyKeyHash,
          requestHash: input.requestHash,
          status: 'PROCESSING',
          expiresAt: input.idempotencyExpiresAt,
        },
        skipDuplicates: true,
      });

      if (idempotencyClaim.count === 0) {
        const existing = await transaction.idempotencyRecord.findUniqueOrThrow({
          where: {
            userId_scope_keyHash: {
              userId: contract.tenantId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
          select: {
            requestHash: true,
            status: true,
            responseCode: true,
            responseBody: true,
          },
        });

        if (existing.requestHash !== input.requestHash) {
          return {
            kind: 'IDEMPOTENCY_CONFLICT',
          };
        }

        if (
          existing.status === 'COMPLETED' &&
          existing.responseCode === 'PAYMENT_ATTEMPT_RECORDED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as PaymentExecutionData,
          };
        }

        return {
          kind: 'IDEMPOTENCY_IN_PROGRESS',
        };
      }

      const releaseIdempotencyClaim = async (): Promise<void> => {
        await transaction.idempotencyRecord.delete({
          where: {
            userId_scope_keyHash: {
              userId: contract.tenantId!,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
        });
      };

      let payment = scheduleItem.payment;

      if (
        payment === null &&
        scheduleItem.status !== 'SCHEDULED' &&
        scheduleItem.status !== 'DUE' &&
        scheduleItem.status !== 'OVERDUE'
      ) {
        await releaseIdempotencyClaim();
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      if (payment !== null) {
        if (
          !this.isValidRentalPayment(
            payment,
            scheduleItem,
            contract.tenantId,
            contract.id,
          )
        ) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        if (input.mode === 'RETRY') {
          if (
            input.expectedPaymentId === null ||
            payment.id !== input.expectedPaymentId
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'SOURCE_STATE_CONFLICT',
            };
          }

          if (payment.status === 'PAID') {
            const data = this.alreadyPaidData(payment);
            await releaseIdempotencyClaim();
            return {
              kind: 'ALREADY_PAID',
              data,
            };
          }

          if (payment.status !== 'FAILED' && payment.status !== 'OVERDUE') {
            await releaseIdempotencyClaim();
            return {
              kind: 'RETRY_NOT_ALLOWED',
            };
          }

          if (
            payment.transaction === null ||
            payment.transaction.status !== 'FAILED' ||
            payment.transaction.userId !== contract.tenantId ||
            payment.transaction.type !== 'RENTAL_PAID' ||
            payment.transaction.sourceObjectId !== contract.id ||
            payment.transaction.currencyCode !== 'JOD' ||
            !this.sameMoney(payment.transaction.amount, scheduleItem.amount)
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'DATA_INCONSISTENT',
            };
          }
        } else {
          if (payment.status === 'PAID') {
            const data = this.alreadyPaidData(payment);
            await releaseIdempotencyClaim();
            return {
              kind: 'ALREADY_PAID',
              data,
            };
          }

          if (payment.status === 'FAILED' || payment.transaction !== null) {
            await releaseIdempotencyClaim();
            return {
              kind: 'RETRY_REQUIRED',
            };
          }

          if (
            payment.status === 'PROCESSING' ||
            payment.status === 'RETRYING'
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'SOURCE_STATE_CONFLICT',
            };
          }

          if (
            payment.status !== 'SCHEDULED' &&
            payment.status !== 'DUE' &&
            payment.status !== 'OVERDUE'
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'DATA_INCONSISTENT',
            };
          }
        }
      } else if (input.mode === 'RETRY') {
        await releaseIdempotencyClaim();
        return {
          kind: 'RETRY_NOT_ALLOWED',
        };
      }

      const card = await transaction.mockPaymentCard.findUnique({
        where: {
          userId: contract.tenantId,
        },
        select: {
          status: true,
          expiryMonth: true,
          expiryYear: true,
        },
      });

      const cardAvailable = this.isUsableMockCard(card, input.now);
      const succeeds = input.outcome === 'SUCCESS' && cardAvailable;

      const baseStatus =
        this.startOfUtcDay(scheduleItem.scheduledDate) <
        this.startOfUtcDay(input.now)
          ? 'OVERDUE'
          : 'DUE';
      const baseOccurredAt = new Date(input.now.getTime() - 2);
      const processingOccurredAt = new Date(input.now.getTime() - 1);

      if (payment === null) {
        payment = await transaction.payment.create({
          data: {
            userId: contract.tenantId,
            rentalScheduleItemId: scheduleItem.id,
            paymentNumber: input.paymentNumber,
            sourceModule: 'RENTALS',
            sourceObjectId: contract.id,
            sourceDisplayName: scheduleItem.revision.contractName,
            amount: scheduleItem.amount,
            currencyCode: 'JOD',
            status: baseStatus,
            dueDate: scheduleItem.scheduledDate,
            rentalPeriodStart: scheduleItem.periodStart,
            rentalPeriodEnd: scheduleItem.periodEnd,
            jam3eteCycleNumber: null,
            jam3eteShareNumber: null,
            paidAt: null,
          },
          select: {
            id: true,
            userId: true,
            rentalScheduleItemId: true,
            paymentNumber: true,
            sourceModule: true,
            sourceObjectId: true,
            sourceDisplayName: true,
            amount: true,
            currencyCode: true,
            status: true,
            dueDate: true,
            rentalPeriodStart: true,
            rentalPeriodEnd: true,
            jam3eteCycleNumber: true,
            jam3eteShareNumber: true,
            paidAt: true,
            transaction: {
              select: {
                id: true,
                userId: true,
                type: true,
                status: true,
                amount: true,
                currencyCode: true,
                sourceObjectId: true,
              },
            },
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: baseStatus,
            occurredAt: baseOccurredAt,
          },
        });
      } else if (input.mode === 'INITIAL' && payment.status !== baseStatus) {
        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: baseStatus,
            paidAt: null,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: baseStatus,
            occurredAt: baseOccurredAt,
          },
        });
      }

      const processingStatus =
        input.mode === 'RETRY' ? 'RETRYING' : 'PROCESSING';

      await transaction.payment.update({
        where: {
          id: payment.id,
        },
        data: {
          status: processingStatus,
          paidAt: null,
        },
      });

      await transaction.paymentTimelineEvent.create({
        data: {
          paymentId: payment.id,
          status: processingStatus,
          occurredAt: processingOccurredAt,
        },
      });

      await transaction.rentalScheduleItem.update({
        where: {
          id: scheduleItem.id,
        },
        data: {
          status: processingStatus,
        },
      });

      let payerTransactionId: string;

      if (input.mode === 'RETRY') {
        const transactionRecord = payment.transaction;

        if (transactionRecord === null) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        const updated = await transaction.walletTransaction.update({
          where: {
            id: transactionRecord.id,
          },
          data: {
            status: 'PENDING',
            occurredAt: input.now,
          },
          select: {
            id: true,
          },
        });

        payerTransactionId = updated.id;
      } else {
        const created = await transaction.walletTransaction.create({
          data: {
            userId: contract.tenantId,
            paymentId: payment.id,
            type: 'RENTAL_PAID',
            status: 'PENDING',
            title: 'Rental payment',
            sourceObjectId: contract.id,
            sourceDisplayName: scheduleItem.revision.contractName,
            amount: scheduleItem.amount,
            currencyCode: 'JOD',
            occurredAt: input.now,
          },
          select: {
            id: true,
          },
        });

        payerTransactionId = created.id;
      }

      let counterpartyTransactionId: string | null = null;
      let failureReason: PaymentExecutionFailureReason | null = null;

      if (succeeds) {
        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: 'PAID',
            paidAt: input.now,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: 'PAID',
            occurredAt: input.now,
          },
        });

        await transaction.rentalScheduleItem.update({
          where: {
            id: scheduleItem.id,
          },
          data: {
            status: 'PAID',
          },
        });

        await transaction.walletTransaction.update({
          where: {
            id: payerTransactionId,
          },
          data: {
            status: 'COMPLETED',
            occurredAt: input.now,
          },
        });

        const landlordTransaction = await transaction.walletTransaction.create({
          data: {
            userId: contract.landlordId,
            paymentId: null,
            type: 'RENTAL_RECEIVED',
            status: 'COMPLETED',
            title: 'Rental payment received',
            sourceObjectId: contract.id,
            sourceDisplayName: scheduleItem.revision.contractName,
            amount: scheduleItem.amount,
            currencyCode: 'JOD',
            occurredAt: input.now,
          },
          select: {
            id: true,
          },
        });

        counterpartyTransactionId = landlordTransaction.id;

        await transaction.notification.create({
          data: {
            userId: contract.tenantId,
            module: 'WALLET',
            type: 'PAYMENT_UPDATED',
            title: 'Rental payment completed',
            message:
              'Your simulated rental payment was completed successfully.',
            target: {
              create: {
                type: 'PAYMENT_DETAILS',
                paymentId: payment.id,
              },
            },
          },
        });

        await transaction.notification.create({
          data: {
            userId: contract.landlordId,
            module: 'WALLET',
            type: 'PAYMENT_RECEIVED',
            title: 'Rental payment received',
            message: 'A simulated rental payment was credited to your Wallet.',
            target: {
              create: {
                type: 'TRANSACTION_DETAILS',
                transactionId: landlordTransaction.id,
              },
            },
          },
        });

        await transaction.rentalContractHistoryEvent.create({
          data: {
            contractId: contract.id,
            kind: 'PAYMENT_STATUS',
            title: 'Rental Payment Completed',
            description: `Scheduled payment ${scheduleItem.sequence} was completed successfully.`,
            revisionNumber: scheduleItem.revision.revisionNumber,
            occurredAt: input.now,
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'RENTAL_PAYMENT_COMPLETED',
            entityType: 'Payment',
            entityId: payment.id,
            metadata: {
              contractId: contract.id,
              scheduleItemId: scheduleItem.id,
              tenantUserId: contract.tenantId,
              landlordUserId: contract.landlordId,
              transactionId: payerTransactionId,
              counterpartyTransactionId: landlordTransaction.id,
              retry: input.mode === 'RETRY',
            },
          },
        });
      } else {
        failureReason = cardAvailable
          ? 'SIMULATED_FAILURE'
          : 'MOCK_PAYMENT_CARD_UNAVAILABLE';

        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: 'FAILED',
            paidAt: null,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: 'FAILED',
            occurredAt: input.now,
          },
        });

        await transaction.rentalScheduleItem.update({
          where: {
            id: scheduleItem.id,
          },
          data: {
            status: 'FAILED',
          },
        });

        await transaction.walletTransaction.update({
          where: {
            id: payerTransactionId,
          },
          data: {
            status: 'FAILED',
            occurredAt: input.now,
          },
        });

        await transaction.notification.create({
          data: {
            userId: contract.tenantId,
            module: 'WALLET',
            type: 'PAYMENT_UPDATED',
            title: 'Rental payment failed',
            message:
              'Your simulated rental payment was not completed. No real money was processed.',
            target: {
              create: {
                type: 'PAYMENT_DETAILS',
                paymentId: payment.id,
              },
            },
          },
        });

        await transaction.rentalContractHistoryEvent.create({
          data: {
            contractId: contract.id,
            kind: 'PAYMENT_STATUS',
            title: 'Rental Payment Failed',
            description: `Scheduled payment ${scheduleItem.sequence} was not completed.`,
            revisionNumber: scheduleItem.revision.revisionNumber,
            occurredAt: input.now,
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'RENTAL_PAYMENT_FAILED',
            entityType: 'Payment',
            entityId: payment.id,
            metadata: {
              contractId: contract.id,
              scheduleItemId: scheduleItem.id,
              tenantUserId: contract.tenantId,
              transactionId: payerTransactionId,
              failureReason,
              retry: input.mode === 'RETRY',
            },
          },
        });
      }

      const responseData: PaymentExecutionData = {
        paymentId: payment.id,
        paymentNumber: payment.paymentNumber,
        sourceModule: 'RENTALS',
        sourceObjectId: contract.id,
        sourceDisplayName: scheduleItem.revision.contractName,
        amount: this.toMoneyNumber(scheduleItem.amount),
        currencyCode: 'JOD',
        status: succeeds ? 'PAID' : 'FAILED',
        transactionId: payerTransactionId,
        counterpartyTransactionId,
        payoutTransactionId: null,
        paidAt: succeeds ? input.now.toISOString() : null,
        failureReason,
      };

      await transaction.idempotencyRecord.update({
        where: {
          userId_scope_keyHash: {
            userId: contract.tenantId,
            scope: input.idempotencyScope,
            keyHash: input.idempotencyKeyHash,
          },
        },
        data: {
          status: 'COMPLETED',
          responseStatusCode: 200,
          responseCode: 'PAYMENT_ATTEMPT_RECORDED',
          responseBody: {
            paymentId: responseData.paymentId,
            paymentNumber: responseData.paymentNumber,
            sourceModule: responseData.sourceModule,
            sourceObjectId: responseData.sourceObjectId,
            sourceDisplayName: responseData.sourceDisplayName,
            amount: responseData.amount,
            currencyCode: responseData.currencyCode,
            status: responseData.status,
            transactionId: responseData.transactionId,
            counterpartyTransactionId: responseData.counterpartyTransactionId,
            payoutTransactionId: responseData.payoutTransactionId,
            paidAt: responseData.paidAt,
            failureReason: responseData.failureReason,
          },
          resourceId: payment.id,
          completedAt: input.now,
        },
      });

      return {
        kind: 'RECORDED',
        data: responseData,
      };
    });
  }

  async executeJam3etePayment(
    input: Jam3etePaymentExecutionRepositoryInput,
  ): Promise<PaymentExecutionRepositoryResult> {
    return this.prisma.$transaction(async (transaction) => {
      const associationLocks = await transaction.$queryRaw<
        Array<{ id: string }>
      >`
        SELECT id
        FROM associations
        WHERE id = ${input.associationId}::uuid
        FOR UPDATE
      `;

      if (associationLocks.length !== 1) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      const association = await transaction.association.findUnique({
        where: {
          id: input.associationId,
        },
        select: {
          id: true,
          name: true,
          status: true,
          totalShares: true,
          monthlyReceivingAmount: true,
          monthlyContributionPerShare: true,
        },
      });

      if (association === null) {
        return {
          kind: 'SOURCE_NOT_FOUND',
        };
      }

      if (association.status !== 'ACTIVE') {
        return {
          kind: 'SOURCE_STATE_CONFLICT',
        };
      }

      if (
        !Number.isInteger(association.totalShares) ||
        association.totalShares < 1 ||
        !this.isPositiveMoney(association.monthlyReceivingAmount) ||
        !this.isPositiveMoney(association.monthlyContributionPerShare) ||
        this.toCents(association.monthlyReceivingAmount) !==
          this.toCents(association.monthlyContributionPerShare) *
            association.totalShares
      ) {
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      const activeShareCount = await transaction.associationShare.count({
        where: {
          associationId: association.id,
          status: 'ACTIVE',
        },
      });

      if (activeShareCount !== association.totalShares) {
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      const turnLocks = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM association_receiving_turns
        WHERE association_id = ${association.id}::uuid
          AND turn_number = ${input.cycleNumber}
        FOR UPDATE
      `;

      if (turnLocks.length !== 1) {
        return {
          kind: 'SOURCE_STATE_CONFLICT',
        };
      }

      const receivingTurn =
        await transaction.associationReceivingTurn.findUnique({
          where: {
            associationId_turnNumber: {
              associationId: association.id,
              turnNumber: input.cycleNumber,
            },
          },
          select: {
            id: true,
            shareId: true,
            turnNumber: true,
            scheduledDate: true,
            completedAt: true,
          },
        });

      if (
        receivingTurn === null ||
        receivingTurn.shareId === null ||
        receivingTurn.turnNumber !== input.cycleNumber ||
        input.cycleNumber < 1 ||
        input.cycleNumber > association.totalShares
      ) {
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      if (
        this.startOfUtcDay(receivingTurn.scheduledDate) >
        this.startOfUtcDay(input.now)
      ) {
        return {
          kind: 'NOT_DUE',
        };
      }

      const shareLocks = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM association_shares
        WHERE association_id = ${association.id}::uuid
          AND share_number = ${input.shareNumber}
        FOR UPDATE
      `;

      if (shareLocks.length !== 1) {
        return {
          kind: 'SOURCE_STATE_CONFLICT',
        };
      }

      const payerShare = await transaction.associationShare.findUnique({
        where: {
          associationId_shareNumber: {
            associationId: association.id,
            shareNumber: input.shareNumber,
          },
        },
        select: {
          id: true,
          associationId: true,
          memberId: true,
          shareNumber: true,
          status: true,
          member: {
            select: {
              id: true,
              userId: true,
              status: true,
            },
          },
        },
      });

      if (
        payerShare === null ||
        payerShare.memberId === null ||
        payerShare.member === null ||
        payerShare.status !== 'ACTIVE' ||
        payerShare.member.status !== 'ACTIVE' ||
        payerShare.member.userId !== input.userId ||
        payerShare.shareNumber !== input.shareNumber
      ) {
        return {
          kind: 'USER_FORBIDDEN',
        };
      }

      const userLocks = await transaction.$queryRaw<
        Array<{
          id: string;
          status: string;
        }>
      >`
        SELECT id, status::text AS status
        FROM users
        WHERE id = ${input.userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (userLocks.length !== 1 || userLocks[0].status !== 'ACTIVE') {
        return {
          kind: 'USER_FORBIDDEN',
        };
      }

      const idempotencyClaim = await transaction.idempotencyRecord.createMany({
        data: {
          userId: input.userId,
          scope: input.idempotencyScope,
          keyHash: input.idempotencyKeyHash,
          requestHash: input.requestHash,
          status: 'PROCESSING',
          expiresAt: input.idempotencyExpiresAt,
        },
        skipDuplicates: true,
      });

      if (idempotencyClaim.count === 0) {
        const existing = await transaction.idempotencyRecord.findUniqueOrThrow({
          where: {
            userId_scope_keyHash: {
              userId: input.userId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
          select: {
            requestHash: true,
            status: true,
            responseCode: true,
            responseBody: true,
          },
        });

        if (existing.requestHash !== input.requestHash) {
          return {
            kind: 'IDEMPOTENCY_CONFLICT',
          };
        }

        if (
          existing.status === 'COMPLETED' &&
          existing.responseCode === 'PAYMENT_ATTEMPT_RECORDED' &&
          existing.responseBody !== null
        ) {
          return {
            kind: 'REPLAY',
            data: existing.responseBody as unknown as PaymentExecutionData,
          };
        }

        return {
          kind: 'IDEMPOTENCY_IN_PROGRESS',
        };
      }

      const releaseIdempotencyClaim = async (): Promise<void> => {
        await transaction.idempotencyRecord.delete({
          where: {
            userId_scope_keyHash: {
              userId: input.userId,
              scope: input.idempotencyScope,
              keyHash: input.idempotencyKeyHash,
            },
          },
        });
      };

      let payment = await transaction.payment.findFirst({
        where: {
          userId: input.userId,
          sourceModule: 'JAM3ETE',
          sourceObjectId: association.id,
          jam3eteCycleNumber: input.cycleNumber,
          jam3eteShareNumber: input.shareNumber,
        },
        select: {
          id: true,
          userId: true,
          rentalScheduleItemId: true,
          paymentNumber: true,
          sourceModule: true,
          sourceObjectId: true,
          sourceDisplayName: true,
          amount: true,
          currencyCode: true,
          status: true,
          dueDate: true,
          rentalPeriodStart: true,
          rentalPeriodEnd: true,
          jam3eteCycleNumber: true,
          jam3eteShareNumber: true,
          paidAt: true,
          transaction: {
            select: {
              id: true,
              userId: true,
              type: true,
              status: true,
              amount: true,
              currencyCode: true,
              sourceObjectId: true,
            },
          },
        },
      });

      if (payment !== null) {
        if (
          !this.isValidJam3etePayment(
            payment,
            association,
            input,
            receivingTurn.scheduledDate,
          )
        ) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        if (input.mode === 'RETRY') {
          if (
            input.expectedPaymentId === null ||
            payment.id !== input.expectedPaymentId
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'SOURCE_STATE_CONFLICT',
            };
          }

          if (payment.status === 'PAID') {
            const data = this.alreadyPaidData(payment);
            await releaseIdempotencyClaim();
            return {
              kind: 'ALREADY_PAID',
              data,
            };
          }

          if (payment.status !== 'FAILED' && payment.status !== 'OVERDUE') {
            await releaseIdempotencyClaim();
            return {
              kind: 'RETRY_NOT_ALLOWED',
            };
          }

          if (
            payment.transaction === null ||
            payment.transaction.status !== 'FAILED' ||
            payment.transaction.userId !== input.userId ||
            payment.transaction.type !== 'JAM3ETE_CONTRIBUTION' ||
            payment.transaction.sourceObjectId !== association.id ||
            payment.transaction.currencyCode !== 'JOD' ||
            !this.sameMoney(
              payment.transaction.amount,
              association.monthlyContributionPerShare,
            )
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'DATA_INCONSISTENT',
            };
          }
        } else {
          if (payment.status === 'PAID') {
            const data = this.alreadyPaidData(payment);
            await releaseIdempotencyClaim();
            return {
              kind: 'ALREADY_PAID',
              data,
            };
          }

          if (payment.status === 'FAILED' || payment.transaction !== null) {
            await releaseIdempotencyClaim();
            return {
              kind: 'RETRY_REQUIRED',
            };
          }

          if (
            payment.status === 'PROCESSING' ||
            payment.status === 'RETRYING'
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'SOURCE_STATE_CONFLICT',
            };
          }

          if (
            payment.status !== 'SCHEDULED' &&
            payment.status !== 'DUE' &&
            payment.status !== 'OVERDUE'
          ) {
            await releaseIdempotencyClaim();
            return {
              kind: 'DATA_INCONSISTENT',
            };
          }
        }
      } else if (input.mode === 'RETRY') {
        await releaseIdempotencyClaim();
        return {
          kind: 'RETRY_NOT_ALLOWED',
        };
      }

      const paidBefore = await transaction.payment.findMany({
        where: {
          sourceModule: 'JAM3ETE',
          sourceObjectId: association.id,
          jam3eteCycleNumber: input.cycleNumber,
          status: 'PAID',
        },
        select: {
          id: true,
          jam3eteShareNumber: true,
        },
      });

      const paidShareNumbers = new Set<number>();

      for (const paidPayment of paidBefore) {
        if (
          paidPayment.jam3eteShareNumber === null ||
          paidPayment.jam3eteShareNumber < 1 ||
          paidPayment.jam3eteShareNumber > association.totalShares ||
          paidShareNumbers.has(paidPayment.jam3eteShareNumber)
        ) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        paidShareNumbers.add(paidPayment.jam3eteShareNumber);
      }

      if (paidShareNumbers.has(input.shareNumber)) {
        await releaseIdempotencyClaim();
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      if (
        receivingTurn.completedAt !== null &&
        paidBefore.length < association.totalShares
      ) {
        await releaseIdempotencyClaim();
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      const card = await transaction.mockPaymentCard.findUnique({
        where: {
          userId: input.userId,
        },
        select: {
          status: true,
          expiryMonth: true,
          expiryYear: true,
        },
      });

      const cardAvailable = this.isUsableMockCard(card, input.now);
      const succeeds = input.outcome === 'SUCCESS' && cardAvailable;

      let payoutRecipientUserId: string | null = null;
      let completesAssociation = false;

      if (succeeds && paidBefore.length + 1 === association.totalShares) {
        const recipientShare = await transaction.associationShare.findUnique({
          where: {
            id: receivingTurn.shareId,
          },
          select: {
            id: true,
            associationId: true,
            status: true,
            member: {
              select: {
                userId: true,
                status: true,
              },
            },
          },
        });

        if (
          recipientShare === null ||
          recipientShare.associationId !== association.id ||
          recipientShare.status !== 'ACTIVE' ||
          recipientShare.member === null ||
          recipientShare.member.status !== 'ACTIVE' ||
          receivingTurn.completedAt !== null
        ) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        payoutRecipientUserId = recipientShare.member.userId;

        const otherIncompleteTurns =
          await transaction.associationReceivingTurn.count({
            where: {
              associationId: association.id,
              completedAt: null,
              id: {
                not: receivingTurn.id,
              },
            },
          });

        completesAssociation = otherIncompleteTurns === 0;
      } else if (
        paidBefore.length + (succeeds ? 1 : 0) >
        association.totalShares
      ) {
        await releaseIdempotencyClaim();
        return {
          kind: 'DATA_INCONSISTENT',
        };
      }

      const baseStatus =
        this.startOfUtcDay(receivingTurn.scheduledDate) <
        this.startOfUtcDay(input.now)
          ? 'OVERDUE'
          : 'DUE';
      const baseOccurredAt = new Date(input.now.getTime() - 2);
      const processingOccurredAt = new Date(input.now.getTime() - 1);

      if (payment === null) {
        payment = await transaction.payment.create({
          data: {
            userId: input.userId,
            rentalScheduleItemId: null,
            paymentNumber: input.paymentNumber,
            sourceModule: 'JAM3ETE',
            sourceObjectId: association.id,
            sourceDisplayName: association.name,
            amount: association.monthlyContributionPerShare,
            currencyCode: 'JOD',
            status: baseStatus,
            dueDate: receivingTurn.scheduledDate,
            rentalPeriodStart: null,
            rentalPeriodEnd: null,
            jam3eteCycleNumber: input.cycleNumber,
            jam3eteShareNumber: input.shareNumber,
            paidAt: null,
          },
          select: {
            id: true,
            userId: true,
            rentalScheduleItemId: true,
            paymentNumber: true,
            sourceModule: true,
            sourceObjectId: true,
            sourceDisplayName: true,
            amount: true,
            currencyCode: true,
            status: true,
            dueDate: true,
            rentalPeriodStart: true,
            rentalPeriodEnd: true,
            jam3eteCycleNumber: true,
            jam3eteShareNumber: true,
            paidAt: true,
            transaction: {
              select: {
                id: true,
                userId: true,
                type: true,
                status: true,
                amount: true,
                currencyCode: true,
                sourceObjectId: true,
              },
            },
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: baseStatus,
            occurredAt: baseOccurredAt,
          },
        });
      } else if (input.mode === 'INITIAL' && payment.status !== baseStatus) {
        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: baseStatus,
            paidAt: null,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: baseStatus,
            occurredAt: baseOccurredAt,
          },
        });
      }

      const processingStatus =
        input.mode === 'RETRY' ? 'RETRYING' : 'PROCESSING';

      await transaction.payment.update({
        where: {
          id: payment.id,
        },
        data: {
          status: processingStatus,
          paidAt: null,
        },
      });

      await transaction.paymentTimelineEvent.create({
        data: {
          paymentId: payment.id,
          status: processingStatus,
          occurredAt: processingOccurredAt,
        },
      });

      let payerTransactionId: string;

      if (input.mode === 'RETRY') {
        const transactionRecord = payment.transaction;

        if (transactionRecord === null) {
          await releaseIdempotencyClaim();
          return {
            kind: 'DATA_INCONSISTENT',
          };
        }

        const updated = await transaction.walletTransaction.update({
          where: {
            id: transactionRecord.id,
          },
          data: {
            status: 'PENDING',
            occurredAt: input.now,
          },
          select: {
            id: true,
          },
        });

        payerTransactionId = updated.id;
      } else {
        const created = await transaction.walletTransaction.create({
          data: {
            userId: input.userId,
            paymentId: payment.id,
            type: 'JAM3ETE_CONTRIBUTION',
            status: 'PENDING',
            title: 'Jam3ete contribution',
            sourceObjectId: association.id,
            sourceDisplayName: association.name,
            amount: association.monthlyContributionPerShare,
            currencyCode: 'JOD',
            occurredAt: input.now,
          },
          select: {
            id: true,
          },
        });

        payerTransactionId = created.id;
      }

      let payoutTransactionId: string | null = null;
      let failureReason: PaymentExecutionFailureReason | null = null;

      if (succeeds) {
        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: 'PAID',
            paidAt: input.now,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: 'PAID',
            occurredAt: input.now,
          },
        });

        await transaction.walletTransaction.update({
          where: {
            id: payerTransactionId,
          },
          data: {
            status: 'COMPLETED',
            occurredAt: input.now,
          },
        });

        if (payoutRecipientUserId !== null) {
          const payoutTransaction = await transaction.walletTransaction.create({
            data: {
              userId: payoutRecipientUserId,
              paymentId: null,
              type: 'JAM3ETE_PAYOUT',
              status: 'COMPLETED',
              title: 'Jam3ete payout',
              sourceObjectId: association.id,
              sourceDisplayName: association.name,
              amount: association.monthlyReceivingAmount,
              currencyCode: 'JOD',
              occurredAt: input.now,
            },
            select: {
              id: true,
            },
          });

          payoutTransactionId = payoutTransaction.id;

          await transaction.associationReceivingTurn.update({
            where: {
              id: receivingTurn.id,
            },
            data: {
              completedAt: input.now,
            },
          });

          await transaction.notification.create({
            data: {
              userId: payoutRecipientUserId,
              module: 'WALLET',
              type: 'PAYMENT_RECEIVED',
              title: 'Jam3ete payout received',
              message:
                'A simulated Jam3ete payout was credited to your Wallet.',
              target: {
                create: {
                  type: 'TRANSACTION_DETAILS',
                  transactionId: payoutTransaction.id,
                },
              },
            },
          });

          await transaction.auditEvent.create({
            data: {
              actorType: 'SYSTEM',
              actorUserId: null,
              action: 'JAM3ETE_PAYOUT_COMPLETED',
              entityType: 'AssociationReceivingTurn',
              entityId: receivingTurn.id,
              metadata: {
                associationId: association.id,
                cycleNumber: input.cycleNumber,
                recipientUserId: payoutRecipientUserId,
                transactionId: payoutTransaction.id,
              },
            },
          });

          if (completesAssociation) {
            await transaction.association.update({
              where: {
                id: association.id,
              },
              data: {
                status: 'COMPLETED',
                completedAt: input.now,
              },
            });

            await transaction.associationShare.updateMany({
              where: {
                associationId: association.id,
                status: 'ACTIVE',
              },
              data: {
                status: 'COMPLETED',
              },
            });

            await transaction.auditEvent.create({
              data: {
                actorType: 'SYSTEM',
                actorUserId: null,
                action: 'ASSOCIATION_COMPLETED',
                entityType: 'Association',
                entityId: association.id,
                metadata: {
                  finalCycleNumber: input.cycleNumber,
                },
              },
            });
          }
        }

        await transaction.notification.create({
          data: {
            userId: input.userId,
            module: 'WALLET',
            type: 'PAYMENT_UPDATED',
            title: 'Jam3ete contribution completed',
            message:
              'Your simulated Jam3ete contribution was completed successfully.',
            target: {
              create: {
                type: 'PAYMENT_DETAILS',
                paymentId: payment.id,
              },
            },
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'JAM3ETE_CONTRIBUTION_COMPLETED',
            entityType: 'Payment',
            entityId: payment.id,
            metadata: {
              associationId: association.id,
              cycleNumber: input.cycleNumber,
              shareNumber: input.shareNumber,
              userId: input.userId,
              transactionId: payerTransactionId,
              payoutTransactionId,
              retry: input.mode === 'RETRY',
            },
          },
        });
      } else {
        failureReason = cardAvailable
          ? 'SIMULATED_FAILURE'
          : 'MOCK_PAYMENT_CARD_UNAVAILABLE';

        await transaction.payment.update({
          where: {
            id: payment.id,
          },
          data: {
            status: 'FAILED',
            paidAt: null,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: payment.id,
            status: 'FAILED',
            occurredAt: input.now,
          },
        });

        await transaction.walletTransaction.update({
          where: {
            id: payerTransactionId,
          },
          data: {
            status: 'FAILED',
            occurredAt: input.now,
          },
        });

        await transaction.notification.create({
          data: {
            userId: input.userId,
            module: 'WALLET',
            type: 'PAYMENT_UPDATED',
            title: 'Jam3ete contribution failed',
            message:
              'Your simulated Jam3ete contribution was not completed. No real money was processed.',
            target: {
              create: {
                type: 'PAYMENT_DETAILS',
                paymentId: payment.id,
              },
            },
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'JAM3ETE_CONTRIBUTION_FAILED',
            entityType: 'Payment',
            entityId: payment.id,
            metadata: {
              associationId: association.id,
              cycleNumber: input.cycleNumber,
              shareNumber: input.shareNumber,
              userId: input.userId,
              transactionId: payerTransactionId,
              failureReason,
              retry: input.mode === 'RETRY',
            },
          },
        });
      }

      const responseData: PaymentExecutionData = {
        paymentId: payment.id,
        paymentNumber: payment.paymentNumber,
        sourceModule: 'JAM3ETE',
        sourceObjectId: association.id,
        sourceDisplayName: association.name,
        amount: this.toMoneyNumber(association.monthlyContributionPerShare),
        currencyCode: 'JOD',
        status: succeeds ? 'PAID' : 'FAILED',
        transactionId: payerTransactionId,
        counterpartyTransactionId: null,
        payoutTransactionId,
        paidAt: succeeds ? input.now.toISOString() : null,
        failureReason,
      };

      await transaction.idempotencyRecord.update({
        where: {
          userId_scope_keyHash: {
            userId: input.userId,
            scope: input.idempotencyScope,
            keyHash: input.idempotencyKeyHash,
          },
        },
        data: {
          status: 'COMPLETED',
          responseStatusCode: 200,
          responseCode: 'PAYMENT_ATTEMPT_RECORDED',
          responseBody: {
            paymentId: responseData.paymentId,
            paymentNumber: responseData.paymentNumber,
            sourceModule: responseData.sourceModule,
            sourceObjectId: responseData.sourceObjectId,
            sourceDisplayName: responseData.sourceDisplayName,
            amount: responseData.amount,
            currencyCode: responseData.currencyCode,
            status: responseData.status,
            transactionId: responseData.transactionId,
            counterpartyTransactionId: responseData.counterpartyTransactionId,
            payoutTransactionId: responseData.payoutTransactionId,
            paidAt: responseData.paidAt,
            failureReason: responseData.failureReason,
          },
          resourceId: payment.id,
          completedAt: input.now,
        },
      });

      return {
        kind: 'RECORDED',
        data: responseData,
      };
    });
  }

  async markOverdue(input: {
    asOf: Date;
  }): Promise<OverdueReconciliationResult> {
    return this.prisma.$transaction(async (transaction) => {
      const asOfDay = new Date(
        Date.UTC(
          input.asOf.getUTCFullYear(),
          input.asOf.getUTCMonth(),
          input.asOf.getUTCDate(),
        ),
      );

      const paymentRows = await transaction.$queryRaw<
        Array<{
          id: string;
          userId: string;
          rentalScheduleItemId: string | null;
        }>
      >`
        SELECT
          p.id,
          p.user_id AS "userId",
          p.rental_schedule_item_id AS "rentalScheduleItemId"
        FROM payments p
        WHERE p.due_date < ${asOfDay}::date
          AND p.status IN ('SCHEDULED', 'DUE', 'FAILED')
          AND (
            (
              p.source_module = 'RENTALS'
              AND EXISTS (
                SELECT 1
                FROM rental_contracts rc
                WHERE rc.id = p.source_object_id
                  AND rc.status IN ('ACTIVE', 'TERMINATION_REQUESTED', 'TERMINATION_REJECTED')
              )
            )
            OR
            (
              p.source_module = 'JAM3ETE'
              AND EXISTS (
                SELECT 1
                FROM associations a
                WHERE a.id = p.source_object_id
                  AND a.status = 'ACTIVE'
              )
            )
          )
        ORDER BY p.id
        FOR UPDATE OF p
      `;

      for (const row of paymentRows) {
        await transaction.payment.update({
          where: {
            id: row.id,
          },
          data: {
            status: 'OVERDUE',
            paidAt: null,
          },
        });

        await transaction.paymentTimelineEvent.create({
          data: {
            paymentId: row.id,
            status: 'OVERDUE',
            occurredAt: input.asOf,
          },
        });

        if (row.rentalScheduleItemId !== null) {
          await transaction.rentalScheduleItem.update({
            where: {
              id: row.rentalScheduleItemId,
            },
            data: {
              status: 'OVERDUE',
            },
          });
        }

        await transaction.notification.create({
          data: {
            userId: row.userId,
            module: 'WALLET',
            type: 'PAYMENT_DUE',
            title: 'Payment overdue',
            message:
              'This simulated payment is overdue. No penalty has been added.',
            target: {
              create: {
                type: 'PAYMENT_DETAILS',
                paymentId: row.id,
              },
            },
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'PAYMENT_MARKED_OVERDUE',
            entityType: 'Payment',
            entityId: row.id,
            metadata: {
              asOf: input.asOf.toISOString(),
            },
          },
        });
      }

      const rentalScheduleRows = await transaction.$queryRaw<
        Array<{
          id: string;
          contractId: string;
          revisionNumber: number;
          sequence: number;
        }>
      >`
        SELECT
          rsi.id,
          rcr.contract_id AS "contractId",
          rcr.revision_number AS "revisionNumber",
          rsi.sequence
        FROM rental_schedule_items rsi
        INNER JOIN rental_contract_revisions rcr
          ON rcr.id = rsi.revision_id
        INNER JOIN rental_contracts rc
          ON rc.id = rcr.contract_id
        LEFT JOIN payments p
          ON p.rental_schedule_item_id = rsi.id
        WHERE p.id IS NULL
          AND rsi.scheduled_date < ${asOfDay}::date
          AND rsi.status IN ('SCHEDULED', 'DUE', 'FAILED')
          AND rc.status IN ('ACTIVE', 'TERMINATION_REQUESTED', 'TERMINATION_REJECTED')
          AND rcr.id = (
            SELECT rcr2.id
            FROM rental_contract_revisions rcr2
            WHERE rcr2.contract_id = rc.id
            ORDER BY rcr2.revision_number DESC, rcr2.created_at DESC, rcr2.id ASC
            LIMIT 1
          )
        ORDER BY rsi.id
        FOR UPDATE OF rsi
      `;

      for (const row of rentalScheduleRows) {
        await transaction.rentalScheduleItem.update({
          where: {
            id: row.id,
          },
          data: {
            status: 'OVERDUE',
          },
        });

        await transaction.rentalContractHistoryEvent.create({
          data: {
            contractId: row.contractId,
            kind: 'PAYMENT_STATUS',
            title: 'Rental Payment Overdue',
            description: `Scheduled payment ${row.sequence} became overdue. No penalty was added.`,
            revisionNumber: row.revisionNumber,
            occurredAt: input.asOf,
          },
        });

        await transaction.auditEvent.create({
          data: {
            actorType: 'SYSTEM',
            actorUserId: null,
            action: 'RENTAL_SCHEDULE_PAYMENT_MARKED_OVERDUE',
            entityType: 'RentalScheduleItem',
            entityId: row.id,
            metadata: {
              contractId: row.contractId,
              sequence: row.sequence,
              asOf: input.asOf.toISOString(),
            },
          },
        });
      }

      return {
        paymentsMarkedOverdue: paymentRows.length,
        rentalScheduleItemsMarkedOverdue: rentalScheduleRows.length,
      };
    });
  }

  private isValidRentalPayment(
    payment: {
      id: string;
      userId: string;
      rentalScheduleItemId: string | null;
      paymentNumber: string;
      sourceModule: string;
      sourceObjectId: string;
      sourceDisplayName: string;
      amount: { toString(): string };
      currencyCode: string;
      status: string;
      dueDate: Date;
      rentalPeriodStart: Date | null;
      rentalPeriodEnd: Date | null;
      jam3eteCycleNumber: number | null;
      jam3eteShareNumber: number | null;
      paidAt: Date | null;
      transaction: {
        id: string;
        userId: string;
        type: string;
        status: string;
        amount: { toString(): string };
        currencyCode: string;
        sourceObjectId: string;
      } | null;
    },
    scheduleItem: {
      id: string;
      periodStart: Date;
      periodEnd: Date;
      scheduledDate: Date;
      amount: { toString(): string };
      revision: {
        contractName: string;
      };
    },
    tenantUserId: string,
    contractId: string,
  ): boolean {
    return (
      payment.userId === tenantUserId &&
      payment.rentalScheduleItemId === scheduleItem.id &&
      payment.paymentNumber.trim().length > 0 &&
      payment.sourceModule === 'RENTALS' &&
      payment.sourceObjectId === contractId &&
      payment.sourceDisplayName.trim() ===
        scheduleItem.revision.contractName.trim() &&
      payment.currencyCode === 'JOD' &&
      this.sameMoney(payment.amount, scheduleItem.amount) &&
      this.sameDateOnly(payment.dueDate, scheduleItem.scheduledDate) &&
      payment.rentalPeriodStart !== null &&
      payment.rentalPeriodEnd !== null &&
      this.sameDateOnly(payment.rentalPeriodStart, scheduleItem.periodStart) &&
      this.sameDateOnly(payment.rentalPeriodEnd, scheduleItem.periodEnd) &&
      payment.jam3eteCycleNumber === null &&
      payment.jam3eteShareNumber === null &&
      (payment.status === 'PAID'
        ? payment.paidAt !== null
        : payment.paidAt === null)
    );
  }

  private isValidJam3etePayment(
    payment: {
      id: string;
      userId: string;
      rentalScheduleItemId: string | null;
      paymentNumber: string;
      sourceModule: string;
      sourceObjectId: string;
      sourceDisplayName: string;
      amount: { toString(): string };
      currencyCode: string;
      status: string;
      dueDate: Date;
      rentalPeriodStart: Date | null;
      rentalPeriodEnd: Date | null;
      jam3eteCycleNumber: number | null;
      jam3eteShareNumber: number | null;
      paidAt: Date | null;
      transaction: {
        id: string;
        userId: string;
        type: string;
        status: string;
        amount: { toString(): string };
        currencyCode: string;
        sourceObjectId: string;
      } | null;
    },
    association: {
      id: string;
      name: string;
      monthlyContributionPerShare: { toString(): string };
    },
    input: Jam3etePaymentExecutionRepositoryInput,
    dueDate: Date,
  ): boolean {
    return (
      payment.userId === input.userId &&
      payment.rentalScheduleItemId === null &&
      payment.paymentNumber.trim().length > 0 &&
      payment.sourceModule === 'JAM3ETE' &&
      payment.sourceObjectId === association.id &&
      payment.sourceDisplayName.trim() === association.name.trim() &&
      payment.currencyCode === 'JOD' &&
      this.sameMoney(payment.amount, association.monthlyContributionPerShare) &&
      this.sameDateOnly(payment.dueDate, dueDate) &&
      payment.rentalPeriodStart === null &&
      payment.rentalPeriodEnd === null &&
      payment.jam3eteCycleNumber === input.cycleNumber &&
      payment.jam3eteShareNumber === input.shareNumber &&
      (payment.status === 'PAID'
        ? payment.paidAt !== null
        : payment.paidAt === null)
    );
  }

  private alreadyPaidData(payment: {
    id: string;
    paymentNumber: string;
    sourceModule: 'RENTALS' | 'JAM3ETE';
    sourceObjectId: string;
    sourceDisplayName: string;
    amount: { toString(): string };
    currencyCode: 'JOD';
    paidAt: Date | null;
    transaction: {
      id: string;
    } | null;
  }): PaymentExecutionData {
    if (payment.paidAt === null || payment.transaction === null) {
      throw new Error(
        'Persisted PAID payment is missing required financial linkage.',
      );
    }

    return {
      paymentId: payment.id,
      paymentNumber: payment.paymentNumber,
      sourceModule: payment.sourceModule,
      sourceObjectId: payment.sourceObjectId,
      sourceDisplayName: payment.sourceDisplayName,
      amount: this.toMoneyNumber(payment.amount),
      currencyCode: 'JOD',
      status: 'PAID',
      transactionId: payment.transaction.id,
      counterpartyTransactionId: null,
      payoutTransactionId: null,
      paidAt: payment.paidAt.toISOString(),
      failureReason: null,
    };
  }

  private isUsableMockCard(
    card: {
      status: string;
      expiryMonth: number;
      expiryYear: number;
    } | null,
    now: Date,
  ): boolean {
    if (card === null || card.status !== 'ACTIVE') {
      return false;
    }

    const currentYear = now.getUTCFullYear();
    const currentMonth = now.getUTCMonth() + 1;

    return (
      card.expiryYear > currentYear ||
      (card.expiryYear === currentYear && card.expiryMonth >= currentMonth)
    );
  }

  private isPositiveMoney(value: { toString(): string }): boolean {
    const numberValue = Number(value.toString());

    if (!Number.isFinite(numberValue) || numberValue <= 0) {
      return false;
    }

    const cents = Math.round(numberValue * 100);

    return Number.isSafeInteger(cents) && cents > 0;
  }

  private sameMoney(
    left: { toString(): string },
    right: { toString(): string },
  ): boolean {
    return this.toCents(left) === this.toCents(right);
  }

  private toCents(value: { toString(): string }): number {
    return Math.round(Number(value.toString()) * 100);
  }

  private toMoneyNumber(value: { toString(): string }): number {
    return this.toCents(value) / 100;
  }

  private sameDateOnly(left: Date, right: Date): boolean {
    return this.startOfUtcDay(left) === this.startOfUtcDay(right);
  }

  private startOfUtcDay(value: Date): number {
    return Date.UTC(
      value.getUTCFullYear(),
      value.getUTCMonth(),
      value.getUTCDate(),
    );
  }
}
