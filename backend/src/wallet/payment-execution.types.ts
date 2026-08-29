export type PaymentSimulationOutcome = 'SUCCESS' | 'FAILURE';

export type PaymentExecutionFailureReason =
  'SIMULATED_FAILURE' | 'MOCK_PAYMENT_CARD_UNAVAILABLE';

export interface PaymentExecutionData {
  paymentId: string;
  paymentNumber: string;
  sourceModule: 'RENTALS' | 'JAM3ETE';
  sourceObjectId: string;
  sourceDisplayName: string;
  amount: number;
  currencyCode: 'JOD';
  status: 'PAID' | 'FAILED';
  transactionId: string;
  counterpartyTransactionId: string | null;
  payoutTransactionId: string | null;
  paidAt: string | null;
  failureReason: PaymentExecutionFailureReason | null;
}

export type PaymentExecutionRepositoryResult =
  | {
      kind: 'RECORDED';
      data: PaymentExecutionData;
    }
  | {
      kind: 'REPLAY';
      data: PaymentExecutionData;
    }
  | {
      kind: 'ALREADY_PAID';
      data: PaymentExecutionData;
    }
  | {
      kind: 'IDEMPOTENCY_CONFLICT';
    }
  | {
      kind: 'IDEMPOTENCY_IN_PROGRESS';
    }
  | {
      kind: 'SOURCE_NOT_FOUND';
    }
  | {
      kind: 'USER_FORBIDDEN';
    }
  | {
      kind: 'SOURCE_STATE_CONFLICT';
    }
  | {
      kind: 'NOT_DUE';
    }
  | {
      kind: 'RETRY_REQUIRED';
    }
  | {
      kind: 'RETRY_NOT_ALLOWED';
    }
  | {
      kind: 'DATA_INCONSISTENT';
    };

export interface PaymentExecutionCommonRepositoryInput {
  mode: 'INITIAL' | 'RETRY';
  expectedPaymentId: string | null;

  idempotencyScope: string;
  idempotencyKeyHash: string;
  requestHash: string;
  idempotencyExpiresAt: Date;

  paymentNumber: string;
  outcome: PaymentSimulationOutcome;
  now: Date;
}

export interface RentalPaymentExecutionRepositoryInput extends PaymentExecutionCommonRepositoryInput {
  scheduleItemId: string;
}

export interface Jam3etePaymentExecutionRepositoryInput extends PaymentExecutionCommonRepositoryInput {
  userId: string;
  associationId: string;
  cycleNumber: number;
  shareNumber: number;
}

export interface PaymentRetryTarget {
  paymentId: string;
  userId: string;
  sourceModule: 'RENTALS' | 'JAM3ETE';
  sourceObjectId: string;
  rentalScheduleItemId: string | null;
  jam3eteCycleNumber: number | null;
  jam3eteShareNumber: number | null;
}

export interface OverdueReconciliationResult {
  paymentsMarkedOverdue: number;
  rentalScheduleItemsMarkedOverdue: number;
}
