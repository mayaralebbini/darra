import { randomUUID } from 'node:crypto';

import { HomeRepository } from './home.repository';
import { HomeService } from './home.service';

describe('HomeService', () => {
  let repository: jest.Mocked<Pick<HomeRepository, 'getSummary'>>;
  let service: HomeService;

  const userId = randomUUID();

  beforeEach(() => {
    repository = {
      getSummary: jest.fn(),
    };

    service = new HomeService(repository as unknown as HomeRepository);
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it('returns the authoritative authenticated-user home summary', async () => {
    repository.getSummary.mockResolvedValue({
      user: {
        id: userId,
        fullName: '  Rana Khalil  ',
        status: 'ACTIVE',
      },
      activeJam3eteCycles: 2,
      rentalPaymentsDue: 1,
      unreadNotifications: 3,
    });

    await expect(service.getSummary(userId)).resolves.toEqual({
      displayName: 'Rana Khalil',
      activeJam3eteCycles: 2,
      rentalPaymentsDueSoon: 1,
      unreadNotifications: 3,
    });

    expect(repository.getSummary).toHaveBeenCalledTimes(1);
    expect(repository.getSummary).toHaveBeenCalledWith(userId);
  });

  it('returns zero counts without manufacturing activity', async () => {
    repository.getSummary.mockResolvedValue({
      user: {
        id: userId,
        fullName: 'Zero User',
        status: 'ACTIVE',
      },
      activeJam3eteCycles: 0,
      rentalPaymentsDue: 0,
      unreadNotifications: 0,
    });

    await expect(service.getSummary(userId)).resolves.toEqual({
      displayName: 'Zero User',
      activeJam3eteCycles: 0,
      rentalPaymentsDueSoon: 0,
      unreadNotifications: 0,
    });
  });

  it('rejects a missing user', async () => {
    repository.getSummary.mockResolvedValue({
      user: null,
      activeJam3eteCycles: 0,
      rentalPaymentsDue: 0,
      unreadNotifications: 0,
    });

    await expect(service.getSummary(userId)).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'USER_NOT_FOUND',
      },
    });
  });

  it('rejects an inactive user', async () => {
    repository.getSummary.mockResolvedValue({
      user: {
        id: userId,
        fullName: 'Inactive User',
        status: 'INACTIVE',
      },
      activeJam3eteCycles: 0,
      rentalPaymentsDue: 0,
      unreadNotifications: 0,
    });

    await expect(service.getSummary(userId)).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'HOME_SUMMARY_FORBIDDEN',
      },
    });
  });

  it('maps repository failure to HOME_SUMMARY_UNAVAILABLE', async () => {
    repository.getSummary.mockRejectedValue(new Error('synthetic failure'));

    await expect(service.getSummary(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'HOME_SUMMARY_UNAVAILABLE',
      },
    });
  });

  it.each([
    {
      activeJam3eteCycles: -1,
      rentalPaymentsDue: 0,
      unreadNotifications: 0,
    },
    {
      activeJam3eteCycles: 0,
      rentalPaymentsDue: -1,
      unreadNotifications: 0,
    },
    {
      activeJam3eteCycles: 0,
      rentalPaymentsDue: 0,
      unreadNotifications: -1,
    },
  ])('rejects inconsistent summary counts', async (counts) => {
    repository.getSummary.mockResolvedValue({
      user: {
        id: userId,
        fullName: 'Summary User',
        status: 'ACTIVE',
      },
      ...counts,
    });

    await expect(service.getSummary(userId)).rejects.toMatchObject({
      status: 500,
      response: {
        code: 'HOME_SUMMARY_SERVER_ERROR',
      },
    });
  });

  it('rejects an empty display name projection', async () => {
    repository.getSummary.mockResolvedValue({
      user: {
        id: userId,
        fullName: '   ',
        status: 'ACTIVE',
      },
      activeJam3eteCycles: 0,
      rentalPaymentsDue: 0,
      unreadNotifications: 0,
    });

    await expect(service.getSummary(userId)).rejects.toMatchObject({
      status: 500,
      response: {
        code: 'HOME_SUMMARY_SERVER_ERROR',
      },
    });
  });
});
