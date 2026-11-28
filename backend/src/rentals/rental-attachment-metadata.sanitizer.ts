import { crc32 } from 'node:zlib';

import type { RentalAttachmentMimeType } from './rental-attachment-image.validator';

/**
 * Removes privacy-sensitive metadata (EXIF incl. GPS location, XMP, IPTC,
 * comments, embedded secondary images) from an already validated image
 * before it is stored.
 *
 * The image is rebuilt from an allow-list of structural parts; anything
 * not needed to render the image is dropped. Pixel data is copied
 * byte-for-byte (no re-encoding, no quality loss).
 *
 * For JPEG the EXIF Orientation value is preserved in a freshly written,
 * minimal EXIF block so phone photos keep displaying upright.
 *
 * Returns null when the structure cannot be walked safely; callers must
 * then reject the upload.
 */
export function stripImageMetadata(
  buffer: Buffer,
  mimeType: RentalAttachmentMimeType,
): Buffer | null {
  try {
    switch (mimeType) {
      case 'image/jpeg':
        return stripJpeg(buffer);
      case 'image/png':
        return stripPng(buffer);
      case 'image/webp':
        return stripWebp(buffer);
    }
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------------------
// JPEG
// ---------------------------------------------------------------------------

const APP0 = 0xe0;
const APP1 = 0xe1;
const APP2 = 0xe2;
const APP14 = 0xee;
const COM = 0xfe;
const SOS = 0xda;
const EOI = 0xd9;

function stripJpeg(buffer: Buffer): Buffer | null {
  if (buffer.length < 4 || buffer[0] !== 0xff || buffer[1] !== 0xd8) {
    return null;
  }

  const kept: Buffer[] = [];
  let orientation: number | null = null;
  let offset = 2;
  let insertExifAt = 0;
  let sawFirstSegment = false;

  while (offset < buffer.length) {
    if (buffer[offset] !== 0xff) {
      return null;
    }

    // Skip fill bytes.
    while (offset + 1 < buffer.length && buffer[offset + 1] === 0xff) {
      offset += 1;
    }

    if (offset + 1 >= buffer.length) {
      return null;
    }

    const marker = buffer[offset + 1];

    if (marker === EOI) {
      kept.push(buffer.subarray(offset, offset + 2));
      // Everything after EOI (MPF secondary images, vendor trailers) is
      // dropped: it can carry its own full EXIF block.
      return assembleJpeg(kept, insertExifAt, orientation);
    }

    // Standalone markers (TEM, RSTn) carry no length.
    if (marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      kept.push(buffer.subarray(offset, offset + 2));
      offset += 2;
      continue;
    }

    if (offset + 4 > buffer.length) {
      return null;
    }

    const length = buffer.readUInt16BE(offset + 2);
    const end = offset + 2 + length;

    if (length < 2 || end > buffer.length) {
      return null;
    }

    const segment = buffer.subarray(offset, end);
    const payload = buffer.subarray(offset + 4, end);

    if (marker === SOS) {
      kept.push(segment);
      const scanEnd = findEndOfEntropyData(buffer, end);

      if (scanEnd === null) {
        return null;
      }

      kept.push(buffer.subarray(end, scanEnd));
      offset = scanEnd;
      continue;
    }

    if (marker === APP1 && orientation === null) {
      orientation = readExifOrientation(payload);
    }

    if (keepJpegSegment(marker, payload)) {
      kept.push(segment);

      // A minimal EXIF block goes right after a leading JFIF segment.
      if (!sawFirstSegment && marker === APP0) {
        insertExifAt = kept.length;
      }
    }

    sawFirstSegment = true;
    offset = end;
  }

  // No EOI: truncated file.
  return null;
}

function keepJpegSegment(marker: number, payload: Buffer): boolean {
  if (marker === COM) {
    return false;
  }

  if (marker >= APP0 && marker <= 0xef) {
    if (marker === APP0) {
      return (
        startsWithAscii(payload, 'JFIF\0') || startsWithAscii(payload, 'JFXX\0')
      );
    }

    if (marker === APP2) {
      // Colour profile only; MPF and FlashPix are dropped.
      return startsWithAscii(payload, 'ICC_PROFILE\0');
    }

    if (marker === APP14) {
      // Adobe segment controls colour transform of CMYK/YCCK images.
      return startsWithAscii(payload, 'Adobe');
    }

    // APP1 (EXIF/XMP), APP13 (IPTC/Photoshop) and all other APPn.
    return false;
  }

  // DQT, DHT, SOFn, DRI, DNL, etc. are required to decode the image.
  return true;
}

/** Returns the offset of the next marker that ends the entropy data. */
function findEndOfEntropyData(buffer: Buffer, start: number): number | null {
  let index = start;

  while (index + 1 < buffer.length) {
    if (buffer[index] !== 0xff) {
      index += 1;
      continue;
    }

    const next = buffer[index + 1];

    // Stuffed zero byte or restart marker: still entropy-coded data.
    if (next === 0x00 || (next >= 0xd0 && next <= 0xd7)) {
      index += 2;
      continue;
    }

    // Fill byte before a marker.
    if (next === 0xff) {
      index += 1;
      continue;
    }

    return index;
  }

  return null;
}

function assembleJpeg(
  kept: Buffer[],
  insertExifAt: number,
  orientation: number | null,
): Buffer {
  const parts: Buffer[] = [Buffer.from([0xff, 0xd8])];

  const exif =
    orientation !== null && orientation >= 2 && orientation <= 8
      ? minimalOrientationExif(orientation)
      : null;

  kept.forEach((part, index) => {
    if (exif !== null && index === insertExifAt) {
      parts.push(exif);
    }

    parts.push(part);
  });

  if (exif !== null && insertExifAt >= kept.length) {
    parts.push(exif);
  }

  return Buffer.concat(parts);
}

function readExifOrientation(payload: Buffer): number | null {
  if (!startsWithAscii(payload, 'Exif\0\0') || payload.length < 14) {
    return null;
  }

  const tiff = payload.subarray(6);
  const order = tiff.toString('ascii', 0, 2);

  if (order !== 'II' && order !== 'MM') {
    return null;
  }

  const little = order === 'II';
  const u16 = (at: number) =>
    little ? tiff.readUInt16LE(at) : tiff.readUInt16BE(at);
  const u32 = (at: number) =>
    little ? tiff.readUInt32LE(at) : tiff.readUInt32BE(at);

  if (u16(2) !== 42) {
    return null;
  }

  const ifd = u32(4);

  if (ifd + 2 > tiff.length) {
    return null;
  }

  const count = u16(ifd);

  for (let index = 0; index < count; index += 1) {
    const entry = ifd + 2 + index * 12;

    if (entry + 12 > tiff.length) {
      return null;
    }

    // Orientation, SHORT, count 1 (value stored inline).
    if (u16(entry) === 0x0112 && u16(entry + 2) === 3 && u32(entry + 4) === 1) {
      return u16(entry + 8);
    }
  }

  return null;
}

/** APP1 EXIF block containing nothing but IFD0 Orientation. */
function minimalOrientationExif(orientation: number): Buffer {
  const tiff = Buffer.alloc(8 + 2 + 12 + 4);
  tiff.write('MM', 0, 'ascii');
  tiff.writeUInt16BE(42, 2);
  tiff.writeUInt32BE(8, 4);
  tiff.writeUInt16BE(1, 8);
  tiff.writeUInt16BE(0x0112, 10);
  tiff.writeUInt16BE(3, 12);
  tiff.writeUInt32BE(1, 14);
  tiff.writeUInt16BE(orientation, 18);
  tiff.writeUInt32BE(0, 22);

  const body = Buffer.concat([Buffer.from('Exif\0\0', 'binary'), tiff]);
  const header = Buffer.from([0xff, APP1, 0, 0]);
  header.writeUInt16BE(body.length + 2, 2);

  return Buffer.concat([header, body]);
}

// ---------------------------------------------------------------------------
// PNG
// ---------------------------------------------------------------------------

/** Chunks needed to render the image correctly. Everything else is dropped. */
const PNG_KEEP_CHUNKS = new Set([
  'IHDR',
  'PLTE',
  'IDAT',
  'IEND',
  'tRNS',
  'gAMA',
  'cHRM',
  'sRGB',
  'iCCP',
  'sBIT',
  'bKGD',
  'pHYs',
  'acTL',
  'fcTL',
  'fdAT',
]);

function stripPng(buffer: Buffer): Buffer | null {
  const kept: Buffer[] = [buffer.subarray(0, 8)];
  let offset = 8;

  while (offset + 12 <= buffer.length) {
    const length = buffer.readUInt32BE(offset);
    const type = buffer.toString('ascii', offset + 4, offset + 8);
    const end = offset + 12 + length;

    if (end > buffer.length) {
      return null;
    }

    if (PNG_KEEP_CHUNKS.has(type)) {
      const expected = crc32(buffer.subarray(offset + 4, offset + 8 + length));

      if (expected >>> 0 !== buffer.readUInt32BE(offset + 8 + length)) {
        return null;
      }

      kept.push(buffer.subarray(offset, end));
    }

    if (type === 'IEND') {
      // Trailing bytes after IEND are dropped.
      return Buffer.concat(kept);
    }

    offset = end;
  }

  return null;
}

// ---------------------------------------------------------------------------
// WebP
// ---------------------------------------------------------------------------

const WEBP_EXIF_FLAG = 0x08;
const WEBP_XMP_FLAG = 0x04;

function stripWebp(buffer: Buffer): Buffer | null {
  const riffEnd = 8 + buffer.readUInt32LE(4);

  if (riffEnd > buffer.length || riffEnd < 12) {
    return null;
  }

  const chunks: Buffer[] = [];
  let offset = 12;

  while (offset + 8 <= riffEnd) {
    const type = buffer.toString('ascii', offset, offset + 4);
    const size = buffer.readUInt32LE(offset + 4);
    const padded = size + (size % 2);
    const end = offset + 8 + padded;

    if (offset + 8 + size > riffEnd) {
      return null;
    }

    if (type !== 'EXIF' && type !== 'XMP ') {
      const chunk = Buffer.from(
        buffer.subarray(offset, Math.min(end, riffEnd)),
      );

      if (type === 'VP8X' && chunk.length > 8) {
        chunk[8] &= ~(WEBP_EXIF_FLAG | WEBP_XMP_FLAG) & 0xff;
      }

      chunks.push(chunk);
    }

    offset = end;
  }

  const body = Buffer.concat(chunks);
  const header = Buffer.alloc(12);
  header.write('RIFF', 0, 'ascii');
  header.writeUInt32LE(4 + body.length, 4);
  header.write('WEBP', 8, 'ascii');

  // Bytes after the RIFF container are dropped.
  return Buffer.concat([header, body]);
}

function startsWithAscii(buffer: Buffer, prefix: string): boolean {
  return (
    buffer.length >= prefix.length &&
    buffer.toString('binary', 0, prefix.length) === prefix
  );
}
