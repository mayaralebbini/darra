import { Test } from '@nestjs/testing';

import {
  AssociationCreatedData,
  AssociationCreationRepository,
} from './association-creation.repository';
import { AssociationCreationService } from './association-creation.service';
import { CreateAssociationDto } from './dto/create-association.dto';

describe('AssociationCreationService', () => {
  let service: AssociationCreationService;

  let repository: jest.Mocked<
    Pick<AssociationCreationRepository, 'createIdempotently'>
  >;

  const userId = '11111111-1111-4111-8111-111111111111';

  function createDto(
    overrides: Partial<CreateAssociationDto> = {},
  ): CreateAssociationDto {
    return Object.assign(new CreateAssociationDto(), {
      name: 'Future Builders Jam3ete',
      visibility: 'PUBLIC' as const,
      monthlyReceivingAmount: 1000,
      totalShares: 4,
      startDate: '2026-10-31',
      ownerReceivingTurn: 3,
      description: 'Synthetic Jam3ete for training.',
      conditions: 'Synthetic conditions for training.',
      ...overrides,
    });
  }

  function createdData(
    overrides: Partial<AssociationCreatedData> = {},
  ): AssociationCreatedData {
    return {
      associationId: '22222222-2222-4222-8222-222222222222',
      displayId: 'DR-1234',
      name: 'Future Builders Jam3ete',
      visibility: 'PUBLIC',
      status: 'OPEN_FOR_JOINING',
      monthlyReceivingAmount: 1000,
      monthlyContributionPerShare: 250,
      totalShares: 4,
      monthlyCycles: 4,
      filledShares: 1,
      availableShares: 3,
      ownerReceivingTurn: 3,
      startDate: '2026-10-31',
      createdAt: '2026-08-27T12:00:00.000Z',
      privateAccess: null,
      ...overrides,
    };
  }

  beforeEach(async () => {
    jest.useFakeTimers();
    jest.setSystemTime(new Date('2026-08-27T12:00:00.000Z'));

    repository = {
      createIdempotently: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        AssociationCreationService,
        {
          provide: AssociationCreationRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(AssociationCreationService);
  });

  afterEach(() => {
    jest.useRealTimers();
  });

  it('creates a public Jam3ete with backend-calculated values and schedule', async () => {
    const expected = createdData();

    repository.createIdempotently.mockResolvedValue({
      kind: 'CREATED',
      data: expected,
    });

    const result = await service.createAssociation(
      userId,
      '  create-public-001  ',
      createDto(),
    );

    expect(result).toEqual(expected);
    expect(repository.createIdempotently).toHaveBeenCalledTimes(1);

    const input = repository.createIdempotently.mock.calls[0][0];

    expect(input.userId).toBe(userId);
    expect(input.idempotencyScope).toBe('ASSOCIATIONS_CREATE');

    expect(input.idempotencyKeyHash).toMatch(/^[0-9a-f]{64}$/);

    expect(input.requestHash).toMatch(/^[0-9a-f]{64}$/);

    expect(input.displayId).toMatch(/^DR-\d{4}$/);

    expect(input.monthlyReceivingAmountDb).toBe('1000.00');

    expect(input.monthlyReceivingAmountResponse).toBe(1000);

    expect(input.monthlyContributionDb).toBe('250.00');

    expect(input.monthlyContributionResponse).toBe(250);

    expect(input.privateJoinCode).toBeNull();

    expect(input.schedule).toEqual([
      {
        turnNumber: 1,
        scheduledDate: new Date('2026-10-31T00:00:00.000Z'),
      },
      {
        turnNumber: 2,
        scheduledDate: new Date('2026-11-30T00:00:00.000Z'),
      },
      {
        turnNumber: 3,
        scheduledDate: new Date('2026-12-31T00:00:00.000Z'),
      },
      {
        turnNumber: 4,
        scheduledDate: new Date('2027-01-31T00:00:00.000Z'),
      },
    ]);
  });

  it('generates a six-character uppercase alphanumeric join code for a private Jam3ete', async () => {
    const expected = createdData({
      visibility: 'PRIVATE',
      privateAccess: {
        joinCode: 'ABC123',
        joinCodeAvailable: true,
        invitationsAvailable: true,
      },
    });

    repository.createIdempotently.mockResolvedValue({
      kind: 'CREATED',
      data: expected,
    });

    await service.createAssociation(
      userId,
      'private-create-001',
      createDto({
        visibility: 'PRIVATE',
      }),
    );

    const input = repository.createIdempotently.mock.calls[0][0];

    expect(input.privateJoinCode).toMatch(/^[A-Z0-9]{6}$/);
  });

  it('requires an Idempotency-Key header', async () => {
    await expect(
      service.createAssociation(userId, undefined, createDto()),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'IDEMPOTENCY_KEY_REQUIRED',
        message: 'A valid Idempotency-Key header is required.',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('rejects an empty Idempotency-Key header', async () => {
    await expect(
      service.createAssociation(userId, '   ', createDto()),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'IDEMPOTENCY_KEY_REQUIRED',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('rejects an owner receiving turn outside total shares', async () => {
    await expect(
      service.createAssociation(
        userId,
        'owner-turn-invalid',
        createDto({
          totalShares: 4,
          ownerReceivingTurn: 5,
        }),
      ),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'OWNER_RECEIVING_TURN_OUT_OF_RANGE',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('rejects a start date that is today', async () => {
    await expect(
      service.createAssociation(
        userId,
        'today-invalid',
        createDto({
          startDate: '2026-08-27',
        }),
      ),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'START_DATE_MUST_BE_FUTURE',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('rejects an invalid calendar date', async () => {
    await expect(
      service.createAssociation(
        userId,
        'invalid-date',
        createDto({
          startDate: '2026-02-31',
        }),
      ),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_START_DATE',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('rejects a calculated contribution below one cent', async () => {
    await expect(
      service.createAssociation(
        userId,
        'tiny-contribution',
        createDto({
          monthlyReceivingAmount: 0.01,
          totalShares: 50,
          ownerReceivingTurn: 1,
        }),
      ),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'MONTHLY_CONTRIBUTION_TOO_SMALL',
        errors: [],
      },
    });

    expect(repository.createIdempotently).not.toHaveBeenCalled();
  });

  it('returns the stored response when the idempotency request is replayed', async () => {
    const expected = createdData();

    repository.createIdempotently.mockResolvedValue({
      kind: 'REPLAY',
      data: expected,
    });

    await expect(
      service.createAssociation(userId, 'replay-key', createDto()),
    ).resolves.toEqual(expected);
  });

  it('rejects reuse of an idempotency key with a different request', async () => {
    repository.createIdempotently.mockResolvedValue({
      kind: 'IDEMPOTENCY_CONFLICT',
    });

    await expect(
      service.createAssociation(userId, 'conflicting-key', createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'IDEMPOTENCY_KEY_CONFLICT',
        errors: [],
      },
    });
  });

  it('reports an idempotency request that is still processing', async () => {
    repository.createIdempotently.mockResolvedValue({
      kind: 'IDEMPOTENCY_IN_PROGRESS',
    });

    await expect(
      service.createAssociation(userId, 'processing-key', createDto()),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'IDEMPOTENCY_REQUEST_IN_PROGRESS',
        errors: [],
      },
    });
  });

  it('rejects association creation when the repository reports the user is forbidden', async () => {
    repository.createIdempotently.mockResolvedValue({
      kind: 'FORBIDDEN',
    });

    await expect(
      service.createAssociation(userId, 'forbidden-key', createDto()),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'ASSOCIATION_CREATION_FORBIDDEN',
        errors: [],
      },
    });
  });

  it('retries generated identifier collisions without changing the logical request hashes', async () => {
    const expected = createdData();

    repository.createIdempotently
      .mockRejectedValueOnce({
        code: 'P2002',
      })
      .mockResolvedValueOnce({
        kind: 'CREATED',
        data: expected,
      });

    await expect(
      service.createAssociation(
        userId,
        'retry-generated-id',
        createDto({
          visibility: 'PRIVATE',
        }),
      ),
    ).resolves.toEqual(expected);

    expect(repository.createIdempotently).toHaveBeenCalledTimes(2);

    const first = repository.createIdempotently.mock.calls[0][0];

    const second = repository.createIdempotently.mock.calls[1][0];

    expect(second.idempotencyKeyHash).toBe(first.idempotencyKeyHash);

    expect(second.requestHash).toBe(first.requestHash);

    expect(second.userId).toBe(first.userId);
    expect(second.idempotencyScope).toBe(first.idempotencyScope);

    expect(first.privateJoinCode).toMatch(/^[A-Z0-9]{6}$/);

    expect(second.privateJoinCode).toMatch(/^[A-Z0-9]{6}$/);
  });

  it('does not retry unrelated repository failures', async () => {
    const error = new Error('Database unavailable');

    repository.createIdempotently.mockRejectedValue(error);

    await expect(
      service.createAssociation(userId, 'database-failure', createDto()),
    ).rejects.toBe(error);

    expect(repository.createIdempotently).toHaveBeenCalledTimes(1);
  });
});
