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
}

export interface CreateLoginSessionInput {
  sessionId: string;
  userId: string;
  refreshTokenHash: string;
  rememberMe: boolean;
  expiresAt: Date;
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
