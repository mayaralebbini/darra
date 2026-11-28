import { randomBytes, randomUUID } from 'node:crypto';
import { mkdtemp, readdir, readFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import * as path from 'node:path';

import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { Response } from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { PrismaService } from '../src/database/prisma.service';
import { LocalObjectStorageAdapter } from '../src/storage/local-object-storage.adapter';
import { ObjectStorageService } from '../src/storage/object-storage.service';
import {
  buildHeic,
  buildJpeg,
  buildJpegWithMetadata,
  buildPng,
  buildPngWithMetadata,
  buildWebp,
  buildWebpWithMetadata,
  SECRET_CAMERA,
  SECRET_LOCATION,
} from './utils/rental-attachment-images';

jest.setTimeout(180_000);

interface SuccessEnvelope<T> {
  success: true;
  code: string;
  message: string;
  data: T;
}

interface ErrorEnvelope {
  success: false;
  code: string;
  message: string;
  errors: unknown[];
}

interface TestAccount {
  id: string;
  email: string;
  accessToken: string;
}

interface AttachmentView {
  attachmentId: string;
  revisionNumber: number | null;
  pageNumber: number;
  originalFilename: string;
  mimeType: string;
  sizeBytes: number;
  width: number;
  height: number;
  uploadedAt: string;
}

interface AttachmentList {
  contractId: string;
  revisionNumber: number;
  latestRevisionNumber: number;
  role: 'LANDLORD' | 'TENANT';
  editMode: string;
  attachments: AttachmentView[];
  stagedAttachments: AttachmentView[];
}

describe('DARRA Rentals contract image attachments (e2e)', () => {
  const password = 'AttachmentsE2e123';

  let app: INestApplication;
  let httpServer: Parameters<typeof request>[0];
  let prisma: PrismaService;
  let storageRoot: string;

  let landlord: TestAccount;
  let tenant: TestAccount;
  let otherUser: TestAccount;
  let termsVersion: string;

  const createdEmails = new Set<string>();
  const createdContractIds = new Set<string>();

  let imageSeed = 1;

  /** Distinct, valid PNG for every call (unique content hash). */
  function nextPng(): Buffer {
    imageSeed += 1;
    return buildPng(4, 6, imageSeed);
  }

  beforeAll(async () => {
    storageRoot = await mkdtemp(path.join(tmpdir(), 'darra-attachments-e2e-'));

    const module = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = module.createNestApplication();

    const config = app.get(ConfigService);

    config.set('jwt.accessSecret', randomBytes(32).toString('hex'));
    config.set('jwt.refreshSecret', randomBytes(32).toString('hex'));
    config.set('jwt.accessTtlSeconds', 3600);
    config.set('jwt.refreshTtlSeconds', 3600);
    config.set('jwt.rememberMeRefreshTtlSeconds', 7200);

    termsVersion = `attach-${randomUUID().slice(0, 8)}`;

    config.set('terms.currentVersion', termsVersion);
    config.set('rentals.shareAppLink', 'https://training.example.test/join');

    configureApplication(app, config);

    await app.init();

    app
      .get(ObjectStorageService)
      .useAdapter(new LocalObjectStorageAdapter(storageRoot));

    httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    prisma = app.get(PrismaService);

    landlord = await createAccount('Attachments Landlord');
    tenant = await createAccount('Attachments Tenant');
    otherUser = await createAccount('Attachments Other User');
  });

  afterAll(async () => {
    try {
      if (!prisma) {
        return;
      }

      const contractIds = Array.from(createdContractIds);

      const users = await prisma.user.findMany({
        where: { email: { in: Array.from(createdEmails) } },
        select: { id: true },
      });

      const userIds = users.map((user) => user.id);

      const revisionIds = (
        await prisma.rentalContractRevision.findMany({
          where: { contractId: { in: contractIds } },
          select: { id: true },
        })
      ).map((revision) => revision.id);

      await prisma.$transaction(async (tx) => {
        await tx.rentalContractAttachment.updateMany({
          where: { contractId: { in: contractIds } },
          data: { sourceAttachmentId: null },
        });
        await tx.rentalContractAttachment.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalTenantReview.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalScheduleItem.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalPropertySnapshot.deleteMany({
          where: { revisionId: { in: revisionIds } },
        });
        await tx.rentalLinkRequest.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalTerminationRequest.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractHistoryEvent.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractCode.deleteMany({
          where: { contractId: { in: contractIds } },
        });
        await tx.rentalContractRevision.deleteMany({
          where: { id: { in: revisionIds } },
        });
        await tx.rentalContract.deleteMany({
          where: { id: { in: contractIds } },
        });
        await tx.notification.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.auditEvent.deleteMany({
          where: { actorUserId: { in: userIds } },
        });
        await tx.idempotencyRecord.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.passwordRecoveryContext.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.mockPaymentCard.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.authSession.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.termsAcceptance.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.userSettings.deleteMany({
          where: { userId: { in: userIds } },
        });
        await tx.user.deleteMany({ where: { id: { in: userIds } } });
      });
    } finally {
      if (app) {
        await app.close();
      }

      if (storageRoot) {
        await rm(storageRoot, { recursive: true, force: true });
      }
    }
  });

  async function createAccount(fullName: string): Promise<TestAccount> {
    const suffix = randomUUID().replace(/-/g, '');
    const email = `attach-${suffix}@example.test`;
    const username = `attach_${suffix.slice(0, 18)}`;
    const mobileDigits = BigInt(`0x${randomBytes(6).toString('hex')}`)
      .toString()
      .padStart(12, '0')
      .slice(-12);

    createdEmails.add(email);

    const response = await request(httpServer)
      .post('/api/auth/register')
      .send({
        fullName,
        username,
        email,
        mobileNumber: `+999${mobileDigits}`,
        password,
        confirmPassword: password,
        termsAccepted: true,
        termsVersion,
      })
      .expect(201);

    const body = response.body as SuccessEnvelope<{
      user: { id: string };
      tokens: { accessToken: string };
    }>;

    return {
      id: body.data.user.id,
      email,
      accessToken: body.data.tokens.accessToken,
    };
  }

  function contractPayload() {
    return {
      contractName: 'Attachments Apartment Rental',
      startDate: '2027-01-01',
      endDate: '2027-12-31',
      monthlyRent: 450,
      paymentFrequencyMonths: 1,
      description: 'Training rental contract with paper contract photos.',
      terms: 'Simulated rental terms.',
      notes: 'Training landlord notes.',
      upfront: { received: false },
      property: {
        name: 'Attachments Apartment',
        type: 'APARTMENT',
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Synthetic training address',
        rooms: 2,
        bathrooms: 1,
        approximateAreaSqM: 90,
        furnished: false,
      },
    };
  }

  function expectError(response: Response, status: number, code: string) {
    const raw: unknown = response.body;

    // The binary content helper hands JSON error bodies back as Buffers.
    const body = (
      Buffer.isBuffer(raw) ? JSON.parse(raw.toString('utf8')) : raw
    ) as ErrorEnvelope;

    expect({ status: response.status, code: body.code }).toEqual({
      status,
      code,
    });
    expect(body.success).toBe(false);
  }

  function auth(account: TestAccount) {
    return `Bearer ${account.accessToken}`;
  }

  async function createDraft(): Promise<{ contractId: string; code: string }> {
    const response = await request(httpServer)
      .post('/api/rentals/contracts')
      .set('Authorization', auth(landlord))
      .set('Idempotency-Key', `create-${randomUUID()}`)
      .send(contractPayload())
      .expect(201);

    const body = response.body as SuccessEnvelope<{
      contractId: string;
      share: { contractCode: string };
    }>;

    createdContractIds.add(body.data.contractId);

    return {
      contractId: body.data.contractId,
      code: body.data.share.contractCode,
    };
  }

  function upload(
    contractId: string,
    account: TestAccount,
    content: Buffer,
    options: {
      key?: string;
      filename?: string;
      contentType?: string;
      replaceAttachmentId?: string;
    } = {},
  ) {
    const call = request(httpServer)
      .post(`/api/rentals/contracts/${contractId}/attachments`)
      .set('Authorization', auth(account))
      .set('Idempotency-Key', options.key ?? `upload-${randomUUID()}`);

    if (options.replaceAttachmentId) {
      void call.field('replaceAttachmentId', options.replaceAttachmentId);
    }

    return call.attach('file', content, {
      filename: options.filename ?? 'page.png',
      contentType: options.contentType ?? 'image/png',
    });
  }

  async function uploadOk(
    contractId: string,
    content: Buffer = nextPng(),
    options: Parameters<typeof upload>[3] = {},
  ): Promise<AttachmentView> {
    const response = await upload(contractId, landlord, content, options);

    expect(response.status).toBe(201);

    const body = response.body as SuccessEnvelope<AttachmentView>;

    expect(body.code).toBe('RENTAL_ATTACHMENT_UPLOADED');

    return body.data;
  }

  async function list(
    contractId: string,
    account: TestAccount,
    revisionNumber?: number,
  ): Promise<AttachmentList> {
    const response = await request(httpServer)
      .get(
        `/api/rentals/contracts/${contractId}/attachments${
          revisionNumber === undefined
            ? ''
            : `?revisionNumber=${revisionNumber}`
        }`,
      )
      .set('Authorization', auth(account))
      .expect(200);

    return (response.body as SuccessEnvelope<AttachmentList>).data;
  }

  function content(
    contractId: string,
    attachmentId: string,
    account: TestAccount,
  ) {
    return request(httpServer)
      .get(
        `/api/rentals/contracts/${contractId}/attachments/${attachmentId}/content`,
      )
      .set('Authorization', auth(account))
      .buffer(true)
      .parse((res, callback) => {
        const chunks: Buffer[] = [];
        res.on('data', (chunk: Buffer) => chunks.push(chunk));
        res.on('end', () => callback(null, Buffer.concat(chunks)));
      });
  }

  async function submitCode(code: string): Promise<string> {
    const response = await request(httpServer)
      .post('/api/rentals/contracts/link-requests/by-code')
      .set('Authorization', auth(tenant))
      .set('Idempotency-Key', `link-${randomUUID()}`)
      .send({ code })
      .expect(201);

    return (response.body as SuccessEnvelope<{ requestId: string }>).data
      .requestId;
  }

  async function approveLink(requestId: string) {
    await request(httpServer)
      .patch(`/api/rentals/link-requests/${requestId}/approve`)
      .set('Authorization', auth(landlord))
      .expect(200);
  }

  async function returnWithNotes(contractId: string, revisionNumber: number) {
    await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/return`)
      .set('Authorization', auth(tenant))
      .send({ revisionNumber, notes: 'Please attach the signed second page.' })
      .expect(200);
  }

  function resubmit(
    contractId: string,
    expectedRevisionNumber: number,
    attachmentIds?: string[],
  ) {
    return request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/resubmit`)
      .set('Authorization', auth(landlord))
      .set('Idempotency-Key', `resubmit-${randomUUID()}`)
      .send({
        ...contractPayload(),
        expectedRevisionNumber,
        ...(attachmentIds === undefined ? {} : { attachmentIds }),
      });
  }

  async function storedFileCount(contractId: string): Promise<number> {
    try {
      return (
        await readdir(path.join(storageRoot, 'rental-contracts', contractId))
      ).length;
    } catch {
      return 0;
    }
  }

  it('requires authentication on every attachment endpoint', async () => {
    const contractId = randomUUID();
    const attachmentId = randomUUID();

    expectError(
      await request(httpServer).get(
        `/api/rentals/contracts/${contractId}/attachments`,
      ),
      401,
      'AUTHENTICATION_REQUIRED',
    );
    expectError(
      await request(httpServer)
        .post(`/api/rentals/contracts/${contractId}/attachments`)
        .attach('file', buildPng(), 'a.png'),
      401,
      'AUTHENTICATION_REQUIRED',
    );
    expectError(
      await request(httpServer).get(
        `/api/rentals/contracts/${contractId}/attachments/${attachmentId}/content`,
      ),
      401,
      'AUTHENTICATION_REQUIRED',
    );
    expectError(
      await request(httpServer).delete(
        `/api/rentals/contracts/${contractId}/attachments/${attachmentId}`,
      ),
      401,
      'AUTHENTICATION_REQUIRED',
    );
  });

  it('lets the landlord upload JPEG, PNG and WebP pages and stream them back privately', async () => {
    const { contractId } = await createDraft();

    const png = nextPng();
    const jpeg = buildJpeg(1200, 1600, 3);
    const webp = buildWebp(800, 600);

    const first = await uploadOk(contractId, png, { filename: 'page-1.png' });
    const second = await uploadOk(contractId, jpeg, {
      filename: 'page-2.jpeg',
      contentType: 'image/jpeg',
    });
    const third = await uploadOk(contractId, webp, {
      filename: 'page-3.webp',
      contentType: 'image/webp',
    });

    expect(first).toMatchObject({
      revisionNumber: 1,
      pageNumber: 1,
      mimeType: 'image/png',
      width: 4,
      height: 6,
      sizeBytes: png.length,
      originalFilename: 'page-1.png',
    });
    expect(second).toMatchObject({
      pageNumber: 2,
      mimeType: 'image/jpeg',
      width: 1200,
      height: 1600,
      originalFilename: 'page-2.jpg',
    });
    expect(third).toMatchObject({ pageNumber: 3, mimeType: 'image/webp' });

    const listed = await list(contractId, landlord);

    expect(listed.editMode).toBe('DRAFT_REVISION');
    expect(listed.attachments.map((item) => item.attachmentId)).toEqual([
      first.attachmentId,
      second.attachmentId,
      third.attachmentId,
    ]);
    expect(JSON.stringify(listed)).not.toMatch(
      /storage|sha256|rental-contracts\//,
    );

    const streamed = await content(
      contractId,
      second.attachmentId,
      landlord,
    ).expect(200);

    expect(streamed.headers['content-type']).toBe('image/jpeg');
    expect(streamed.headers['cache-control']).toContain('no-store');
    expect(streamed.headers['x-content-type-options']).toBe('nosniff');
    expect(Buffer.compare(streamed.body as Buffer, jpeg)).toBe(0);

    // Persisted on private storage, one object per page, under a server name.
    expect(await storedFileCount(contractId)).toBe(3);
    const rows = await prisma.rentalContractAttachment.findMany({
      where: { contractId },
      select: { storageKey: true, uploadedByUserId: true },
    });
    for (const row of rows) {
      expect(row.storageKey).toMatch(
        new RegExp(
          `^rental-contracts/${contractId}/[0-9a-f-]{36}\\.(png|jpg|webp)$`,
        ),
      );
      expect(row.uploadedByUserId).toBe(landlord.id);
    }
  });

  it('strips EXIF/GPS and other metadata before storing images', async () => {
    const { contractId } = await createDraft();

    const inputs = [
      {
        content: buildJpegWithMetadata(1200, 1600, 6),
        type: 'image/jpeg',
        name: 'IMG_0001.jpg',
      },
      { content: buildPngWithMetadata(), type: 'image/png', name: 'scan.png' },
      {
        content: buildWebpWithMetadata(800, 600),
        type: 'image/webp',
        name: 'page.webp',
      },
    ];

    for (const input of inputs) {
      expect(input.content.includes(SECRET_LOCATION)).toBe(true);

      const page = await uploadOk(contractId, input.content, {
        filename: input.name,
        contentType: input.type,
      });

      const streamed = await content(
        contractId,
        page.attachmentId,
        landlord,
      ).expect(200);
      const body = streamed.body as Buffer;

      expect(body.includes(SECRET_LOCATION)).toBe(false);
      expect(body.includes(SECRET_CAMERA)).toBe(false);
      // Reported size matches the cleaned object actually stored.
      expect(page.sizeBytes).toBe(body.length);
      expect(page.sizeBytes).toBeLessThan(input.content.length);
    }

    // The JPEG keeps only its Orientation (6) so it still displays upright.
    const [jpegPage] = (await list(contractId, landlord)).attachments;
    const jpeg = (
      await content(contractId, jpegPage.attachmentId, landlord).expect(200)
    ).body as Buffer;
    const exif = jpeg.indexOf(Buffer.from('Exif\0\0', 'binary'));
    expect(exif).toBeGreaterThan(0);
    expect(jpeg.readUInt16BE(exif + 6 + 18)).toBe(6);
    expect(jpegPage).toMatchObject({ width: 1200, height: 1600 });

    // Nothing with metadata was written to private storage either.
    const directory = path.join(storageRoot, 'rental-contracts', contractId);
    for (const name of await readdir(directory)) {
      const stored = await readFile(path.join(directory, name));
      expect(stored.includes(SECRET_LOCATION)).toBe(false);
      expect(stored.includes(SECRET_CAMERA)).toBe(false);
    }
  });

  it('requires an Idempotency-Key and handles retries and duplicates safely', async () => {
    const { contractId } = await createDraft();
    const image = nextPng();

    expectError(
      await request(httpServer)
        .post(`/api/rentals/contracts/${contractId}/attachments`)
        .set('Authorization', auth(landlord))
        .attach('file', image, 'page.png'),
      400,
      'IDEMPOTENCY_KEY_REQUIRED',
    );

    const key = `retry-${randomUUID()}`;
    const first = await uploadOk(contractId, image, { key });
    const retry = await uploadOk(contractId, image, { key });

    expect(retry.attachmentId).toBe(first.attachmentId);

    expectError(
      await upload(contractId, landlord, nextPng(), { key }),
      409,
      'IDEMPOTENCY_CONFLICT',
    );

    expectError(
      await upload(contractId, landlord, image),
      409,
      'RENTAL_ATTACHMENT_DUPLICATE',
    );

    expect((await list(contractId, landlord)).attachments).toHaveLength(1);
    // Rejected uploads leave no orphaned objects behind.
    expect(await storedFileCount(contractId)).toBe(1);
  });

  it('validates file contents, format and size on the server', async () => {
    const { contractId } = await createDraft();

    expectError(
      await upload(contractId, landlord, Buffer.from('#!/bin/sh\necho owned'), {
        filename: 'evil.png',
        contentType: 'image/png',
      }),
      415,
      'RENTAL_ATTACHMENT_UNSUPPORTED_TYPE',
    );
    expectError(
      await upload(contractId, landlord, Buffer.from('%PDF-1.7 contract'), {
        filename: 'contract.pdf',
        contentType: 'application/pdf',
      }),
      415,
      'RENTAL_ATTACHMENT_UNSUPPORTED_TYPE',
    );
    expectError(
      await upload(contractId, landlord, buildHeic(), {
        filename: 'IMG_0001.HEIC',
        contentType: 'image/heic',
      }),
      415,
      'RENTAL_ATTACHMENT_HEIC_UNSUPPORTED',
    );
    expectError(
      await upload(contractId, landlord, buildPng().subarray(0, 30)),
      422,
      'RENTAL_ATTACHMENT_INVALID_IMAGE',
    );
    expectError(
      await upload(
        contractId,
        landlord,
        Buffer.concat([buildJpeg(), Buffer.alloc(5 * 1024 * 1024)]),
        { filename: 'big.jpg', contentType: 'image/jpeg' },
      ),
      413,
      'RENTAL_ATTACHMENT_TOO_LARGE',
    );
    expectError(
      await request(httpServer)
        .post(`/api/rentals/contracts/${contractId}/attachments`)
        .set('Authorization', auth(landlord))
        .set('Idempotency-Key', randomUUID())
        .field('replaceAttachmentId', ''),
      400,
      'RENTAL_ATTACHMENT_FILE_REQUIRED',
    );

    expect(await storedFileCount(contractId)).toBe(0);
  });

  it('enforces the five-image limit, including under concurrent uploads', async () => {
    const { contractId } = await createDraft();

    const responses = await Promise.all(
      Array.from({ length: 7 }, () => upload(contractId, landlord, nextPng())),
    );

    const statuses = responses.map((response) => response.status).sort();

    expect(statuses.filter((status) => status === 201)).toHaveLength(5);
    for (const response of responses.filter((item) => item.status !== 201)) {
      expectError(response, 409, 'RENTAL_ATTACHMENT_LIMIT_REACHED');
    }

    const listed = await list(contractId, landlord);
    expect(listed.attachments.map((item) => item.pageNumber)).toEqual([
      1, 2, 3, 4, 5,
    ]);
    expect(await storedFileCount(contractId)).toBe(5);
  });

  it('reorders, removes and replaces draft pages', async () => {
    const { contractId } = await createDraft();

    const a = await uploadOk(contractId);
    const b = await uploadOk(contractId);
    const c = await uploadOk(contractId);

    const reordered = await request(httpServer)
      .put(`/api/rentals/contracts/${contractId}/attachments/order`)
      .set('Authorization', auth(landlord))
      .send({ attachmentIds: [c.attachmentId, a.attachmentId, b.attachmentId] })
      .expect(200);

    expect(
      (reordered.body as SuccessEnvelope<AttachmentList>).data.attachments.map(
        (item) => item.attachmentId,
      ),
    ).toEqual([c.attachmentId, a.attachmentId, b.attachmentId]);

    expectError(
      await request(httpServer)
        .put(`/api/rentals/contracts/${contractId}/attachments/order`)
        .set('Authorization', auth(landlord))
        .send({ attachmentIds: [c.attachmentId, a.attachmentId] }),
      409,
      'RENTAL_ATTACHMENT_ORDER_MISMATCH',
    );

    await request(httpServer)
      .delete(
        `/api/rentals/contracts/${contractId}/attachments/${a.attachmentId}`,
      )
      .set('Authorization', auth(landlord))
      .expect(200);

    let listed = await list(contractId, landlord);
    expect(
      listed.attachments.map((item) => [item.attachmentId, item.pageNumber]),
    ).toEqual([
      [c.attachmentId, 1],
      [b.attachmentId, 2],
    ]);

    const replacement = await uploadOk(contractId, nextPng(), {
      replaceAttachmentId: c.attachmentId,
    });

    listed = await list(contractId, landlord);
    expect(listed.attachments.map((item) => item.attachmentId)).toEqual([
      replacement.attachmentId,
      b.attachmentId,
    ]);

    // Removed and replaced objects are deleted from storage.
    expect(await storedFileCount(contractId)).toBe(2);

    await content(contractId, a.attachmentId, landlord).expect(404);
  });

  it('keeps images private until the landlord verifies the tenant, then shares them read-only', async () => {
    const { contractId, code } = await createDraft();
    const page = await uploadOk(contractId);

    // Unrelated user.
    expectError(
      await request(httpServer)
        .get(`/api/rentals/contracts/${contractId}/attachments`)
        .set('Authorization', auth(otherUser)),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );

    const requestId = await submitCode(code);

    // Holding the Contract Code (pending verification) grants nothing.
    expectError(
      await request(httpServer)
        .get(`/api/rentals/contracts/${contractId}/attachments`)
        .set('Authorization', auth(tenant)),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );
    expectError(
      await content(contractId, page.attachmentId, tenant),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );
    expectError(
      await upload(contractId, tenant, nextPng()),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );

    await approveLink(requestId);

    const tenantList = await list(contractId, tenant);
    expect(tenantList.role).toBe('TENANT');
    expect(tenantList.editMode).toBe('READ_ONLY');
    expect(tenantList.attachments.map((item) => item.attachmentId)).toEqual([
      page.attachmentId,
    ]);

    await content(contractId, page.attachmentId, tenant).expect(200);

    const review = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/review`)
      .set('Authorization', auth(tenant))
      .expect(200);
    expect(
      (review.body as SuccessEnvelope<{ attachments: AttachmentView[] }>).data
        .attachments,
    ).toEqual([
      expect.objectContaining({
        attachmentId: page.attachmentId,
        pageNumber: 1,
      }),
    ]);

    for (const account of [landlord, tenant]) {
      const details = await request(httpServer)
        .get(`/api/rentals/contracts/${contractId}`)
        .set('Authorization', auth(account))
        .expect(200);
      expect(
        (details.body as SuccessEnvelope<{ attachments: AttachmentView[] }>)
          .data.attachments,
      ).toHaveLength(1);
    }

    // Tenant can never modify.
    expectError(
      await upload(contractId, tenant, nextPng()),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );
    expectError(
      await request(httpServer)
        .delete(
          `/api/rentals/contracts/${contractId}/attachments/${page.attachmentId}`,
        )
        .set('Authorization', auth(tenant)),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );
    expectError(
      await request(httpServer)
        .put(`/api/rentals/contracts/${contractId}/attachments/order`)
        .set('Authorization', auth(tenant))
        .send({ attachmentIds: [page.attachmentId] }),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );

    // The landlord cannot silently change the version under review.
    expectError(
      await upload(contractId, landlord, nextPng()),
      409,
      'RENTAL_ATTACHMENTS_LOCKED_FOR_REVIEW',
    );
    expectError(
      await request(httpServer)
        .delete(
          `/api/rentals/contracts/${contractId}/attachments/${page.attachmentId}`,
        )
        .set('Authorization', auth(landlord)),
      409,
      'RENTAL_ATTACHMENTS_LOCKED_FOR_REVIEW',
    );

    // Unrelated users still cannot open the image URL.
    expectError(
      await content(contractId, page.attachmentId, otherUser),
      403,
      'RENTAL_ATTACHMENT_FORBIDDEN',
    );
  });

  it('prevents IDOR across contracts', async () => {
    const first = await createDraft();
    const second = await createDraft();
    const page = await uploadOk(first.contractId);

    // Landlord owns both contracts, but the page belongs to the first only.
    await content(second.contractId, page.attachmentId, landlord).expect(404);

    expectError(
      await request(httpServer)
        .delete(
          `/api/rentals/contracts/${second.contractId}/attachments/${page.attachmentId}`,
        )
        .set('Authorization', auth(landlord)),
      404,
      'RENTAL_ATTACHMENT_NOT_FOUND',
    );

    await content(first.contractId, page.attachmentId, landlord).expect(200);
  });

  it('versions images through Return With Notes, resubmission and approval', async () => {
    const { contractId, code } = await createDraft();

    const page1 = await uploadOk(contractId);
    const page2 = await uploadOk(contractId);

    await approveLink(await submitCode(code));
    await returnWithNotes(contractId, 1);

    // Landlord stages a new page for revision 2.
    const staged = await uploadOk(contractId);
    const unused = await uploadOk(contractId);

    expect(staged.revisionNumber).toBeNull();

    const landlordList = await list(contractId, landlord);
    expect(landlordList.editMode).toBe('NEXT_REVISION_STAGING');
    expect(landlordList.attachments.map((item) => item.attachmentId)).toEqual([
      page1.attachmentId,
      page2.attachmentId,
    ]);
    expect(
      landlordList.stagedAttachments.map((item) => item.attachmentId),
    ).toEqual([staged.attachmentId, unused.attachmentId]);

    // Staged drafts are invisible to the tenant.
    expect((await list(contractId, tenant)).stagedAttachments).toEqual([]);
    expectError(
      await content(contractId, staged.attachmentId, tenant),
      404,
      'RENTAL_ATTACHMENT_NOT_FOUND',
    );

    // Pages of the submitted revision are history and cannot be removed.
    expectError(
      await request(httpServer)
        .delete(
          `/api/rentals/contracts/${contractId}/attachments/${page1.attachmentId}`,
        )
        .set('Authorization', auth(landlord)),
      409,
      'RENTAL_ATTACHMENTS_READ_ONLY',
    );

    const edit = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/edit`)
      .set('Authorization', auth(landlord))
      .expect(200);
    const editData = (
      edit.body as SuccessEnvelope<{
        attachments: AttachmentView[];
        stagedAttachments: AttachmentView[];
      }>
    ).data;
    expect(editData.attachments).toHaveLength(2);
    expect(editData.stagedAttachments).toHaveLength(2);

    // Unknown IDs are rejected without creating a revision.
    expectError(
      await resubmit(contractId, 1, [randomUUID()]),
      409,
      'RENTAL_ATTACHMENT_SET_CONFLICT',
    );

    const resubmitted = await resubmit(contractId, 1, [
      page2.attachmentId,
      staged.attachmentId,
      page1.attachmentId,
    ]).expect(200);
    expect(
      (resubmitted.body as SuccessEnvelope<{ revisionNumber: number }>).data
        .revisionNumber,
    ).toBe(2);

    const revision2 = await list(contractId, tenant);
    expect(revision2.revisionNumber).toBe(2);
    expect(revision2.attachments).toHaveLength(3);
    expect(revision2.attachments[1].attachmentId).toBe(staged.attachmentId);

    // Revision 1 history is preserved unchanged.
    const revision1 = await list(contractId, tenant, 1);
    expect(revision1.attachments.map((item) => item.attachmentId)).toEqual([
      page1.attachmentId,
      page2.attachmentId,
    ]);
    await content(contractId, page1.attachmentId, tenant).expect(200);

    // Carried-over pages reuse the same immutable object; the unused staged
    // page was discarded from the database and from storage.
    const carried = await prisma.rentalContractAttachment.findMany({
      where: {
        sourceAttachmentId: { in: [page1.attachmentId, page2.attachmentId] },
      },
      select: { storageKey: true, sourceAttachmentId: true },
    });
    expect(carried).toHaveLength(2);
    expect(
      await prisma.rentalContractAttachment.count({
        where: { id: unused.attachmentId },
      }),
    ).toBe(0);
    expect(await storedFileCount(contractId)).toBe(3);

    const review = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}/review`)
      .set('Authorization', auth(tenant))
      .expect(200);
    const reviewData = (
      review.body as SuccessEnvelope<{
        attachments: AttachmentView[];
        revisionHistory: Array<{
          revisionNumber: number;
          attachmentCount: number;
        }>;
      }>
    ).data;
    expect(reviewData.revisionHistory).toEqual([
      expect.objectContaining({ revisionNumber: 1, attachmentCount: 2 }),
    ]);

    // Approval against the old revision or a different image set is rejected.
    expectError(
      await request(httpServer)
        .patch(`/api/rentals/contracts/${contractId}/approve`)
        .set('Authorization', auth(tenant))
        .send({ revisionNumber: 1 }),
      409,
      'RENTAL_REVISION_CONFLICT',
    );
    expectError(
      await request(httpServer)
        .patch(`/api/rentals/contracts/${contractId}/approve`)
        .set('Authorization', auth(tenant))
        .send({
          revisionNumber: 2,
          attachmentIds: [page1.attachmentId, page2.attachmentId],
        }),
      409,
      'RENTAL_REVISION_CONFLICT',
    );

    await request(httpServer)
      .patch(`/api/rentals/contracts/${contractId}/approve`)
      .set('Authorization', auth(tenant))
      .send({
        revisionNumber: 2,
        attachmentIds: reviewData.attachments.map((item) => item.attachmentId),
      })
      .expect(200);

    // Approved images are read-only for everyone, but remain viewable.
    expectError(
      await upload(contractId, landlord, nextPng()),
      409,
      'RENTAL_ATTACHMENTS_READ_ONLY',
    );
    expectError(
      await request(httpServer)
        .delete(
          `/api/rentals/contracts/${contractId}/attachments/${revision2.attachments[0].attachmentId}`,
        )
        .set('Authorization', auth(landlord)),
      409,
      'RENTAL_ATTACHMENTS_READ_ONLY',
    );
    expectError(
      await request(httpServer)
        .put(`/api/rentals/contracts/${contractId}/attachments/order`)
        .set('Authorization', auth(landlord))
        .send({
          attachmentIds: [...revision2.attachments]
            .reverse()
            .map((item) => item.attachmentId),
        }),
      409,
      'RENTAL_ATTACHMENTS_READ_ONLY',
    );

    for (const account of [landlord, tenant]) {
      const approvedList = await list(contractId, account);
      expect(approvedList.editMode).toBe('READ_ONLY');
      expect(approvedList.attachments).toHaveLength(3);
      await content(
        contractId,
        approvedList.attachments[0].attachmentId,
        account,
      ).expect(200);
    }
  });

  it('carries images over unchanged when an older client resubmits without attachmentIds', async () => {
    const { contractId, code } = await createDraft();
    const page = await uploadOk(contractId);

    await approveLink(await submitCode(code));
    await returnWithNotes(contractId, 1);

    await resubmit(contractId, 1).expect(200);

    const latest = await list(contractId, tenant);
    expect(latest.revisionNumber).toBe(2);
    expect(latest.attachments).toHaveLength(1);
    expect(latest.attachments[0].attachmentId).not.toBe(page.attachmentId);

    const streamed = await content(
      contractId,
      latest.attachments[0].attachmentId,
      tenant,
    ).expect(200);
    const original = await content(
      contractId,
      page.attachmentId,
      tenant,
    ).expect(200);
    expect(
      Buffer.compare(streamed.body as Buffer, original.body as Buffer),
    ).toBe(0);
  });

  it('keeps contract creation independent of optional attachments', async () => {
    const { contractId } = await createDraft();

    const details = await request(httpServer)
      .get(`/api/rentals/contracts/${contractId}`)
      .set('Authorization', auth(landlord))
      .expect(200);

    expect(
      (
        details.body as SuccessEnvelope<{
          status: string;
          attachments: unknown[];
        }>
      ).data,
    ).toMatchObject({ status: 'DRAFT', attachments: [] });
  });
});
