import { WalletObligationsRepository } from './wallet-obligations.repository';
import { WalletObligationsService } from './wallet-obligations.service';
import { WalletRepository } from './wallet.repository';

describe('WalletObligationsService', () => {
  let service: WalletObligationsService;

  let walletRepository: {
    findUserAccess: jest.Mock;
  };

  let obligationsRepository: {
    findRentalSources: jest.Mock;
    findJam3eteSources: jest.Mock;
  };

  const userId = '11111111-1111-4111-8111-111111111111';

  beforeEach(() => {
    walletRepository = {
      findUserAccess: jest.fn().mockResolvedValue({
        id: userId,
        status: 'ACTIVE',
      }),
    };

    obligationsRepository = {
      findRentalSources: jest.fn().mockResolvedValue([]),

      findJam3eteSources: jest.fn().mockResolvedValue({
        associations: [],
        payments: [],
      }),
    };

    service = new WalletObligationsService(
      walletRepository as unknown as WalletRepository,
      obligationsRepository as unknown as WalletObligationsRepository,
    );
  });

  it('returns authoritative Rental schedule obligations without manufacturing Payment records', async () => {
    obligationsRepository.findRentalSources.mockResolvedValue([
      rentalSource(userId),
    ]);

    const result = await service.getSourceObligations(userId);

    expect(result.jam3ete).toEqual([]);

    expect(result.rental).toEqual([
      {
        sourceModule: 'RENTALS',

        contractId: '22222222-2222-4222-8222-222222222222',

        sourceDisplayName: 'Dabouq Apartment',
        contractStatus: 'ACTIVE',

        scheduleItemId: '44444444-4444-4444-8444-444444444441',

        sequence: 1,

        periodStart: new Date('2026-09-01T00:00:00.000Z'),

        periodEnd: new Date('2026-09-30T00:00:00.000Z'),

        dueDate: new Date('2026-09-01T00:00:00.000Z'),

        amount: 450,
        scheduleStatus: 'DUE',

        payment: null,
      },

      {
        sourceModule: 'RENTALS',

        contractId: '22222222-2222-4222-8222-222222222222',

        sourceDisplayName: 'Dabouq Apartment',
        contractStatus: 'ACTIVE',

        scheduleItemId: '44444444-4444-4444-8444-444444444442',

        sequence: 2,

        periodStart: new Date('2026-10-01T00:00:00.000Z'),

        periodEnd: new Date('2026-10-31T00:00:00.000Z'),

        dueDate: new Date('2026-10-01T00:00:00.000Z'),

        amount: 450,
        scheduleStatus: 'SCHEDULED',

        payment: {
          paymentId: '55555555-5555-4555-8555-555555555555',

          status: 'DUE',
          amount: 450,

          dueDate: new Date('2026-10-01T00:00:00.000Z'),
        },
      },
    ]);

    expect(obligationsRepository.findRentalSources).toHaveBeenCalledWith(
      userId,
    );

    expect(obligationsRepository.findJam3eteSources).toHaveBeenCalledWith(
      userId,
    );
  });

  it('rejects an inconsistent paid Rental Payment that still appears as an open source obligation', async () => {
    const source = rentalSource(userId);

    const persistedPayment = source.revisions[0].schedule[1].payment;

    if (persistedPayment === null) {
      throw new Error(
        'Invalid test fixture: the second Rental schedule item must contain a Payment.',
      );
    }

    persistedPayment.status = 'PAID';

    obligationsRepository.findRentalSources.mockResolvedValue([source]);

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
        errors: [],
      },
    });
  });

  it('creates one Jam3ete contribution obligation per owned share per cycle and excludes already-paid contributions', async () => {
    obligationsRepository.findJam3eteSources.mockResolvedValue(
      jam3eteSnapshot(userId),
    );

    const result = await service.getSourceObligations(userId);

    expect(result.rental).toEqual([]);

    expect(result.jam3ete).toHaveLength(3);

    expect(result.jam3ete).toEqual([
      {
        sourceModule: 'JAM3ETE',

        associationId: '66666666-6666-4666-8666-666666666666',

        sourceDisplayName: 'Family Circle',
        associationStatus: 'ACTIVE',

        shareId: '88888888-8888-4888-8888-888888888881',

        shareNumber: 1,

        cycleNumber: 1,

        dueDate: new Date('2026-09-05T00:00:00.000Z'),

        amount: 100,

        payment: {
          paymentId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1',

          status: 'DUE',
          amount: 100,

          dueDate: new Date('2026-09-05T00:00:00.000Z'),
        },
      },

      {
        sourceModule: 'JAM3ETE',

        associationId: '66666666-6666-4666-8666-666666666666',

        sourceDisplayName: 'Family Circle',
        associationStatus: 'ACTIVE',

        shareId: '88888888-8888-4888-8888-888888888881',

        shareNumber: 1,

        cycleNumber: 2,

        dueDate: new Date('2026-10-05T00:00:00.000Z'),

        amount: 100,

        payment: null,
      },

      {
        sourceModule: 'JAM3ETE',

        associationId: '66666666-6666-4666-8666-666666666666',

        sourceDisplayName: 'Family Circle',
        associationStatus: 'ACTIVE',

        shareId: '88888888-8888-4888-8888-888888888882',

        shareNumber: 2,

        cycleNumber: 2,

        dueDate: new Date('2026-10-05T00:00:00.000Z'),

        amount: 100,

        payment: null,
      },
    ]);
  });

  it('fails closed when duplicate persisted Jam3ete Payments claim the same association, cycle, and share', async () => {
    const snapshot = jam3eteSnapshot(userId);

    snapshot.payments.push({
      ...snapshot.payments[0],

      id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa3',
    });

    obligationsRepository.findJam3eteSources.mockResolvedValue(snapshot);

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
      },
    });
  });

  it('fails closed when the Jam3ete receiving schedule is structurally inconsistent', async () => {
    const snapshot = jam3eteSnapshot(userId);

    snapshot.associations[0].receivingTurns[1].shareId = null;

    obligationsRepository.findJam3eteSources.mockResolvedValue(snapshot);

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
      },
    });
  });

  it('rejects a mismatched persisted Jam3ete Payment amount or due date', async () => {
    const snapshot = jam3eteSnapshot(userId);

    snapshot.payments[0].amount = money('999.00');

    obligationsRepository.findJam3eteSources.mockResolvedValue(snapshot);

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
      },
    });
  });

  it('returns empty source collections without fabricating financial obligations', async () => {
    await expect(service.getSourceObligations(userId)).resolves.toEqual({
      rental: [],
      jam3ete: [],
    });
  });

  it('blocks source-obligation access for an inactive account', async () => {
    walletRepository.findUserAccess.mockResolvedValue({
      id: userId,
      status: 'INACTIVE',
    });

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 403,

      response: {
        code: 'WALLET_OBLIGATIONS_FORBIDDEN',
        errors: [],
      },
    });

    expect(obligationsRepository.findRentalSources).not.toHaveBeenCalled();

    expect(obligationsRepository.findJam3eteSources).not.toHaveBeenCalled();
  });

  it('maps source repository failures to WALLET_OBLIGATIONS_UNAVAILABLE', async () => {
    obligationsRepository.findRentalSources.mockRejectedValue(
      new Error('rental source unavailable'),
    );

    await expect(service.getSourceObligations(userId)).rejects.toMatchObject({
      status: 503,

      response: {
        code: 'WALLET_OBLIGATIONS_UNAVAILABLE',
        errors: [],
      },
    });
  });
});

function money(value: string) {
  return {
    toString: () => value,
  };
}

function rentalSource(userId: string) {
  const contractId = '22222222-2222-4222-8222-222222222222';

  const revisionId = '33333333-3333-4333-8333-333333333333';

  const firstScheduleItemId = '44444444-4444-4444-8444-444444444441';

  const secondScheduleItemId = '44444444-4444-4444-8444-444444444442';

  return {
    id: contractId,
    displayId: 'RNT-WALLET81',
    tenantId: userId,
    status: 'ACTIVE',

    revisions: [
      {
        id: revisionId,
        revisionNumber: 1,
        contractName: 'Dabouq Apartment',

        schedule: [
          {
            id: firstScheduleItemId,
            revisionId,

            sequence: 1,

            periodStart: new Date('2026-09-01T00:00:00.000Z'),

            periodEnd: new Date('2026-09-30T00:00:00.000Z'),

            scheduledDate: new Date('2026-09-01T00:00:00.000Z'),

            amount: money('450.00'),
            status: 'DUE',

            payment: null,
          },

          {
            id: secondScheduleItemId,
            revisionId,

            sequence: 2,

            periodStart: new Date('2026-10-01T00:00:00.000Z'),

            periodEnd: new Date('2026-10-31T00:00:00.000Z'),

            scheduledDate: new Date('2026-10-01T00:00:00.000Z'),

            amount: money('450.00'),
            status: 'SCHEDULED',

            payment: {
              id: '55555555-5555-4555-8555-555555555555',

              userId,

              rentalScheduleItemId: secondScheduleItemId,

              sourceModule: 'RENTALS',
              sourceObjectId: contractId,
              sourceDisplayName: 'Dabouq Apartment',

              amount: money('450.00'),
              currencyCode: 'JOD',

              status: 'DUE',

              dueDate: new Date('2026-10-01T00:00:00.000Z'),

              rentalPeriodStart: new Date('2026-10-01T00:00:00.000Z'),

              rentalPeriodEnd: new Date('2026-10-31T00:00:00.000Z'),

              jam3eteCycleNumber: null,
              jam3eteShareNumber: null,
            },
          },
        ],
      },
    ],
  };
}

function jam3eteSnapshot(userId: string) {
  const associationId = '66666666-6666-4666-8666-666666666666';

  const memberId = '77777777-7777-4777-8777-777777777777';

  const shareOneId = '88888888-8888-4888-8888-888888888881';

  const shareTwoId = '88888888-8888-4888-8888-888888888882';

  return {
    associations: [
      {
        id: associationId,
        name: 'Family Circle',
        status: 'ACTIVE',

        totalShares: 2,

        monthlyContributionPerShare: money('100.00'),

        members: [
          {
            id: memberId,
            associationId,
            userId,
            status: 'ACTIVE',

            shares: [
              {
                id: shareOneId,
                associationId,
                memberId,
                shareNumber: 1,
                status: 'ACTIVE',
              },

              {
                id: shareTwoId,
                associationId,
                memberId,
                shareNumber: 2,
                status: 'ACTIVE',
              },
            ],
          },
        ],

        receivingTurns: [
          {
            id: '99999999-9999-4999-8999-999999999991',

            associationId,

            shareId: shareOneId as string | null,

            turnNumber: 1,

            scheduledDate: new Date('2026-09-05T00:00:00.000Z'),

            completedAt: null,
          },

          {
            id: '99999999-9999-4999-8999-999999999992',

            associationId,

            shareId: shareTwoId as string | null,

            turnNumber: 2,

            scheduledDate: new Date('2026-10-05T00:00:00.000Z'),

            completedAt: null,
          },
        ],
      },
    ],

    payments: [
      {
        id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1',

        userId,

        sourceModule: 'JAM3ETE',
        sourceObjectId: associationId,
        sourceDisplayName: 'Family Circle',

        amount: money('100.00'),
        currencyCode: 'JOD',

        status: 'DUE',

        dueDate: new Date('2026-09-05T00:00:00.000Z'),

        jam3eteCycleNumber: 1,
        jam3eteShareNumber: 1,
      },

      {
        id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa2',

        userId,

        sourceModule: 'JAM3ETE',
        sourceObjectId: associationId,
        sourceDisplayName: 'Family Circle',

        amount: money('100.00'),
        currencyCode: 'JOD',

        status: 'PAID',

        dueDate: new Date('2026-09-05T00:00:00.000Z'),

        jam3eteCycleNumber: 1,
        jam3eteShareNumber: 2,
      },
    ],
  };
}
