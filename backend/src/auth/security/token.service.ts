import { createHash } from 'node:crypto';

import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';

type AuthUserRole = 'USER' | 'ADMIN';

interface TokenUser {
  id: string;
  role: AuthUserRole;
}

interface AccessTokenPayload {
  sub: string;
  role: AuthUserRole;
  type: 'access';
}

interface RefreshTokenPayload {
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

  hashRefreshToken(refreshToken: string): string {
    return createHash('sha256').update(refreshToken).digest('hex');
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
