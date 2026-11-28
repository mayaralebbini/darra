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

  storage: {
    /*
     * Private attachment storage. 'local' (default outside production)
     * or 's3' for any S3-compatible private bucket. In production the
     * local driver requires an explicit persistent directory.
     */
    driver: process.env.ATTACHMENT_STORAGE_DRIVER?.trim() ?? '',
    localDirectory: process.env.ATTACHMENT_STORAGE_LOCAL_DIR?.trim() ?? '',

    /*
     * Injected by Railway when a volume is attached to the service; used
     * to refuse a production directory outside the persistent volume.
     */
    volumeMountPath: process.env.RAILWAY_VOLUME_MOUNT_PATH?.trim() ?? '',
    onRailway: Boolean(
      process.env.RAILWAY_ENVIRONMENT_NAME ?? process.env.RAILWAY_PROJECT_ID,
    ),

    s3: {
      bucket: process.env.ATTACHMENT_S3_BUCKET?.trim() ?? '',
      region: process.env.ATTACHMENT_S3_REGION?.trim() ?? '',
      endpoint: process.env.ATTACHMENT_S3_ENDPOINT?.trim() ?? '',
      accessKeyId: process.env.ATTACHMENT_S3_ACCESS_KEY_ID?.trim() ?? '',
      secretAccessKey:
        process.env.ATTACHMENT_S3_SECRET_ACCESS_KEY?.trim() ?? '',
      forcePathStyle: process.env.ATTACHMENT_S3_FORCE_PATH_STYLE === 'true',
      keyPrefix: process.env.ATTACHMENT_S3_KEY_PREFIX?.trim() ?? '',
    },
  },
});
