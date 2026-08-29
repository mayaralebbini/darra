import { HttpException } from '@nestjs/common';

import { RentalTerminationRepository } from './rental-termination.repository';
import { RentalTerminationService } from './rental-termination.service';

type RepositoryMock = {
  createIdempotently: jest.MockedFunction<
    RentalTerminationRepository['createIdempotently']
  >;
  findTerminationRequestForContract: jest.MockedFunction<
    RentalTerminationRepository['findTerminationRequestForContract']
  >;
  decide: jest.MockedFunction<RentalTerminationRepository['decide']>;
};

type RentalTerminationReadRecord = NonNullable<
  Awaited<
    ReturnType<RentalTerminationRepository['findTerminationRequestForContract']>
  >
>;

describe('RentalTerminationService', () => {
  let repository: RepositoryMock;
  let service: RentalTerminationService;

  beforeEach(() => {
    repository = {
      createIdempotently: jest.fn(),
      findTerminationRequestForContract: jest.fn(),
      decide: jest.fn(),
    };

    service = new RentalTerminationService(
      repository as unknown as RentalTerminationRepository,
    );
  });

  it('creates a normalized termination request through the idempotent repository boundary', async () => {
    const createdData = {
      requestId: 'request-1',
      contractId: 'contract-1',
      status: 'PENDING' as const,
      contractStatus: 'TERMINATION_REQUESTED' as const,
      requestedByRole: 'LANDLORD' as const,
      requestedAt: '2026-08-29T08:00:00.000Z',
    };

    repository.createIdempotently.mockResolvedValue({
      kind: 'CREATED',
      data: createdData,
    });

    const result = await service.createTerminationRequest(
      'contract-1',
      'landlord-1',
      {
        reason: '  The parties want to end the rental early.  ',
      },
      '  termination-key-1  ',
    );

    expect(result).toEqual(createdData);

    expect(repository.createIdempotently).toHaveBeenCalledTimes(1);

    const input = repository.createIdempotently.mock.calls[0][0];

    expect(input).toMatchObject({
      contractId: 'contract-1',
      actorUserId: 'landlord-1',
      reason: 'The parties want to end the rental early.',
      idempotencyScope: 'rentals.contract-termination-request.create',
    });

    expect(input.idempotencyKeyHash).toMatch(/^[a-f0-9]{64}$/);
    expect(input.requestHash).toMatch(/^[a-f0-9]{64}$/);

    expect(input.idempotencyKeyHash).not.toBe('termination-key-1');

    expect(input.idempotencyExpiresAt).toBeInstanceOf(Date);
    expect(Number.isFinite(input.idempotencyExpiresAt.getTime())).toBe(true);
  });

  it('returns the original successful result for an idempotent replay', async () => {
    const replayData = {
      requestId: 'request-1',
      contractId: 'contract-1',
      status: 'PENDING' as const,
      contractStatus: 'TERMINATION_REQUESTED' as const,
      requestedByRole: 'TENANT' as const,
      requestedAt: '2026-08-29T08:00:00.000Z',
    };

    repository.createIdempotently.mockResolvedValue({
      kind: 'REPLAY',
      data: replayData,
    });

    const result = await service.createTerminationRequest(
      'contract-1',
      'tenant-1',
      {
        reason: 'Mutual termination requested.',
      },
      'termination-key-1',
    );

    expect(result).toEqual(replayData);
  });

  it('rejects a blank termination reason before calling the repository', async () => {
    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'landlord-1',
        {
          reason: '     ',
        },
        'termination-key-1',
      ),
      400,
      'INVALID_TERMINATION_REQUEST',
    );

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('requires an Idempotency-Key for termination-request creation', async () => {
    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'landlord-1',
        {
          reason: 'Mutual termination requested.',
        },
        undefined,
      ),
      400,
      'IDEMPOTENCY_KEY_REQUIRED',
    );

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('maps creation conflicts to the approved stable error codes', async () => {
    repository.createIdempotently.mockResolvedValueOnce({
      kind: 'IDEMPOTENCY_CONFLICT',
    });

    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'landlord-1',
        {
          reason: 'First reason.',
        },
        'termination-key-1',
      ),
      409,
      'IDEMPOTENCY_CONFLICT',
    );

    repository.createIdempotently.mockResolvedValueOnce({
      kind: 'ALREADY_PENDING',
    });

    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'landlord-1',
        {
          reason: 'Second intentional request.',
        },
        'termination-key-2',
      ),
      409,
      'RENTAL_TERMINATION_ALREADY_PENDING',
    );

    repository.createIdempotently.mockResolvedValueOnce({
      kind: 'STATE_CONFLICT',
    });

    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'landlord-1',
        {
          reason: 'Another request.',
        },
        'termination-key-3',
      ),
      409,
      'RENTAL_TERMINATION_STATE_CONFLICT',
    );
  });

  it('maps creation authorization and contract-not-found failures correctly', async () => {
    repository.createIdempotently.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    await expectHttpError(
      service.createTerminationRequest(
        'contract-1',
        'outsider-1',
        {
          reason: 'Unauthorized request.',
        },
        'termination-key-1',
      ),
      403,
      'RENTAL_TERMINATION_REQUEST_FORBIDDEN',
    );

    repository.createIdempotently.mockResolvedValueOnce({
      kind: 'CONTRACT_NOT_FOUND',
    });

    await expectHttpError(
      service.createTerminationRequest(
        'contract-missing',
        'landlord-1',
        {
          reason: 'Missing contract request.',
        },
        'termination-key-2',
      ),
      404,
      'RENTAL_CONTRACT_NOT_FOUND',
    );
  });

  it('loads a pending request as read-only for its requester', async () => {
    repository.findTerminationRequestForContract.mockResolvedValue(
      buildPendingReadRecord('LANDLORD'),
    );

    const result = await service.getTerminationRequest(
      'contract-1',
      'landlord-1',
    );

    expect(result).toEqual({
      requestId: 'request-1',
      contractId: 'contract-1',
      status: 'PENDING',

      requester: {
        userId: 'landlord-1',
        role: 'LANDLORD',
        fullName: 'Demo Landlord',
      },

      reason: 'Mutual termination requested.',
      requestedAt: '2026-08-29T08:00:00.000Z',

      permissions: {
        canApprove: false,
        canReject: false,
      },

      decision: null,
    });
  });

  it('allows only the linked non-requesting party to decide a pending request', async () => {
    repository.findTerminationRequestForContract.mockResolvedValue(
      buildPendingReadRecord('LANDLORD'),
    );

    const result = await service.getTerminationRequest(
      'contract-1',
      'tenant-1',
    );

    expect(result.permissions).toEqual({
      canApprove: true,
      canReject: true,
    });

    expect(result.requester).toEqual({
      userId: 'landlord-1',
      role: 'LANDLORD',
      fullName: 'Demo Landlord',
    });

    expect(result.decision).toBeNull();
  });

  it('maps an approved request to a processed read-only decision', async () => {
    repository.findTerminationRequestForContract.mockResolvedValue(
      buildApprovedReadRecord(),
    );

    const result = await service.getTerminationRequest(
      'contract-1',
      'tenant-1',
    );

    expect(result.status).toBe('APPROVED');

    expect(result.permissions).toEqual({
      canApprove: false,
      canReject: false,
    });

    expect(result.decision).toEqual({
      status: 'APPROVED',
      decidedAt: '2026-08-29T08:30:00.000Z',
      effectiveAt: '2026-08-29T08:30:00.000Z',
      note: null,
    });
  });

  it('maps a rejected request to a processed read-only decision with normalized note', async () => {
    repository.findTerminationRequestForContract.mockResolvedValue(
      buildRejectedReadRecord(),
    );

    const result = await service.getTerminationRequest(
      'contract-1',
      'landlord-1',
    );

    expect(result.status).toBe('REJECTED');

    expect(result.permissions).toEqual({
      canApprove: false,
      canReject: false,
    });

    expect(result.decision).toEqual({
      status: 'REJECTED',
      decidedAt: '2026-08-29T08:30:00.000Z',
      effectiveAt: null,
      note: 'I do not agree to terminate.',
    });
  });

  it('protects termination-request reads from outsiders and missing requests', async () => {
    repository.findTerminationRequestForContract.mockResolvedValueOnce(
      buildPendingReadRecord('LANDLORD'),
    );

    await expectHttpError(
      service.getTerminationRequest('contract-1', 'outsider-1'),
      403,
      'RENTAL_TERMINATION_REQUEST_FORBIDDEN',
    );

    repository.findTerminationRequestForContract.mockResolvedValueOnce(null);

    await expectHttpError(
      service.getTerminationRequest('contract-missing', 'landlord-1'),
      404,
      'RENTAL_TERMINATION_REQUEST_NOT_FOUND',
    );
  });

  it('refuses structurally inconsistent termination-request read state', async () => {
    const record = buildPendingReadRecord('LANDLORD');

    record.terminationRequests[0].decisionByUserId = 'tenant-1';

    repository.findTerminationRequestForContract.mockResolvedValue(record);

    await expectHttpError(
      service.getTerminationRequest('contract-1', 'tenant-1'),
      503,
      'RENTAL_TERMINATION_REQUEST_UNAVAILABLE',
    );
  });

  it('approves through the repository without inventing an Idempotency-Key decision boundary', async () => {
    const approvedData = {
      requestId: 'request-1',
      contractId: 'contract-1',
      requestStatus: 'APPROVED' as const,
      contractStatus: 'TERMINATED' as const,
      effectiveAt: '2026-08-29T08:30:00.000Z',
    };

    repository.decide.mockResolvedValue({
      kind: 'APPROVED',
      data: approvedData,
    });

    const result = await service.approveTermination('request-1', 'tenant-1');

    expect(result).toEqual(approvedData);

    expect(repository.decide).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'tenant-1',
      decision: 'APPROVE',
      decisionNote: null,
    });
  });

  it('normalizes an optional rejection note before sending the decision to the repository', async () => {
    const rejectedData = {
      requestId: 'request-1',
      contractId: 'contract-1',
      requestStatus: 'REJECTED' as const,
      contractStatus: 'TERMINATION_REJECTED' as const,
      decidedAt: '2026-08-29T08:30:00.000Z',
    };

    repository.decide.mockResolvedValue({
      kind: 'REJECTED',
      data: rejectedData,
    });

    const result = await service.rejectTermination('request-1', 'tenant-1', {
      note: '  I do not agree to terminate.  ',
    });

    expect(result).toEqual(rejectedData);

    expect(repository.decide).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'tenant-1',
      decision: 'REJECT',
      decisionNote: 'I do not agree to terminate.',
    });

    repository.decide.mockClear();

    repository.decide.mockResolvedValue({
      kind: 'REJECTED',
      data: rejectedData,
    });

    await service.rejectTermination('request-1', 'tenant-1', {
      note: '      ',
    });

    expect(repository.decide).toHaveBeenCalledWith({
      requestId: 'request-1',
      actorUserId: 'tenant-1',
      decision: 'REJECT',
      decisionNote: null,
    });
  });

  it('maps termination decision failures to the approved stable codes', async () => {
    repository.decide.mockResolvedValueOnce({
      kind: 'REQUEST_NOT_FOUND',
    });

    await expectHttpError(
      service.approveTermination('request-missing', 'tenant-1'),
      404,
      'RENTAL_TERMINATION_REQUEST_NOT_FOUND',
    );

    repository.decide.mockResolvedValueOnce({
      kind: 'FORBIDDEN',
    });

    await expectHttpError(
      service.approveTermination('request-1', 'landlord-1'),
      403,
      'RENTAL_TERMINATION_DECISION_FORBIDDEN',
    );

    repository.decide.mockResolvedValueOnce({
      kind: 'ALREADY_DECIDED',
    });

    await expectHttpError(
      service.approveTermination('request-1', 'tenant-1'),
      409,
      'RENTAL_TERMINATION_ALREADY_DECIDED',
    );

    repository.decide.mockResolvedValueOnce({
      kind: 'STATE_CONFLICT',
    });

    await expectHttpError(
      service.approveTermination('request-1', 'tenant-1'),
      409,
      'RENTAL_TERMINATION_STATE_CONFLICT',
    );

    repository.decide.mockResolvedValueOnce({
      kind: 'UNAVAILABLE',
    });

    await expectHttpError(
      service.approveTermination('request-1', 'tenant-1'),
      503,
      'RENTAL_TERMINATION_DECISION_UNAVAILABLE',
    );
  });
});

async function expectHttpError(
  promise: Promise<unknown>,
  expectedStatus: number,
  expectedCode: string,
): Promise<void> {
  try {
    await promise;

    throw new Error(
      `Expected HTTP ${expectedStatus} with code ${expectedCode}.`,
    );
  } catch (error: unknown) {
    expect(error).toBeInstanceOf(HttpException);

    const exception = error as HttpException;

    expect(exception.getStatus()).toBe(expectedStatus);

    expect(exception.getResponse()).toMatchObject({
      code: expectedCode,
      errors: [],
    });
  }
}

function buildPendingReadRecord(
  requesterRole: 'LANDLORD' | 'TENANT',
): RentalTerminationReadRecord {
  const requesterUserId =
    requesterRole === 'LANDLORD' ? 'landlord-1' : 'tenant-1';

  const requesterFullName =
    requesterRole === 'LANDLORD' ? 'Demo Landlord' : 'Demo Tenant';

  return {
    id: 'contract-1',
    landlordId: 'landlord-1',
    tenantId: 'tenant-1',
    status: 'TERMINATION_REQUESTED',

    landlord: {
      id: 'landlord-1',
      fullName: 'Demo Landlord',
    },

    tenant: {
      id: 'tenant-1',
      fullName: 'Demo Tenant',
    },

    terminationRequests: [
      {
        id: 'request-1',
        contractId: 'contract-1',

        requesterUserId,
        requesterRole,

        reason: 'Mutual termination requested.',

        status: 'PENDING',

        decisionByUserId: null,
        decisionNote: null,

        requestedAt: new Date('2026-08-29T08:00:00.000Z'),

        decidedAt: null,
        effectiveAt: null,

        requester: {
          id: requesterUserId,
          fullName: requesterFullName,
        },
      },
    ],
  } as unknown as RentalTerminationReadRecord;
}

function buildApprovedReadRecord(): RentalTerminationReadRecord {
  return {
    id: 'contract-1',
    landlordId: 'landlord-1',
    tenantId: 'tenant-1',
    status: 'TERMINATED',

    landlord: {
      id: 'landlord-1',
      fullName: 'Demo Landlord',
    },

    tenant: {
      id: 'tenant-1',
      fullName: 'Demo Tenant',
    },

    terminationRequests: [
      {
        id: 'request-1',
        contractId: 'contract-1',

        requesterUserId: 'landlord-1',
        requesterRole: 'LANDLORD',

        reason: 'Mutual termination requested.',

        status: 'APPROVED',

        decisionByUserId: 'tenant-1',
        decisionNote: null,

        requestedAt: new Date('2026-08-29T08:00:00.000Z'),

        decidedAt: new Date('2026-08-29T08:30:00.000Z'),
        effectiveAt: new Date('2026-08-29T08:30:00.000Z'),

        requester: {
          id: 'landlord-1',
          fullName: 'Demo Landlord',
        },
      },
    ],
  } as unknown as RentalTerminationReadRecord;
}

function buildRejectedReadRecord(): RentalTerminationReadRecord {
  return {
    id: 'contract-1',
    landlordId: 'landlord-1',
    tenantId: 'tenant-1',
    status: 'TERMINATION_REJECTED',

    landlord: {
      id: 'landlord-1',
      fullName: 'Demo Landlord',
    },

    tenant: {
      id: 'tenant-1',
      fullName: 'Demo Tenant',
    },

    terminationRequests: [
      {
        id: 'request-1',
        contractId: 'contract-1',

        requesterUserId: 'tenant-1',
        requesterRole: 'TENANT',

        reason: 'Mutual termination requested.',

        status: 'REJECTED',

        decisionByUserId: 'landlord-1',
        decisionNote: '  I do not agree to terminate.  ',

        requestedAt: new Date('2026-08-29T08:00:00.000Z'),

        decidedAt: new Date('2026-08-29T08:30:00.000Z'),
        effectiveAt: null,

        requester: {
          id: 'tenant-1',
          fullName: 'Demo Tenant',
        },
      },
    ],
  } as unknown as RentalTerminationReadRecord;
}
