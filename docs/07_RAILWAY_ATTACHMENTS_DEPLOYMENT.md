# Railway deployment — rental contract attachments

## What runs automatically

`backend/railway.toml`:

```toml
[deploy]
preDeployCommand = ["npm run railway:predeploy"]
startCommand = "npm run railway:start"
```

`npm run railway:predeploy` =
`node scripts/require-deploy-database-url.js && prisma migrate deploy`

- Runs in a separate container from the app image, **before** the new
  version starts, with the service variables (Railway's `DATABASE_URL`).
- The guard script runs before dotenv, so only a real environment
  `DATABASE_URL` is accepted (never a local `.env`). It also refuses a
  missing/invalid URL and a localhost database when running on Railway.
- A non-zero exit stops the deployment; the previous version keeps
  running. Volumes are **not** mounted during pre-deploy (not needed).
- `prisma` is a runtime dependency so the CLI exists in the deploy image.

## Migration `20261128175453_rental_contract_attachments`

Purely additive: one new table, its indexes, foreign keys from the new
table to existing tables, and CHECK constraints on the new table. No
`DROP`, `RENAME`, `ALTER COLUMN`, `UPDATE` or `DELETE`, and no change to
any existing table. Verified by applying it to a copy of the previous
schema with seeded data (all row counts unchanged; re-run is a no-op) and
by `prisma migrate diff` (no drift).

## Storage: Railway Volume + local driver

| Setting | Value |
| --- | --- |
| Volume mount path (service settings) | `/data` |
| `ATTACHMENT_STORAGE_DRIVER` | `local` |
| `ATTACHMENT_STORAGE_LOCAL_DIR` | `/data/attachments` |

- The directory is created on startup/first write if missing.
- In production the backend **refuses** (503 on attachment endpoints,
  error in deploy logs) a relative directory, a missing volume
  (`RAILWAY_VOLUME_MOUNT_PATH` absent on Railway), or a directory outside
  the volume mount path, because those would write to the ephemeral
  container filesystem.
- Startup log on success:
  `Attachment storage ready (local): /data/attachments`
  On failure: `Attachment storage is NOT ready: <reason>` (the rest of the
  API keeps running).

## Railway volume constraints

- One volume per service; replicas cannot be used with volumes.
- Each redeploy of a service with a volume has a short downtime (Railway
  never mounts one volume into two deployments at once).
- Volumes are mounted as root. If the app image ever runs as a non-root
  user, set `RAILWAY_RUN_UID=0`.
- Plan size limits apply (Hobby 5 GB, Pro 50 GB); images are ≤ 5 MB each.
- Back up the volume (Railway volume backups) together with the database:
  attachment rows reference files on the volume.
