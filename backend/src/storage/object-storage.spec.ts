import { mkdtemp, readdir, rm, stat, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import * as path from 'node:path';

import { ConfigService } from '@nestjs/config';

import { LocalObjectStorageAdapter } from './local-object-storage.adapter';
import { ObjectStorageService } from './object-storage.service';
import {
  assertSafeStorageKey,
  ObjectNotFoundError,
} from './object-storage.types';
import { S3ObjectStorageAdapter } from './s3-object-storage.adapter';

const KEY =
  'rental-contracts/123e4567-e89b-42d3-a456-426614174000/0b8f9f5e-1c1d-4b8e-9a51-6f1d2b3c4d5e.png';

describe('assertSafeStorageKey', () => {
  it('accepts generated keys and rejects traversal or odd keys', () => {
    expect(() => assertSafeStorageKey(KEY)).not.toThrow();

    for (const key of [
      '../etc/passwd.png',
      'rental-contracts/../../x.png',
      '/abs/path.png',
      'rental-contracts/a/b.exe',
      'Rental/Upper.png',
      'single.png',
      'a\\b.png',
    ]) {
      expect(() => assertSafeStorageKey(key)).toThrow();
    }
  });
});

describe('LocalObjectStorageAdapter', () => {
  let root: string;

  beforeEach(async () => {
    root = await mkdtemp(path.join(tmpdir(), 'darra-storage-'));
  });

  afterEach(async () => {
    await rm(root, { recursive: true, force: true });
  });

  it('writes private files, reads them back and deletes them', async () => {
    const adapter = new LocalObjectStorageAdapter(root);

    await adapter.putObject(KEY, Buffer.from('hello'));

    await expect(adapter.getObject(KEY)).resolves.toEqual(Buffer.from('hello'));

    const fileStat = await stat(path.join(root, ...KEY.split('/')));
    expect(fileStat.mode & 0o077).toBe(0);

    // No temporary files are left behind.
    const directory = path.dirname(path.join(root, ...KEY.split('/')));
    expect(await readdir(directory)).toHaveLength(1);

    await adapter.deleteObject(KEY);

    await expect(adapter.getObject(KEY)).rejects.toBeInstanceOf(
      ObjectNotFoundError,
    );
  });

  it('refuses unsafe keys', async () => {
    const adapter = new LocalObjectStorageAdapter(root);

    await expect(
      adapter.putObject('../outside.png', Buffer.from('x')),
    ).rejects.toThrow();
  });
});

describe('S3ObjectStorageAdapter', () => {
  it('sends private put/get/delete commands with the prefixed key', async () => {
    const send = jest.fn((command: { constructor: { name: string } }) => {
      if (command.constructor.name === 'GetObjectCommand') {
        return Promise.resolve({
          Body: {
            transformToByteArray: () =>
              Promise.resolve(new Uint8Array([1, 2, 3])),
          },
        });
      }

      return Promise.resolve({});
    });

    const adapter = new S3ObjectStorageAdapter(
      {
        bucket: 'private-bucket',
        region: 'auto',
        accessKeyId: 'id',
        secretAccessKey: 'secret',
        forcePathStyle: true,
        keyPrefix: 'darra/',
      },
      { send },
    );

    await adapter.putObject(KEY, Buffer.from('x'), 'image/png');
    await expect(adapter.getObject(KEY)).resolves.toEqual(
      Buffer.from([1, 2, 3]),
    );
    await adapter.deleteObject(KEY);

    const inputs = send.mock.calls.map(
      ([command]) =>
        (command as unknown as { input: Record<string, unknown> }).input,
    );

    expect(inputs[0]).toMatchObject({
      Bucket: 'private-bucket',
      Key: `darra/${KEY}`,
      ContentType: 'image/png',
    });
    expect(inputs[0]).not.toHaveProperty('ACL');
    expect(inputs[1]).toMatchObject({ Key: `darra/${KEY}` });
    expect(inputs[2]).toMatchObject({ Key: `darra/${KEY}` });
  });

  it('maps NoSuchKey to ObjectNotFoundError', async () => {
    const error = Object.assign(new Error('missing'), { name: 'NoSuchKey' });

    const adapter = new S3ObjectStorageAdapter(
      {
        bucket: 'b',
        region: 'r',
        accessKeyId: 'i',
        secretAccessKey: 's',
        forcePathStyle: false,
      },
      { send: jest.fn().mockRejectedValue(error) },
    );

    await expect(adapter.getObject(KEY)).rejects.toBeInstanceOf(
      ObjectNotFoundError,
    );
  });
});

describe('ObjectStorageService driver resolution', () => {
  function service(values: Record<string, unknown>) {
    return new ObjectStorageService({
      get: (key: string) => values[key],
    } as unknown as ConfigService);
  }

  const emptyS3 = {
    bucket: '',
    region: '',
    endpoint: '',
    accessKeyId: '',
    secretAccessKey: '',
    forcePathStyle: false,
    keyPrefix: '',
  };

  it('defaults to local storage outside production', () => {
    expect(
      service({
        'app.environment': 'development',
        storage: { driver: '', localDirectory: '', s3: emptyS3 },
      }).isConfigured(),
    ).toBe(true);
  });

  it('never falls back to ephemeral local storage in production', () => {
    expect(
      service({
        'app.environment': 'production',
        storage: { driver: '', localDirectory: '', s3: emptyS3 },
      }).isConfigured(),
    ).toBe(false);

    expect(
      service({
        'app.environment': 'production',
        storage: { driver: 'local', localDirectory: '', s3: emptyS3 },
      }).isConfigured(),
    ).toBe(false);

    expect(
      service({
        'app.environment': 'production',
        storage: {
          driver: 'local',
          localDirectory: '/data/attachments',
          s3: emptyS3,
        },
      }).isConfigured(),
    ).toBe(true);
  });

  it('requires complete S3 configuration', () => {
    expect(
      service({
        'app.environment': 'production',
        storage: { driver: 's3', localDirectory: '', s3: emptyS3 },
      }).isConfigured(),
    ).toBe(false);

    expect(
      service({
        'app.environment': 'production',
        storage: {
          driver: 's3',
          localDirectory: '',
          s3: {
            ...emptyS3,
            bucket: 'b',
            region: 'auto',
            accessKeyId: 'i',
            secretAccessKey: 's',
          },
        },
      }).isConfigured(),
    ).toBe(true);
  });
});

describe('production volume storage (Railway)', () => {
  let root: string;

  beforeEach(async () => {
    root = await mkdtemp(path.join(tmpdir(), 'darra-volume-'));
  });

  afterEach(async () => {
    await rm(root, { recursive: true, force: true });
  });

  function productionService(storage: Record<string, unknown>) {
    const values: Record<string, unknown> = {
      'app.environment': 'production',
      storage: {
        driver: 'local',
        localDirectory: '',
        volumeMountPath: '',
        onRailway: false,
        s3: {},
        ...storage,
      },
    };

    return new ObjectStorageService({
      get: (key: string) => values[key],
    } as unknown as ConfigService);
  }

  it('creates a missing nested directory like /data/attachments on first write', async () => {
    // Simulates a freshly attached, empty volume mounted at <root>/data.
    const mount = path.join(root, 'data');
    const directory = path.join(mount, 'attachments');
    const adapter = new LocalObjectStorageAdapter(directory);

    await adapter.putObject(KEY, Buffer.from('page'));

    await expect(adapter.getObject(KEY)).resolves.toEqual(Buffer.from('page'));
    expect((await stat(directory)).isDirectory()).toBe(true);
  });

  it('verifies at startup that the volume directory is creatable and writable', async () => {
    const directory = path.join(root, 'data', 'attachments');
    const adapter = new LocalObjectStorageAdapter(directory);

    await adapter.verifyWritable();

    expect(await readdir(directory)).toEqual([]); // probe file cleaned up
  });

  it('reports a directory that cannot be written', async () => {
    const blocker = path.join(root, 'not-a-directory');
    await writeFile(blocker, 'x');

    await expect(
      new LocalObjectStorageAdapter(
        path.join(blocker, 'attachments'),
      ).verifyWritable(),
    ).rejects.toThrow();
  });

  it('accepts a directory inside the attached Railway volume', () => {
    expect(
      productionService({
        localDirectory: '/data/attachments',
        volumeMountPath: '/data',
        onRailway: true,
      }).isConfigured(),
    ).toBe(true);

    expect(
      productionService({
        localDirectory: '/data',
        volumeMountPath: '/data/',
        onRailway: true,
      }).isConfigured(),
    ).toBe(true);
  });

  it('refuses paths that would land on the ephemeral container filesystem', () => {
    // Relative path.
    expect(
      productionService({ localDirectory: '.storage/private' }).isConfigured(),
    ).toBe(false);

    // On Railway without an attached volume.
    expect(
      productionService({
        localDirectory: '/data/attachments',
        onRailway: true,
      }).isConfigured(),
    ).toBe(false);

    // Outside the mount path (including a lookalike prefix).
    for (const localDirectory of ['/app/uploads', '/database/attachments']) {
      expect(
        productionService({
          localDirectory,
          volumeMountPath: '/data',
          onRailway: true,
        }).isConfigured(),
      ).toBe(false);
    }
  });

  it('logs readiness at startup without crashing when misconfigured', async () => {
    const ok = productionService({
      localDirectory: path.join(root, 'data', 'attachments'),
    });
    const bad = productionService({
      localDirectory: '/data/attachments',
      onRailway: true,
    });

    await expect(ok.onModuleInit()).resolves.toBeUndefined();
    await expect(bad.onModuleInit()).resolves.toBeUndefined();
    expect(bad.isConfigured()).toBe(false);
  });
});
