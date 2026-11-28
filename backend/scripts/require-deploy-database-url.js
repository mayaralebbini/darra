/*
 * Pre-deploy guard for `prisma migrate deploy` on Railway.
 *
 * Runs BEFORE dotenv is loaded, so it only accepts a DATABASE_URL that
 * comes from the real process environment (Railway service variables),
 * never from a local .env file. prisma.config.ts falls back to a
 * placeholder URL when DATABASE_URL is missing, so fail loudly here
 * instead. On Railway, a localhost database is also rejected.
 *
 * Prints no part of the connection string.
 */

const value = process.env.DATABASE_URL?.trim() ?? '';

if (value.length === 0) {
  console.error(
    '[predeploy] DATABASE_URL is not set in the service environment. Refusing to run migrations.',
  );
  process.exit(1);
}

let url;

try {
  url = new URL(value);
} catch {
  console.error('[predeploy] DATABASE_URL is not a valid URL.');
  process.exit(1);
}

if (url.protocol !== 'postgresql:' && url.protocol !== 'postgres:') {
  console.error('[predeploy] DATABASE_URL must be a PostgreSQL URL.');
  process.exit(1);
}

const onRailway = Boolean(
  process.env.RAILWAY_ENVIRONMENT_NAME ?? process.env.RAILWAY_PROJECT_ID,
);

const localHosts = new Set(['localhost', '127.0.0.1', '::1', '[::1]']);

if (onRailway && localHosts.has(url.hostname)) {
  console.error(
    '[predeploy] DATABASE_URL points at a local database on Railway. Refusing to run migrations.',
  );
  process.exit(1);
}

console.log(
  `[predeploy] Running migrations against database "${url.pathname.slice(1)}"${
    onRailway
      ? ` (Railway environment: ${process.env.RAILWAY_ENVIRONMENT_NAME ?? 'unknown'})`
      : ''
  }.`,
);
