import {
  buildHeic,
  buildJpeg,
  buildPng,
  buildWebp,
} from '../../test/utils/rental-attachment-images';
import {
  RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES,
  sanitizeAttachmentFilename,
  validateRentalAttachmentImage,
} from './rental-attachment-image.validator';

describe('validateRentalAttachmentImage', () => {
  it('detects PNG, JPEG and WebP from content with real dimensions', () => {
    expect(validateRentalAttachmentImage(buildPng(3, 5))).toEqual({
      ok: true,
      image: { mimeType: 'image/png', extension: 'png', width: 3, height: 5 },
    });

    expect(validateRentalAttachmentImage(buildJpeg(1200, 1600))).toEqual({
      ok: true,
      image: {
        mimeType: 'image/jpeg',
        extension: 'jpg',
        width: 1200,
        height: 1600,
      },
    });

    expect(validateRentalAttachmentImage(buildWebp(800, 600))).toEqual({
      ok: true,
      image: {
        mimeType: 'image/webp',
        extension: 'webp',
        width: 800,
        height: 600,
      },
    });
  });

  it('rejects executables, PDFs, text and SVG regardless of declared type', () => {
    for (const content of [
      Buffer.from('MZ\x90\x00executable'),
      Buffer.from('%PDF-1.7 fake'),
      Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"></svg>'),
      Buffer.from('#!/bin/sh\nrm -rf /'),
    ]) {
      expect(validateRentalAttachmentImage(content)).toEqual({
        ok: false,
        reason: 'UNSUPPORTED',
      });
    }
  });

  it('reports HEIC separately so the client can show a compatibility message', () => {
    expect(validateRentalAttachmentImage(buildHeic())).toEqual({
      ok: false,
      reason: 'HEIC',
    });
  });

  it('rejects truncated or malformed images with a valid signature', () => {
    expect(validateRentalAttachmentImage(buildPng().subarray(0, 40))).toEqual({
      ok: false,
      reason: 'MALFORMED',
    });

    expect(
      validateRentalAttachmentImage(
        Buffer.from([0xff, 0xd8, 0xff, 0xda, 0, 2]),
      ),
    ).toEqual({ ok: false, reason: 'MALFORMED' });

    expect(validateRentalAttachmentImage(buildJpeg(0, 10))).toEqual({
      ok: false,
      reason: 'MALFORMED',
    });

    expect(
      validateRentalAttachmentImage(buildWebp(800, 600).subarray(0, 20)),
    ).toEqual({ ok: false, reason: 'MALFORMED' });
  });

  it('rejects decompression-bomb dimensions', () => {
    expect(validateRentalAttachmentImage(buildJpeg(60000, 60000))).toEqual({
      ok: false,
      reason: 'MALFORMED',
    });
  });

  it('rejects empty and oversized files', () => {
    expect(validateRentalAttachmentImage(Buffer.alloc(0))).toEqual({
      ok: false,
      reason: 'EMPTY',
    });

    const oversized = Buffer.concat([
      buildJpeg(),
      Buffer.alloc(RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES),
    ]);

    expect(validateRentalAttachmentImage(oversized)).toEqual({
      ok: false,
      reason: 'TOO_LARGE',
    });
  });
});

describe('sanitizeAttachmentFilename', () => {
  it('strips paths and control characters and forces the detected extension', () => {
    expect(sanitizeAttachmentFilename('../../etc/passwd', 'png')).toBe(
      'passwd.png',
    );
    expect(sanitizeAttachmentFilename('C:\\x\\page 1.exe', 'jpg')).toBe(
      'page 1.jpg',
    );
    expect(sanitizeAttachmentFilename('a\u0000b<>.png', 'webp')).toBe(
      'ab.webp',
    );
    expect(sanitizeAttachmentFilename('', 'jpg')).toBe('contract-page.jpg');
    expect(sanitizeAttachmentFilename(undefined, 'jpg')).toBe(
      'contract-page.jpg',
    );
  });

  it('recovers UTF-8 (Arabic) names that multer exposes as latin1', () => {
    const latin1 = Buffer.from('عقد-صفحة١.jpg', 'utf8').toString('latin1');

    expect(sanitizeAttachmentFilename(latin1, 'jpg')).toBe('عقد-صفحة١.jpg');
  });
});
