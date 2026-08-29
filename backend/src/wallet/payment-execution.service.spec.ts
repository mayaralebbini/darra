import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { PaymentExecutionRepository } from './payment-execution.repository';
import { PaymentExecutionService } from './payment-execution.service';
import type {
  PaymentExecutionData,
  PaymentRetryTarget,
} from './payment-execution.types';

describe('PaymentExecutionService', () => {
  let service: PaymentExecutionService;
  let repository: jest.Mocked<
    Pick<
      PaymentExecutionRepository,
      | 'executeRentalPayment'
      | 'executeJam3etePayment'
      | 'findRetryTarget'
      | 'markOverdue'
    >
  >;

  const userId = '11111111-1111-4111-8111-111111111111';
  const scheduleItemId = '22222222-2222-4222-8222-222222222222';
  const associationId = '33333333-3333-4333-8333-333333333333';
  const paymentId = '44444444-4444-4444-8444-444444444444';

  beforeEach(() => {
    repository = {
      executeRentalPayment: jest.fn(),
      executeJam3etePayment: jest.fn(),
      findRetryTarget: jest.fn(),
      markOverdue: jest.fn(),
    };

    service = new PaymentExecutionService(
      repository as unknown as PaymentExecutionRepository,
    );
  });

  it('executes a Rental obligation through the internal idempotent engine', async () => {
    const data = executionData({
      paymentId,
      sourceModule: 'RENTALS',
      sourceObjectId: '55555555-5555-4555-8555-555555555555',
      transactionId: '66666666-6666-4666-8666-666666666666',
      counterpartyTransactionId: '77777777-7777-4777-8777-777777777777',
    });

    repository.executeRentalPayment.mockResolvedValue({
      kind: 'RECORDED',
      data,
    });

    await expect(
      service.executeRentalScheduledPayment(
        scheduleItemId,
        'rental-run-001',
        'SUCCESS',
      ),
    ).resolves.toEqual(data);

    expect(repository.executeRentalPayment).toHaveBeenCalledTimes(1);

    const input = repository.executeRentalPayment.mock.calls[0][0];

    expect(input).toMatchObject({
      mode: 'INITIAL',
      expectedPaymentId: null,
      scheduleItemId,
      idempotencyScope: 'PAYMENT_RENTAL_EXECUTION',
      outcome: 'SUCCESS',
    });
    expect(input.idempotencyKeyHash).toMatch(/^[a-f0-9]{64}$/);
    expect(input.requestHash).toMatch(/^[a-f0-9]{64}$/);
    expect(input.paymentNumber).toMatch(/^PAY-\d{8}-[A-F0-9]{12}$/);
  });

  it('executes one Jam3ete contribution per explicit user/share/cycle identity', async () => {
    const data = executionData({
      paymentId,
      sourceModule: 'JAM3ETE',
      sourceObjectId: associationId,
      transactionId: '66666666-6666-4666-8666-666666666666',
    });

    repository.executeJam3etePayment.mockResolvedValue({
      kind: 'RECORDED',
      data,
    });

    await expect(
      service.executeJam3eteContribution(
        userId,
        associationId,
        2,
        3,
        'jam3ete-run-001',
        'SUCCESS',
      ),
    ).resolves.toEqual(data);

    expect(repository.executeJam3etePayment).toHaveBeenCalledTimes(1);

    const input = repository.executeJam3etePayment.mock.calls[0][0];

    expect(input).toMatchObject({
      mode: 'INITIAL',
      expectedPaymentId: null,
      userId,
      associationId,
      cycleNumber: 2,
      shareNumber: 3,
      idempotencyScope: 'PAYMENT_JAM3ETE_EXECUTION',
      outcome: 'SUCCESS',
    });
  });

  it('routes a Rental retry back to the exact persisted Rental obligation', async () => {
    repository.findRetryTarget.mockResolvedValue(
      retryTarget({
        sourceModule: 'RENTALS',
        rentalScheduleItemId: scheduleItemId,
      }),
    );

    const data = executionData({
      paymentId,
      sourceModule: 'RENTALS',
      sourceObjectId: '55555555-5555-4555-8555-555555555555',
      transactionId: '66666666-6666-4666-8666-666666666666',
    });

    repository.executeRentalPayment.mockResolvedValue({
      kind: 'RECORDED',
      data,
    });

    await expect(
      service.retryPayment(paymentId, 'retry-001', 'SUCCESS'),
    ).resolves.toEqual(data);

    expect(repository.executeRentalPayment).toHaveBeenCalledWith(
      expect.objectContaining({
        mode: 'RETRY',
        expectedPaymentId: paymentId,
        scheduleItemId,
        idempotencyScope: 'PAYMENT_RETRY',
        outcome: 'SUCCESS',
      }),
    );
    expect(repository.executeJam3etePayment).not.toHaveBeenCalled();
  });

  it('routes a Jam3ete retry to the exact persisted association/cycle/share obligation', async () => {
    repository.findRetryTarget.mockResolvedValue(
      retryTarget({
        sourceModule: 'JAM3ETE',
        sourceObjectId: associationId,
        rentalScheduleItemId: null,
        jam3eteCycleNumber: 4,
        jam3eteShareNumber: 2,
      }),
    );

    const data = executionData({
      paymentId,
      sourceModule: 'JAM3ETE',
      sourceObjectId: associationId,
      transactionId: '66666666-6666-4666-8666-666666666666',
    });

    repository.executeJam3etePayment.mockResolvedValue({
      kind: 'RECORDED',
      data,
    });

    await expect(
      service.retryPayment(paymentId, 'retry-002', 'FAILURE'),
    ).resolves.toEqual(data);

    expect(repository.executeJam3etePayment).toHaveBeenCalledWith(
      expect.objectContaining({
        mode: 'RETRY',
        expectedPaymentId: paymentId,
        userId,
        associationId,
        cycleNumber: 4,
        shareNumber: 2,
        idempotencyScope: 'PAYMENT_RETRY',
        outcome: 'FAILURE',
      }),
    );
  });

  it.each([
    ['RECORDED', executionData()],
    ['REPLAY', executionData()],
    ['ALREADY_PAID', executionData()],
  ] as const)(
    'returns authoritative data for repository result %s',
    async (kind, data) => {
      repository.executeRentalPayment.mockResolvedValue({ kind, data });

      await expect(
        service.executeRentalScheduledPayment(
          scheduleItemId,
          `key-${kind}`,
          'SUCCESS',
        ),
      ).resolves.toEqual(data);
    },
  );

  it.each([
    ['IDEMPOTENCY_CONFLICT', ConflictException, 'IDEMPOTENCY_KEY_CONFLICT'],
    [
      'IDEMPOTENCY_IN_PROGRESS',
      ConflictException,
      'IDEMPOTENCY_REQUEST_IN_PROGRESS',
    ],
    ['SOURCE_NOT_FOUND', NotFoundException, 'PAYMENT_SOURCE_NOT_FOUND'],
    ['USER_FORBIDDEN', ForbiddenException, 'PAYMENT_EXECUTION_FORBIDDEN'],
    [
      'SOURCE_STATE_CONFLICT',
      ConflictException,
      'PAYMENT_SOURCE_STATE_CONFLICT',
    ],
    ['NOT_DUE', ConflictException, 'PAYMENT_NOT_DUE'],
    ['RETRY_REQUIRED', ConflictException, 'PAYMENT_RETRY_REQUIRED'],
    ['RETRY_NOT_ALLOWED', ConflictException, 'PAYMENT_RETRY_NOT_ALLOWED'],
    [
      'DATA_INCONSISTENT',
      ServiceUnavailableException,
      'PAYMENT_EXECUTION_UNAVAILABLE',
    ],
  ] as const)(
    'maps repository result %s to a stable service failure',
    async (kind, exceptionType, code) => {
      repository.executeRentalPayment.mockResolvedValue({
        kind,
      });

      const promise = service.executeRentalScheduledPayment(
        scheduleItemId,
        `key-${kind}`,
        'SUCCESS',
      );

      await expect(promise).rejects.toBeInstanceOf(exceptionType);
      await expect(promise).rejects.toMatchObject({
        response: {
          code,
          errors: [],
        },
      });
    },
  );

  it('returns PAYMENT_NOT_FOUND when retry target no longer exists', async () => {
    repository.findRetryTarget.mockResolvedValue(null);

    const promise = service.retryPayment(paymentId, 'retry-missing', 'SUCCESS');

    await expect(promise).rejects.toBeInstanceOf(NotFoundException);
    await expect(promise).rejects.toMatchObject({
      response: {
        code: 'PAYMENT_NOT_FOUND',
        errors: [],
      },
    });
  });

  it('fails closed when persisted retry source identity is structurally inconsistent', async () => {
    repository.findRetryTarget.mockResolvedValue(
      retryTarget({
        sourceModule: 'RENTALS',
        rentalScheduleItemId: null,
      }),
    );

    await expect(
      service.retryPayment(paymentId, 'retry-invalid-source', 'SUCCESS'),
    ).rejects.toMatchObject({
      response: {
        code: 'PAYMENT_EXECUTION_UNAVAILABLE',
      },
    });

    expect(repository.executeRentalPayment).not.toHaveBeenCalled();
  });

  it.each([
    ['', 'SUCCESS'],
    ['   ', 'SUCCESS'],
    ['x'.repeat(201), 'SUCCESS'],
  ] as const)('rejects an invalid execution key', async (key, outcome) => {
    const promise = service.executeRentalScheduledPayment(
      scheduleItemId,
      key,
      outcome,
    );

    await expect(promise).rejects.toBeInstanceOf(BadRequestException);
    await expect(promise).rejects.toMatchObject({
      response: {
        code: 'IDEMPOTENCY_KEY_REQUIRED',
      },
    });

    expect(repository.executeRentalPayment).not.toHaveBeenCalled();
  });

  it('rejects malformed internal source identifiers before repository execution', async () => {
    await expect(
      service.executeRentalScheduledPayment(
        'not-a-uuid',
        'valid-key',
        'SUCCESS',
      ),
    ).rejects.toMatchObject({
      response: {
        code: 'INVALID_PAYMENT_EXECUTION_REQUEST',
      },
    });

    await expect(
      service.executeJam3eteContribution(
        userId,
        associationId,
        0,
        1,
        'valid-key',
        'SUCCESS',
      ),
    ).rejects.toMatchObject({
      response: {
        code: 'INVALID_PAYMENT_EXECUTION_REQUEST',
      },
    });
  });

  it('maps repository infrastructure failures to PAYMENT_EXECUTION_UNAVAILABLE', async () => {
    repository.executeRentalPayment.mockRejectedValue(
      new Error('database unavailable'),
    );

    await expect(
      service.executeRentalScheduledPayment(
        scheduleItemId,
        'infra-failure',
        'SUCCESS',
      ),
    ).rejects.toMatchObject({
      response: {
        code: 'PAYMENT_EXECUTION_UNAVAILABLE',
        errors: [],
      },
    });
  });

  it('delegates overdue reconciliation to the backend repository boundary', async () => {
    repository.markOverdue.mockResolvedValue({
      paymentsMarkedOverdue: 2,
      rentalScheduleItemsMarkedOverdue: 3,
    });

    const referenceDate = new Date('2026-08-29T12:00:00.000Z');

    await expect(service.reconcileOverdue(referenceDate)).resolves.toEqual({
      paymentsMarkedOverdue: 2,
      rentalScheduleItemsMarkedOverdue: 3,
    });

    expect(repository.markOverdue).toHaveBeenCalledWith({
      asOf: referenceDate,
    });
  });

  it('rejects an invalid overdue reconciliation timestamp', async () => {
    await expect(
      service.reconcileOverdue(new Date('invalid')),
    ).rejects.toMatchObject({
      response: {
        code: 'INVALID_PAYMENT_EXECUTION_REQUEST',
      },
    });

    expect(repository.markOverdue).not.toHaveBeenCalled();
  });
});

function executionData(
  overrides: Partial<PaymentExecutionData> = {},
): PaymentExecutionData {
  return {
    paymentId: '44444444-4444-4444-8444-444444444444',
    paymentNumber: 'PAY-20260829-ABCDEF123456',
    sourceModule: 'RENTALS',
    sourceObjectId: '55555555-5555-4555-8555-555555555555',
    sourceDisplayName: 'Training Contract',
    amount: 450,
    currencyCode: 'JOD',
    status: 'PAID',
    transactionId: '66666666-6666-4666-8666-666666666666',
    counterpartyTransactionId: null,
    payoutTransactionId: null,
    paidAt: '2026-08-29T12:00:00.000Z',
    failureReason: null,
    ...overrides,
  };
}

function retryTarget(
  overrides: Partial<PaymentRetryTarget> = {},
): PaymentRetryTarget {
  return {
    paymentId: '44444444-4444-4444-8444-444444444444',
    userId: '11111111-1111-4111-8111-111111111111',
    sourceModule: 'RENTALS',
    sourceObjectId: '55555555-5555-4555-8555-555555555555',
    rentalScheduleItemId: '22222222-2222-4222-8222-222222222222',
    jam3eteCycleNumber: null,
    jam3eteShareNumber: null,
    ...overrides,
  };
}
