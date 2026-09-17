import 'dotenv/config';

import { defineConfig } from 'prisma/config';

const databaseUrl =
  process.env.DATABASE_URL ??
  'postgresql://prisma:prisma@127.0.0.1:5432/prisma_generate?schema=public';

export default defineConfig({
  schema: 'prisma/schema.prisma',

  migrations: {
    path: 'prisma/migrations',
  },

  datasource: {
    url: databaseUrl,

    ...(process.env.SHADOW_DATABASE_URL
      ? {
          shadowDatabaseUrl: process.env.SHADOW_DATABASE_URL,
        }
      : {}),
  },
});