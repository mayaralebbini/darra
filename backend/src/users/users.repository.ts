import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface RegistrationIdentity {
  username: string;
  email: string;
  mobileNumber: string;
}

export interface CreateRegisteredUserInput {
  userId: string;
  sessionId: string;
  fullName: string;
  username: string;
  mobileNumber: string;
  email: string;
  passwordHash: string;
  termsVersion: string;
  refreshTokenHash: string;
  sessionExpiresAt: Date;
  mockPaymentCard: {
    last4: string;
    expiryMonth: number;
    expiryYear: number;
  };
}

export interface CreateLoginSessionInput {
  sessionId: string;
  userId: string;
  refreshTokenHash: string;
  rememberMe: boolean;
  expiresAt: Date;
}

export interface CreatePasswordRecoveryContextInput {
  userId: string | null;
  tokenHash: string;
  expiresAt: Date;
}

export interface CreateMockPaymentCardInput {
  userId: string;
  last4: string;
  expiryMonth: number;
  expiryYear: number;
}

@Injectable()
export class UsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  findAuthenticationUser(identifier: string) {
    const normalizedIdentifier = this.normalizeLoginIdentifier(identifier);

    return this.prisma.user.findFirst({
      where: {
        OR: [
          {
            email: normalizedIdentifier,
          },
          {
            mobileNumber: normalizedIdentifier,
          },
        ],
      },
      select: {
        id: true,
        fullName: true,
        username: true,
        mobileNumber: true,
        email: true,
        passwordHash: true,
        role: true,
        status: true,
      },
    });
  }

  findRegistrationConflict(identity: RegistrationIdentity) {
    return this.prisma.user.findFirst({
      where: {
        OR: [
          {
            username: identity.username,
          },
          {
            email: identity.email,
          },
          {
            mobileNumber: identity.mobileNumber,
          },
        ],
      },
      select: {
        username: true,
        email: true,
        mobileNumber: true,
      },
    });
  }

  async createRegisteredUser(input: CreateRegisteredUserInput) {
    return this.prisma.$transaction(async (transaction) => {
      const user = await transaction.user.create({
        data: {
          id: input.userId,
          fullName: input.fullName,
          username: input.username,
          mobileNumber: input.mobileNumber,
          email: input.email,
          passwordHash: input.passwordHash,
        },
        select: {
          id: true,
          fullName: true,
          username: true,
          mobileNumber: true,
          email: true,
          role: true,
          status: true,
          createdAt: true,
        },
      });

      await transaction.termsAcceptance.create({
        data: {
          userId: input.userId,
          termsVersion: input.termsVersion,
          source: 'REGISTRATION',
        },
      });

      await transaction.userSettings.create({
        data: {
          userId: input.userId,
        },
      });

      await transaction.mockPaymentCard.create({
        data: {
          userId: input.userId,
          last4: input.mockPaymentCard.last4,
          expiryMonth: input.mockPaymentCard.expiryMonth,
          expiryYear: input.mockPaymentCard.expiryYear,
        },
      });

      await transaction.authSession.create({
        data: {
          id: input.sessionId,
          userId: input.userId,
          refreshTokenHash: input.refreshTokenHash,
          rememberMe: false,
          expiresAt: input.sessionExpiresAt,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.userId,
          action: 'USER_REGISTERED',
          entityType: 'User',
          entityId: input.userId,
        },
      });

      return user;
    });
  }

  async createLoginSession(input: CreateLoginSessionInput): Promise<void> {
    await this.prisma.$transaction([
      this.prisma.authSession.create({
        data: {
          id: input.sessionId,
          userId: input.userId,
          refreshTokenHash: input.refreshTokenHash,
          rememberMe: input.rememberMe,
          expiresAt: input.expiresAt,
        },
      }),

      this.prisma.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: input.userId,
          action: 'USER_LOGGED_IN',
          entityType: 'User',
          entityId: input.userId,
        },
      }),
    ]);
  }

  async hasTermsAcceptance(
    userId: string,
    termsVersion: string,
  ): Promise<boolean> {
    const acceptance = await this.prisma.termsAcceptance.findUnique({
      where: {
        userId_termsVersion: {
          userId,
          termsVersion,
        },
      },
      select: {
        id: true,
      },
    });

    return acceptance !== null;
  }

  async acceptTerms(userId: string, termsVersion: string) {
    return this.prisma.$transaction(async (transaction) => {
      // ON CONFLICT preserves idempotency even for concurrent acceptances.
      const created = await transaction.termsAcceptance.createMany({
        data: {
          userId,
          termsVersion,
          source: 'LOGIN_ONBOARDING',
        },
        skipDuplicates: true,
      });

      const acceptance = await transaction.termsAcceptance.findUniqueOrThrow({
        where: {
          userId_termsVersion: {
            userId,
            termsVersion,
          },
        },
        select: {
          id: true,
          termsVersion: true,
          acceptedAt: true,
        },
      });

      if (created.count === 1) {
        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: userId,
            action: 'TERMS_ACCEPTED',
            entityType: 'TermsAcceptance',
            entityId: acceptance.id,
          },
        });
      }

      return acceptance;
    });
  }

  async createPasswordRecoveryContext(
    input: CreatePasswordRecoveryContextInput,
  ) {
    return this.prisma.$transaction(async (transaction) => {
      if (input.userId !== null) {
        // Serialize recovery issuance and resets for the same user.
        await transaction.$queryRaw`
          SELECT id
          FROM users
          WHERE id = ${input.userId}::uuid
          FOR NO KEY UPDATE
        `;

        const now = new Date();

        await transaction.passwordRecoveryContext.updateMany({
          where: {
            userId: input.userId,
            consumedAt: null,
            expiresAt: {
              gt: now,
            },
          },
          data: {
            consumedAt: now,
          },
        });
      }

      const context = await transaction.passwordRecoveryContext.create({
        data: {
          userId: input.userId,
          tokenHash: input.tokenHash,
          expiresAt: input.expiresAt,
        },
      });

      if (input.userId !== null) {
        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: input.userId,
            action: 'PASSWORD_RECOVERY_REQUESTED',
            entityType: 'PasswordRecoveryContext',
            entityId: context.id,
          },
        });
      }

      return context;
    });
  }

  findPasswordRecoveryContext(tokenHash: string) {
    return this.prisma.passwordRecoveryContext.findUnique({
      where: {
        tokenHash,
      },
      select: {
        userId: true,
        consumedAt: true,
        expiresAt: true,
      },
    });
  }

  async resetPassword(
    tokenHash: string,
    userId: string,
    passwordHash: string,
  ): Promise<boolean> {
    return this.prisma.$transaction(async (transaction) => {
      // Use the same lock order as issuance before touching recovery contexts.
      await transaction.$queryRaw`
        SELECT id
        FROM users
        WHERE id = ${userId}::uuid
        FOR NO KEY UPDATE
      `;

      const now = new Date();

      const consumed = await transaction.passwordRecoveryContext.updateMany({
        where: {
          tokenHash,
          userId,
          consumedAt: null,
          expiresAt: {
            gt: now,
          },
        },
        data: {
          consumedAt: now,
        },
      });

      // Recheck in the write: a lookup before hashing cannot prevent replay.
      if (consumed.count !== 1) {
        return false;
      }

      await transaction.user.update({
        where: {
          id: userId,
        },
        data: {
          passwordHash,
        },
      });

      await transaction.authSession.updateMany({
        where: {
          userId,
          revokedAt: null,
        },
        data: {
          revokedAt: now,
          lastUsedAt: now,
        },
      });

      await transaction.passwordRecoveryContext.updateMany({
        where: {
          userId,
          consumedAt: null,
          expiresAt: {
            gt: now,
          },
        },
        data: {
          consumedAt: now,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: userId,
          action: 'PASSWORD_RESET',
          entityType: 'User',
          entityId: userId,
        },
      });

      return true;
    });
  }

  findUserSettings(userId: string) {
    return this.prisma.userSettings.findUnique({
      where: {
        userId,
      },
      select: {
        userId: true,
        inAppNotificationsEnabled: true,
        createdAt: true,
        updatedAt: true,
      },
    });
  }

  async updateInAppNotificationsPreference(
    userId: string,
    inAppNotificationsEnabled: boolean,
  ) {
    return this.prisma.$transaction(async (transaction) => {
      const lockedUsers = await transaction.$queryRaw<
        Array<{
          id: string;
          status: string;
        }>
      >`
        SELECT
          id,
          status::text AS status
        FROM users
        WHERE id = ${userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (lockedUsers.length !== 1) {
        return {
          kind: 'UNAVAILABLE' as const,
        };
      }

      if (lockedUsers[0].status !== 'ACTIVE') {
        return {
          kind: 'FORBIDDEN' as const,
        };
      }

      const current = await transaction.userSettings.findUnique({
        where: {
          userId,
        },
        select: {
          userId: true,
          inAppNotificationsEnabled: true,
          createdAt: true,
          updatedAt: true,
        },
      });

      if (!current) {
        return {
          kind: 'UNAVAILABLE' as const,
        };
      }

      if (current.inAppNotificationsEnabled === inAppNotificationsEnabled) {
        return {
          kind: 'UNCHANGED' as const,
          settings: current,
        };
      }

      const settings = await transaction.userSettings.update({
        where: {
          userId,
        },
        data: {
          inAppNotificationsEnabled,
        },
        select: {
          userId: true,
          inAppNotificationsEnabled: true,
          createdAt: true,
          updatedAt: true,
        },
      });

      await transaction.auditEvent.create({
        data: {
          actorType: 'USER',
          actorUserId: userId,
          action: 'USER_SETTINGS_UPDATED',
          entityType: 'UserSettings',
          entityId: userId,
          metadata: {
            changedFields: ['inAppNotificationsEnabled'],
          },
        },
      });

      return {
        kind: 'UPDATED' as const,
        settings,
      };
    });
  }

  findMockPaymentCard(userId: string) {
    return this.prisma.mockPaymentCard.findUnique({
      where: {
        userId,
      },
      select: {
        id: true,
        userId: true,
        status: true,
        last4: true,
        expiryMonth: true,
        expiryYear: true,
        createdAt: true,
      },
    });
  }

  async createMockPaymentCard(input: CreateMockPaymentCardInput) {
    return this.prisma.$transaction(async (transaction) => {
      const lockedUsers = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM users
        WHERE id = ${input.userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (lockedUsers.length !== 1) {
        return {
          kind: 'UNAVAILABLE' as const,
        };
      }

      const existing = await transaction.mockPaymentCard.findUnique({
        where: {
          userId: input.userId,
        },
        select: {
          id: true,
        },
      });

      if (existing) {
        return {
          kind: 'ALREADY_EXISTS' as const,
        };
      }

      const card = await transaction.mockPaymentCard.create({
        data: {
          userId: input.userId,
          last4: input.last4,
          expiryMonth: input.expiryMonth,
          expiryYear: input.expiryYear,
        },
        select: {
          id: true,
          userId: true,
          status: true,
          last4: true,
          expiryMonth: true,
          expiryYear: true,
          createdAt: true,
        },
      });

      return {
        kind: 'CREATED' as const,
        card,
      };
    });
  }

  async removeMockPaymentCard(userId: string) {
    return this.prisma.$transaction(async (transaction) => {
      const lockedUsers = await transaction.$queryRaw<Array<{ id: string }>>`
        SELECT id
        FROM users
        WHERE id = ${userId}::uuid
        FOR NO KEY UPDATE
      `;

      if (lockedUsers.length !== 1) {
        return {
          kind: 'UNAVAILABLE' as const,
        };
      }

      const current = await transaction.mockPaymentCard.findUnique({
        where: {
          userId,
        },
        select: {
          id: true,
        },
      });

      if (!current) {
        return {
          kind: 'ALREADY_REMOVED' as const,
        };
      }

      await transaction.mockPaymentCard.delete({
        where: {
          id: current.id,
        },
      });

      return {
        kind: 'REMOVED' as const,
        mockCardId: current.id,
      };
    });
  }

  findById(userId: string) {
    return this.prisma.user.findUnique({
      where: {
        id: userId,
      },
      select: {
        id: true,
        fullName: true,
        username: true,
        mobileNumber: true,
        email: true,
        role: true,
        status: true,
        deactivatedAt: true,
        createdAt: true,
        updatedAt: true,
      },
    });
  }

  findAuthSession(sessionId: string) {
    return this.prisma.authSession.findUnique({
      where: {
        id: sessionId,
      },
      select: {
        id: true,
        userId: true,
        refreshTokenHash: true,
        rememberMe: true,
        expiresAt: true,
        revokedAt: true,
      },
    });
  }

  async rotateAuthSession(
    sessionId: string,
    userId: string,
    currentRefreshTokenHash: string,
    nextRefreshTokenHash: string,
    nextExpiresAt: Date,
  ): Promise<boolean> {
    const result = await this.prisma.authSession.updateMany({
      where: {
        id: sessionId,
        userId,
        refreshTokenHash: currentRefreshTokenHash,
        revokedAt: null,
        expiresAt: {
          gt: new Date(),
        },
      },
      data: {
        refreshTokenHash: nextRefreshTokenHash,
        expiresAt: nextExpiresAt,
        lastUsedAt: new Date(),
      },
    });

    return result.count === 1;
  }

  async revokeAuthSession(
    sessionId: string,
    userId: string,
    refreshTokenHash: string,
  ): Promise<boolean> {
    const now = new Date();

    const result = await this.prisma.$transaction(async (transaction) => {
      const updateResult = await transaction.authSession.updateMany({
        where: {
          id: sessionId,
          userId,
          refreshTokenHash,
          revokedAt: null,
        },
        data: {
          revokedAt: now,
          lastUsedAt: now,
        },
      });

      if (updateResult.count === 1) {
        await transaction.auditEvent.create({
          data: {
            actorType: 'USER',
            actorUserId: userId,
            action: 'USER_LOGGED_OUT',
            entityType: 'AuthSession',
            entityId: sessionId,
          },
        });
      }

      return updateResult;
    });

    return result.count === 1;
  }

  private normalizeLoginIdentifier(identifier: string): string {
    const trimmed = identifier.trim();

    if (trimmed.includes('@')) {
      return trimmed.toLowerCase();
    }

    return trimmed.replace(/[\s-]+/g, '');
  }
}
