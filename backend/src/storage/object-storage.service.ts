import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { LocalObjectStorageAdapter } from './local-object-storage.adapter';
import {
  ObjectStorageAdapter,
  ObjectStorageUnavailableError,
} from './object-storage.types';
import { S3ObjectStorageAdapter } from './s3-object-storage.adapter';

export interface ObjectStorageConfig {
  driver: string;
  localDirectory: string;
  s3: {
    bucket: string;
    region: string;
    endpoint: string;
    accessKeyId: string;
    secretAccessKey: string;
    forcePathStyle: boolean;
    keyPrefix: string;
  };
}

const DEFAULT_LOCAL_DIRECTORY = '.storage/private';

/**
 * Resolves the configured private storage adapter lazily so that a
 * missing production configuration disables attachment storage with a
 * clear 503 instead of preventing the whole API from starting.
 */
@Injectable()
export class ObjectStorageService {
  private readonly logger = new Logger(ObjectStorageService.name);

  private adapter: ObjectStorageAdapter | null = null;

  private overrideAdapter: ObjectStorageAdapter | null = null;

  constructor(private readonly config: ConfigService) {}

  /** Test hook: replace the resolved adapter. */
  useAdapter(adapter: ObjectStorageAdapter | null): void {
    this.overrideAdapter = adapter;
    this.adapter = null;
  }

  putObject(key: string, body: Buffer, contentType: string): Promise<void> {
    return this.resolve().putObject(key, body, contentType);
  }

  getObject(key: string): Promise<Buffer> {
    return this.resolve().getObject(key);
  }

  deleteObject(key: string): Promise<void> {
    return this.resolve().deleteObject(key);
  }

  isConfigured(): boolean {
    try {
      this.resolve();
      return true;
    } catch {
      return false;
    }
  }

  private resolve(): ObjectStorageAdapter {
    if (this.overrideAdapter) {
      return this.overrideAdapter;
    }

    if (this.adapter) {
      return this.adapter;
    }

    const environment =
      this.config.get<string>('app.environment') ?? 'development';

    const storage = this.config.get<ObjectStorageConfig>('storage');

    const driver = (storage?.driver ?? '').trim().toLowerCase();

    if (driver === 's3') {
      const s3 = storage?.s3;

      if (
        !s3 ||
        s3.bucket.length === 0 ||
        s3.region.length === 0 ||
        s3.accessKeyId.length === 0 ||
        s3.secretAccessKey.length === 0
      ) {
        throw new ObjectStorageUnavailableError(
          'S3 attachment storage is not fully configured.',
        );
      }

      this.adapter = new S3ObjectStorageAdapter({
        bucket: s3.bucket,
        region: s3.region,
        endpoint: s3.endpoint.length > 0 ? s3.endpoint : undefined,
        accessKeyId: s3.accessKeyId,
        secretAccessKey: s3.secretAccessKey,
        forcePathStyle: s3.forcePathStyle,
        keyPrefix: s3.keyPrefix,
      });

      this.logger.log('Attachment storage driver: s3');

      return this.adapter;
    }

    const configuredDirectory = storage?.localDirectory?.trim() ?? '';

    const localAllowed =
      driver === 'local' ||
      (driver.length === 0 && environment !== 'production');

    /*
     * Never fall back to an ephemeral container directory in production.
     * Production may use the local driver only with an explicitly
     * configured (persistent volume) directory.
     */
    if (
      !localAllowed ||
      (environment === 'production' && configuredDirectory.length === 0)
    ) {
      throw new ObjectStorageUnavailableError(
        'Attachment storage is not configured for this environment.',
      );
    }

    this.adapter = new LocalObjectStorageAdapter(
      configuredDirectory.length > 0
        ? configuredDirectory
        : DEFAULT_LOCAL_DIRECTORY,
    );

    this.logger.log('Attachment storage driver: local');

    return this.adapter;
  }
}
