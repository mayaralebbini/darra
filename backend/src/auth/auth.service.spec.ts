import { createHash, randomUUID } from 'node:crypto';

import { BadRequestException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { Test } from '@nestjs/testing';

import { UsersRepository } from '../users/users.repository';
import { AuthService } from './auth.service';
import { PasswordService } from './security/password.service';
import { TokenService } from './security/token.service';

type RecoveryContext = NonNullable<
  Awaited<ReturnType<UsersRepository['findPasswordRecoveryContext']>>
>;

describe('AuthService batch 4', () => {
  let service: AuthService;
  let config: ConfigService;
  let tokens: TokenService;
  let repository: jest.Mocked<
    Pick<
      UsersRepository,
      | 'acceptTerms'
      | 'findAuthenticationUser'
      | 'createPasswordRecoveryContext'
      | 'findPasswordRecoveryContext'
      | 'resetPassword'
    >
  >;
  let passwords: jest.Mocked<Pick<PasswordService, 'hashPassword'>>;

  const userId = randomUUID();
  const validContext = (): RecoveryContext => ({
    userId,
    consumedAt: null,
    expiresAt: new Date(Date.now() + 60_000),
  });
  const resetDto = {
    recoveryContext: 'synthetic-opaque-context',
    newPassword: 'NewPassword123',
    confirmPassword: 'NewPassword123',
  };

  beforeEach(async () => {
    repository = {
      acceptTerms: jest.fn(),
      findAuthenticationUser: jest.fn(),
      createPasswordRecoveryContext: jest.fn(),
      findPasswordRecoveryContext: jest.fn(),
      resetPassword: jest.fn(),
    };
    passwords = { hashPassword: jest.fn() };
    config = new ConfigService({
      terms: { currentVersion: '2.0' },
      passwordRecovery: { ttlSeconds: 600 },
    });
    tokens = new TokenService(new JwtService(), config);

    const module = await Test.createTestingModule({
      providers: [
        AuthService,
        { provide: UsersRepository, useValue: repository },
        { provide: PasswordService, useValue: passwords },
        { provide: TokenService, useValue: tokens },
        { provide: ConfigService, useValue: config },
      ],
    }).compile();

    service = module.get(AuthService);
  });

  it('rejects a non-current terms version before writing', async () => {
    await expect(
      service.acceptTerms(userId, { termsVersion: '1.0' }),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'TERMS_VERSION_MISMATCH',
        message: 'The current Terms and Conditions must be accepted.',
        errors: [],
      },
    });
    expect(repository.acceptTerms).not.toHaveBeenCalled();
  });

  it('returns the stored acceptance time on repeat acceptance', async () => {
    const acceptance = {
      id: randomUUID(),
      termsVersion: '2.0',
      acceptedAt: new Date(),
    };
    repository.acceptTerms.mockResolvedValue(acceptance);

    const first = await service.acceptTerms(userId, { termsVersion: '2.0' });
    const second = await service.acceptTerms(userId, { termsVersion: '2.0' });

    expect(first).toEqual({
      termsVersion: '2.0',
      acceptedAt: acceptance.acceptedAt,
      requiresTermsAcceptance: false,
    });
    expect(second).toEqual(first);
    expect(repository.acceptTerms).toHaveBeenCalledWith(userId, '2.0');
  });

  it.each([true, false])(
    'returns the same opaque contract with only a hash passed to storage (known=%p)',
    async (known) => {
      repository.findAuthenticationUser.mockResolvedValue(
        known
          ? {
              id: userId,
              fullName: 'Synthetic User',
              username: 'synthetic_user',
              email: 'synthetic@example.test',
              mobileNumber: '+999123456789',
              passwordHash: 'synthetic-password-hash',
              role: 'USER',
              status: 'ACTIVE',
            }
          : null,
      );
      const startedAt = Date.now();
      const result = await service.forgotPassword({
        identifier: ' SYNTHETIC@EXAMPLE.TEST ',
      });

      expect(Object.keys(result).sort()).toEqual([
        'expiresAt',
        'recoveryContext',
      ]);
      expect(result.recoveryContext).toMatch(/^[A-Za-z0-9_-]{43}$/);
      expect(result.expiresAt.getTime()).toBeGreaterThanOrEqual(
        startedAt + 600_000,
      );
      expect(result.expiresAt.getTime()).toBeLessThanOrEqual(
        Date.now() + 600_000,
      );
      const tokenHash = createHash('sha256')
        .update(result.recoveryContext)
        .digest('hex');
      expect(tokenHash).toMatch(/^[a-f0-9]{64}$/);
      expect(repository.createPasswordRecoveryContext).toHaveBeenCalledWith({
        userId: known ? userId : null,
        tokenHash,
        expiresAt: result.expiresAt,
      });
      expect(repository.findAuthenticationUser).toHaveBeenCalledWith(
        ' SYNTHETIC@EXAMPLE.TEST ',
      );
    },
  );

  it('defaults recovery expiry to 900 seconds and generates distinct contexts', async () => {
    // set(undefined) writes the string "undefined" to process.env, not an absent value.
    jest.spyOn(config, 'get').mockReturnValue(undefined);
    repository.findAuthenticationUser.mockResolvedValue(null);
    const startedAt = Date.now();

    const first = await service.forgotPassword({
      identifier: 'unknown@example.test',
    });
    const second = await service.forgotPassword({
      identifier: 'unknown@example.test',
    });

    expect(first.recoveryContext).not.toBe(second.recoveryContext);
    expect(first.expiresAt.getTime()).toBeGreaterThanOrEqual(
      startedAt + 900_000,
    );
    expect(first.expiresAt.getTime()).toBeLessThanOrEqual(Date.now() + 900_000);
  });

  it('rejects password confirmation mismatch before looking up a context', async () => {
    await expect(
      service.resetPassword({
        ...resetDto,
        confirmPassword: 'DifferentPassword123',
      }),
    ).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'PASSWORD_CONFIRMATION_MISMATCH',
        message: 'The passwords do not match.',
        errors: [],
      },
    });
    expect(repository.findPasswordRecoveryContext).not.toHaveBeenCalled();
    expect(passwords.hashPassword).not.toHaveBeenCalled();
  });

  it.each<{ name: string; context: () => RecoveryContext | null }>([
    { name: 'missing', context: () => null },
    {
      name: 'unknown-user',
      context: () => ({ ...validContext(), userId: null }),
    },
    {
      name: 'expired',
      context: () => ({ ...validContext(), expiresAt: new Date(0) }),
    },
    {
      name: 'consumed',
      context: () => ({ ...validContext(), consumedAt: new Date() }),
    },
  ])('rejects a $name context with the same error', async ({ context }) => {
    repository.findPasswordRecoveryContext.mockResolvedValue(context());

    await expect(service.resetPassword(resetDto)).rejects.toMatchObject({
      status: 400,
      response: {
        code: 'INVALID_RECOVERY_CONTEXT',
        message: 'The password recovery context is invalid or expired.',
        errors: [],
      },
    });
    expect(repository.findPasswordRecoveryContext).toHaveBeenCalledWith(
      createHash('sha256').update(resetDto.recoveryContext).digest('hex'),
    );
    expect(passwords.hashPassword).not.toHaveBeenCalled();
    expect(repository.resetPassword).not.toHaveBeenCalled();
  });

  it('delegates hashing and atomic reset without passing the raw context', async () => {
    repository.findPasswordRecoveryContext.mockResolvedValue(validContext());
    passwords.hashPassword.mockResolvedValue('synthetic-bcrypt-hash');
    repository.resetPassword.mockResolvedValue(true);

    await expect(service.resetPassword(resetDto)).resolves.toEqual({
      passwordReset: true,
    });
    expect(passwords.hashPassword).toHaveBeenCalledWith(resetDto.newPassword);
    expect(repository.resetPassword).toHaveBeenCalledWith(
      tokens.hashRecoveryContext(resetDto.recoveryContext),
      userId,
      'synthetic-bcrypt-hash',
    );
  });

  it('rejects a context consumed concurrently after the initial lookup', async () => {
    repository.findPasswordRecoveryContext.mockResolvedValue(validContext());
    passwords.hashPassword.mockResolvedValue('synthetic-bcrypt-hash');
    repository.resetPassword.mockResolvedValue(false);

    await expect(service.resetPassword(resetDto)).rejects.toMatchObject({
      status: 400,
      response: { code: 'INVALID_RECOVERY_CONTEXT' },
    });
  });

  it('preserves PasswordService byte-safety errors without writing', async () => {
    repository.findPasswordRecoveryContext.mockResolvedValue(validContext());
    passwords.hashPassword.mockRejectedValue(
      new BadRequestException({ code: 'PASSWORD_TOO_LONG' }),
    );

    await expect(service.resetPassword(resetDto)).rejects.toMatchObject({
      response: { code: 'PASSWORD_TOO_LONG' },
    });
    expect(repository.resetPassword).not.toHaveBeenCalled();
  });
});
