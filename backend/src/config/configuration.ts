import {
  APP_NAME,
  DEFAULT_CORS_ORIGINS,
  DEFAULT_PORT,
} from '../common/constants/app.constants';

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

export default () => ({
  app: {
    name: APP_NAME,
    environment: process.env.NODE_ENV ?? 'development',
    port: Number.parseInt(process.env.PORT ?? DEFAULT_PORT.toString(), 10),
  },

  cors: {
    origins: resolveCorsOrigins(process.env.CORS_ORIGINS),
  },
});
