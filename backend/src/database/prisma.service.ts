import { Injectable, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { PrismaPg } from '@prisma/adapter-pg';

import { PrismaClient } from '../generated/prisma/client';

/**
 * The pg driver adapter sends and parses timestamptz values as UTC wall-clock
 * strings. When the Postgres server's default TimeZone is not UTC (a local
 * Homebrew install picks the machine's zone, e.g. Asia/Amman), app-written
 * timestamps are stored shifted by the zone offset while DB defaults such as
 * NOW() are not, which breaks createdAt/readAt ordering. Pin every pooled
 * session to UTC, keeping any other `options` already present in the URL.
 */
export function buildPgPoolConfig(connectionString: string): {
  connectionString: string;
  options: string;
} {
  let existingOptions = '';

  try {
    existingOptions =
      new URL(connectionString).searchParams.get('options') ?? '';
  } catch {
    existingOptions = '';
  }

  // Appended last so it wins over any TimeZone set earlier in the options.
  const options = [existingOptions.trim(), '-c TimeZone=UTC']
    .filter(Boolean)
    .join(' ');

  return {
    connectionString,
    options,
  };
}

@Injectable()
export class PrismaService
  extends PrismaClient
  implements OnModuleInit, OnModuleDestroy
{
  constructor(configService: ConfigService) {
    const connectionString = configService.get<string>('DATABASE_URL');

    if (!connectionString) {
      throw new Error('DATABASE_URL is required to initialize Prisma.');
    }

    const adapter = new PrismaPg(buildPgPoolConfig(connectionString));

    super({
      adapter,
    });
  }

  async onModuleInit(): Promise<void> {
    await this.$connect();
  }

  async onModuleDestroy(): Promise<void> {
    await this.$disconnect();
  }

  async isDatabaseHealthy(): Promise<boolean> {
    try {
      await this.$queryRaw`SELECT 1`;
      return true;
    } catch {
      return false;
    }
  }
}
