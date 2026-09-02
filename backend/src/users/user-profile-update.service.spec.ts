import { WalletService } from '../wallet/wallet.service';
import { UserProfileRepository } from './user-profile.repository';
import { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

describe('UsersService profile update', () => {
  const userId = '11111111-1111-4111-8111-111111111111';

  let usersRepository: {
    findById: jest.Mock;
  };

  let profileRepository: {
    getParticipationCounts: jest.Mock;
    updateIdentity: jest.Mock;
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
      getParticipationCounts: jest.fn().mockResolvedValue({
        jam3eteCount: 3,
        rentalContractsCount: 2,
      }),
      updateIdentity: jest.fn(),
    };

    walletService = {
      getWalletSummary: jest.fn().mockResolvedValue({
        currencyCode: 'JOD',
        lifetime: {
          totalBalance: 1250,
        },
        permissions: {
          canManageMockCard: true,
        },
      }),
    };

    service = new UsersService(
      usersRepository as unknown as UsersRepository,
      profileRepository as unknown as UserProfileRepository,
      walletService as unknown as WalletService,
    );
  });

  test('normalizes identity and returns the authoritative profile projection', async () => {
    profileRepository.updateIdentity.mockResolvedValue({
      kind: 'UPDATED',
      user: {
        id: userId,
        fullName: 'Rana Ahmad Khalil',
        username: 'rana.updated',
        status: 'ACTIVE',
      },
    });

    await expect(
      service.updateMyProfile(userId, {
        fullName: '  Rana   Ahmad   Khalil  ',
        username: '  @RANA.UPDATED  ',
      }),
    ).resolves.toEqual({
      userId,
      fullName: 'Rana Ahmad Khalil',
      username: 'rana.updated',
      summary: {
        jam3eteCount: 3,
        rentalContractsCount: 2,
        walletBalance: 1250,
        currencyCode: 'JOD',
      },
      permissions: {
        canEditProfile: true,
        canManageMockCard: true,
        canOpenSettings: true,
      },
    });

    expect(profileRepository.updateIdentity).toHaveBeenCalledWith({
      userId,
      fullName: 'Rana Ahmad Khalil',
      username: 'rana.updated',
    });
  });

  test('returns authoritative projection for an unchanged normalized request', async () => {
    profileRepository.updateIdentity.mockResolvedValue({
      kind: 'UNCHANGED',
      user: {
        id: userId,
        fullName: 'Rana Khalil',
        username: 'ranakh',
        status: 'ACTIVE',
      },
    });

    await expect(
      service.updateMyProfile(userId, {
        fullName: ' Rana   Khalil ',
        username: ' @RANAKH ',
      }),
    ).resolves.toMatchObject({
      userId,
      fullName: 'Rana Khalil',
      username: 'ranakh',
    });
  });

  test('rejects unsupported profile fields before persistence', async () => {
    await expect(
      service.updateMyProfile(userId, {
        fullName: 'Rana Khalil',
        username: 'ranakh',
        email: 'not-allowed@example.test',
      }),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_PROFILE_UPDATE',
      },
    });

    expect(profileRepository.updateIdentity).not.toHaveBeenCalled();
  });

  test('rejects invalid approved fields with profile validation response', async () => {
    await expect(
      service.updateMyProfile(userId, {
        fullName: 'R',
        username: 'bad username!',
      }),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'PROFILE_VALIDATION_FAILED',
      },
    });

    expect(profileRepository.updateIdentity).not.toHaveBeenCalled();
  });

  test('maps username uniqueness conflict without loading protected summary', async () => {
    profileRepository.updateIdentity.mockResolvedValue({
      kind: 'USERNAME_TAKEN',
    });

    await expect(
      service.updateMyProfile(userId, {
        fullName: 'Rana Khalil',
        username: 'existing.user',
      }),
    ).rejects.toMatchObject({
      status: 409,
      response: {
        code: 'USERNAME_TAKEN',
      },
    });

    expect(profileRepository.getParticipationCounts).not.toHaveBeenCalled();
    expect(walletService.getWalletSummary).not.toHaveBeenCalled();
  });

  test('maps backend permission denial to PROFILE_UPDATE_FORBIDDEN', async () => {
    profileRepository.updateIdentity.mockResolvedValue({
      kind: 'FORBIDDEN',
    });

    await expect(
      service.updateMyProfile(userId, {
        fullName: 'Rana Khalil',
        username: 'ranakh',
      }),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'PROFILE_UPDATE_FORBIDDEN',
      },
    });
  });

  test('maps post-update projection failure to PROFILE_UPDATE_FAILED', async () => {
    profileRepository.updateIdentity.mockResolvedValue({
      kind: 'UPDATED',
      user: {
        id: userId,
        fullName: 'Rana Khalil',
        username: 'ranakh',
        status: 'ACTIVE',
      },
    });

    profileRepository.getParticipationCounts.mockRejectedValue(
      new Error('synthetic projection failure'),
    );

    await expect(
      service.updateMyProfile(userId, {
        fullName: 'Rana Khalil',
        username: 'ranakh',
      }),
    ).rejects.toMatchObject({
      status: 500,
      response: {
        code: 'PROFILE_UPDATE_FAILED',
      },
    });
  });
});
