import { ForbiddenException } from '@nestjs/common';

import { WalletService } from '../wallet/wallet.service';
import { UserProfileRepository } from './user-profile.repository';
import { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

describe('UsersService profile projection', () => {
  const userId = '11111111-1111-4111-8111-111111111111';

  let usersRepository: {
    findById: jest.Mock;
  };

  let profileRepository: {
    getParticipationCounts: jest.Mock;
  };

  let walletService: {
    getWalletSummary: jest.Mock;
  };

  let service: UsersService;

  beforeEach(() => {
    usersRepository = {
      findById: jest.fn(),
    };

    profileRepository = {
      getParticipationCounts: jest.fn(),
    };

    walletService = {
      getWalletSummary: jest.fn(),
    };

    service = new UsersService(
      usersRepository as unknown as UsersRepository,
      profileRepository as unknown as UserProfileRepository,
      walletService as unknown as WalletService,
    );
  });

  it('returns the authoritative MOB-14 profile projection', async () => {
    usersRepository.findById.mockResolvedValue({
      id: userId,
      fullName: '  Synthetic User  ',
      username: 'synthetic_user',
      mobileNumber: '+999123456789',
      email: 'synthetic@example.test',
      role: 'USER',
      status: 'ACTIVE',
      deactivatedAt: null,
      createdAt: new Date('2026-09-01T10:00:00.000Z'),
      updatedAt: new Date('2026-09-01T10:00:00.000Z'),
    });

    profileRepository.getParticipationCounts.mockResolvedValue({
      jam3eteCount: 3,
      rentalContractsCount: 2,
    });

    walletService.getWalletSummary.mockResolvedValue({
      currencyCode: 'JOD',
      lifetime: {
        totalBalance: 1275.5,
        totalCredited: 1500,
        totalDeducted: 224.5,
      },
      currentMonth: {
        year: 2026,
        month: 9,
        rentalReceived: 0,
        rentalPaid: 0,
        jam3etePayouts: 0,
        jam3eteContributions: 0,
      },
      permissions: {
        canManageMockCard: true,
      },
    });

    await expect(service.getMyProfile(userId)).resolves.toEqual({
      userId,
      fullName: 'Synthetic User',
      username: 'synthetic_user',

      summary: {
        jam3eteCount: 3,
        rentalContractsCount: 2,
        walletBalance: 1275.5,
        currencyCode: 'JOD',
      },

      permissions: {
        canEditProfile: true,
        canManageMockCard: true,
        canOpenSettings: true,
      },
    });

    expect(profileRepository.getParticipationCounts).toHaveBeenCalledWith(
      userId,
    );

    expect(walletService.getWalletSummary).toHaveBeenCalledWith(userId);
  });

  it('returns USER_NOT_FOUND without exposing summary data', async () => {
    usersRepository.findById.mockResolvedValue(null);

    await expect(service.getMyProfile(userId)).rejects.toMatchObject({
      status: 404,
      response: {
        code: 'USER_NOT_FOUND',
        message: 'The user profile could not be found.',
        errors: [],
      },
    });

    expect(profileRepository.getParticipationCounts).not.toHaveBeenCalled();

    expect(walletService.getWalletSummary).not.toHaveBeenCalled();
  });

  it('blocks an inactive account before loading protected summary data', async () => {
    usersRepository.findById.mockResolvedValue({
      id: userId,
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+999123456789',
      email: 'synthetic@example.test',
      role: 'USER',
      status: 'INACTIVE',
      deactivatedAt: new Date(),
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    await expect(service.getMyProfile(userId)).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'PROFILE_ACCESS_FORBIDDEN',
        message: 'You are not allowed to access this profile.',
        errors: [],
      },
    });

    expect(profileRepository.getParticipationCounts).not.toHaveBeenCalled();

    expect(walletService.getWalletSummary).not.toHaveBeenCalled();
  });

  it('maps profile summary storage failure to PROFILE_UNAVAILABLE', async () => {
    usersRepository.findById.mockResolvedValue({
      id: userId,
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+999123456789',
      email: 'synthetic@example.test',
      role: 'USER',
      status: 'ACTIVE',
      deactivatedAt: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    profileRepository.getParticipationCounts.mockRejectedValue(
      new Error('synthetic database failure'),
    );

    walletService.getWalletSummary.mockResolvedValue({
      currencyCode: 'JOD',
      lifetime: {
        totalBalance: 0,
      },
      permissions: {
        canManageMockCard: true,
      },
    });

    await expect(service.getMyProfile(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'PROFILE_UNAVAILABLE',
        message: 'Profile information is temporarily unavailable.',
        errors: [],
      },
    });
  });

  it('maps wallet authorization failure to protected profile failure', async () => {
    usersRepository.findById.mockResolvedValue({
      id: userId,
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+999123456789',
      email: 'synthetic@example.test',
      role: 'USER',
      status: 'ACTIVE',
      deactivatedAt: null,
      createdAt: new Date(),
      updatedAt: new Date(),
    });

    profileRepository.getParticipationCounts.mockResolvedValue({
      jam3eteCount: 0,
      rentalContractsCount: 0,
    });

    walletService.getWalletSummary.mockRejectedValue(new ForbiddenException());

    await expect(service.getMyProfile(userId)).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'PROFILE_ACCESS_FORBIDDEN',
        message: 'You are not allowed to access this profile.',
        errors: [],
      },
    });
  });
});
