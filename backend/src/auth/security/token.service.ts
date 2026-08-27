import { createHash, randomBytes } from 'node:crypto';

import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';

type AuthUserRole = 'USER' | 'ADMIN';

interface TokenUser {
  id: string;
  role: AuthUserRole;
}

export interface AccessTokenPayload {
  sub: string;
  sessionId: string;
  role: AuthUserRole;
  type: 'access';
}

export interface RefreshTokenPayload {
  sub: string;
  sessionId: string;
  type: 'refresh';
}

export interface IssuedAuthTokens {
  accessToken: string;
  refreshToken: string;
  tokenType: 'Bearer';
  accessTokenExpiresIn: number;
  refreshTokenExpiresAt: Date;
}

@Injectable()
export class TokenService {
  constructor(
    private readonly jwtService: JwtService,
    private readonly configService: ConfigService,
  ) {}

  async issueTokens(
    user: TokenUser,
    sessionId: string,
    rememberMe: boolean,
  ): Promise<IssuedAuthTokens> {
    const accessSecret = this.getRequiredString('jwt.accessSecret');
    const refreshSecret = this.getRequiredString('jwt.refreshSecret');

    const accessTtlSeconds = this.getRequiredNumber('jwt.accessTtlSeconds');

    const refreshTtlSeconds = rememberMe
      ? this.getRequiredNumber('jwt.rememberMeRefreshTtlSeconds')
      : this.getRequiredNumber('jwt.refreshTtlSeconds');

    const accessPayload: AccessTokenPayload = {
      sub: user.id,
      sessionId,
      role: user.role,
      type: 'access',
    };

    const refreshPayload: RefreshTokenPayload = {
      sub: user.id,
      sessionId,
      type: 'refresh',
    };

    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(accessPayload, {
        secret: accessSecret,
        expiresIn: accessTtlSeconds,
      }),
      this.jwtService.signAsync(refreshPayload, {
        secret: refreshSecret,
        expiresIn: refreshTtlSeconds,
      }),
    ]);

    return {
      accessToken,
      refreshToken,
      tokenType: 'Bearer',
      accessTokenExpiresIn: accessTtlSeconds,
      refreshTokenExpiresAt: new Date(Date.now() + refreshTtlSeconds * 1000),
    };
  }

  async verifyAccessToken(accessToken: string): Promise<AccessTokenPayload> {
    try {
      const payload = await this.jwtService.verifyAsync<AccessTokenPayload>(
        accessToken,
        {
          secret: this.getRequiredString('jwt.accessSecret'),
        },
      );

      if (
        payload.type !== 'access' ||
        !payload.sub ||
        !payload.sessionId ||
        (payload.role !== 'USER' && payload.role !== 'ADMIN')
      ) {
        throw this.invalidAccessTokenException();
      }

      return payload;
    } catch {
      throw this.invalidAccessTokenException();
    }
  }

  async verifyRefreshToken(refreshToken: string): Promise<RefreshTokenPayload> {
    try {
      const payload = await this.jwtService.verifyAsync<RefreshTokenPayload>(
        refreshToken,
        {
          secret: this.getRequiredString('jwt.refreshSecret'),
        },
      );

      if (payload.type !== 'refresh' || !payload.sub || !payload.sessionId) {
        throw this.invalidRefreshTokenException();
      }

      return payload;
    } catch {
      throw this.invalidRefreshTokenException();
    }
  }

  hashRefreshToken(refreshToken: string): string {
    return createHash('sha256').update(refreshToken).digest('hex');
  }

  generateRecoveryContext(): string {
    return randomBytes(32).toString('base64url');
  }

  hashRecoveryContext(recoveryContext: string): string {
    return createHash('sha256').update(recoveryContext).digest('hex');
  }

  private invalidAccessTokenException(): UnauthorizedException {
    return new UnauthorizedException({
      code: 'INVALID_ACCESS_TOKEN',
      message: 'The access token is invalid or expired.',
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

  private getRequiredString(key: string): string {
    const value = this.configService.get<string>(key);

    if (!value || value.trim().length === 0) {
      throw new Error(`${key} is required.`);
    }

    return value;
  }

  private getRequiredNumber(key: string): number {
    const value = this.configService.get<number>(key);

    if (!value || value <= 0) {
      throw new Error(`${key} must be a positive number.`);
    }

    return value;
  }
}
