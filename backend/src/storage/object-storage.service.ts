import * as path from 'node:path';

import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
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
  volumeMountPath?: string;
  onRailway?: boolean;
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
export class ObjectStorageService implements OnModuleInit {
  private readonly logger = new Logger(ObjectStorageService.name);

  private adapter: ObjectStorageAdapter | null = null;

  private overrideAdapter: ObjectStorageAdapter | null = null;

  constructor(private readonly config: ConfigService) {}

  /**
   * In production, check storage once at startup so a missing or
   * misconfigured volume is visible in the deploy logs immediately. The
   * API still starts (other modules keep working); attachment endpoints
   * answer 503 until storage is fixed.
   */
  async onModuleInit(): Promise<void> {
    if (this.config.get<string>('app.environment') !== 'production') {
      return;
    }

    try {
      const adapter = this.resolve();

      if (adapter instanceof LocalObjectStorageAdapter) {
        await adapter.verifyWritable();
        this.logger.log(
          `Attachment storage ready (local): ${adapter.rootDirectory}`,
        );
      } else {
        this.logger.log(`Attachment storage ready (${adapter.driver}).`);
      }
    } catch (error) {
      const reason =
        error instanceof ObjectStorageUnavailableError
          ? error.message
          : ((error as NodeJS.ErrnoException).code ?? 'unknown error');

      this.logger.error(`Attachment storage is NOT ready: ${reason}`);
    }
  }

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

    if (environment === 'production') {
      this.assertPersistentProductionDirectory(configuredDirectory, storage);
    }

    this.adapter = new LocalObjectStorageAdapter(
      configuredDirectory.length > 0
        ? configuredDirectory
        : DEFAULT_LOCAL_DIRECTORY,
    );

    this.logger.log('Attachment storage driver: local');

    return this.adapter;
  }

  /**
   * A relative path, or a path outside the attached Railway volume, would
   * land on the container's ephemeral filesystem and lose every upload on
   * the next deploy. Refuse it instead of failing silently later.
   */
  private assertPersistentProductionDirectory(
    directory: string,
    storage: ObjectStorageConfig | undefined,
  ): void {
    if (!path.isAbsolute(directory)) {
      throw new ObjectStorageUnavailableError(
        'ATTACHMENT_STORAGE_LOCAL_DIR must be an absolute path in production.',
      );
    }

    if (!storage?.onRailway) {
      return;
    }

    const mountPath = storage.volumeMountPath?.trim() ?? '';

    if (mountPath.length === 0) {
      throw new ObjectStorageUnavailableError(
        'No Railway volume is attached to this service (RAILWAY_VOLUME_MOUNT_PATH is missing).',
      );
    }

    const mount = path.resolve(mountPath);
    const target = path.resolve(directory);

    if (target !== mount && !target.startsWith(`${mount}${path.sep}`)) {
      throw new ObjectStorageUnavailableError(
        `ATTACHMENT_STORAGE_LOCAL_DIR (${target}) must be inside the Railway volume mount path (${mount}).`,
      );
    }
  }
}
