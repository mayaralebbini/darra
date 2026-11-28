import { randomUUID } from 'node:crypto';
import { promises as fs } from 'node:fs';
import * as path from 'node:path';

import {
  assertSafeStorageKey,
  ObjectNotFoundError,
  ObjectStorageAdapter,
} from './object-storage.types';

/**
 * Filesystem adapter for local development and tests. In production it
 * is only acceptable when the directory is a persistent volume (for
 * example a Railway volume mount); the storage service refuses to use it
 * in production unless a directory is configured explicitly.
 */
export class LocalObjectStorageAdapter implements ObjectStorageAdapter {
  readonly driver = 'local' as const;

  private readonly root: string;

  constructor(rootDirectory: string) {
    this.root = path.resolve(rootDirectory);
  }

  get rootDirectory(): string {
    return this.root;
  }

  /**
   * Creates the storage root if missing (e.g. /data/attachments inside a
   * freshly attached volume) and proves it is writable.
   */
  async verifyWritable(): Promise<void> {
    await fs.mkdir(this.root, { recursive: true, mode: 0o700 });

    const probe = path.join(this.root, `.write-probe-${randomUUID()}`);

    try {
      await fs.writeFile(probe, 'ok', { flag: 'wx', mode: 0o600 });
    } finally {
      await fs.rm(probe, { force: true });
    }
  }

  async putObject(key: string, body: Buffer): Promise<void> {
    const target = this.resolve(key);

    await fs.mkdir(path.dirname(target), { recursive: true, mode: 0o700 });

    const temporary = `${target}.${randomUUID()}.partial`;

    try {
      await fs.writeFile(temporary, body, { flag: 'wx', mode: 0o600 });
      await fs.rename(temporary, target);
    } catch (error) {
      await fs.rm(temporary, { force: true });
      throw error;
    }
  }

  async getObject(key: string): Promise<Buffer> {
    try {
      return await fs.readFile(this.resolve(key));
    } catch (error) {
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') {
        throw new ObjectNotFoundError();
      }

      throw error;
    }
  }

  async deleteObject(key: string): Promise<void> {
    await fs.rm(this.resolve(key), { force: true });
  }

  private resolve(key: string): string {
    assertSafeStorageKey(key);

    const target = path.resolve(this.root, ...key.split('/'));

    if (!target.startsWith(`${this.root}${path.sep}`)) {
      throw new ObjectNotFoundError();
    }

    return target;
  }
}
