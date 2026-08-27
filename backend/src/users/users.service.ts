import { randomInt } from 'node:crypto';

import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';

import { UpdateSettingsDto } from './dto/update-settings.dto';
import { UsersRepository } from './users.repository';

@Injectable()
export class UsersService {
  constructor(private readonly usersRepository: UsersRepository) {}

  async getMyProfile(userId: string) {
    const user = await this.usersRepository.findById(userId);

    if (!user) {
      throw new NotFoundException({
        code: 'USER_NOT_FOUND',
        message: 'The user profile could not be found.',
        errors: [],
      });
    }

    return {
      id: user.id,
      fullName: user.fullName,
      username: user.username,
      mobileNumber: user.mobileNumber,
      email: user.email,
      role: user.role,
      status: user.status,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
    };
  }

  async getMySettings(userId: string) {
    const user = await this.usersRepository.findById(userId);

    if (!user) {
      throw this.settingsUnavailableException();
    }

    const settings = await this.usersRepository.findUserSettings(userId);

    if (!settings) {
      throw this.settingsUnavailableException();
    }

    return this.buildSettingsProjection(
      settings.inAppNotificationsEnabled,
      user.status === 'ACTIVE',
    );
  }

  async updateMySettings(userId: string, dto: UpdateSettingsDto) {
    const result =
      await this.usersRepository.updateInAppNotificationsPreference(
        userId,
        dto.inAppNotificationsEnabled,
      );

    if (result.kind === 'FORBIDDEN') {
      throw new ForbiddenException({
        code: 'SETTINGS_UPDATE_FORBIDDEN',
        message: 'You are not allowed to update this preference.',
        errors: [],
      });
    }

    if (result.kind === 'UNAVAILABLE') {
      throw this.settingsUnavailableException();
    }

    return this.buildSettingsProjection(
      result.settings.inAppNotificationsEnabled,
      true,
    );
  }

  async getMyMockPaymentCard(userId: string) {
    const card = await this.usersRepository.findMockPaymentCard(userId);

    return {
      card: card ? this.buildMockPaymentCardProjection(card) : null,
    };
  }

  async createMyMockPaymentCard(userId: string) {
    const createdAt = new Date();

    const result = await this.usersRepository.createMockPaymentCard({
      userId,
      last4: randomInt(0, 10_000).toString().padStart(4, '0'),
      expiryMonth: createdAt.getUTCMonth() + 1,
      expiryYear: createdAt.getUTCFullYear() + 3,
    });

    if (result.kind === 'ALREADY_EXISTS') {
      throw new ConflictException({
        code: 'MOCK_PAYMENT_CARD_ALREADY_EXISTS',
        message: 'A mock card already exists.',
        errors: [],
      });
    }

    if (result.kind === 'UNAVAILABLE') {
      throw new ServiceUnavailableException({
        code: 'MOCK_PAYMENT_CARD_UNAVAILABLE',
        message: 'Mock payment card information is temporarily unavailable.',
        errors: [],
      });
    }

    return {
      card: this.buildMockPaymentCardProjection(result.card),
    };
  }

  async removeMyMockPaymentCard(userId: string) {
    const result = await this.usersRepository.removeMockPaymentCard(userId);

    if (result.kind === 'ALREADY_REMOVED') {
      throw new ConflictException({
        code: 'MOCK_PAYMENT_CARD_ALREADY_REMOVED',
        message: 'Mock card was already removed.',
        errors: [],
      });
    }

    if (result.kind === 'UNAVAILABLE') {
      throw new ServiceUnavailableException({
        code: 'MOCK_PAYMENT_CARD_UNAVAILABLE',
        message: 'Mock payment card information is temporarily unavailable.',
        errors: [],
      });
    }

    return {
      mockCardId: result.mockCardId,
    };
  }

  private buildSettingsProjection(
    inAppNotificationsEnabled: boolean,
    canUpdateNotificationPreference: boolean,
  ) {
    return {
      languageCode: 'en',
      inAppNotificationsEnabled,
      permissions: {
        canUpdateNotificationPreference,
      },
    };
  }

  private buildMockPaymentCardProjection(card: {
    id: string;
    status: string;
    last4: string;
    expiryMonth: number;
    expiryYear: number;
    createdAt: Date;
  }) {
    return {
      mockCardId: card.id,
      status: card.status,
      last4: card.last4.trim(),
      expiryMonth: card.expiryMonth,
      expiryYear: card.expiryYear,
      createdAt: card.createdAt,
    };
  }

  private settingsUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'SETTINGS_UNAVAILABLE',
      message: 'Your account settings are temporarily unavailable.',
      errors: [],
    });
  }
}
