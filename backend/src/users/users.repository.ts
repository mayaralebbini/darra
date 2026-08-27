import { Injectable } from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

export interface RegistrationIdentity {
  username: string;
  email: string;
  mobileNumber: string;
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

  private normalizeLoginIdentifier(identifier: string): string {
    const trimmed = identifier.trim();

    if (trimmed.includes('@')) {
      return trimmed.toLowerCase();
    }

    return trimmed.replace(/[\s-]+/g, '');
  }
}
