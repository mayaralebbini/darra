import { HttpException } from '@nestjs/common';

import { AdminRentalsRepository } from './admin-rentals.repository';
import { AdminRentalsService } from './admin-rentals.service';
import type { AdminRentalDetailsData } from './admin-rentals.types';

type RepositoryMock = jest.Mocked<
  Pick<AdminRentalsRepository, 'listRentals' | 'findRentalDetailsById'>
>;

const CONTRACT_ID = '11111111-1111-4111-8111-111111111111';

describe('AdminRentalsService', () => {
  let repository: RepositoryMock;
  let service: AdminRentalsService;

  beforeEach(() => {
    repository = {
      listRentals: jest.fn(),
      findRentalDetailsById: jest.fn(),
    };

    service = new AdminRentalsService(
      repository as unknown as AdminRentalsRepository,
    );
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('returns backend-authoritative read-only rental contract pagination', async () => {
    repository.listRentals.mockResolvedValue({
      total: 1,
      totalContracts: 24,
      items: [
        {
          id: CONTRACT_ID,
          displayId: 'RNT-48291',
          revisionNumber: 2,
          contractName: 'Abdoun Residence Lease',
          landlord: {
            id: '22222222-2222-4222-8222-222222222222',
            fullName: 'Omar Haddad',
            username: 'omar.haddad',
          },
          tenant: {
            id: '33333333-3333-4333-8333-333333333333',
            fullName: 'Lina Nasser',
            username: 'lina.nasser',
          },
          status: 'ACTIVE',
          property: {
            name: 'Abdoun Heights - Apt 14',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: 'APARTMENT',
            governorate: 'Amman',
            cityArea: 'Abdoun',
          },
          monthlyRent: 650,
          paymentFrequencyMonths: 1,
          pricingUnit: 'MONTH',
          unitPrice: 650,
          billingEveryUnits: 1,
          startDate: '2026-08-01',
          endDate: '2027-07-31',
        },
      ],
    });

    await expect(
      service.listRentals({
        search: 'Abdoun',
        status: 'ACTIVE',
        propertyType: 'APARTMENT',
        startFrom: '2026-08-01',
        startTo: '2026-08-31',
        page: '2',
        pageSize: '6',
      }),
    ).resolves.toEqual({
      items: [
        {
          id: CONTRACT_ID,
          displayId: 'RNT-48291',
          revisionNumber: 2,
          contractName: 'Abdoun Residence Lease',
          landlord: {
            id: '22222222-2222-4222-8222-222222222222',
            fullName: 'Omar Haddad',
            username: 'omar.haddad',
          },
          tenant: {
            id: '33333333-3333-4333-8333-333333333333',
            fullName: 'Lina Nasser',
            username: 'lina.nasser',
          },
          status: 'ACTIVE',
          property: {
            name: 'Abdoun Heights - Apt 14',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: 'APARTMENT',
            governorate: 'Amman',
            cityArea: 'Abdoun',
          },
          monthlyRent: 650,
          paymentFrequencyMonths: 1,
          pricingUnit: 'MONTH',
          unitPrice: 650,
          billingEveryUnits: 1,
          startDate: '2026-08-01',
          endDate: '2027-07-31',
        },
      ],
      totalContracts: 24,
      pagination: {
        page: 2,
        pageSize: 6,
        total: 1,
        totalPages: 1,
      },
    });

    expect(repository.listRentals).toHaveBeenCalledWith({
      search: 'Abdoun',
      status: 'ACTIVE',
      propertyType: 'APARTMENT',
      startFrom: new Date('2026-08-01T00:00:00.000Z'),
      startTo: new Date('2026-08-31T00:00:00.000Z'),
      page: 2,
      pageSize: 6,
    });
  });

  it('uses the default page and page size when pagination is omitted', async () => {
    repository.listRentals.mockResolvedValue({
      total: 0,
      totalContracts: 0,
      items: [],
    });

    await service.listRentals({});

    expect(repository.listRentals).toHaveBeenCalledWith({
      search: undefined,
      status: undefined,
      propertyType: undefined,
      startFrom: undefined,
      startTo: undefined,
      page: 1,
      pageSize: 6,
    });
  });

  it('rejects an inverted contract start-date range', async () => {
    const error = await catchHttpException(
      service.listRentals({
        startFrom: '2026-09-10',
        startTo: '2026-09-01',
      }),
    );

    expect(error.getStatus()).toBe(400);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTALS_DATE_RANGE_INVALID',
      message: 'Start from date cannot be after start to date.',
      errors: [],
    });

    expect(repository.listRentals).not.toHaveBeenCalled();
  });

  it('rejects an invalid calendar date', async () => {
    const error = await catchHttpException(
      service.listRentals({
        startFrom: '2026-02-30',
      }),
    );

    expect(error.getStatus()).toBe(400);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTALS_DATE_INVALID',
      message: 'startFrom must be a valid date in YYYY-MM-DD format.',
      errors: [],
    });

    expect(repository.listRentals).not.toHaveBeenCalled();
  });

  it('rejects page sizes above the administration limit', async () => {
    const error = await catchHttpException(
      service.listRentals({
        pageSize: '51',
      }),
    );

    expect(error.getStatus()).toBe(400);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTALS_PAGE_SIZE_INVALID',
      message: 'pageSize must not exceed 50.',
      errors: [],
    });

    expect(repository.listRentals).not.toHaveBeenCalled();
  });

  it('rejects inconsistent persisted rental list data', async () => {
    repository.listRentals.mockResolvedValue({
      total: 1,
      totalContracts: 1,
      items: [
        {
          id: CONTRACT_ID,
          displayId: 'RNT-48291',
          revisionNumber: 2,
          contractName: 'Abdoun Residence Lease',
          landlord: {
            id: '22222222-2222-4222-8222-222222222222',
            fullName: 'Omar Haddad',
            username: 'omar.haddad',
          },
          tenant: null,
          status: 'ACTIVE',
          property: {
            name: 'Abdoun Heights - Apt 14',
            type: 'APARTMENT',
            category: 'RESIDENTIAL',
            subtype: 'APARTMENT',
            governorate: 'Amman',
            cityArea: 'Abdoun',
          },
          monthlyRent: 650,
          paymentFrequencyMonths: 2,
          pricingUnit: 'MONTH',
          unitPrice: 650,
          billingEveryUnits: 2,
          startDate: '2026-08-01',
          endDate: '2027-07-31',
        },
      ],
    });

    const error = await catchHttpException(service.listRentals({}));

    expect(error.getStatus()).toBe(503);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTALS_DATA_INCONSISTENT',
      message: 'Rental contract list data is temporarily unavailable.',
      errors: [],
    });
  });

  it('returns complete backend-authoritative rental contract details', async () => {
    const details = rentalDetails();

    repository.findRentalDetailsById.mockResolvedValue({
      kind: 'FOUND',
      data: details,
    });

    await expect(service.getRental(CONTRACT_ID)).resolves.toEqual(details);

    expect(repository.findRentalDetailsById).toHaveBeenCalledWith(CONTRACT_ID);
  });

  it('returns not found when the rental contract does not exist', async () => {
    repository.findRentalDetailsById.mockResolvedValue({
      kind: 'NOT_FOUND',
    });

    const error = await catchHttpException(service.getRental(CONTRACT_ID));

    expect(error.getStatus()).toBe(404);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTAL_NOT_FOUND',
      message: 'Rental contract not found.',
      errors: [],
    });
  });

  it('rejects a persisted rental contract that has no authoritative revision', async () => {
    repository.findRentalDetailsById.mockResolvedValue({
      kind: 'INCONSISTENT',
    });

    const error = await catchHttpException(service.getRental(CONTRACT_ID));

    expect(error.getStatus()).toBe(503);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTAL_DETAILS_UNAVAILABLE',
      message: 'Rental contract details are temporarily unavailable.',
      errors: [],
    });
  });

  it('rejects incomplete persisted rental contract detail data', async () => {
    const details = rentalDetails();

    details.latestRevision.property = null;

    repository.findRentalDetailsById.mockResolvedValue({
      kind: 'FOUND',
      data: details,
    });

    const error = await catchHttpException(service.getRental(CONTRACT_ID));

    expect(error.getStatus()).toBe(503);
    expect(error.getResponse()).toEqual({
      code: 'ADMIN_RENTAL_DETAILS_UNAVAILABLE',
      message: 'Rental contract details are temporarily unavailable.',
      errors: [],
    });
  });
});

function rentalDetails(): AdminRentalDetailsData {
  return {
    id: CONTRACT_ID,
    displayId: 'RNT-48291',
    status: 'ACTIVE',

    landlord: {
      id: '22222222-2222-4222-8222-222222222222',
      fullName: 'Omar Haddad',
      username: 'omar.haddad',
    },

    tenant: {
      id: '33333333-3333-4333-8333-333333333333',
      fullName: 'Lina Nasser',
      username: 'lina.nasser',
    },

    tenantLinkedAt: '2026-07-27T08:00:00.000Z',
    approvedAt: '2026-07-28T13:42:00.000Z',
    readyToStartAt: '2026-07-28T13:42:00.000Z',
    activatedAt: '2026-08-01T00:00:00.000Z',
    expiredAt: null,
    terminatedAt: null,
    cancelledAt: null,

    createdAt: '2026-07-25T06:35:00.000Z',
    updatedAt: '2026-08-01T00:00:00.000Z',

    latestRevision: {
      id: '44444444-4444-4444-8444-444444444444',
      revisionNumber: 3,
      contractName: 'Abdoun Residence Lease',
      startDate: '2026-08-01',
      endDate: '2027-07-31',
      monthlyRent: 650,
      paymentFrequencyMonths: 1,
      pricingUnit: 'MONTH',
      unitPrice: 650,
      billingEveryUnits: 1,
      securityDepositAmount: 0,
      scheduledPaymentAmount: 650,
      description:
        'Residential lease for a furnished apartment in Abdoun for the agreed contract period.',
      terms:
        'Rent is scheduled monthly. Utilities remain outside the simulated rental payment schedule.',
      notes:
        'Synthetic training contract. No legal or financial processing occurs.',
      upfrontReceived: false,
      upfrontAmount: 0,
      upfrontFullMonthsCovered: 0,
      upfrontRemainderAmount: 0,
      firstDeductionDate: '2026-08-01',
      createdAt: '2026-07-28T13:00:00.000Z',

      property: {
        name: 'Abdoun Heights - Apt 14',
        type: 'APARTMENT',
        category: 'RESIDENTIAL',
        subtype: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Abdoun',
        detailedAddress: 'Abdoun, Amman - Training property address',
        buildingNumber: '14',
        floorNumber: '3',
        unitNumber: '14',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 145,
        furnished: true,
        description: 'Synthetic furnished apartment used for training.',
        attributes: {},
      },

      schedule: [
        {
          id: '55555555-5555-4555-8555-555555555555',
          sequence: 1,
          periodStart: '2026-08-01',
          periodEnd: '2026-08-31',
          scheduledDate: '2026-08-01',
          amount: 650,
          status: 'PAID',
          payment: {
            id: '66666666-6666-4666-8666-666666666666',
            paymentNumber: 'PAY-RNT-84021',
            status: 'PAID',
            paidAt: '2026-08-01T08:00:00.000Z',
          },
        },
        {
          id: '77777777-7777-4777-8777-777777777777',
          sequence: 2,
          periodStart: '2026-09-01',
          periodEnd: '2026-09-30',
          scheduledDate: '2026-09-01',
          amount: 650,
          status: 'DUE',
          payment: null,
        },
      ],
    },

    transactions: {
      total: 2,
      items: [
        {
          id: '88888888-8888-4888-8888-888888888888',
          user: {
            id: '33333333-3333-4333-8333-333333333333',
            fullName: 'Lina Nasser',
            username: 'lina.nasser',
          },
          type: 'RENTAL_PAID',
          status: 'COMPLETED',
          title: 'Rental payment',
          amount: 650,
          currencyCode: 'JOD',
          occurredAt: '2026-08-01T08:00:00.000Z',
        },
        {
          id: '99999999-9999-4999-8999-999999999999',
          user: {
            id: '22222222-2222-4222-8222-222222222222',
            fullName: 'Omar Haddad',
            username: 'omar.haddad',
          },
          type: 'RENTAL_RECEIVED',
          status: 'COMPLETED',
          title: 'Rental payment received',
          amount: 650,
          currencyCode: 'JOD',
          occurredAt: '2026-08-01T08:00:00.000Z',
        },
      ],
    },

    terminationRequests: [],
    historyEvents: [
      {
        id: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
        kind: 'STATUS_CHANGE',
        title: 'Contract activated',
        description: 'The rental contract became active.',
        revisionNumber: 3,
        occurredAt: '2026-08-01T00:00:00.000Z',
      },
    ],
    auditEvents: [
      {
        id: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
        actorType: 'SYSTEM',
        actor: null,
        action: 'RENTAL_PAYMENT_COMPLETED',
        entityType: 'Payment',
        entityId: '66666666-6666-4666-8666-666666666666',
        createdAt: '2026-08-01T08:00:00.000Z',
      },
    ],
  };
}

async function catchHttpException(
  promise: Promise<unknown>,
): Promise<HttpException> {
  try {
    await promise;
  } catch (error) {
    if (error instanceof HttpException) {
      return error;
    }

    throw error;
  }

  throw new Error('Expected request to fail.');
}
