import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import {
  type ApproveRentalLinkRequestResult,
  type RejectRentalLinkRequestResult,
  type RentalLinkVerificationRecord,
  RentalLinkVerificationRepository,
} from './rental-link-verification.repository';
import { RentalLinkVerificationService } from './rental-link-verification.service';

describe('RentalLinkVerificationService', () => {
  let service: RentalLinkVerificationService;

  let findVerificationRequest: jest.Mock<
    Promise<RentalLinkVerificationRecord | null>,
    [string]
  >;

  let approve: jest.Mock<
    Promise<ApproveRentalLinkRequestResult>,
    [
      {
        requestId: string;
        actorUserId: string;
      },
    ]
  >;

  let reject: jest.Mock<
    Promise<RejectRentalLinkRequestResult>,
    [
      {
        requestId: string;
        actorUserId: string;
        reason: string | null;
      },
    ]
  >;

  beforeEach(() => {
    findVerificationRequest = jest.fn<
      Promise<RentalLinkVerificationRecord | null>,
      [string]
    >();

    approve = jest.fn<
      Promise<ApproveRentalLinkRequestResult>,
      [
        {
          requestId: string;
          actorUserId: string;
        },
      ]
    >();

    reject = jest.fn<
      Promise<RejectRentalLinkRequestResult>,
      [
        {
          requestId: string;
          actorUserId: string;
          reason: string | null;
        },
      ]
    >();

    const repository = {
      findVerificationRequest,
      approve,
      reject,
    } as unknown as RentalLinkVerificationRepository;

    service = new RentalLinkVerificationService(repository);
  });

  function pendingRecord(): RentalLinkVerificationRecord {
    return {
      requestId: 'request-1',
      status: 'PENDING',
      requestedAt: new Date('2026-08-28T20:00:00.000Z'),

      requester: {
        userId: 'tenant-1',
        username: 'tenant_user',
        fullName: 'Batch Seven Tenant',
      },

      contractCode: {
        id: 'code-1',
        contractId: 'contract-1',
        available: true,
      },

      contract: {
        id: 'contract-1',
        displayId: 'RNT-1001',
        landlordId: 'landlord-1',
        tenantId: null,
        status: 'WAITING_FOR_TENANT_VERIFICATION',

        latestRevision: {
          id: 'revision-1',
          revisionNumber: 1,
          contractName: 'Apartment Rental',
          propertyName: 'Al Yasmeen Apartment',
          propertyCategory: 'RESIDENTIAL',
          propertySubtype: 'APARTMENT',
        },
      },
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

  it('loads a privacy-safe landlord verification view', async () => {
    findVerificationRequest.mockResolvedValueOnce(pendingRecord());

    const result = await service.getRequest('landlord-1', 'request-1');

    expect(findVerificationRequest).toHaveBeenCalledWith('request-1');

    expect(result).toEqual({
      requestId: 'request-1',
      contractId: 'contract-1',
      contractDisplayId: 'RNT-1001',
      contractName: 'Apartment Rental',
      propertyName: 'Al Yasmeen Apartment',
      category: 'RESIDENTIAL',
      subtype: 'APARTMENT',

      requester: {
        userId: 'tenant-1',
        username: 'tenant_user',
        fullName: 'Batch Seven Tenant',
        initials: 'BT',
      },

      status: 'PENDING',
      requestedAt: '2026-08-28T20:00:00.000Z',

      permissions: {
        canApprove: true,
        canReject: true,
      },
    });
  });

  it('blocks non-landlords before exposing verification details', async () => {
    findVerificationRequest.mockResolvedValueOnce(pendingRecord());

    const error = await captureError(() =>
      service.getRequest('other-user', 'request-1'),
    );

    expect(error).toBeInstanceOf(ForbiddenException);

    if (!(error instanceof ForbiddenException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_FORBIDDEN',
      message: 'You do not have access to this tenant verification request.',
      errors: [],
    });
  });

  it('returns not found for an unknown verification request', async () => {
    findVerificationRequest.mockResolvedValueOnce(null);

    const error = await captureError(() =>
      service.getRequest('landlord-1', 'missing-request'),
    );

    expect(error).toBeInstanceOf(NotFoundException);

    if (!(error instanceof NotFoundException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_NOT_FOUND',
      message: 'Tenant verification request not found.',
      errors: [],
    });
  });

  it('does not expose an incomplete persisted verification record', async () => {
    const record = pendingRecord();

    record.contract.latestRevision = null;

    findVerificationRequest.mockResolvedValueOnce(record);

    const error = await captureError(() =>
      service.getRequest('landlord-1', 'request-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    if (!(error instanceof ServiceUnavailableException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_UNAVAILABLE',
      message:
        'We could not load this tenant verification request. Please try again.',
      errors: [],
    });
  });

  it('disables decision permissions when persisted state is no longer actionable', async () => {
    const record = pendingRecord();

    record.status = 'APPROVED';
    record.contract.status = 'WAITING_FOR_TENANT_REVIEW';
    record.contract.tenantId = 'tenant-1';
    record.contractCode.available = false;

    findVerificationRequest.mockResolvedValueOnce(record);

    const result = await service.getRequest('landlord-1', 'request-1');

    expect(result.status).toBe('APPROVED');

    expect(result.permissions).toEqual({
      canApprove: false,
      canReject: false,
    });
  });

  it('approves the authoritative tenant verification request', async () => {
    approve.mockResolvedValueOnce({
      kind: 'APPROVED',

      data: {
        requestId: 'request-1',
        contractId: 'contract-1',
        requestStatus: 'APPROVED',
        contractStatus: 'WAITING_FOR_TENANT_REVIEW',

        tenant: {
          userId: 'tenant-1',
          username: 'tenant_user',
          fullName: 'Batch Seven Tenant',
        },
      },
    });

    const result = await service.approveRequest('landlord-1', 'request-1');

    expect(approve).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'landlord-1',
    });

    expect(result).toEqual({
      requestId: 'request-1',
      contractId: 'contract-1',
      requestStatus: 'APPROVED',
      contractStatus: 'WAITING_FOR_TENANT_REVIEW',

      tenant: {
        userId: 'tenant-1',
        username: 'tenant_user',
        fullName: 'Batch Seven Tenant',
      },
    });
  });

  it('maps an already processed approval to a stable conflict', async () => {
    approve.mockResolvedValueOnce({
      kind: 'ALREADY_PROCESSED',
    });

    const error = await captureError(() =>
      service.approveRequest('landlord-1', 'request-1'),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
      message: 'This tenant verification request has already been processed.',
      errors: [],
    });
  });

  it('maps a stale approval lifecycle to a state conflict', async () => {
    approve.mockResolvedValueOnce({
      kind: 'STATE_CONFLICT',
    });

    const error = await captureError(() =>
      service.approveRequest('landlord-1', 'request-1'),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_STATE_CONFLICT',
      message:
        'The rental contract state has changed. Reload the verification request.',
      errors: [],
    });
  });

  it('blocks a non-authoritative decision actor', async () => {
    approve.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    const error = await captureError(() =>
      service.approveRequest('other-user', 'request-1'),
    );

    expect(error).toBeInstanceOf(ForbiddenException);

    if (!(error instanceof ForbiddenException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_DECISION_FORBIDDEN',
      message: 'You cannot decide this tenant verification request.',
      errors: [],
    });
  });

  it('normalizes an optional landlord rejection reason', async () => {
    reject.mockResolvedValueOnce({
      kind: 'REJECTED',

      data: {
        requestId: 'request-1',
        contractId: 'contract-1',
        requestStatus: 'REJECTED',
        contractStatus: 'TENANT_VERIFICATION_REJECTED',
      },
    });

    const result = await service.rejectRequest(
      'landlord-1',
      'request-1',
      '  Wrong tenant account.  ',
    );

    expect(reject).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'landlord-1',
      reason: 'Wrong tenant account.',
    });

    expect(result).toEqual({
      requestId: 'request-1',
      contractId: 'contract-1',
      requestStatus: 'REJECTED',
      contractStatus: 'TENANT_VERIFICATION_REJECTED',
    });
  });

  it('allows rejection without inventing a mandatory rejection reason', async () => {
    reject.mockResolvedValueOnce({
      kind: 'REJECTED',

      data: {
        requestId: 'request-1',
        contractId: 'contract-1',
        requestStatus: 'REJECTED',
        contractStatus: 'TENANT_VERIFICATION_REJECTED',
      },
    });

    await service.rejectRequest('landlord-1', 'request-1', undefined);

    expect(reject).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'landlord-1',
      reason: null,
    });
  });

  it('rejects a non-text rejection reason before repository mutation', async () => {
    const error = await captureError(() =>
      service.rejectRequest('landlord-1', 'request-1', 123),
    );

    expect(error).toBeInstanceOf(BadRequestException);

    if (!(error instanceof BadRequestException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'VALIDATION_FAILED',
      message: 'One or more fields are invalid.',
      errors: [
        {
          field: 'reason',
          message: 'Reason must be text when provided.',
        },
      ],
    });

    expect(reject).not.toHaveBeenCalled();
  });

  it('maps an already processed rejection to a stable conflict', async () => {
    reject.mockResolvedValueOnce({
      kind: 'ALREADY_PROCESSED',
    });

    const error = await captureError(() =>
      service.rejectRequest('landlord-1', 'request-1', null),
    );

    expect(error).toBeInstanceOf(ConflictException);

    if (!(error instanceof ConflictException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_ALREADY_PROCESSED',
      message: 'This tenant verification request has already been processed.',
      errors: [],
    });
  });

  it('maps repository failure to a stable decision-unavailable response', async () => {
    approve.mockRejectedValueOnce(new Error('database unavailable'));

    const error = await captureError(() =>
      service.approveRequest('landlord-1', 'request-1'),
    );

    expect(error).toBeInstanceOf(ServiceUnavailableException);

    if (!(error instanceof ServiceUnavailableException)) {
      throw error;
    }

    expect(error.getResponse()).toEqual({
      code: 'RENTAL_LINK_REQUEST_DECISION_UNAVAILABLE',
      message:
        'We could not update this tenant verification request. Please try again.',
      errors: [],
    });
  });
});
