/**
 * Server-side validation of uploaded contract photographs.
 *
 * The declared Content-Type and filename sent by the client are never
 * trusted: the format is detected from the file signature and the image
 * header is parsed to obtain real dimensions. Anything that is not a
 * structurally plausible JPEG, PNG or WebP image is rejected.
 */

export const RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES = 5 * 1024 * 1024;

export const RENTAL_ATTACHMENT_MAX_COUNT = 5;

export const RENTAL_ATTACHMENT_MAX_DIMENSION = 12_000;

export const RENTAL_ATTACHMENT_MAX_PIXELS = 80_000_000;

export const RENTAL_ATTACHMENT_ALLOWED_MIME_TYPES = [
  'image/jpeg',
  'image/png',
  'image/webp',
] as const;

export type RentalAttachmentMimeType =
  (typeof RENTAL_ATTACHMENT_ALLOWED_MIME_TYPES)[number];

export interface DetectedRentalAttachmentImage {
  mimeType: RentalAttachmentMimeType;
  extension: 'jpg' | 'png' | 'webp';
  width: number;
  height: number;
}

export type RentalAttachmentImageValidationResult =
  | { ok: true; image: DetectedRentalAttachmentImage }
  | {
      ok: false;
      reason: 'EMPTY' | 'TOO_LARGE' | 'UNSUPPORTED' | 'HEIC' | 'MALFORMED';
    };

export function validateRentalAttachmentImage(
  buffer: Buffer,
): RentalAttachmentImageValidationResult {
  if (buffer.length === 0) {
    return { ok: false, reason: 'EMPTY' };
  }

  if (buffer.length > RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES) {
    return { ok: false, reason: 'TOO_LARGE' };
  }

  let detected: DetectedRentalAttachmentImage | null | 'UNSUPPORTED';

  if (isJpeg(buffer)) {
    detected = parseJpeg(buffer);
  } else if (isPng(buffer)) {
    detected = parsePng(buffer);
  } else if (isWebp(buffer)) {
    detected = parseWebp(buffer);
  } else if (isHeif(buffer)) {
    return { ok: false, reason: 'HEIC' };
  } else {
    detected = 'UNSUPPORTED';
  }

  if (detected === 'UNSUPPORTED') {
    return { ok: false, reason: 'UNSUPPORTED' };
  }

  if (
    detected === null ||
    detected.width < 1 ||
    detected.height < 1 ||
    detected.width > RENTAL_ATTACHMENT_MAX_DIMENSION ||
    detected.height > RENTAL_ATTACHMENT_MAX_DIMENSION ||
    detected.width * detected.height > RENTAL_ATTACHMENT_MAX_PIXELS
  ) {
    return { ok: false, reason: 'MALFORMED' };
  }

  return { ok: true, image: detected };
}

/**
 * Produces a safe display filename. It is metadata only and is never
 * used to build a storage path.
 */
export function sanitizeAttachmentFilename(
  original: unknown,
  extension: DetectedRentalAttachmentImage['extension'],
): string {
  let name = typeof original === 'string' ? original : '';

  // Multer exposes multipart filenames as latin1; recover UTF-8 names.
  const recovered = Buffer.from(name, 'latin1').toString('utf8');

  if (!recovered.includes('�')) {
    name = recovered;
  }

  name = name.split(/[\\/]/).pop() ?? '';

  name = name
    .normalize('NFC')
    // eslint-disable-next-line no-control-regex
    .replace(/[\u0000-\u001f\u007f<>:"|?*]/g, '')
    .replace(/\s+/g, ' ')
    .trim();

  const base = name
    .replace(/\.[^.]*$/, '')
    .replace(/^\.+/, '')
    .trim();

  const safeBase = Array.from(base).slice(0, 100).join('');

  return `${safeBase.length > 0 ? safeBase : 'contract-page'}.${extension}`;
}

function isJpeg(buffer: Buffer): boolean {
  return (
    buffer.length >= 4 &&
    buffer[0] === 0xff &&
    buffer[1] === 0xd8 &&
    buffer[2] === 0xff
  );
}

const PNG_SIGNATURE = Buffer.from([
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a,
]);

function isPng(buffer: Buffer): boolean {
  return buffer.length >= 8 && buffer.subarray(0, 8).equals(PNG_SIGNATURE);
}

function isWebp(buffer: Buffer): boolean {
  return (
    buffer.length >= 16 &&
    buffer.toString('ascii', 0, 4) === 'RIFF' &&
    buffer.toString('ascii', 8, 12) === 'WEBP'
  );
}

function isHeif(buffer: Buffer): boolean {
  if (buffer.length < 12 || buffer.toString('ascii', 4, 8) !== 'ftyp') {
    return false;
  }

  const brand = buffer.toString('ascii', 8, 12);

  return [
    'heic',
    'heix',
    'hevc',
    'hevx',
    'heim',
    'heis',
    'mif1',
    'msf1',
    'avif',
  ].includes(brand);
}

function parseJpeg(buffer: Buffer): DetectedRentalAttachmentImage | null {
  let offset = 2;

  while (offset + 4 <= buffer.length) {
    if (buffer[offset] !== 0xff) {
      return null;
    }

    let marker = buffer[offset + 1];

    // Skip fill bytes.
    while (marker === 0xff && offset + 2 < buffer.length) {
      offset += 1;
      marker = buffer[offset + 1];
    }

    // Standalone markers without a length field.
    if (marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      offset += 2;
      continue;
    }

    // Start of scan or end of image before a frame header is malformed.
    if (marker === 0xda || marker === 0xd9) {
      return null;
    }

    const length = buffer.readUInt16BE(offset + 2);

    if (length < 2 || offset + 2 + length > buffer.length) {
      return null;
    }

    const isStartOfFrame =
      marker >= 0xc0 &&
      marker <= 0xcf &&
      marker !== 0xc4 &&
      marker !== 0xc8 &&
      marker !== 0xcc;

    if (isStartOfFrame) {
      if (length < 7) {
        return null;
      }

      const height = buffer.readUInt16BE(offset + 5);
      const width = buffer.readUInt16BE(offset + 7);

      return { mimeType: 'image/jpeg', extension: 'jpg', width, height };
    }

    offset += 2 + length;
  }

  return null;
}

function parsePng(buffer: Buffer): DetectedRentalAttachmentImage | null {
  if (buffer.length < 8 + 25 + 12) {
    return null;
  }

  if (
    buffer.readUInt32BE(8) !== 13 ||
    buffer.toString('ascii', 12, 16) !== 'IHDR'
  ) {
    return null;
  }

  // An IEND chunk must be present (a truncated file has none). Bytes after
  // it are tolerated here and removed by the metadata sanitizer.
  const iend = buffer.indexOf(
    Buffer.from([0, 0, 0, 0, 0x49, 0x45, 0x4e, 0x44]),
    33,
  );

  if (iend < 0 || iend + 12 > buffer.length) {
    return null;
  }

  return {
    mimeType: 'image/png',
    extension: 'png',
    width: buffer.readUInt32BE(16),
    height: buffer.readUInt32BE(20),
  };
}

function parseWebp(buffer: Buffer): DetectedRentalAttachmentImage | null {
  const riffSize = buffer.readUInt32LE(4);

  if (riffSize + 8 > buffer.length || buffer.length < 30) {
    return null;
  }

  const chunk = buffer.toString('ascii', 12, 16);

  if (chunk === 'VP8 ') {
    if (buffer[23] !== 0x9d || buffer[24] !== 0x01 || buffer[25] !== 0x2a) {
      return null;
    }

    return {
      mimeType: 'image/webp',
      extension: 'webp',
      width: buffer.readUInt16LE(26) & 0x3fff,
      height: buffer.readUInt16LE(28) & 0x3fff,
    };
  }

  if (chunk === 'VP8L') {
    if (buffer[20] !== 0x2f) {
      return null;
    }

    const b0 = buffer[21];
    const b1 = buffer[22];
    const b2 = buffer[23];
    const b3 = buffer[24];

    return {
      mimeType: 'image/webp',
      extension: 'webp',
      width: 1 + (b0 | ((b1 & 0x3f) << 8)),
      height: 1 + ((b1 >> 6) | (b2 << 2) | ((b3 & 0x0f) << 10)),
    };
  }

  if (chunk === 'VP8X') {
    return {
      mimeType: 'image/webp',
      extension: 'webp',
      width: 1 + buffer.readUIntLE(24, 3),
      height: 1 + buffer.readUIntLE(27, 3),
    };
  }

  return null;
}
