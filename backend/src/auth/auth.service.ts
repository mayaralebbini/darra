import { randomInt, randomUUID } from 'node:crypto';

import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { UsersRepository } from '../users/users.repository';
import { AcceptTermsDto } from './dto/accept-terms.dto';
import { ForgotPasswordDto } from './dto/forgot-password.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { RegisterDto } from './dto/register.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';
import { PasswordService } from './security/password.service';
import { TokenService } from './security/token.service';

@Injectable()
export class AuthService {
  constructor(
    private readonly usersRepository: UsersRepository,
    private readonly passwordService: PasswordService,
    private readonly tokenService: TokenService,
    private readonly configService: ConfigService,
  ) {}

  async register(dto: RegisterDto) {
    if (dto.password !== dto.confirmPassword) {
      throw new BadRequestException({
        code: 'PASSWORD_CONFIRMATION_MISMATCH',
        message: 'The passwords do not match.',
        errors: [],
      });
    }

    const currentTermsVersion = this.getCurrentTermsVersion();

    if (dto.termsVersion !== currentTermsVersion) {
      throw new BadRequestException({
        code: 'TERMS_VERSION_MISMATCH',
        message: 'The current Terms and Conditions must be accepted.',
        errors: [],
      });
    }

    const conflict = await this.usersRepository.findRegistrationConflict({
      username: dto.username,
      email: dto.email,
      mobileNumber: dto.mobileNumber,
    });

    if (conflict) {
      this.throwRegistrationConflict(dto, conflict);
    }

    const passwordHash = await this.passwordService.hashPassword(dto.password);

    const userId = randomUUID();
    const sessionId = randomUUID();

    const mockPaymentCardCreatedAt = new Date();

    const mockPaymentCard = {
      last4: randomInt(0, 10_000).toString().padStart(4, '0'),
      expiryMonth: mockPaymentCardCreatedAt.getUTCMonth() + 1,
      expiryYear: mockPaymentCardCreatedAt.getUTCFullYear() + 3,
    };

    const tokens = await this.tokenService.issueTokens(
      {
        id: userId,
        role: 'USER',
      },
      sessionId,
      false,
    );

    const refreshTokenHash = this.tokenService.hashRefreshToken(
      tokens.refreshToken,
    );

    let user;

    try {
      user = await this.usersRepository.createRegisteredUser({
        userId,
        sessionId,
        fullName: dto.fullName,
        username: dto.username,
        mobileNumber: dto.mobileNumber,
        email: dto.email,
        passwordHash,
        termsVersion: currentTermsVersion,
        refreshTokenHash,
        sessionExpiresAt: tokens.refreshTokenExpiresAt,
        mockPaymentCard,
      });
    } catch (error: unknown) {
      if (this.isPrismaUniqueConstraintError(error)) {
        throw new ConflictException({
          code: 'ACCOUNT_ALREADY_EXISTS',
          message:
            'An account already exists with one of the provided identifiers.',
          errors: [],
        });
      }

      throw error;
    }

    return {
      user,
      requiresTermsAcceptance: false,
      tokens,
    };
  }

  async login(dto: LoginDto) {
    const user = await this.usersRepository.findAuthenticationUser(
      dto.identifier,
    );

    if (!user) {
      throw this.invalidCredentialsException();
    }

    const passwordValid = await this.passwordService.verifyPassword(
      dto.password,
      user.passwordHash,
    );

    if (!passwordValid) {
      throw this.invalidCredentialsException();
    }

    if (user.status !== 'ACTIVE') {
      throw new ForbiddenException({
        code: 'ACCOUNT_INACTIVE',
        message:
          'This account is inactive. Contact the training administrator.',
        errors: [],
      });
    }

    const currentTermsVersion = this.getCurrentTermsVersion();

    const hasCurrentTermsAcceptance =
      await this.usersRepository.hasTermsAcceptance(
        user.id,
        currentTermsVersion,
      );

    const sessionId = randomUUID();

    const tokens = await this.tokenService.issueTokens(
      {
        id: user.id,
        role: user.role,
      },
      sessionId,
      dto.rememberMe,
    );

    await this.usersRepository.createLoginSession({
      sessionId,
      userId: user.id,
      refreshTokenHash: this.tokenService.hashRefreshToken(tokens.refreshToken),
      rememberMe: dto.rememberMe,
      expiresAt: tokens.refreshTokenExpiresAt,
    });

    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        username: user.username,
        mobileNumber: user.mobileNumber,
        email: user.email,
        role: user.role,
        status: user.status,
      },
      requiresTermsAcceptance: !hasCurrentTermsAcceptance,
      termsVersion: currentTermsVersion,
      tokens,
    };
  }

  async refresh(dto: RefreshTokenDto) {
    const payload = await this.tokenService.verifyRefreshToken(
      dto.refreshToken,
    );

    const session = await this.usersRepository.findAuthSession(
      payload.sessionId,
    );

    if (
      !session ||
      session.userId !== payload.sub ||
      session.revokedAt !== null ||
      session.expiresAt <= new Date()
    ) {
      throw this.invalidRefreshTokenException();
    }

    const presentedTokenHash = this.tokenService.hashRefreshToken(
      dto.refreshToken,
    );

    if (session.refreshTokenHash !== presentedTokenHash) {
      throw this.invalidRefreshTokenException();
    }

    const user = await this.usersRepository.findById(payload.sub);

    if (!user || user.status !== 'ACTIVE') {
      throw this.invalidRefreshTokenException();
    }

    const tokens = await this.tokenService.issueTokens(
      {
        id: user.id,
        role: user.role,
      },
      session.id,
      session.rememberMe,
    );

    const rotated = await this.usersRepository.rotateAuthSession(
      session.id,
      user.id,
      presentedTokenHash,
      this.tokenService.hashRefreshToken(tokens.refreshToken),
      tokens.refreshTokenExpiresAt,
    );

    if (!rotated) {
      throw this.invalidRefreshTokenException();
    }

    return {
      tokens,
    };
  }

  async logout(dto: RefreshTokenDto) {
    const payload = await this.tokenService.verifyRefreshToken(
      dto.refreshToken,
    );

    const revoked = await this.usersRepository.revokeAuthSession(
      payload.sessionId,
      payload.sub,
      this.tokenService.hashRefreshToken(dto.refreshToken),
    );

    if (!revoked) {
      throw this.invalidRefreshTokenException();
    }

    return {
      loggedOut: true,
    };
  }

  async acceptTerms(userId: string, dto: AcceptTermsDto) {
    if (dto.termsVersion !== this.getCurrentTermsVersion()) {
      throw new BadRequestException({
        code: 'TERMS_VERSION_MISMATCH',
        message: 'The current Terms and Conditions must be accepted.',
        errors: [],
      });
    }

    const acceptance = await this.usersRepository.acceptTerms(
      userId,
      dto.termsVersion,
    );

    return {
      termsVersion: acceptance.termsVersion,
      acceptedAt: acceptance.acceptedAt,
      requiresTermsAcceptance: false,
    };
  }

  async forgotPassword(dto: ForgotPasswordDto) {
    const user = await this.usersRepository.findAuthenticationUser(
      dto.identifier,
    );
    const recoveryContext = this.tokenService.generateRecoveryContext();
    const ttlSeconds =
      this.configService.get<number>('passwordRecovery.ttlSeconds') ?? 900;
    const expiresAt = new Date(Date.now() + ttlSeconds * 1000);

    await this.usersRepository.createPasswordRecoveryContext({
      userId: user?.id ?? null,
      tokenHash: this.tokenService.hashRecoveryContext(recoveryContext),
      expiresAt,
    });

    return {
      recoveryContext,
      expiresAt,
    };
  }

  async resetPassword(dto: ResetPasswordDto) {
    if (dto.newPassword !== dto.confirmPassword) {
      throw new BadRequestException({
        code: 'PASSWORD_CONFIRMATION_MISMATCH',
        message: 'The passwords do not match.',
        errors: [],
      });
    }

    const tokenHash = this.tokenService.hashRecoveryContext(
      dto.recoveryContext,
    );
    const context =
      await this.usersRepository.findPasswordRecoveryContext(tokenHash);

    if (
      !context ||
      context.userId === null ||
      context.consumedAt !== null ||
      context.expiresAt <= new Date()
    ) {
      throw this.invalidRecoveryContextException();
    }

    const passwordHash = await this.passwordService.hashPassword(
      dto.newPassword,
    );
    const reset = await this.usersRepository.resetPassword(
      tokenHash,
      context.userId,
      passwordHash,
    );

    if (!reset) {
      throw this.invalidRecoveryContextException();
    }

    return {
      passwordReset: true,
    };
  }

  private invalidRecoveryContextException(): BadRequestException {
    return new BadRequestException({
      code: 'INVALID_RECOVERY_CONTEXT',
      message: 'The password recovery context is invalid or expired.',
      errors: [],
    });
  }

  private getCurrentTermsVersion(): string {
    return this.configService.get<string>('terms.currentVersion') ?? '1.0';
  }

  private invalidCredentialsException(): UnauthorizedException {
    return new UnauthorizedException({
      code: 'INVALID_CREDENTIALS',
      message: 'The email/mobile or password is incorrect.',
      errors: [],
    });
  }

  private invalidRefreshTokenException(): UnauthorizedException {
    return new UnauthorizedException({
      code: 'INVALID_REFRESH_TOKEN',
      message: 'The refresh token is invalid or expired.',
      errors: [],
    });
  }

  private throwRegistrationConflict(
    dto: RegisterDto,
    conflict: {
      username: string;
      email: string;
      mobileNumber: string;
    },
  ): never {
    if (conflict.username === dto.username) {
      throw new ConflictException({
        code: 'USERNAME_ALREADY_EXISTS',
        message: 'This username is already in use.',
        errors: [],
      });
    }

    if (conflict.email === dto.email) {
      throw new ConflictException({
        code: 'EMAIL_ALREADY_EXISTS',
        message: 'This email address is already in use.',
        errors: [],
      });
    }

    throw new ConflictException({
      code: 'MOBILE_NUMBER_ALREADY_EXISTS',
      message: 'This mobile number is already in use.',
      errors: [],
    });
  }

  private isPrismaUniqueConstraintError(error: unknown): boolean {
    if (typeof error !== 'object' || error === null) {
      return false;
    }

    if (!('code' in error)) {
      return false;
    }

    return error.code === 'P2002';
  }
}
