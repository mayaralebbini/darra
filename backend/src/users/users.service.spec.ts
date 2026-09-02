import { randomUUID } from 'node:crypto';

import { Test } from '@nestjs/testing';

import { WalletService } from '../wallet/wallet.service';
import { UsersRepository } from './users.repository';
import { UserProfileRepository } from './user-profile.repository';
import { UsersService } from './users.service';

describe('UsersService batch 5', () => {
  let service: UsersService;

  let repository: jest.Mocked<
    Pick<
      UsersRepository,
      | 'findById'
      | 'findUserSettings'
      | 'updateInAppNotificationsPreference'
      | 'findMockPaymentCard'
      | 'createMockPaymentCard'
      | 'removeMockPaymentCard'
    >
  >;

  const userId = randomUUID();
  const now = new Date();

  const activeUser = {
    id: userId,
    fullName: 'Synthetic User',
    username: 'synthetic_user',
    mobileNumber: '+999123456789',
    email: 'synthetic@example.test',
    role: 'USER' as const,
    status: 'ACTIVE' as const,
    deactivatedAt: null,
    createdAt: now,
    updatedAt: now,
  };

  const settings = {
    userId,
    inAppNotificationsEnabled: true,
    createdAt: now,
    updatedAt: now,
  };

  const card = {
    id: randomUUID(),
    userId,
    status: 'ACTIVE' as const,
    last4: '0042',
    expiryMonth: 8,
    expiryYear: now.getUTCFullYear() + 3,
    createdAt: now,
  };

  beforeEach(async () => {
    repository = {
      findById: jest.fn(),
      findUserSettings: jest.fn(),
      updateInAppNotificationsPreference: jest.fn(),
      findMockPaymentCard: jest.fn(),
      createMockPaymentCard: jest.fn(),
      removeMockPaymentCard: jest.fn(),
    };

    const module = await Test.createTestingModule({
      providers: [
        UsersService,
        {
          provide: UserProfileRepository,
          useValue: {
            getParticipationCounts: jest.fn(),
          },
        },
        {
          provide: WalletService,
          useValue: {
            getWalletSummary: jest.fn(),
          },
        },
        {
          provide: UsersRepository,
          useValue: repository,
        },
      ],
    }).compile();

    service = module.get(UsersService);
  });

  it('returns the current settings projection for an active user', async () => {
    repository.findById.mockResolvedValue(activeUser);
    repository.findUserSettings.mockResolvedValue(settings);

    await expect(service.getMySettings(userId)).resolves.toEqual({
      languageCode: 'en',
      inAppNotificationsEnabled: true,
      permissions: {
        canUpdateNotificationPreference: true,
      },
    });
  });

  it('reports settings as unavailable when the user cannot be found', async () => {
    repository.findById.mockResolvedValue(null);

    await expect(service.getMySettings(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'SETTINGS_UNAVAILABLE',
        message: 'Your account settings are temporarily unavailable.',
        errors: [],
      },
    });

    expect(repository.findUserSettings).not.toHaveBeenCalled();
  });

  it('reports settings as unavailable when the settings row cannot be found', async () => {
    repository.findById.mockResolvedValue(activeUser);
    repository.findUserSettings.mockResolvedValue(null);

    await expect(service.getMySettings(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'SETTINGS_UNAVAILABLE',
        message: 'Your account settings are temporarily unavailable.',
        errors: [],
      },
    });
  });

  it('updates the notification preference and returns the authoritative projection', async () => {
    repository.updateInAppNotificationsPreference.mockResolvedValue({
      kind: 'UPDATED',
      settings: {
        ...settings,
        inAppNotificationsEnabled: false,
      },
    });

    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: false,
      }),
    ).resolves.toEqual({
      languageCode: 'en',
      inAppNotificationsEnabled: false,
      permissions: {
        canUpdateNotificationPreference: true,
      },
    });

    expect(repository.updateInAppNotificationsPreference).toHaveBeenCalledWith(
      userId,
      false,
    );
  });

  it('rejects a settings update when the backend permission check forbids it', async () => {
    repository.updateInAppNotificationsPreference.mockResolvedValue({
      kind: 'FORBIDDEN',
    });

    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: false,
      }),
    ).rejects.toMatchObject({
      status: 403,
      response: {
        code: 'SETTINGS_UPDATE_FORBIDDEN',
        message: 'You are not allowed to update this preference.',
        errors: [],
      },
    });
  });

  it('reports settings as unavailable when the settings update cannot be completed', async () => {
    repository.updateInAppNotificationsPreference.mockResolvedValue({
      kind: 'UNAVAILABLE',
    });

    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: false,
      }),
    ).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'SETTINGS_UNAVAILABLE',
        message: 'Your account settings are temporarily unavailable.',
        errors: [],
      },
    });
  });

  it('returns the authoritative settings projection for an unchanged assignment', async () => {
    repository.updateInAppNotificationsPreference.mockResolvedValue({
      kind: 'UNCHANGED',
      settings,
    });

    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: true,
      }),
    ).resolves.toEqual({
      languageCode: 'en',
      inAppNotificationsEnabled: true,
      permissions: {
        canUpdateNotificationPreference: true,
      },
    });
  });

  it('rejects unsupported settings fields before persistence', async () => {
    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: true,
        languageCode: 'en',
      }),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_SETTINGS_UPDATE',
      },
    });

    expect(
      repository.updateInAppNotificationsPreference,
    ).not.toHaveBeenCalled();
  });

  it('rejects a non-boolean notification preference with settings validation code', async () => {
    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: 'false',
      }),
    ).rejects.toMatchObject({
      status: 422,
      response: {
        code: 'SETTINGS_VALIDATION_FAILED',
      },
    });

    expect(
      repository.updateInAppNotificationsPreference,
    ).not.toHaveBeenCalled();
  });

  it('maps settings read infrastructure failure to SETTINGS_UNAVAILABLE', async () => {
    repository.findById.mockRejectedValue(new Error('synthetic read failure'));

    await expect(service.getMySettings(userId)).rejects.toMatchObject({
      status: 503,
      response: {
        code: 'SETTINGS_UNAVAILABLE',
      },
    });
  });

  it('maps unexpected settings mutation failure to SETTINGS_UPDATE_FAILED', async () => {
    repository.updateInAppNotificationsPreference.mockRejectedValue(
      new Error('synthetic mutation failure'),
    );

    await expect(
      service.updateMySettings(userId, {
        inAppNotificationsEnabled: false,
      }),
    ).rejects.toMatchObject({
      status: 500,
      response: {
        code: 'SETTINGS_UPDATE_FAILED',
      },
    });
  });

  it('returns card null when no mock payment card exists', async () => {
    repository.findMockPaymentCard.mockResolvedValue(null);

    await expect(service.getMyMockPaymentCard(userId)).resolves.toEqual({
      card: null,
    });
  });

  it('returns the safe mock payment card projection', async () => {
    repository.findMockPaymentCard.mockResolvedValue(card);

    await expect(service.getMyMockPaymentCard(userId)).resolves.toEqual({
      card: {
        mockCardId: card.id,
        status: 'ACTIVE',
        last4: '0042',
        expiryMonth: card.expiryMonth,
        expiryYear: card.expiryYear,
        createdAt: card.createdAt,
      },
    });
  });

  it('creates backend-generated mock card values without accepting card data from the caller', async () => {
    repository.createMockPaymentCard.mockResolvedValue({
      kind: 'CREATED',
      card,
    });

    const currentYear = new Date().getUTCFullYear();

    await expect(service.createMyMockPaymentCard(userId)).resolves.toEqual({
      card: {
        mockCardId: card.id,
        status: 'ACTIVE',
        last4: '0042',
        expiryMonth: card.expiryMonth,
        expiryYear: card.expiryYear,
        createdAt: card.createdAt,
      },
    });

    expect(repository.createMockPaymentCard).toHaveBeenCalledTimes(1);

    const input = repository.createMockPaymentCard.mock.calls[0][0];

    expect(input.userId).toBe(userId);
    expect(input.last4).toMatch(/^[0-9]{4}$/);
    expect(input.expiryMonth).toBeGreaterThanOrEqual(1);
    expect(input.expiryMonth).toBeLessThanOrEqual(12);
    expect(input.expiryYear).toBe(currentYear + 3);
  });

  it('rejects creation when a mock payment card already exists', async () => {
    repository.createMockPaymentCard.mockResolvedValue({
      kind: 'ALREADY_EXISTS',
    });

    await expect(service.createMyMockPaymentCard(userId)).rejects.toMatchObject(
      {
        status: 409,
        response: {
          code: 'MOCK_PAYMENT_CARD_ALREADY_EXISTS',
          message: 'A mock card already exists.',
          errors: [],
        },
      },
    );
  });

  it('reports mock card creation as unavailable when the user cannot be resolved', async () => {
    repository.createMockPaymentCard.mockResolvedValue({
      kind: 'UNAVAILABLE',
    });

    await expect(service.createMyMockPaymentCard(userId)).rejects.toMatchObject(
      {
        status: 503,
        response: {
          code: 'MOCK_PAYMENT_CARD_UNAVAILABLE',
          message: 'Mock payment card information is temporarily unavailable.',
          errors: [],
        },
      },
    );
  });

  it('removes the current mock payment card', async () => {
    repository.removeMockPaymentCard.mockResolvedValue({
      kind: 'REMOVED',
      mockCardId: card.id,
    });

    await expect(service.removeMyMockPaymentCard(userId)).resolves.toEqual({
      mockCardId: card.id,
    });
  });

  it('rejects removal when the mock payment card was already removed', async () => {
    repository.removeMockPaymentCard.mockResolvedValue({
      kind: 'ALREADY_REMOVED',
    });

    await expect(service.removeMyMockPaymentCard(userId)).rejects.toMatchObject(
      {
        status: 409,
        response: {
          code: 'MOCK_PAYMENT_CARD_ALREADY_REMOVED',
          message: 'Mock card was already removed.',
          errors: [],
        },
      },
    );
  });

  it('reports mock card removal as unavailable when the user cannot be resolved', async () => {
    repository.removeMockPaymentCard.mockResolvedValue({
      kind: 'UNAVAILABLE',
    });

    await expect(service.removeMyMockPaymentCard(userId)).rejects.toMatchObject(
      {
        status: 503,
        response: {
          code: 'MOCK_PAYMENT_CARD_UNAVAILABLE',
          message: 'Mock payment card information is temporarily unavailable.',
          errors: [],
        },
      },
    );
  });
});
