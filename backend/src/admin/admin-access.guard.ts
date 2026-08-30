import {
  CanActivate,
  ExecutionContext,
  ForbiddenException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';

import { PrismaService } from '../database/prisma.service';

interface AuthenticatedAdminRequest {
  user?: {
    id?: string;
  };
}

@Injectable()
export class AdminAccessGuard implements CanActivate {
  constructor(private readonly prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context
      .switchToHttp()
      .getRequest<AuthenticatedAdminRequest>();

    const userId =
      typeof request.user?.id === 'string' ? request.user.id.trim() : '';

    if (!userId) {
      throw this.adminAccessForbidden();
    }

    let user: {
      role: 'USER' | 'ADMIN';
      status: 'ACTIVE' | 'INACTIVE';
    } | null;

    try {
      user = await this.prisma.user.findUnique({
        where: {
          id: userId,
        },
        select: {
          role: true,
          status: true,
        },
      });
    } catch {
      throw new ServiceUnavailableException({
        code: 'ADMIN_ACCESS_UNAVAILABLE',
        message: 'Administrator access could not be verified.',
        errors: [],
      });
    }

    if (!user || user.role !== 'ADMIN') {
      throw this.adminAccessForbidden();
    }

    if (user.status !== 'ACTIVE') {
      throw new ForbiddenException({
        code: 'ADMIN_ACCOUNT_INACTIVE',
        message: 'This administrator account is inactive.',
        errors: [],
      });
    }

    return true;
  }

  private adminAccessForbidden(): ForbiddenException {
    return new ForbiddenException({
      code: 'ADMIN_ACCESS_FORBIDDEN',
      message: 'This account is not authorized for the Administration Portal.',
      errors: [],
    });
  }
}
