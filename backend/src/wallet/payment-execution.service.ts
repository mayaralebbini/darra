import { createHash, randomUUID } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { PaymentExecutionRepository } from './payment-execution.repository';
import type {
  PaymentExecutionData,
  PaymentExecutionRepositoryResult,
  PaymentSimulationOutcome,
} from './payment-execution.types';

const RENTAL_EXECUTION_SCOPE = 'PAYMENT_RENTAL_EXECUTION';
const JAM3ETE_EXECUTION_SCOPE = 'PAYMENT_JAM3ETE_EXECUTION';
const PAYMENT_RETRY_SCOPE = 'PAYMENT_RETRY';
const IDEMPOTENCY_FAR_FUTURE_EXPIRY = new Date('9999-12-31T23:59:59.999Z');

const UUID_V4_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

@Injectable()
export class PaymentExecutionService {
  constructor(private readonly repository: PaymentExecutionRepository) {}

  async executeRentalScheduledPayment(
    scheduleItemId: string,
    executionKey: string,
    outcome: PaymentSimulationOutcome,
  ): Promise<PaymentExecutionData> {
    const normalizedScheduleItemId = this.requireUuid(
      scheduleItemId,
      'scheduleItemId',
    );
    const normalizedKey = this.requireExecutionKey(executionKey);
    const normalizedOutcome = this.requireOutcome(outcome);

    const result = await this.callRepository(() =>
      this.repository.executeRentalPayment({
        mode: 'INITIAL',
        expectedPaymentId: null,
        scheduleItemId: normalizedScheduleItemId,

        idempotencyScope: RENTAL_EXECUTION_SCOPE,
        idempotencyKeyHash: this.hash(normalizedKey),
        requestHash: this.hashCanonical({
          operation: RENTAL_EXECUTION_SCOPE,
          scheduleItemId: normalizedScheduleItemId,
          outcome: normalizedOutcome,
        }),
        idempotencyExpiresAt: IDEMPOTENCY_FAR_FUTURE_EXPIRY,

        paymentNumber: this.generatePaymentNumber(),
        outcome: normalizedOutcome,
        now: new Date(),
      }),
    );

    return this.resolveResult(result);
  }

  async executeJam3eteContribution(
    userId: string,
    associationId: string,
    cycleNumber: number,
    shareNumber: number,
    executionKey: string,
    outcome: PaymentSimulationOutcome,
  ): Promise<PaymentExecutionData> {
    const normalizedUserId = this.requireUuid(userId, 'userId');
    const normalizedAssociationId = this.requireUuid(
      associationId,
      'associationId',
    );
    const normalizedCycleNumber = this.requirePositiveInteger(
      cycleNumber,
      'cycleNumber',
    );
    const normalizedShareNumber = this.requirePositiveInteger(
      shareNumber,
      'shareNumber',
    );
    const normalizedKey = this.requireExecutionKey(executionKey);
    const normalizedOutcome = this.requireOutcome(outcome);

    const result = await this.callRepository(() =>
      this.repository.executeJam3etePayment({
        mode: 'INITIAL',
        expectedPaymentId: null,

        userId: normalizedUserId,
        associationId: normalizedAssociationId,
        cycleNumber: normalizedCycleNumber,
        shareNumber: normalizedShareNumber,

        idempotencyScope: JAM3ETE_EXECUTION_SCOPE,
        idempotencyKeyHash: this.hash(normalizedKey),
        requestHash: this.hashCanonical({
          operation: JAM3ETE_EXECUTION_SCOPE,
          userId: normalizedUserId,
          associationId: normalizedAssociationId,
          cycleNumber: normalizedCycleNumber,
          shareNumber: normalizedShareNumber,
          outcome: normalizedOutcome,
        }),
        idempotencyExpiresAt: IDEMPOTENCY_FAR_FUTURE_EXPIRY,

        paymentNumber: this.generatePaymentNumber(),
        outcome: normalizedOutcome,
        now: new Date(),
      }),
    );

    return this.resolveResult(result);
  }

  async retryPayment(
    paymentId: string,
    executionKey: string,
    outcome: PaymentSimulationOutcome,
  ): Promise<PaymentExecutionData> {
    const normalizedPaymentId = this.requireUuid(paymentId, 'paymentId');
    const normalizedKey = this.requireExecutionKey(executionKey);
    const normalizedOutcome = this.requireOutcome(outcome);

    const target = await this.callRepository(() =>
      this.repository.findRetryTarget(normalizedPaymentId),
    );

    if (target === null) {
      throw this.paymentNotFound();
    }

    const common = {
      mode: 'RETRY' as const,
      expectedPaymentId: normalizedPaymentId,

      idempotencyScope: PAYMENT_RETRY_SCOPE,
      idempotencyKeyHash: this.hash(normalizedKey),
      requestHash: this.hashCanonical({
        operation: PAYMENT_RETRY_SCOPE,
        paymentId: normalizedPaymentId,
        outcome: normalizedOutcome,
      }),
      idempotencyExpiresAt: IDEMPOTENCY_FAR_FUTURE_EXPIRY,

      paymentNumber: this.generatePaymentNumber(),
      outcome: normalizedOutcome,
      now: new Date(),
    };

    let result: PaymentExecutionRepositoryResult;

    if (target.sourceModule === 'RENTALS') {
      if (target.rentalScheduleItemId === null) {
        throw this.executionUnavailable();
      }

      result = await this.callRepository(() =>
        this.repository.executeRentalPayment({
          ...common,
          scheduleItemId: target.rentalScheduleItemId!,
        }),
      );
    } else {
      if (
        target.jam3eteCycleNumber === null ||
        target.jam3eteShareNumber === null
      ) {
        throw this.executionUnavailable();
      }

      result = await this.callRepository(() =>
        this.repository.executeJam3etePayment({
          ...common,
          userId: target.userId,
          associationId: target.sourceObjectId,
          cycleNumber: target.jam3eteCycleNumber!,
          shareNumber: target.jam3eteShareNumber!,
        }),
      );
    }

    return this.resolveResult(result);
  }

  async reconcileOverdue(referenceDate = new Date()) {
    if (
      !(referenceDate instanceof Date) ||
      Number.isNaN(referenceDate.getTime())
    ) {
      throw this.invalidRequest('referenceDate');
    }

    return this.callRepository(() =>
      this.repository.markOverdue({
        asOf: referenceDate,
      }),
    );
  }

  private resolveResult(
    result: PaymentExecutionRepositoryResult,
  ): PaymentExecutionData {
    switch (result.kind) {
      case 'RECORDED':
      case 'REPLAY':
      case 'ALREADY_PAID':
        return result.data;

      case 'IDEMPOTENCY_CONFLICT':
        throw new ConflictException({
          code: 'IDEMPOTENCY_KEY_CONFLICT',
          message:
            'The idempotency key was already used for a different request.',
          errors: [],
        });

      case 'IDEMPOTENCY_IN_PROGRESS':
        throw new ConflictException({
          code: 'IDEMPOTENCY_REQUEST_IN_PROGRESS',
          message:
            'A request with this idempotency key is already being processed.',
          errors: [],
        });

      case 'SOURCE_NOT_FOUND':
        throw new NotFoundException({
          code: 'PAYMENT_SOURCE_NOT_FOUND',
          message: 'The payment source could not be found.',
          errors: [],
        });

      case 'USER_FORBIDDEN':
        throw new ForbiddenException({
          code: 'PAYMENT_EXECUTION_FORBIDDEN',
          message: 'This simulated payment cannot be processed for this user.',
          errors: [],
        });

      case 'SOURCE_STATE_CONFLICT':
        throw new ConflictException({
          code: 'PAYMENT_SOURCE_STATE_CONFLICT',
          message:
            'The latest source state does not allow this payment attempt.',
          errors: [],
        });

      case 'NOT_DUE':
        throw new ConflictException({
          code: 'PAYMENT_NOT_DUE',
          message: 'This simulated payment is not due yet.',
          errors: [],
        });

      case 'RETRY_REQUIRED':
        throw new ConflictException({
          code: 'PAYMENT_RETRY_REQUIRED',
          message:
            'This payment must continue through the backend retry lifecycle.',
          errors: [],
        });

      case 'RETRY_NOT_ALLOWED':
        throw new ConflictException({
          code: 'PAYMENT_RETRY_NOT_ALLOWED',
          message: 'The latest payment status does not allow a retry attempt.',
          errors: [],
        });

      case 'DATA_INCONSISTENT':
        throw this.executionUnavailable();
    }
  }

  private async callRepository<T>(operation: () => Promise<T>): Promise<T> {
    try {
      return await operation();
    } catch (error) {
      if (
        error instanceof BadRequestException ||
        error instanceof ConflictException ||
        error instanceof ForbiddenException ||
        error instanceof NotFoundException ||
        error instanceof ServiceUnavailableException
      ) {
        throw error;
      }

      throw this.executionUnavailable();
    }
  }

  private requireExecutionKey(value: string): string {
    if (typeof value !== 'string') {
      throw this.invalidExecutionKey();
    }

    const normalized = value.trim();

    if (normalized.length === 0 || normalized.length > 200) {
      throw this.invalidExecutionKey();
    }

    return normalized;
  }

  private requireOutcome(
    value: PaymentSimulationOutcome,
  ): PaymentSimulationOutcome {
    if (value !== 'SUCCESS' && value !== 'FAILURE') {
      throw this.invalidRequest('outcome');
    }

    return value;
  }

  private requireUuid(value: string, field: string): string {
    if (typeof value !== 'string') {
      throw this.invalidRequest(field);
    }

    const normalized = value.trim();

    if (!UUID_V4_PATTERN.test(normalized)) {
      throw this.invalidRequest(field);
    }

    return normalized.toLowerCase();
  }

  private requirePositiveInteger(value: number, field: string): number {
    if (!Number.isInteger(value) || value < 1) {
      throw this.invalidRequest(field);
    }

    return value;
  }

  private generatePaymentNumber(): string {
    const now = new Date();
    const date = [
      now.getUTCFullYear().toString().padStart(4, '0'),
      (now.getUTCMonth() + 1).toString().padStart(2, '0'),
      now.getUTCDate().toString().padStart(2, '0'),
    ].join('');

    const suffix = randomUUID().replace(/-/g, '').slice(0, 12).toUpperCase();

    return `PAY-${date}-${suffix}`;
  }

  private hash(value: string): string {
    return createHash('sha256').update(value, 'utf8').digest('hex');
  }

  private hashCanonical(value: Record<string, unknown>): string {
    return this.hash(JSON.stringify(value));
  }

  private invalidExecutionKey(): BadRequestException {
    return new BadRequestException({
      code: 'IDEMPOTENCY_KEY_REQUIRED',
      message: 'A valid execution idempotency key is required.',
      errors: [],
    });
  }

  private invalidRequest(field: string): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_PAYMENT_EXECUTION_REQUEST',
      message: `The payment execution field ${field} is invalid.`,
      errors: [],
    });
  }

  private paymentNotFound(): NotFoundException {
    return new NotFoundException({
      code: 'PAYMENT_NOT_FOUND',
      message: 'Payment not found.',
      errors: [],
    });
  }

  private executionUnavailable(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'PAYMENT_EXECUTION_UNAVAILABLE',
      message: 'The simulated payment engine is temporarily unavailable.',
      errors: [],
    });
  }
}
