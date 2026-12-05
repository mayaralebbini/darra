import { createHash } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';

describe('RentalsService', () => {
  let service: RentalsService;

  let repository: {
    findHomeContracts: jest.Mock;
    createLinkRequestIdempotently: jest.Mock;
  };

  beforeEach(() => {
    repository = {
      findHomeContracts: jest.fn(),
      createLinkRequestIdempotently: jest.fn(),
    };

    service = new RentalsService(repository as unknown as RentalsRepository);
  });

  function decimal(value: string) {
    return {
      toString: () => value,
    };
  }

  function homeRecord(overrides: Record<string, unknown> = {}) {
    return {
      id: 'contract-1',
      displayId: 'RNT-1001',
      landlordId: 'landlord-1',
      tenantId: 'tenant-1',
      status: 'ACTIVE',
      createdAt: new Date('2026-08-01T10:00:00.000Z'),

      landlord: {
        id: 'landlord-1',
        fullName: 'Landlord User',
      },

      tenant: {
        id: 'tenant-1',
        fullName: 'Tenant User',
      },

      revisions: [
        {
          revisionNumber: 1,
          contractName: 'Apartment Lease',
          startDate: new Date('2026-09-01T00:00:00.000Z'),
          endDate: new Date('2027-08-31T00:00:00.000Z'),
          monthlyRent: decimal('450.00'),
          paymentFrequencyMonths: 1,

          scheduledPaymentAmount: decimal('450.00'),

          pricingUnit: 'MONTH',

          unitPrice: decimal('450.00'),

          billingEveryUnits: 1,

          securityDepositAmount: decimal('0.00'),
          createdAt: new Date('2026-08-01T10:00:00.000Z'),

          property: {
            name: 'Abdoun Apartment',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: null,
          },

          tenantReview: {
            status: 'APPROVED',
            notes: null,
            decidedAt: new Date('2026-08-05T10:00:00.000Z'),
            createdAt: new Date('2026-08-04T10:00:00.000Z'),
            updatedAt: new Date('2026-08-05T10:00:00.000Z'),
          },
        },
      ],

      linkRequests: [],
      terminationRequests: [],

      ...overrides,
    };
  }

  it('returns an empty successful Rentals Home', async () => {
    repository.findHomeContracts.mockResolvedValue([]);

    await expect(service.getHome('user-1')).resolves.toEqual({
      summary: {
        totalContracts: 0,
        needsAttentionCount: 0,
      },
      permissions: {
        canCreateContract: true,
        canSubmitContractCode: true,
      },
      needsAttention: [],
      contracts: [],
    });
  });

  it('maps an ACTIVE landlord contract with termination permission', async () => {
    repository.findHomeContracts.mockResolvedValue([homeRecord()]);

    const result = await service.getHome('landlord-1');

    expect(result.summary).toEqual({
      totalContracts: 1,
      needsAttentionCount: 0,
    });

    expect(result.contracts).toEqual([
      {
        contractId: 'contract-1',
        displayId: 'RNT-1001',
        contractName: 'Apartment Lease',
        role: 'LANDLORD',
        status: 'ACTIVE',
        propertyName: 'Abdoun Apartment',
        otherParty: 'Tenant User',
        monthlyRent: 450,
        paymentFrequencyMonths: 1,
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        pricingUnit: 'MONTH',
        unitPrice: 450,
        billingEveryUnits: 1,
        securityDepositAmount: 0,
        startDate: '2026-09-01',
        endDate: '2027-08-31',
        permissions: {
          canOpen: true,
          canEdit: false,
          canReviewTenantVerification: false,
          canReviewContract: false,
          canRequestTermination: true,
          canReviewTermination: false,
        },
      },
    ]);
  });

  it('maps the same ACTIVE contract relative to the tenant', async () => {
    repository.findHomeContracts.mockResolvedValue([homeRecord()]);

    const result = await service.getHome('tenant-1');

    expect(result.contracts[0]).toMatchObject({
      role: 'TENANT',
      otherParty: 'Landlord User',
      permissions: {
        canOpen: true,
        canEdit: false,
        canReviewTenantVerification: false,
        canReviewContract: false,
        canRequestTermination: true,
        canReviewTermination: false,
      },
    });
  });

  it('surfaces landlord tenant-verification attention', async () => {
    repository.findHomeContracts.mockResolvedValue([
      homeRecord({
        tenantId: null,
        tenant: null,
        status: 'WAITING_FOR_TENANT_VERIFICATION',

        linkRequests: [
          {
            id: 'link-request-1',
            requesterUserId: 'candidate-1',
            requestedAt: new Date('2026-08-10T09:00:00.000Z'),
          },
        ],

        revisions: [
          {
            revisionNumber: 1,
            contractName: 'Apartment Lease',
            startDate: new Date('2026-09-01T00:00:00.000Z'),
            endDate: new Date('2027-08-31T00:00:00.000Z'),
            monthlyRent: decimal('450.00'),
            paymentFrequencyMonths: 1,

            scheduledPaymentAmount: decimal('450.00'),

            pricingUnit: 'MONTH',

            unitPrice: decimal('450.00'),

            billingEveryUnits: 1,

            securityDepositAmount: decimal('0.00'),
            createdAt: new Date('2026-08-01T10:00:00.000Z'),
            property: {
              name: 'Abdoun Apartment',
              type: 'APARTMENT',
              category: 'RESIDENTIAL',
              subtype: null,
            },
            tenantReview: null,
          },
        ],
      }),
    ]);

    const result = await service.getHome('landlord-1');

    expect(result.summary).toEqual({
      totalContracts: 1,
      needsAttentionCount: 1,
    });

    expect(result.needsAttention).toEqual([
      {
        type: 'TENANT_VERIFICATION',
        contractId: 'contract-1',
        requestId: 'link-request-1',
        title: 'Tenant verification required',
        createdAt: '2026-08-10T09:00:00.000Z',
      },
    ]);

    expect(result.contracts[0].permissions.canReviewTenantVerification).toBe(
      true,
    );
  });

  it('surfaces tenant contract-review attention', async () => {
    repository.findHomeContracts.mockResolvedValue([
      homeRecord({
        status: 'WAITING_FOR_TENANT_REVIEW',

        revisions: [
          {
            revisionNumber: 1,
            contractName: 'Apartment Lease',
            startDate: new Date('2026-09-01T00:00:00.000Z'),
            endDate: new Date('2027-08-31T00:00:00.000Z'),
            monthlyRent: decimal('450.00'),
            paymentFrequencyMonths: 1,

            scheduledPaymentAmount: decimal('450.00'),

            pricingUnit: 'MONTH',

            unitPrice: decimal('450.00'),

            billingEveryUnits: 1,

            securityDepositAmount: decimal('0.00'),
            createdAt: new Date('2026-08-01T10:00:00.000Z'),
            property: {
              name: 'Abdoun Apartment',
              type: 'APARTMENT',
              category: 'RESIDENTIAL',
              subtype: null,
            },
            tenantReview: {
              status: 'PENDING',
              notes: null,
              decidedAt: null,
              createdAt: new Date('2026-08-11T08:00:00.000Z'),
              updatedAt: new Date('2026-08-11T08:00:00.000Z'),
            },
          },
        ],
      }),
    ]);

    const result = await service.getHome('tenant-1');

    expect(result.needsAttention).toEqual([
      {
        type: 'TENANT_CONTRACT_REVIEW',
        contractId: 'contract-1',
        requestId: null,
        title: 'Contract review required',
        createdAt: '2026-08-11T08:00:00.000Z',
      },
    ]);

    expect(result.contracts[0].permissions.canReviewContract).toBe(true);
  });

  it('allows landlord editing only for RETURNED_WITH_NOTES', async () => {
    repository.findHomeContracts.mockResolvedValue([
      homeRecord({
        status: 'RETURNED_WITH_NOTES',

        revisions: [
          {
            revisionNumber: 1,
            contractName: 'Apartment Lease',
            startDate: new Date('2026-09-01T00:00:00.000Z'),
            endDate: new Date('2027-08-31T00:00:00.000Z'),
            monthlyRent: decimal('450.00'),
            paymentFrequencyMonths: 1,

            scheduledPaymentAmount: decimal('450.00'),

            pricingUnit: 'MONTH',

            unitPrice: decimal('450.00'),

            billingEveryUnits: 1,

            securityDepositAmount: decimal('0.00'),
            createdAt: new Date('2026-08-01T10:00:00.000Z'),
            property: {
              name: 'Abdoun Apartment',
              type: 'APARTMENT',
              category: 'RESIDENTIAL',
              subtype: null,
            },
            tenantReview: {
              status: 'RETURNED_WITH_NOTES',
              notes: 'Please update the terms.',
              decidedAt: new Date('2026-08-12T12:00:00.000Z'),
              createdAt: new Date('2026-08-11T08:00:00.000Z'),
              updatedAt: new Date('2026-08-12T12:00:00.000Z'),
            },
          },
        ],
      }),
    ]);

    const result = await service.getHome('landlord-1');

    expect(result.contracts[0].permissions.canEdit).toBe(true);

    expect(result.needsAttention[0]).toMatchObject({
      type: 'RETURNED_WITH_NOTES',
      contractId: 'contract-1',
      title: 'Contract returned with tenant notes',
    });
  });

  it('surfaces termination attention only to the other party', async () => {
    repository.findHomeContracts.mockResolvedValue([
      homeRecord({
        status: 'TERMINATION_REQUESTED',

        terminationRequests: [
          {
            id: 'termination-1',
            requesterUserId: 'tenant-1',
            requestedAt: new Date('2026-08-14T10:00:00.000Z'),
          },
        ],
      }),
    ]);

    const landlordResult = await service.getHome('landlord-1');

    expect(landlordResult.contracts[0].permissions.canReviewTermination).toBe(
      true,
    );

    expect(landlordResult.needsAttention).toEqual([
      {
        type: 'TERMINATION_REQUEST',
        contractId: 'contract-1',
        requestId: 'termination-1',
        title: 'Termination review required',
        createdAt: '2026-08-14T10:00:00.000Z',
      },
    ]);

    const tenantResult = await service.getHome('tenant-1');

    expect(tenantResult.contracts[0].permissions.canReviewTermination).toBe(
      false,
    );

    expect(tenantResult.needsAttention).toEqual([]);
  });

  it('rejects inconsistent authoritative Home state', async () => {
    repository.findHomeContracts.mockResolvedValue([
      homeRecord({
        status: 'WAITING_FOR_TENANT_REVIEW',
        tenantId: null,
        tenant: null,
      }),
    ]);

    await expect(service.getHome('landlord-1')).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
  });

  it('normalizes the Contract Code and sends hashed idempotency data', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'CREATED',
      data: {
        requestId: 'request-1',
        status: 'PENDING',
        submittedAt: '2026-08-20T10:00:00.000Z',
      },
    });

    const result = await service.submitContractCode(
      'tenant-1',
      {
        code: ' ab12cd ',
      },
      ' idem-key-1 ',
    );

    expect(result).toEqual({
      requestId: 'request-1',
      status: 'PENDING',
      submittedAt: '2026-08-20T10:00:00.000Z',
    });

    const expectedKeyHash = createHash('sha256')
      .update('idem-key-1')
      .digest('hex');

    const expectedRequestHash = createHash('sha256')
      .update(
        JSON.stringify({
          code: 'AB12CD',
        }),
      )
      .digest('hex');

    expect(repository.createLinkRequestIdempotently).toHaveBeenCalledTimes(1);

    const mockCalls = repository.createLinkRequestIdempotently.mock
      .calls as unknown[][];

    const repositoryInput: unknown = mockCalls[0]?.[0];

    expect(repositoryInput).toMatchObject({
      userId: 'tenant-1',
      normalizedCode: 'AB12CD',

      idempotencyScope: 'rentals.contract-link-request.by-code',

      idempotencyKeyHash: expectedKeyHash,

      requestHash: expectedRequestHash,
    });

    if (
      typeof repositoryInput !== 'object' ||
      repositoryInput === null ||
      !('idempotencyExpiresAt' in repositoryInput) ||
      !(repositoryInput.idempotencyExpiresAt instanceof Date)
    ) {
      throw new Error('Expected idempotencyExpiresAt to be a Date.');
    }

    expect(
      Number.isFinite(repositoryInput.idempotencyExpiresAt.getTime()),
    ).toBe(true);
  });

  it('accepts an idempotent replay as the same successful result', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'REPLAY',
      data: {
        requestId: 'request-1',
        status: 'PENDING',
        submittedAt: '2026-08-20T10:00:00.000Z',
      },
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).resolves.toEqual({
      requestId: 'request-1',
      status: 'PENDING',
      submittedAt: '2026-08-20T10:00:00.000Z',
    });
  });

  it('requires a valid six-character alphanumeric Contract Code', async () => {
    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'ABC',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(BadRequestException);

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'A@12CD',
        },
        'idem-key-2',
      ),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(repository.createLinkRequestIdempotently).not.toHaveBeenCalled();
  });

  it('requires Idempotency-Key before repository mutation', async () => {
    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        undefined,
      ),
    ).rejects.toBeInstanceOf(BadRequestException);

    expect(repository.createLinkRequestIdempotently).not.toHaveBeenCalled();
  });

  it('maps idempotency conflicts to 409', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'IDEMPOTENCY_CONFLICT',
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('maps an unavailable Contract Code to 409', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'CONTRACT_CODE_UNAVAILABLE',
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('maps an unknown Contract Code to 404', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'CONTRACT_CODE_NOT_FOUND',
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(NotFoundException);
  });

  it('blocks a duplicate pending verification request', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'DUPLICATE_RENTAL_LINK_REQUEST',
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(ConflictException);
  });

  it('rejects an invalid repository success payload', async () => {
    repository.createLinkRequestIdempotently.mockResolvedValue({
      kind: 'CREATED',
      data: {
        requestId: '',
        status: 'PENDING',
        submittedAt: 'invalid-date',
      },
    });

    await expect(
      service.submitContractCode(
        'tenant-1',
        {
          code: 'AB12CD',
        },
        'idem-key-1',
      ),
    ).rejects.toBeInstanceOf(ServiceUnavailableException);
  });
});
