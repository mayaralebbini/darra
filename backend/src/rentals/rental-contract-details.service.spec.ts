import {
  ForbiddenException,
  HttpException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { RentalContractDetailsRepository } from './rental-contract-details.repository';
import { RentalContractDetailsService } from './rental-contract-details.service';

type RepositoryMock = {
  findContractDetails: jest.Mock;
  findContractAccess: jest.Mock;
  findLatestPayments: jest.Mock;
  findContractHistory: jest.Mock;
};

describe('RentalContractDetailsService', () => {
  let repository: RepositoryMock;
  let service: RentalContractDetailsService;

  beforeEach(() => {
    repository = {
      findContractDetails: jest.fn(),
      findContractAccess: jest.fn(),
      findLatestPayments: jest.fn(),
      findContractHistory: jest.fn(),
    };

    service = new RentalContractDetailsService(
      repository as unknown as RentalContractDetailsRepository,
    );
  });

  it('loads authoritative ACTIVE contract details for the landlord', async () => {
    repository.findContractDetails.mockResolvedValue(
      buildActiveContractRecord(),
    );

    const result = await service.getContractDetails('contract-1', 'landlord-1');

    expect(result).toMatchObject({
      contractId: 'contract-1',
      displayId: 'RNT-1001',
      contractName: 'Apartment 12 Rental',
      role: 'LANDLORD',
      status: 'ACTIVE',
      revisionNumber: 1,

      landlord: {
        userId: 'landlord-1',
        fullName: 'Demo Landlord',
      },

      tenant: {
        userId: 'tenant-1',
        fullName: 'Demo Tenant',
      },

      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      scheduledPaymentAmount: 450,

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2026-03-01',
      },

      permissions: {
        canEdit: false,
        canRequestTermination: true,
        canReviewTermination: false,
      },
    });

    expect(repository.findContractDetails).toHaveBeenCalledWith('contract-1');
  });

  it('resolves the same authorized contract relative to the tenant', async () => {
    repository.findContractDetails.mockResolvedValue(
      buildActiveContractRecord(),
    );

    const result = await service.getContractDetails('contract-1', 'tenant-1');

    expect(result).toMatchObject({
      contractId: 'contract-1',
      role: 'TENANT',

      permissions: {
        canEdit: false,
        canRequestTermination: true,
        canReviewTermination: false,
      },
    });
  });

  it('blocks a user who is neither the landlord nor linked tenant', async () => {
    repository.findContractDetails.mockResolvedValue(
      buildActiveContractRecord(),
    );

    const error = await captureHttpException(
      service.getContractDetails('contract-1', 'outsider-1'),
    );

    expect(error).toBeInstanceOf(ForbiddenException);

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_FORBIDDEN',
      message: 'You are not authorized to access this rental contract.',
      errors: [],
    });
  });

  it('returns not found for an unknown contract', async () => {
    repository.findContractDetails.mockResolvedValue(null);

    const error = await captureHttpException(
      service.getContractDetails('missing-contract', 'landlord-1'),
    );

    expect(error).toBeInstanceOf(NotFoundException);

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'The rental contract could not be found.',
      errors: [],
    });
  });

  it('does not fabricate persisted payment records before final agreement', async () => {
    repository.findContractAccess.mockResolvedValue({
      id: 'contract-1',
      landlordId: 'landlord-1',
      tenantId: 'tenant-1',
      status: 'WAITING_FOR_TENANT_REVIEW',
    });

    const result = await service.getLatestPayments('contract-1', 'tenant-1');

    expect(result).toEqual({
      contractId: 'contract-1',
      payments: [],
    });

    expect(repository.findLatestPayments).not.toHaveBeenCalled();
  });

  it('maps persisted payment identity without replacing paymentId with paymentNumber or sequence', async () => {
    repository.findContractAccess.mockResolvedValue(buildActiveAccessRecord());

    repository.findLatestPayments.mockResolvedValue([
      buildPaymentRecord({
        id: 'payment-7',
        paymentNumber: 'RNT-1001-P007',
        sequence: 7,
        periodStart: '2026-09-01',
        periodEnd: '2026-09-30',
        status: 'SCHEDULED',
      }),
      buildPaymentRecord({
        id: 'payment-6',
        paymentNumber: 'RNT-1001-P006',
        sequence: 6,
        periodStart: '2026-08-01',
        periodEnd: '2026-08-31',
        status: 'DUE',
        transactionId: 'transaction-6',
      }),
      buildPaymentRecord({
        id: 'payment-5',
        paymentNumber: 'RNT-1001-P005',
        sequence: 5,
        periodStart: '2026-07-01',
        periodEnd: '2026-07-31',
        status: 'PAID',
        paidAt: new Date('2026-07-01T10:30:00.000Z'),
      }),
    ]);

    const result = await service.getLatestPayments('contract-1', 'tenant-1');

    expect(result).toEqual({
      contractId: 'contract-1',

      payments: [
        {
          paymentId: 'payment-7',
          paymentNumber: 'RNT-1001-P007',
          sequence: 7,
          periodStart: '2026-09-01',
          periodEnd: '2026-09-30',
          scheduledDate: '2026-09-01',
          amount: 450,
          status: 'SCHEDULED',
          transactionId: null,
          paidAt: null,
        },
        {
          paymentId: 'payment-6',
          paymentNumber: 'RNT-1001-P006',
          sequence: 6,
          periodStart: '2026-08-01',
          periodEnd: '2026-08-31',
          scheduledDate: '2026-08-01',
          amount: 450,
          status: 'DUE',
          transactionId: 'transaction-6',
          paidAt: null,
        },
        {
          paymentId: 'payment-5',
          paymentNumber: 'RNT-1001-P005',
          sequence: 5,
          periodStart: '2026-07-01',
          periodEnd: '2026-07-31',
          scheduledDate: '2026-07-01',
          amount: 450,
          status: 'PAID',
          transactionId: null,
          paidAt: '2026-07-01T10:30:00.000Z',
        },
      ],
    });
  });

  it('rejects duplicate persisted payment IDs', async () => {
    repository.findContractAccess.mockResolvedValue(buildActiveAccessRecord());

    repository.findLatestPayments.mockResolvedValue([
      buildPaymentRecord({
        id: 'duplicate-payment',
        paymentNumber: 'RNT-1001-P007',
        sequence: 7,
        periodStart: '2026-09-01',
        periodEnd: '2026-09-30',
        status: 'SCHEDULED',
      }),
      buildPaymentRecord({
        id: 'duplicate-payment',
        paymentNumber: 'RNT-1001-P006',
        sequence: 6,
        periodStart: '2026-08-01',
        periodEnd: '2026-08-31',
        status: 'DUE',
      }),
    ]);

    const error = await captureHttpException(
      service.getLatestPayments('contract-1', 'tenant-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    expect(error.getResponse()).toMatchObject({
      code: 'RENTAL_CONTRACT_UNAVAILABLE',
    });
  });

  it('rejects duplicate schedule sequence references across payment records', async () => {
    repository.findContractAccess.mockResolvedValue(buildActiveAccessRecord());

    repository.findLatestPayments.mockResolvedValue([
      buildPaymentRecord({
        id: 'payment-7',
        paymentNumber: 'RNT-1001-P007',
        sequence: 7,
        periodStart: '2026-09-01',
        periodEnd: '2026-09-30',
        status: 'SCHEDULED',
      }),
      buildPaymentRecord({
        id: 'payment-6',
        paymentNumber: 'RNT-1001-P006',
        sequence: 7,
        periodStart: '2026-08-01',
        periodEnd: '2026-08-31',
        status: 'DUE',
      }),
    ]);

    const error = await captureHttpException(
      service.getLatestPayments('contract-1', 'tenant-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    expect(error.getResponse()).toMatchObject({
      code: 'RENTAL_CONTRACT_UNAVAILABLE',
    });
  });

  it('rejects duplicate schedule sequences inside authoritative contract details', async () => {
    const record = buildActiveContractRecord();

    record.revisions[0].schedule[1].sequence = 1;

    repository.findContractDetails.mockResolvedValue(record);

    const error = await captureHttpException(
      service.getContractDetails('contract-1', 'landlord-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    expect(error.getResponse()).toMatchObject({
      code: 'RENTAL_CONTRACT_UNAVAILABLE',
    });
  });

  it('returns safe newest-first contract history', async () => {
    repository.findContractAccess.mockResolvedValue(buildActiveAccessRecord());

    repository.findContractHistory.mockResolvedValue([
      {
        kind: 'STATUS_CHANGE',
        title: '  Contract Active  ',
        description: '  The contract is active.  ',
        revisionNumber: 1,
        occurredAt: new Date('2026-01-01T00:00:00.000Z'),
      },
      {
        kind: 'TENANT_REVIEW',
        title: 'Contract Approved',
        description: 'The tenant approved the contract.',
        revisionNumber: 1,
        occurredAt: new Date('2025-12-20T12:00:00.000Z'),
      },
      {
        kind: 'CONTRACT_CREATED',
        title: 'Contract Created',
        description: 'The rental contract was created.',
        revisionNumber: 1,
        occurredAt: new Date('2025-12-15T10:00:00.000Z'),
      },
    ]);

    const result = await service.getContractHistory('contract-1', 'landlord-1');

    expect(result).toEqual({
      contractId: 'contract-1',

      items: [
        {
          kind: 'STATUS_CHANGE',
          title: 'Contract Active',
          description: 'The contract is active.',
          revisionNumber: 1,
          occurredAt: '2026-01-01T00:00:00.000Z',
        },
        {
          kind: 'TENANT_REVIEW',
          title: 'Contract Approved',
          description: 'The tenant approved the contract.',
          revisionNumber: 1,
          occurredAt: '2025-12-20T12:00:00.000Z',
        },
        {
          kind: 'CONTRACT_CREATED',
          title: 'Contract Created',
          description: 'The rental contract was created.',
          revisionNumber: 1,
          occurredAt: '2025-12-15T10:00:00.000Z',
        },
      ],
    });
  });

  it('rejects history that is not newest-first', async () => {
    repository.findContractAccess.mockResolvedValue(buildActiveAccessRecord());

    repository.findContractHistory.mockResolvedValue([
      {
        kind: 'CONTRACT_CREATED',
        title: 'Contract Created',
        description: 'Created.',
        revisionNumber: 1,
        occurredAt: new Date('2025-12-15T10:00:00.000Z'),
      },
      {
        kind: 'STATUS_CHANGE',
        title: 'Contract Active',
        description: 'Active.',
        revisionNumber: 1,
        occurredAt: new Date('2026-01-01T00:00:00.000Z'),
      },
    ]);

    const error = await captureHttpException(
      service.getContractHistory('contract-1', 'landlord-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    expect(error.getResponse()).toMatchObject({
      code: 'RENTAL_CONTRACT_UNAVAILABLE',
    });
  });
});

function buildActiveAccessRecord() {
  return {
    id: 'contract-1',
    landlordId: 'landlord-1',
    tenantId: 'tenant-1',
    status: 'ACTIVE',
  };
}

function buildActiveContractRecord() {
  return {
    id: 'contract-1',
    displayId: 'RNT-1001',

    landlordId: 'landlord-1',
    tenantId: 'tenant-1',

    status: 'ACTIVE',

    landlord: {
      id: 'landlord-1',
      fullName: ' Demo Landlord ',
    },

    tenant: {
      id: 'tenant-1',
      fullName: ' Demo Tenant ',
    },

    revisions: [
      {
        id: 'revision-1',
        revisionNumber: 1,

        contractName: 'Apartment 12 Rental',

        startDate: new Date('2026-01-01T00:00:00.000Z'),
        endDate: new Date('2026-12-31T00:00:00.000Z'),

        monthlyRent: money(450),

        paymentFrequencyMonths: 1,

        scheduledPaymentAmount: money(450),

        pricingUnit: 'MONTH',

        unitPrice: money(450),

        billingEveryUnits: 1,

        securityDepositAmount: money(0),

        description: 'Synthetic rental contract.',
        terms: 'Synthetic rental terms.',
        notes: 'Training-only notes.',

        upfrontReceived: true,
        upfrontAmount: money(900),
        upfrontFullMonthsCovered: 2,
        upfrontRemainderAmount: money(0),
        firstDeductionDate: new Date('2026-03-01T00:00:00.000Z'),

        property: {
          name: 'Al Yasmeen Apartment',
          type: 'APARTMENT',
          category: 'RESIDENTIAL',
          subtype: 'APARTMENT',
          attributes: {},
          governorate: 'Amman',
          cityArea: 'Khalda',
          detailedAddress: 'Training address only',

          buildingNumber: '12',
          floorNumber: '3',
          unitNumber: '12',

          rooms: 3,
          bathrooms: 2,

          approximateAreaSqM: money(130),

          furnished: false,

          description: 'Synthetic training property.',
        },

        schedule: [
          {
            sequence: 1,
            periodStart: new Date('2026-03-01T00:00:00.000Z'),
            periodEnd: new Date('2026-03-31T00:00:00.000Z'),
            scheduledDate: new Date('2026-03-01T00:00:00.000Z'),
            amount: money(450),
            status: 'PAID',
          },
          {
            sequence: 2,
            periodStart: new Date('2026-04-01T00:00:00.000Z'),
            periodEnd: new Date('2026-04-30T00:00:00.000Z'),
            scheduledDate: new Date('2026-04-01T00:00:00.000Z'),
            amount: money(450),
            status: 'PAID',
          },
        ],

        tenantReview: {
          tenantId: 'tenant-1',
          status: 'APPROVED',
        },
      },
    ],

    terminationRequests: [],
  };
}

function buildPaymentRecord(options: {
  id: string;
  paymentNumber: string;
  sequence: number;
  periodStart: string;
  periodEnd: string;
  status:
    | 'SCHEDULED'
    | 'DUE'
    | 'PROCESSING'
    | 'PAID'
    | 'FAILED'
    | 'RETRYING'
    | 'OVERDUE';
  paidAt?: Date | null;
  transactionId?: string | null;
}) {
  const scheduledDate = new Date(`${options.periodStart}T00:00:00.000Z`);

  return {
    id: options.id,

    paymentNumber: options.paymentNumber,

    amount: money(450),
    currencyCode: 'JOD',

    status: options.status,

    dueDate: scheduledDate,

    rentalPeriodStart: new Date(`${options.periodStart}T00:00:00.000Z`),

    rentalPeriodEnd: new Date(`${options.periodEnd}T00:00:00.000Z`),

    paidAt: options.paidAt ?? null,

    transaction:
      options.transactionId == null
        ? null
        : {
            id: options.transactionId,
          },

    rentalScheduleItem: {
      sequence: options.sequence,

      periodStart: new Date(`${options.periodStart}T00:00:00.000Z`),

      periodEnd: new Date(`${options.periodEnd}T00:00:00.000Z`),

      scheduledDate,

      amount: money(450),

      revision: {
        contractId: 'contract-1',
      },
    },
  };
}

function money(value: number) {
  return {
    toString(): string {
      return String(value);
    },
  };
}

async function captureHttpException(
  promise: Promise<unknown>,
): Promise<HttpException> {
  try {
    await promise;
  } catch (error) {
    expect(error).toBeInstanceOf(HttpException);

    return error as HttpException;
  }

  throw new Error('Expected the operation to throw an HttpException.');
}
