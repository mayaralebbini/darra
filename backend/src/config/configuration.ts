import {
  APP_NAME,
  DEFAULT_CORS_ORIGINS,
  DEFAULT_PORT,
} from '../common/constants/app.constants';

const DEFAULT_ACCESS_TOKEN_TTL_SECONDS = 15 * 60;
const DEFAULT_REFRESH_TOKEN_TTL_SECONDS = 30 * 24 * 60 * 60;
const DEFAULT_REMEMBER_ME_REFRESH_TOKEN_TTL_SECONDS = 90 * 24 * 60 * 60;
const DEFAULT_TERMS_VERSION = '1.0';
const DEFAULT_PASSWORD_RECOVERY_TTL_SECONDS = 900;

function resolveCorsOrigins(value?: string): string[] {
  const origins = (value ?? DEFAULT_CORS_ORIGINS.join(','))
    .split(',')
    .map((origin) => origin.trim())
    .filter((origin) => origin.length > 0);

  if (origins.length === 0) {
    return [...DEFAULT_CORS_ORIGINS];
  }

  return origins;
}

function resolvePositiveInteger(
  value: string | undefined,
  fallback: number,
): number {
  if (!value) {
    return fallback;
  }

  const parsed = Number.parseInt(value, 10);

  if (!Number.isInteger(parsed) || parsed <= 0) {
    return fallback;
  }

  return parsed;
}

export default () => ({
  app: {
    name: APP_NAME,
    environment: process.env.NODE_ENV ?? 'development',
    port: Number.parseInt(process.env.PORT ?? DEFAULT_PORT.toString(), 10),
  },

  cors: {
    origins: resolveCorsOrigins(process.env.CORS_ORIGINS),
  },

  jwt: {
    accessSecret: process.env.JWT_ACCESS_SECRET,
    refreshSecret: process.env.JWT_REFRESH_SECRET,

    accessTtlSeconds: resolvePositiveInteger(
      process.env.JWT_ACCESS_TTL_SECONDS,
      DEFAULT_ACCESS_TOKEN_TTL_SECONDS,
    ),

    refreshTtlSeconds: resolvePositiveInteger(
      process.env.JWT_REFRESH_TTL_SECONDS,
      DEFAULT_REFRESH_TOKEN_TTL_SECONDS,
    ),

    rememberMeRefreshTtlSeconds: resolvePositiveInteger(
      process.env.JWT_REMEMBER_ME_REFRESH_TTL_SECONDS,
      DEFAULT_REMEMBER_ME_REFRESH_TOKEN_TTL_SECONDS,
    ),
  },

  terms: {
    currentVersion: process.env.TERMS_VERSION ?? DEFAULT_TERMS_VERSION,
  },

  passwordRecovery: {
    ttlSeconds: resolvePositiveInteger(
      process.env.PASSWORD_RECOVERY_TTL_SECONDS,
      DEFAULT_PASSWORD_RECOVERY_TTL_SECONDS,
    ),
  },

  rentals: {
    /*
     * Deployment-controlled application share link.
     * Documentation-only example.invalid values are not hard-coded.
     */
    shareAppLink: process.env.RENTALS_SHARE_APP_LINK?.trim() ?? '',
  },
});
