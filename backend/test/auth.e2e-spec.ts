import { createHash, randomBytes, randomUUID } from 'node:crypto';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { PasswordService } from '../src/auth/security/password.service';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';
import { UsersRepository } from '../src/users/users.repository';

jest.setTimeout(30_000);

interface SuccessEnvelope<T> {
  success: boolean;
  code: string;
  message: string;
  data: T;
}

interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

interface AuthData {
  user: { id: string };
  tokens: AuthTokens;
  requiresTermsAcceptance: boolean;
}

interface RecoveryData {
  recoveryContext: string;
  expiresAt: string;
}

interface TermsData {
  termsVersion: string;
  acceptedAt: string;
  requiresTermsAcceptance: boolean;
}

interface TestAccount {
  id: string;
  email: string;
  mobileNumber: string;
  tokens: AuthTokens;
}

describe('DARRA authentication batch 4 (e2e)', () => {
  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let passwords: PasswordService;
  let repository: UsersRepository;
  let recoveryTtlSeconds: number;

  const termsVersion = `batch4-${randomUUID().slice(0, 8)}`;
  const originalPassword = 'OldPassword123';
  const newPassword = 'NewPassword123';
  const createdEmails: string[] = [];
  const createdContextHashes: string[] = [];
  const hashContext = (raw: string): string =>
    createHash('sha256').update(raw).digest('hex');

  beforeAll(async () => {
    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();
    app = module.createNestApplication();

    const config = app.get(ConfigService);
    // Only this application instance uses these synthetic settings; no .env edits.
    config.set('jwt.accessSecret', randomBytes(32).toString('hex'));
    config.set('jwt.refreshSecret', randomBytes(32).toString('hex'));
    config.set('jwt.accessTtlSeconds', 3600);
    config.set('jwt.refreshTtlSeconds', 3600);
    config.set('jwt.rememberMeRefreshTtlSeconds', 7200);
    config.set('terms.currentVersion', termsVersion);
    recoveryTtlSeconds = config.getOrThrow<number>(
      'passwordRecovery.ttlSeconds',
    );

    configureApplication(app, config);
    await app.init();

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];
    prisma = app.get(PrismaService);
    passwords = app.get(PasswordService);
    repository = app.get(UsersRepository);
  }, 30_000);

  afterAll(async () => {
    try {
      if (prisma) {
        await prisma.$transaction(async (transaction) => {
          const users = await transaction.user.findMany({
            where: { email: { in: createdEmails } },
            select: { id: true },
          });
          const userIds = users.map((user) => user.id);
          const contexts = await transaction.passwordRecoveryContext.findMany({
            where: {
              OR: [
                { userId: { in: userIds } },
                { tokenHash: { in: createdContextHashes } },
              ],
            },
            select: { id: true },
          });
          const contextIds = contexts.map((context) => context.id);

          await transaction.auditEvent.deleteMany({
            where: {
              OR: [
                { actorUserId: { in: userIds } },
                {
                  entityType: 'PasswordRecoveryContext',
                  entityId: { in: contextIds },
                },
              ],
            },
          });
          await transaction.passwordRecoveryContext.deleteMany({
            where: { id: { in: contextIds } },
          });
          await transaction.authSession.deleteMany({
            where: { userId: { in: userIds } },
          });
          await transaction.termsAcceptance.deleteMany({
            where: { userId: { in: userIds } },
          });
          await transaction.userSettings.deleteMany({
            where: { userId: { in: userIds } },
          });

          await transaction.mockPaymentCard.deleteMany({
            where: { userId: { in: userIds } },
          });

          await transaction.user.deleteMany({ where: { id: { in: userIds } } });
        });

        expect(
          await prisma.user.count({ where: { email: { in: createdEmails } } }),
        ).toBe(0);
        expect(
          await prisma.passwordRecoveryContext.count({
            where: { tokenHash: { in: createdContextHashes } },
          }),
        ).toBe(0);
      }
    } finally {
      if (app) {
        await app.close();
      }
    }
  }, 30_000);

  async function createAccount(): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `batch4-${suffix}@example.test`;
    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);
    const mobileNumber = `+999${mobileDigits}`;
    createdEmails.push(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName: 'Batch Four Synthetic User',
        username: `batch4_${suffix.slice(0, 20)}`,
        email,
        mobileNumber,
        password: originalPassword,
        confirmPassword: originalPassword,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);
    const body = response.body as SuccessEnvelope<AuthData>;
    expect(body.code).toBe('ACCOUNT_CREATED');
    expect(body.data.requiresTermsAcceptance).toBe(false);
    return {
      id: body.data.user.id,
      email,
      mobileNumber,
      tokens: body.data.tokens,
    };
  }

  async function login(
    account: TestAccount,
    password = originalPassword,
    rememberMe = false,
  ): Promise<AuthData> {
    const response = await request(httpServer)
      .post('/api/auth/login')
      .send({ identifier: account.email, password, rememberMe })
      .expect(200);
    const body = response.body as SuccessEnvelope<AuthData>;
    expect(body.code).toBe('LOGIN_SUCCESS');
    return body.data;
  }

  function expectError(
    response: Response,
    code: string,
    message?: string,
  ): void {
    expect(response.status).toBe(
      code === 'INVALID_ACCESS_TOKEN' ||
        code === 'INVALID_REFRESH_TOKEN' ||
        code === 'AUTHENTICATION_REQUIRED' ||
        code === 'INVALID_CREDENTIALS'
        ? 401
        : 400,
    );
    expect(response.body).toEqual({
      success: false,
      code,
      message: message ?? (expect.any(String) as unknown),
      errors: [],
    });
  }

  function expectInvalidContext(response: Response): void {
    expectError(
      response,
      'INVALID_RECOVERY_CONTEXT',
      'The password recovery context is invalid or expired.',
    );
  }

  async function forgot(identifier: string): Promise<RecoveryData> {
    const startedAt = Date.now();
    const response = await request(httpServer)
      .post('/api/auth/forgot-password')
      .send({ identifier });
    const body = response.body as SuccessEnvelope<RecoveryData>;
    if (typeof body.data?.recoveryContext === 'string') {
      createdContextHashes.push(hashContext(body.data.recoveryContext));
    }
    expect(response.status).toBe(200);
    expect(body).toEqual({
      success: true,
      code: 'PASSWORD_RECOVERY_CONTEXT_CREATED',
      message: 'Password recovery context created for the training flow.',
      data: {
        recoveryContext: expect.stringMatching(
          /^[A-Za-z0-9_-]{43}$/,
        ) as unknown,
        expiresAt: expect.any(String) as unknown,
      },
    });
    const expiresAt = Date.parse(body.data.expiresAt);
    expect(expiresAt).toBeGreaterThanOrEqual(
      startedAt + recoveryTtlSeconds * 1000,
    );
    expect(expiresAt).toBeLessThanOrEqual(
      Date.now() + recoveryTtlSeconds * 1000,
    );
    return body.data;
  }

  function reset(raw: string, password = newPassword) {
    return request(httpServer).post('/api/auth/reset-password').send({
      recoveryContext: raw,
      newPassword: password,
      confirmPassword: password,
    });
  }

  function getContext(raw: string) {
    return prisma.passwordRecoveryContext.findUniqueOrThrow({
      where: { tokenHash: hashContext(raw) },
    });
  }

  async function seedAdditionalContext(userId: string): Promise<string> {
    // Simulate an already-existing active context to verify reset invalidation.
    const raw = randomBytes(32).toString('base64url');
    const tokenHash = hashContext(raw);
    createdContextHashes.push(tokenHash);
    await prisma.passwordRecoveryContext.create({
      data: { userId, tokenHash, expiresAt: new Date(Date.now() + 60_000) },
    });
    return raw;
  }

  it('protects terms acceptance with the existing session-aware guard', async () => {
    const missing = await request(httpServer)
      .post('/api/auth/terms/accept')
      .send({ termsVersion });
    expectError(missing, 'AUTHENTICATION_REQUIRED');
    const invalid = await request(httpServer)
      .post('/api/auth/terms/accept')
      .set('Authorization', 'Bearer synthetic-invalid-token')
      .send({ termsVersion });
    expectError(invalid, 'INVALID_ACCESS_TOKEN');
  });

  it('rejects the wrong terms version without an acceptance or audit', async () => {
    const account = await createAccount();
    const response = await request(httpServer)
      .post('/api/auth/terms/accept')
      .set('Authorization', `Bearer ${account.tokens.accessToken}`)
      .send({ termsVersion: 'wrong-version' });
    expectError(
      response,
      'TERMS_VERSION_MISMATCH',
      'The current Terms and Conditions must be accepted.',
    );
    expect(
      await prisma.termsAcceptance.count({
        where: { userId: account.id, termsVersion: 'wrong-version' },
      }),
    ).toBe(0);
    expect(
      await prisma.auditEvent.count({
        where: { actorUserId: account.id, action: 'TERMS_ACCEPTED' },
      }),
    ).toBe(0);
  });

  it('accepts current terms after login, including concurrent and repeated acceptance, with one audit', async () => {
    const account = await createAccount();
    await prisma.termsAcceptance.deleteMany({
      where: { userId: account.id, termsVersion },
    });
    const beforeAcceptance = await login(account);
    expect(beforeAcceptance.requiresTermsAcceptance).toBe(true);

    const accept = () =>
      request(httpServer)
        .post('/api/auth/terms/accept')
        .set('Authorization', `Bearer ${beforeAcceptance.tokens.accessToken}`)
        .send({ termsVersion })
        .expect(200);
    const responses = await Promise.all([accept(), accept()]);
    responses.push(await accept());
    const body = responses[0].body as SuccessEnvelope<TermsData>;
    expect(body).toEqual({
      success: true,
      code: 'TERMS_ACCEPTED',
      message: 'Terms and Conditions accepted successfully.',
      data: {
        termsVersion,
        acceptedAt: expect.any(String) as unknown,
        requiresTermsAcceptance: false,
      },
    });
    for (const response of responses) {
      expect(response.body).toEqual(body);
    }
    const acceptances = await prisma.termsAcceptance.findMany({
      where: { userId: account.id, termsVersion },
    });
    expect(acceptances).toHaveLength(1);
    expect(acceptances[0].source).toBe('LOGIN_ONBOARDING');
    expect(acceptances[0].acceptedAt.toISOString()).toBe(body.data.acceptedAt);
    const audits = await prisma.auditEvent.findMany({
      where: { actorUserId: account.id, action: 'TERMS_ACCEPTED' },
    });
    expect(audits).toHaveLength(1);
    expect(audits[0]).toMatchObject({
      actorType: 'USER',
      actorUserId: account.id,
      entityType: 'TermsAcceptance',
      entityId: acceptances[0].id,
    });
    expect((await login(account)).requiresTermsAcceptance).toBe(false);
  }, 30_000);

  it('preserves an existing registration acceptance without a new audit', async () => {
    const account = await createAccount();
    const acceptance = await prisma.termsAcceptance.findUniqueOrThrow({
      where: { userId_termsVersion: { userId: account.id, termsVersion } },
    });
    const response = await request(httpServer)
      .post('/api/auth/terms/accept')
      .set('Authorization', `Bearer ${account.tokens.accessToken}`)
      .send({ termsVersion })
      .expect(200);
    const body = response.body as SuccessEnvelope<TermsData>;
    expect(body.data.acceptedAt).toBe(acceptance.acceptedAt.toISOString());
    expect(
      await prisma.termsAcceptance.findUniqueOrThrow({
        where: { id: acceptance.id },
      }),
    ).toEqual(acceptance);
    expect(
      await prisma.auditEvent.count({
        where: { actorUserId: account.id, action: 'TERMS_ACCEPTED' },
      }),
    ).toBe(0);
  });

  it.each(['email', 'mobile'])(
    'normalizes a known %s and persists only a SHA-256 context hash',
    async (kind) => {
      const account = await createAccount();
      const identifier =
        kind === 'email'
          ? `  ${account.email.toUpperCase()}  `
          : ` ${account.mobileNumber.slice(0, 4)} ${account.mobileNumber.slice(4, 8)}-${account.mobileNumber.slice(8)} `;
      const data = await forgot(identifier);
      const stored = await getContext(data.recoveryContext);
      expect(stored.userId).toBe(account.id);
      expect(stored.tokenHash).toBe(hashContext(data.recoveryContext));
      expect(stored.tokenHash).toMatch(/^[a-f0-9]{64}$/);
      expect(Object.values(stored)).not.toContain(data.recoveryContext);
      expect(
        await prisma.passwordRecoveryContext.count({
          where: { tokenHash: data.recoveryContext },
        }),
      ).toBe(0);
      expect(stored.expiresAt.toISOString()).toBe(data.expiresAt);
      const audits = await prisma.auditEvent.findMany({
        where: { entityType: 'PasswordRecoveryContext', entityId: stored.id },
      });
      expect(audits).toHaveLength(1);
      expect(audits[0]).toMatchObject({
        actorType: 'USER',
        actorUserId: account.id,
        action: 'PASSWORD_RECOVERY_REQUESTED',
        metadata: null,
      });
    },
  );

  it('returns the identical success contract for an unknown identifier without a user audit', async () => {
    const data = await forgot(`unknown-${randomUUID()}@example.test`);
    const stored = await getContext(data.recoveryContext);
    expect(stored.userId).toBeNull();
    expect(stored.tokenHash).toMatch(/^[a-f0-9]{64}$/);
    expect(Object.values(stored)).not.toContain(data.recoveryContext);
    expect(
      await prisma.auditEvent.count({
        where: { entityType: 'PasswordRecoveryContext', entityId: stored.id },
      }),
    ).toBe(0);
    expectInvalidContext(await reset(data.recoveryContext));
  });

  it('invalidates the previous active recovery context before issuing a newer one', async () => {
    const account = await createAccount();
    const first = await forgot(account.email);
    const second = await forgot(account.mobileNumber);
    expect(first.recoveryContext).not.toBe(second.recoveryContext);
    expect((await getContext(first.recoveryContext)).consumedAt).not.toBeNull();
    expect((await getContext(second.recoveryContext)).consumedAt).toBeNull();
    expect(
      await prisma.passwordRecoveryContext.count({
        where: {
          userId: account.id,
          consumedAt: null,
          expiresAt: { gt: new Date() },
        },
      }),
    ).toBe(1);
    expectInvalidContext(await reset(first.recoveryContext));
  });

  it('leaves only one usable context when recovery requests race', async () => {
    const account = await createAccount();
    const results = await Promise.all([
      forgot(account.email),
      forgot(account.email),
    ]);
    const contexts = await prisma.passwordRecoveryContext.findMany({
      where: { userId: account.id },
    });
    expect(contexts).toHaveLength(2);
    expect(
      contexts.filter((context) => context.consumedAt === null),
    ).toHaveLength(1);
    const superseded = results.find((result) =>
      contexts.some(
        (context) =>
          context.tokenHash === hashContext(result.recoveryContext) &&
          context.consumedAt !== null,
      ),
    );
    expect(superseded).toBeDefined();
    expectInvalidContext(await reset(superseded!.recoveryContext));
  });

  it('rejects confirmation mismatch without consuming the context', async () => {
    const account = await createAccount();
    const data = await forgot(account.email);
    const response = await request(httpServer)
      .post('/api/auth/reset-password')
      .send({
        recoveryContext: data.recoveryContext,
        newPassword,
        confirmPassword: 'DifferentPassword123',
      });
    expectError(
      response,
      'PASSWORD_CONFIRMATION_MISMATCH',
      'The passwords do not match.',
    );
    expect((await getContext(data.recoveryContext)).consumedAt).toBeNull();
    expect(
      await prisma.auditEvent.count({
        where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
      }),
    ).toBe(0);
  });

  it('rejects a fake recovery context with the generic error', async () => {
    expectInvalidContext(await reset(randomBytes(32).toString('base64url')));
  });

  it.each(['expired', 'consumed'])(
    'rejects a %s context without changing passwords or sessions',
    async (state) => {
      const account = await createAccount();
      const data = await forgot(account.email);
      const before = await prisma.user.findUniqueOrThrow({
        where: { id: account.id },
      });
      const now = Date.now();

      await prisma.passwordRecoveryContext.update({
        where: { tokenHash: hashContext(data.recoveryContext) },
        data:
          state === 'expired'
            ? {
                issuedAt: new Date(now - 30 * 60_000),
                expiresAt: new Date(now - 15 * 60_000),
              }
            : { consumedAt: new Date() },
      });
      expectInvalidContext(await reset(data.recoveryContext));
      const after = await prisma.user.findUniqueOrThrow({
        where: { id: account.id },
      });
      expect(after.passwordHash).toBe(before.passwordHash);
      expect(
        await prisma.authSession.count({
          where: { userId: account.id, revokedAt: { not: null } },
        }),
      ).toBe(0);
      expect(
        await prisma.auditEvent.count({
          where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
        }),
      ).toBe(0);
    },
  );

  it('retains bcrypt byte safety for multibyte passwords', async () => {
    const account = await createAccount();
    const data = await forgot(account.email);
    const multibytePassword = `Ab1${'é'.repeat(35)}`;
    expectError(
      await reset(data.recoveryContext, multibytePassword),
      'PASSWORD_TOO_LONG',
      'The password is too long.',
    );
    expect((await getContext(data.recoveryContext)).consumedAt).toBeNull();
  });

  it('resets the password, invalidates all old tokens and contexts, and preserves other users', async () => {
    const account = await createAccount();
    const other = await createAccount();
    const secondSession = await login(account, originalPassword, true);
    const oldTokens = [account.tokens, secondSession.tokens];
    for (const tokens of oldTokens) {
      await request(httpServer)
        .get('/api/users/me/profile')
        .set('Authorization', `Bearer ${tokens.accessToken}`)
        .expect(200);
    }
    const sessionsBefore = await prisma.authSession.findMany({
      where: { userId: account.id },
    });
    expect(sessionsBefore).toHaveLength(2);
    const data = await forgot(account.email);
    const additionalRaw = await seedAdditionalContext(account.id);
    const otherContext = await forgot(other.email);

    const response = await reset(data.recoveryContext);
    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      success: true,
      code: 'PASSWORD_RESET_SUCCESS',
      message: 'Your password has been reset successfully.',
      data: { passwordReset: true },
    });

    const user = await prisma.user.findUniqueOrThrow({
      where: { id: account.id },
    });
    expect(user.passwordHash).toMatch(/^\$2[aby]\$/);
    expect(
      await passwords.verifyPassword(originalPassword, user.passwordHash),
    ).toBe(false);
    expect(await passwords.verifyPassword(newPassword, user.passwordHash)).toBe(
      true,
    );
    const consumed = await getContext(data.recoveryContext);
    expect(consumed.consumedAt).not.toBeNull();
    expect((await getContext(additionalRaw)).consumedAt).toEqual(
      consumed.consumedAt,
    );
    const sessionsAfter = await prisma.authSession.findMany({
      where: { id: { in: sessionsBefore.map((session) => session.id) } },
    });
    for (const session of sessionsAfter) {
      expect(session.revokedAt).toEqual(consumed.consumedAt);
      expect(session.lastUsedAt).toEqual(consumed.consumedAt);
    }
    const audits = await prisma.auditEvent.findMany({
      where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
    });
    expect(audits).toHaveLength(1);
    expect(audits[0]).toMatchObject({
      actorType: 'USER',
      actorUserId: account.id,
      entityType: 'User',
      entityId: account.id,
    });
    for (const tokens of oldTokens) {
      expectError(
        await request(httpServer)
          .get('/api/users/me/profile')
          .set('Authorization', `Bearer ${tokens.accessToken}`),
        'INVALID_ACCESS_TOKEN',
      );
      expectError(
        await request(httpServer)
          .post('/api/auth/refresh')
          .send({ refreshToken: tokens.refreshToken }),
        'INVALID_REFRESH_TOKEN',
      );
    }
    expectInvalidContext(await reset(data.recoveryContext));
    expectInvalidContext(await reset(additionalRaw));
    expectError(
      await request(httpServer)
        .post('/api/auth/login')
        .send({ identifier: account.email, password: originalPassword }),
      'INVALID_CREDENTIALS',
    );
    const freshLogin = await login(account, newPassword);
    expect(freshLogin.requiresTermsAcceptance).toBe(false);
    await request(httpServer)
      .get('/api/users/me/profile')
      .set('Authorization', `Bearer ${freshLogin.tokens.accessToken}`)
      .expect(200);
    await request(httpServer)
      .get('/api/users/me/profile')
      .set('Authorization', `Bearer ${other.tokens.accessToken}`)
      .expect(200);
    expect(
      (await getContext(otherContext.recoveryContext)).consumedAt,
    ).toBeNull();
    expect(
      await prisma.auditEvent.count({
        where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
      }),
    ).toBe(1);

    const refreshed = await request(httpServer)
      .post('/api/auth/refresh')
      .send({ refreshToken: freshLogin.tokens.refreshToken })
      .expect(200);
    const refreshedBody = refreshed.body as SuccessEnvelope<{
      tokens: AuthTokens;
    }>;
    expect(refreshedBody.code).toBe('TOKEN_REFRESHED');
    await request(httpServer)
      .post('/api/auth/logout')
      .send({ refreshToken: refreshedBody.data.tokens.refreshToken })
      .expect(200);
    expectError(
      await request(httpServer)
        .get('/api/users/me/profile')
        .set(
          'Authorization',
          `Bearer ${refreshedBody.data.tokens.accessToken}`,
        ),
      'INVALID_ACCESS_TOKEN',
    );
    expectError(
      await request(httpServer)
        .post('/api/auth/refresh')
        .send({ refreshToken: refreshedBody.data.tokens.refreshToken }),
      'INVALID_REFRESH_TOKEN',
    );
  }, 30_000);

  it.each(['same', 'different'])(
    'permits only one successful concurrent reset using %s contexts',
    async (kind) => {
      const account = await createAccount();
      const first = await forgot(account.email);
      const secondRaw =
        kind === 'same'
          ? first.recoveryContext
          : await seedAdditionalContext(account.id);
      const candidatePasswords = [
        'ConcurrentPassword123',
        'ConcurrentPassword456',
      ];
      const responses = await Promise.all([
        reset(first.recoveryContext, candidatePasswords[0]),
        reset(secondRaw, candidatePasswords[1]),
      ]);
      expect(responses.map((response) => response.status).sort()).toEqual([
        200, 400,
      ]);
      const loser = responses.find((response) => response.status === 400);
      expectInvalidContext(loser!);
      const winnerIndex = responses.findIndex(
        (response) => response.status === 200,
      );
      const stored = await prisma.user.findUniqueOrThrow({
        where: { id: account.id },
      });
      expect(
        await passwords.verifyPassword(
          candidatePasswords[winnerIndex],
          stored.passwordHash,
        ),
      ).toBe(true);
      expect(
        await passwords.verifyPassword(
          candidatePasswords[1 - winnerIndex],
          stored.passwordHash,
        ),
      ).toBe(false);
      expect(
        await prisma.auditEvent.count({
          where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
        }),
      ).toBe(1);
      expectInvalidContext(await reset(first.recoveryContext));
      expectInvalidContext(await reset(secondRaw));
    },
    30_000,
  );

  it('rolls back context consumption when a later password write fails', async () => {
    const account = await createAccount();
    const data = await forgot(account.email);
    const before = await prisma.user.findUniqueOrThrow({
      where: { id: account.id },
    });

    // Exceed the existing varchar(255) bound to fail after conditional consumption.
    await expect(
      repository.resetPassword(
        hashContext(data.recoveryContext),
        account.id,
        'x'.repeat(256),
      ),
    ).rejects.toThrow();

    expect((await getContext(data.recoveryContext)).consumedAt).toBeNull();
    expect(
      (await prisma.user.findUniqueOrThrow({ where: { id: account.id } }))
        .passwordHash,
    ).toBe(before.passwordHash);
    expect(
      await prisma.authSession.count({
        where: { userId: account.id, revokedAt: { not: null } },
      }),
    ).toBe(0);
    expect(
      await prisma.auditEvent.count({
        where: { actorUserId: account.id, action: 'PASSWORD_RESET' },
      }),
    ).toBe(0);
    expect((await reset(data.recoveryContext)).status).toBe(200);
  }, 30_000);
});
