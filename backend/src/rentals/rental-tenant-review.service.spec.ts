import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  type DecideRentalTenantReviewInput,
  type RentalTenantReviewDecisionResult,
  RentalTenantReviewRepository,
} from './rental-tenant-review.repository';
import { RentalTenantReviewService } from './rental-tenant-review.service';

type FindTenantReviewResult = Awaited<
  ReturnType<RentalTenantReviewRepository['findTenantReview']>
>;

type NonNullTenantReviewResult = NonNullable<FindTenantReviewResult>;

type TenantReviewRevision = NonNullTenantReviewResult['revisions'][number];

type DecimalValue = NonNullable<TenantReviewRevision['scheduledPaymentAmount']>;

describe('RentalTenantReviewService', () => {
  let service: RentalTenantReviewService;

  let findTenantReview: jest.Mock<Promise<FindTenantReviewResult>, [string]>;

  let decide: jest.Mock<
    Promise<RentalTenantReviewDecisionResult>,
    [DecideRentalTenantReviewInput]
  >;

  beforeEach(() => {
    findTenantReview = jest.fn<Promise<FindTenantReviewResult>, [string]>();

    decide = jest.fn<
      Promise<RentalTenantReviewDecisionResult>,
      [DecideRentalTenantReviewInput]
    >();

    const repository = {
      findTenantReview,
      decide,
    } as unknown as RentalTenantReviewRepository;

    service = new RentalTenantReviewService(repository);
  });

  function decimal(value: string): DecimalValue {
    return {
      toString: () => value,
    } as unknown as DecimalValue;
  }

  function pendingRecord(): NonNullTenantReviewResult {
    return {
      id: 'contract-1',
      displayId: 'RNT-1001',
      landlordId: 'landlord-1',
      tenantId: 'tenant-1',
      status: 'WAITING_FOR_TENANT_REVIEW',
      approvedAt: null,
      createdAt: new Date('2026-08-28T18:00:00.000Z'),
      updatedAt: new Date('2026-08-28T20:00:00.000Z'),

      landlord: {
        id: 'landlord-1',
        fullName: 'Batch Seven Landlord',
      },

      revisions: [
        {
          id: 'revision-1',
          revisionNumber: 1,
          contractName: 'Apartment Rental',

          startDate: new Date('2027-01-01T00:00:00.000Z'),
          endDate: new Date('2027-12-31T00:00:00.000Z'),

          monthlyRent: decimal('450.00'),
          paymentFrequencyMonths: 1,
          scheduledPaymentAmount: decimal('450.00'),
          pricingUnit: 'MONTH',
          unitPrice: decimal('450.00'),
          billingEveryUnits: 1,
          securityDepositAmount: decimal('0.00'),

          description: 'Training rental contract.',
          terms: 'Training rental terms.',
          notes: 'Landlord notes.',

          upfrontReceived: true,
          upfrontAmount: decimal('900.00'),
          upfrontFullMonthsCovered: 2,
          upfrontRemainderAmount: decimal('0.00'),
          firstDeductionDate: new Date('2027-03-01T00:00:00.000Z'),

          createdAt: new Date('2026-08-28T18:00:00.000Z'),

          property: {
            name: 'Al Yasmeen Apartment',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: 'APARTMENT',
            attributes: {},
            governorate: 'Amman',
            cityArea: 'Khalda',
            detailedAddress: 'Synthetic training address',
            buildingNumber: '12',
            floorNumber: '3',
            unitNumber: '12',
            rooms: 3,
            bathrooms: 2,
            approximateAreaSqM: decimal('130.00'),
            furnished: false,
            description: 'Training property.',
          },

          schedule: [
            {
              sequence: 1,
              periodStart: new Date('2027-03-01T00:00:00.000Z'),
              periodEnd: new Date('2027-03-31T00:00:00.000Z'),
              scheduledDate: new Date('2027-03-01T00:00:00.000Z'),
              amount: decimal('450.00'),
              status: 'SCHEDULED',
            },
            {
              sequence: 2,
              periodStart: new Date('2027-04-01T00:00:00.000Z'),
              periodEnd: new Date('2027-04-30T00:00:00.000Z'),
              scheduledDate: new Date('2027-04-01T00:00:00.000Z'),
              amount: decimal('450.00'),
              status: 'SCHEDULED',
            },
          ],

          tenantReview: {
            id: 'review-1',
            tenantId: 'tenant-1',
            status: 'PENDING',
            notes: null,
            decidedAt: null,
            createdAt: new Date('2026-08-28T20:00:00.000Z'),
            updatedAt: new Date('2026-08-28T20:00:00.000Z'),
          },

          attachments: [],
        },
      ],
    };
  }

  async function captureError(
    action: () => Promise<unknown>,
  ): Promise<unknown> {
    try {
      await action();

      throw new Error('Expected operation to fail.');
    } catch (error: unknown) {
      return error;
    }
  }

  it('loads the complete latest authoritative tenant review', async () => {
    findTenantReview.mockResolvedValueOnce(pendingRecord());

    const result = await service.getReview('contract-1', 'tenant-1');

    expect(findTenantReview).toHaveBeenCalledWith('contract-1');

    expect(result).toMatchObject({
      contractId: 'contract-1',
      displayId: 'RNT-1001',
      contractName: 'Apartment Rental',
      status: 'WAITING_FOR_TENANT_REVIEW',
      revisionNumber: 1,

      landlord: {
        userId: 'landlord-1',
        fullName: 'Batch Seven Landlord',
      },

      description: 'Training rental contract.',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      scheduledPaymentAmount: 450,

      upfront: {
        received: true,
        amount: 900,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: '2027-03-01',
      },

      terms: 'Training rental terms.',
      notes: 'Landlord notes.',

      property: {
        name: 'Al Yasmeen Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Synthetic training address',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description: 'Training property.',
      },

      revisionHistory: [],

      permissions: {
        canApprove: true,
        canReturnWithNotes: true,
      },
    });

    expect(result.schedule).toEqual([
      {
        sequence: 1,
        periodStart: '2027-03-01',
        periodEnd: '2027-03-31',
        scheduledDate: '2027-03-01',
        amount: 450,
        status: 'SCHEDULED',
      },
      {
        sequence: 2,
        periodStart: '2027-04-01',
        periodEnd: '2027-04-30',
        scheduledDate: '2027-04-01',
        amount: 450,
        status: 'SCHEDULED',
      },
    ]);
  });

  it('blocks the landlord and unrelated users from tenant review data', async () => {
    findTenantReview.mockResolvedValueOnce(pendingRecord());

    const error = await captureError(() =>
      service.getReview('contract-1', 'landlord-1'),
    );

    expect(error).toBeInstanceOf(ForbiddenException);

    if (!(error instanceof ForbiddenException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_REVIEW_FORBIDDEN',
      message: 'You do not have permission to review this contract.',
      errors: [],
    });
  });

  it('returns not found for a missing rental contract', async () => {
    findTenantReview.mockResolvedValueOnce(null);

    const error = await captureError(() =>
      service.getReview('missing-contract', 'tenant-1'),
    );

    expect(error).toBeInstanceOf(NotFoundException);

    if (!(error instanceof NotFoundException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_NOT_FOUND',
      message: 'Rental contract not found.',
      errors: [],
    });
  });

  it('refuses incomplete authoritative review data', async () => {
    const record = pendingRecord();

    record.revisions[0].property = null;

    findTenantReview.mockResolvedValueOnce(record);

    const error = await captureError(() =>
      service.getReview('contract-1', 'tenant-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    if (!(error instanceof ServiceUnavailableException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_REVIEW_UNAVAILABLE',
      message: 'The rental contract review is temporarily unavailable.',
      errors: [],
    });
  });

  it('shows returned review as read-only while preserving tenant notes', async () => {
    const record = pendingRecord();

    record.status = 'RETURNED_WITH_NOTES';

    record.revisions[0].tenantReview = {
      ...record.revisions[0].tenantReview!,
      status: 'RETURNED_WITH_NOTES',
      notes: 'Please correct the property floor.',
      decidedAt: new Date('2026-08-28T21:00:00.000Z'),
    };

    findTenantReview.mockResolvedValueOnce(record);

    const result = await service.getReview('contract-1', 'tenant-1');

    expect(result.status).toBe('RETURNED_WITH_NOTES');

    expect(result.permissions).toEqual({
      canApprove: false,
      canReturnWithNotes: false,
    });
  });

  it('shows an approved review as read-only without promoting lifecycle state', async () => {
    const record = pendingRecord();

    record.status = 'APPROVED';

    record.revisions[0].tenantReview = {
      ...record.revisions[0].tenantReview!,
      status: 'APPROVED',
      notes: null,
      decidedAt: new Date('2026-08-28T21:00:00.000Z'),
    };

    findTenantReview.mockResolvedValueOnce(record);

    const result = await service.getReview('contract-1', 'tenant-1');

    expect(result.status).toBe('APPROVED');

    expect(result.permissions).toEqual({
      canApprove: false,
      canReturnWithNotes: false,
    });
  });

  it('submits exact revision approval to the repository', async () => {
    decide.mockResolvedValueOnce({
      kind: 'APPROVED',
      data: {
        contractId: 'contract-1',
        status: 'APPROVED',
        revisionNumber: 2,
        approvedAt: '2026-08-28T21:00:00.000Z',
      },
    });

    const result = await service.approve('contract-1', 'tenant-1', {
      revisionNumber: 2,
    });

    expect(decide).toHaveBeenCalledWith({
      contractId: 'contract-1',
      actorUserId: 'tenant-1',
      revisionNumber: 2,
      decision: 'APPROVE',
      notes: null,
      drivingLicenseConfirmed: false,
    });

    expect(result).toEqual({
      contractId: 'contract-1',
      status: 'APPROVED',
      revisionNumber: 2,
      approvedAt: '2026-08-28T21:00:00.000Z',
    });
  });

  it('normalizes Return With Notes and preserves the exact reviewed revision', async () => {
    decide.mockResolvedValueOnce({
      kind: 'RETURNED',
      data: {
        contractId: 'contract-1',
        status: 'RETURNED_WITH_NOTES',
        revisionNumber: 2,
        returnedAt: '2026-08-28T21:10:00.000Z',
      },
    });

    const result = await service.returnWithNotes('contract-1', 'tenant-1', {
      revisionNumber: 2,
      notes: '  Please correct the property floor information.  ',
    });

    expect(decide).toHaveBeenCalledWith({
      contractId: 'contract-1',
      actorUserId: 'tenant-1',
      revisionNumber: 2,
      decision: 'RETURN',
      notes: 'Please correct the property floor information.',
    });

    expect(result).toEqual({
      contractId: 'contract-1',
      status: 'RETURNED_WITH_NOTES',
      revisionNumber: 2,
      returnedAt: '2026-08-28T21:10:00.000Z',
    });
  });

  it('rejects invalid revision numbers before persistence', async () => {
    const error = await captureError(() =>
      service.approve('contract-1', 'tenant-1', {
        revisionNumber: 0,
      }),
    );

    expect(error).toBeInstanceOf(BadRequestException);

    if (!(error instanceof BadRequestException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'INVALID_RENTAL_REVIEW_DECISION',
      message: 'Review the information and try again.',
      errors: [],
    });

    expect(decide).not.toHaveBeenCalled();
  });

  it('requires meaningful non-whitespace Return With Notes text', async () => {
    const error = await captureError(() =>
      service.returnWithNotes('contract-1', 'tenant-1', {
        revisionNumber: 1,
        notes: '     ',
      }),
    );

    expect(error).toBeInstanceOf(BadRequestException);

    if (!(error instanceof BadRequestException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'INVALID_RENTAL_REVIEW_DECISION',
      message: 'Enter notes describing the requested changes.',
      errors: [],
    });

    expect(decide).not.toHaveBeenCalled();
  });

  it('maps an outdated tenant decision to revision conflict', async () => {
    decide.mockResolvedValueOnce({
      kind: 'REVISION_CONFLICT',
    });

    const error = await captureError(() =>
      service.approve('contract-1', 'tenant-1', {
        revisionNumber: 1,
      }),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_REVISION_CONFLICT',
      message:
        'A newer contract revision is available. Review the latest version.',
      errors: [],
    });
  });

  it('maps an already processed review to stable conflict', async () => {
    decide.mockResolvedValueOnce({
      kind: 'REVIEW_ALREADY_PROCESSED',
    });

    const error = await captureError(() =>
      service.approve('contract-1', 'tenant-1', {
        revisionNumber: 1,
      }),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_REVIEW_ALREADY_PROCESSED',
      message: 'This contract review has already been processed.',
      errors: [],
    });
  });

  it('maps lifecycle conflict without inventing another transition', async () => {
    decide.mockResolvedValueOnce({
      kind: 'CONTRACT_STATE_CONFLICT',
    });

    const error = await captureError(() =>
      service.approve('contract-1', 'tenant-1', {
        revisionNumber: 1,
      }),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_CONTRACT_STATE_CONFLICT',
      message: 'The contract is no longer available for this review action.',
      errors: [],
    });
  });

  it('maps repository authorization and persistence failures safely', async () => {
    decide.mockResolvedValueOnce({
      kind: 'REVIEW_FORBIDDEN',
    });

    const forbidden = await captureError(() =>
      service.approve('contract-1', 'other-user', {
        revisionNumber: 1,
      }),
    );

    expect(forbidden).toBeInstanceOf(ForbiddenException);

    decide.mockResolvedValueOnce({
      kind: 'DECISION_UNAVAILABLE',
    });

    const unavailable = await captureError(() =>
      service.approve('contract-1', 'tenant-1', {
        revisionNumber: 1,
      }),
    );

    expect(unavailable).toBeInstanceOf(ServiceUnavailableException);
  });
});
