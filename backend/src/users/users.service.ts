import { randomInt } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  InternalServerErrorException,
  NotFoundException,
  ServiceUnavailableException,
  UnprocessableEntityException,
} from '@nestjs/common';

import { WalletService } from '../wallet/wallet.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UpdateSettingsDto } from './dto/update-settings.dto';
import {
  ProfileIdentityRecord,
  UserProfileRepository,
} from './user-profile.repository';
import { UsersRepository } from './users.repository';

type ProfileProjectionMode = 'READ' | 'UPDATE';

interface ProfileValidationError {
  field: string;
  message: string;
}

@Injectable()
export class UsersService {
  constructor(
    private readonly usersRepository: UsersRepository,
    private readonly userProfileRepository: UserProfileRepository,
    private readonly walletService: WalletService,
  ) {}

  async getMyProfile(userId: string) {
    let user: Awaited<ReturnType<UsersRepository['findById']>>;

    try {
      user = await this.usersRepository.findById(userId);
    } catch {
      throw this.profileUnavailableException();
    }

    if (!user) {
      throw new NotFoundException({
        code: 'USER_NOT_FOUND',
        message: 'The user profile could not be found.',
        errors: [],
      });
    }

    if (user.status !== 'ACTIVE') {
      throw this.profileAccessForbiddenException();
    }

    return this.buildProfileProjection(user, 'READ');
  }

  async updateMyProfile(userId: string, rawBody: unknown) {
    const dto = this.parseProfileUpdate(rawBody);

    let result: Awaited<ReturnType<UserProfileRepository['updateIdentity']>>;

    try {
      result = await this.userProfileRepository.updateIdentity({
        userId,
        fullName: dto.fullName,
        username: dto.username,
      });
    } catch {
      throw this.profileUpdateFailedException();
    }

    if (result.kind === 'USERNAME_TAKEN') {
      throw new ConflictException({
        code: 'USERNAME_TAKEN',
        message: 'That username is already in use.',
        errors: [
          {
            field: 'username',
            message: 'That username is already in use.',
          },
        ],
      });
    }

    if (result.kind === 'FORBIDDEN') {
      throw this.profileUpdateForbiddenException();
    }

    if (result.kind === 'UNAVAILABLE') {
      throw this.profileUpdateFailedException();
    }

    return this.buildProfileProjection(result.user, 'UPDATE');
  }

  async getMySettings(userId: string) {
    let user: Awaited<ReturnType<UsersRepository['findById']>>;
    let settings: Awaited<ReturnType<UsersRepository['findUserSettings']>>;

    try {
      user = await this.usersRepository.findById(userId);

      if (!user) {
        throw this.settingsUnavailableException();
      }

      settings = await this.usersRepository.findUserSettings(userId);
    } catch (error) {
      if (error instanceof ServiceUnavailableException) {
        throw error;
      }

      throw this.settingsUnavailableException();
    }

    if (!settings) {
      throw this.settingsUnavailableException();
    }

    return this.buildSettingsProjection(
      settings.inAppNotificationsEnabled,
      user.status === 'ACTIVE',
    );
  }

  async updateMySettings(userId: string, rawBody: unknown) {
    const dto = this.parseSettingsUpdate(rawBody);

    let result: Awaited<
      ReturnType<UsersRepository['updateInAppNotificationsPreference']>
    >;

    try {
      result = await this.usersRepository.updateInAppNotificationsPreference(
        userId,
        dto.inAppNotificationsEnabled,
      );
    } catch {
      throw this.settingsUpdateFailedException();
    }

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

  private async buildProfileProjection(
    user: ProfileIdentityRecord,
    mode: ProfileProjectionMode,
  ) {
    if (user.status !== 'ACTIVE') {
      if (mode === 'UPDATE') {
        throw this.profileUpdateForbiddenException();
      }

      throw this.profileAccessForbiddenException();
    }

    try {
      const [participation, wallet] = await Promise.all([
        this.userProfileRepository.getParticipationCounts(user.id),
        this.walletService.getWalletSummary(user.id),
      ]);

      return {
        userId: user.id,
        fullName: user.fullName.trim(),
        username: user.username.trim(),

        summary: {
          jam3eteCount: participation.jam3eteCount,
          rentalContractsCount: participation.rentalContractsCount,
          walletBalance: wallet.lifetime.totalBalance,
          currencyCode: wallet.currencyCode,
        },

        permissions: {
          canEditProfile: true,
          canManageMockCard: wallet.permissions.canManageMockCard,
          canOpenSettings: true,
        },
      };
    } catch (error) {
      if (error instanceof ForbiddenException) {
        if (mode === 'UPDATE') {
          throw this.profileUpdateForbiddenException();
        }

        throw this.profileAccessForbiddenException();
      }

      if (mode === 'UPDATE') {
        throw this.profileUpdateFailedException();
      }

      throw this.profileUnavailableException();
    }
  }

  private parseProfileUpdate(rawBody: unknown): UpdateProfileDto {
    if (
      typeof rawBody !== 'object' ||
      rawBody === null ||
      Array.isArray(rawBody)
    ) {
      throw this.invalidProfileUpdateException();
    }

    const body = rawBody as Record<string, unknown>;
    const keys = Object.keys(body);

    const hasFullName = Object.prototype.hasOwnProperty.call(body, 'fullName');

    const hasUsername = Object.prototype.hasOwnProperty.call(body, 'username');

    const containsUnsupportedField = keys.some(
      (key) => key !== 'fullName' && key !== 'username',
    );

    if (
      keys.length !== 2 ||
      !hasFullName ||
      !hasUsername ||
      containsUnsupportedField
    ) {
      throw this.invalidProfileUpdateException();
    }

    const errors: ProfileValidationError[] = [];

    let fullName = '';
    let username = '';

    if (typeof body.fullName !== 'string') {
      errors.push({
        field: 'fullName',
        message: 'Full name must be a string.',
      });
    } else {
      fullName = body.fullName.trim().replace(/\s+/g, ' ');

      if (fullName.length < 2 || fullName.length > 80) {
        errors.push({
          field: 'fullName',
          message: 'Full name must be between 2 and 80 characters.',
        });
      }
    }

    if (typeof body.username !== 'string') {
      errors.push({
        field: 'username',
        message: 'Username must be a string.',
      });
    } else {
      username = body.username.trim().toLowerCase();

      if (username.startsWith('@')) {
        username = username.substring(1);
      }

      if (
        username.length < 3 ||
        username.length > 30 ||
        !/^[a-z0-9._]+$/.test(username)
      ) {
        errors.push({
          field: 'username',
          message:
            'Username must be 3 to 30 characters using only lowercase letters, numbers, periods, or underscores.',
        });
      }
    }

    if (errors.length > 0) {
      throw this.profileValidationFailedException(errors);
    }

    return {
      fullName,
      username,
    };
  }

  private parseSettingsUpdate(rawBody: unknown): UpdateSettingsDto {
    if (
      typeof rawBody !== 'object' ||
      rawBody === null ||
      Array.isArray(rawBody)
    ) {
      throw this.invalidSettingsUpdateException();
    }

    const body = rawBody as Record<string, unknown>;
    const keys = Object.keys(body);

    const hasPreference = Object.prototype.hasOwnProperty.call(
      body,
      'inAppNotificationsEnabled',
    );

    if (
      keys.length !== 1 ||
      !hasPreference ||
      keys[0] !== 'inAppNotificationsEnabled'
    ) {
      throw this.invalidSettingsUpdateException();
    }

    if (typeof body.inAppNotificationsEnabled !== 'boolean') {
      throw this.settingsValidationFailedException();
    }

    return {
      inAppNotificationsEnabled: body.inAppNotificationsEnabled,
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

  private invalidProfileUpdateException(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_PROFILE_UPDATE',
      message: 'The profile update request is invalid.',
      errors: [],
    });
  }

  private profileValidationFailedException(
    errors: ProfileValidationError[],
  ): UnprocessableEntityException {
    return new UnprocessableEntityException({
      code: 'PROFILE_VALIDATION_FAILED',
      message: 'One or more profile fields are invalid.',
      errors,
    });
  }

  private profileUpdateForbiddenException(): ForbiddenException {
    return new ForbiddenException({
      code: 'PROFILE_UPDATE_FORBIDDEN',
      message: 'You are not allowed to edit this profile.',
      errors: [],
    });
  }

  private profileUpdateFailedException(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'PROFILE_UPDATE_FAILED',
      message: 'The profile could not be updated.',
      errors: [],
    });
  }

  private profileAccessForbiddenException(): ForbiddenException {
    return new ForbiddenException({
      code: 'PROFILE_ACCESS_FORBIDDEN',
      message: 'You are not allowed to access this profile.',
      errors: [],
    });
  }

  private profileUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'PROFILE_UNAVAILABLE',
      message: 'Profile information is temporarily unavailable.',
      errors: [],
    });
  }

  private invalidSettingsUpdateException(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_SETTINGS_UPDATE',
      message: 'The settings update request is invalid.',
      errors: [],
    });
  }

  private settingsValidationFailedException(): UnprocessableEntityException {
    return new UnprocessableEntityException({
      code: 'SETTINGS_VALIDATION_FAILED',
      message: 'One or more settings values are invalid.',
      errors: [
        {
          field: 'inAppNotificationsEnabled',
          message: 'In-app notifications preference must be a boolean.',
        },
      ],
    });
  }

  private settingsUpdateFailedException(): InternalServerErrorException {
    return new InternalServerErrorException({
      code: 'SETTINGS_UPDATE_FAILED',
      message: 'The settings could not be updated.',
      errors: [],
    });
  }

  private settingsUnavailableException(): ServiceUnavailableException {
    return new ServiceUnavailableException({
      code: 'SETTINGS_UNAVAILABLE',
      message: 'Your account settings are temporarily unavailable.',
      errors: [],
    });
  }
}
