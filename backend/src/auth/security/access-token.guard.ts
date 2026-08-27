import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { Request } from 'express';

import { PrismaService } from '../../database/prisma.service';
import type { AuthenticatedUser } from '../interfaces/authenticated-user.interface';
import { TokenService } from './token.service';

interface AuthenticatedRequest extends Request {
  user?: AuthenticatedUser;
}

@Injectable()
export class AccessTokenGuard implements CanActivate {
  constructor(
    private readonly tokenService: TokenService,
    private readonly prisma: PrismaService,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();

    const accessToken = this.extractBearerToken(request.headers.authorization);

    const payload = await this.tokenService.verifyAccessToken(accessToken);

    const session = await this.prisma.authSession.findUnique({
      where: {
        id: payload.sessionId,
      },
      select: {
        id: true,
        userId: true,
        revokedAt: true,
        expiresAt: true,
        user: {
          select: {
            role: true,
            status: true,
          },
        },
      },
    });

    if (
      !session ||
      session.userId !== payload.sub ||
      session.revokedAt !== null ||
      session.expiresAt <= new Date() ||
      session.user.status !== 'ACTIVE'
    ) {
      throw this.invalidAccessTokenException();
    }

    request.user = {
      id: session.userId,
      role: session.user.role,
      sessionId: session.id,
    };

    return true;
  }

  private extractBearerToken(authorizationHeader: string | undefined): string {
    if (!authorizationHeader) {
      throw new UnauthorizedException({
        code: 'AUTHENTICATION_REQUIRED',
        message: 'Authentication is required.',
        errors: [],
      });
    }

    const parts = authorizationHeader.trim().split(/\s+/);

    if (
      parts.length !== 2 ||
      parts[0].toLowerCase() !== 'bearer' ||
      !parts[1]
    ) {
      throw new UnauthorizedException({
        code: 'INVALID_AUTHORIZATION_HEADER',
        message: 'A valid Bearer token is required.',
        errors: [],
      });
    }

    return parts[1];
  }

  private invalidAccessTokenException(): UnauthorizedException {
    return new UnauthorizedException({
      code: 'INVALID_ACCESS_TOKEN',
      message: 'The access token is invalid, expired, or no longer active.',
      errors: [],
    });
  }
}
