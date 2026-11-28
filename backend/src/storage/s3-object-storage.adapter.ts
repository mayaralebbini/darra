import {
  DeleteObjectCommand,
  GetObjectCommand,
  NoSuchKey,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3';

import {
  assertSafeStorageKey,
  ObjectNotFoundError,
  ObjectStorageAdapter,
} from './object-storage.types';

export interface S3ObjectStorageOptions {
  bucket: string;
  region: string;
  endpoint?: string;
  accessKeyId: string;
  secretAccessKey: string;
  forcePathStyle: boolean;
  keyPrefix?: string;
}

/**
 * Private S3-compatible adapter (AWS S3, Railway buckets, Cloudflare R2,
 * MinIO...). Objects are written without any public ACL; the bucket
 * itself must be private. Credentials are read from configuration only
 * and are never returned or logged.
 */
export class S3ObjectStorageAdapter implements ObjectStorageAdapter {
  readonly driver = 's3' as const;

  constructor(
    private readonly options: S3ObjectStorageOptions,
    private readonly client: Pick<S3Client, 'send'> = new S3Client({
      region: options.region,
      endpoint: options.endpoint,
      forcePathStyle: options.forcePathStyle,
      credentials: {
        accessKeyId: options.accessKeyId,
        secretAccessKey: options.secretAccessKey,
      },
    }),
  ) {}

  async putObject(key: string, body: Buffer, contentType: string) {
    await this.client.send(
      new PutObjectCommand({
        Bucket: this.options.bucket,
        Key: this.objectKey(key),
        Body: body,
        ContentType: contentType,
        ContentLength: body.length,
        CacheControl: 'private, no-store',
      }),
    );
  }

  async getObject(key: string): Promise<Buffer> {
    try {
      const result = await this.client.send(
        new GetObjectCommand({
          Bucket: this.options.bucket,
          Key: this.objectKey(key),
        }),
      );

      if (!result.Body) {
        throw new ObjectNotFoundError();
      }

      const bytes = await result.Body.transformToByteArray();

      return Buffer.from(bytes);
    } catch (error) {
      if (
        error instanceof NoSuchKey ||
        (error as { name?: string }).name === 'NoSuchKey'
      ) {
        throw new ObjectNotFoundError();
      }

      throw error;
    }
  }

  async deleteObject(key: string): Promise<void> {
    await this.client.send(
      new DeleteObjectCommand({
        Bucket: this.options.bucket,
        Key: this.objectKey(key),
      }),
    );
  }

  private objectKey(key: string): string {
    assertSafeStorageKey(key);

    const prefix = this.options.keyPrefix?.replace(/^\/+|\/+$/g, '') ?? '';

    return prefix.length > 0 ? `${prefix}/${key}` : key;
  }
}
