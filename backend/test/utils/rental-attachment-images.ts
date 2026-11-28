import { crc32 } from 'node:zlib';
import { deflateSync } from 'node:zlib';

function pngChunk(type: string, data: Buffer): Buffer {
  const length = Buffer.alloc(4);
  length.writeUInt32BE(data.length);
  const typeBuffer = Buffer.from(type, 'ascii');
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(Buffer.concat([typeBuffer, data])) >>> 0);
  return Buffer.concat([length, typeBuffer, data, crc]);
}

/** A real, decodable RGB PNG. `seed` changes pixel content (and hash). */
export function buildPng(width = 2, height = 2, seed = 0): Buffer {
  const header = Buffer.alloc(13);
  header.writeUInt32BE(width, 0);
  header.writeUInt32BE(height, 4);
  header[8] = 8; // bit depth
  header[9] = 2; // RGB
  const rows: Buffer[] = [];
  for (let y = 0; y < height; y += 1) {
    const row = Buffer.alloc(1 + width * 3);
    for (let x = 0; x < width * 3; x += 1) {
      row[1 + x] = (seed * 31 + x * 7 + y * 13) & 0xff;
    }
    rows.push(row);
  }
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    pngChunk('IHDR', header),
    pngChunk('IDAT', deflateSync(Buffer.concat(rows))),
    pngChunk('IEND', Buffer.alloc(0)),
  ]);
}

/** Structurally valid baseline JPEG header with SOF0 dimensions. */
export function buildJpeg(width = 640, height = 480, seed = 0): Buffer {
  const app0 = Buffer.from([
    0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01, 0x01, 0x00,
    0x00, 0x01, 0x00, 0x01, 0x00, 0x00,
  ]);
  const sof = Buffer.from([
    0xff,
    0xc0,
    0x00,
    0x11,
    0x08,
    (height >> 8) & 0xff,
    height & 0xff,
    (width >> 8) & 0xff,
    width & 0xff,
    0x03,
    0x01,
    0x22,
    0x00,
    0x02,
    0x11,
    0x01,
    0x03,
    0x11,
    0x01,
  ]);
  const sos = Buffer.from([
    0xff,
    0xda,
    0x00,
    0x0c,
    0x03,
    0x01,
    0x00,
    0x02,
    0x11,
    0x03,
    0x11,
    0x00,
    0x3f,
    0x00,
    seed & 0xff,
    0x00,
  ]);
  return Buffer.concat([
    Buffer.from([0xff, 0xd8]),
    app0,
    sof,
    sos,
    Buffer.from([0xff, 0xd9]),
  ]);
}

/** Extended-format (VP8X) WebP header. */
export function buildWebp(width = 800, height = 600): Buffer {
  const body = Buffer.alloc(30);
  body.write('RIFF', 0, 'ascii');
  body.writeUInt32LE(22, 4);
  body.write('WEBP', 8, 'ascii');
  body.write('VP8X', 12, 'ascii');
  body.writeUInt32LE(10, 16);
  body.writeUIntLE(width - 1, 24, 3);
  body.writeUIntLE(height - 1, 27, 3);
  return body;
}

export function buildHeic(): Buffer {
  const body = Buffer.alloc(32);
  body.writeUInt32BE(24, 0);
  body.write('ftypheic', 4, 'ascii');
  return body;
}

/** Distinctive markers that must never survive metadata stripping. */
export const SECRET_CAMERA = 'SECRET-CAMERA-MODEL';
export const SECRET_LOCATION = 'GPS-SECRET-LOCATION';

/**
 * Big-endian EXIF TIFF block with Make, Orientation and a GPS IFD holding
 * latitude/longitude (31°57'42.42"N, 35°55'12.34"E).
 */
export function buildExifTiff(orientation = 6): Buffer {
  const make = Buffer.from(`${SECRET_CAMERA}\0`, 'ascii');
  const ifd0Start = 8;
  const ifd0Count = 3;
  const ifd0Size = 2 + ifd0Count * 12 + 4;
  const makeOffset = ifd0Start + ifd0Size;
  const gpsOffset = makeOffset + make.length;
  const gpsCount = 4;
  const gpsSize = 2 + gpsCount * 12 + 4;
  const latOffset = gpsOffset + gpsSize;
  const lonOffset = latOffset + 24;
  const total = lonOffset + 24;

  const tiff = Buffer.alloc(total);
  tiff.write('MM', 0, 'ascii');
  tiff.writeUInt16BE(42, 2);
  tiff.writeUInt32BE(ifd0Start, 4);

  let at = ifd0Start;
  tiff.writeUInt16BE(ifd0Count, at);
  at += 2;
  const entry = (tag: number, type: number, count: number, value: number) => {
    tiff.writeUInt16BE(tag, at);
    tiff.writeUInt16BE(type, at + 2);
    tiff.writeUInt32BE(count, at + 4);
    tiff.writeUInt32BE(value, at + 8);
    at += 12;
  };
  entry(0x010f, 2, make.length, makeOffset); // Make
  entry(0x0112, 3, 1, orientation << 16); // Orientation (SHORT inline)
  entry(0x8825, 4, 1, gpsOffset); // GPSInfo IFD pointer
  tiff.writeUInt32BE(0, at);

  make.copy(tiff, makeOffset);

  at = gpsOffset;
  tiff.writeUInt16BE(gpsCount, at);
  at += 2;
  entry(0x0001, 2, 2, 0x4e000000); // GPSLatitudeRef "N"
  entry(0x0002, 5, 3, latOffset); // GPSLatitude
  entry(0x0003, 2, 2, 0x45000000); // GPSLongitudeRef "E"
  entry(0x0004, 5, 3, lonOffset); // GPSLongitude
  tiff.writeUInt32BE(0, at);

  const rationals = (offset: number, values: Array<[number, number]>) => {
    values.forEach(([numerator, denominator], index) => {
      tiff.writeUInt32BE(numerator, offset + index * 8);
      tiff.writeUInt32BE(denominator, offset + index * 8 + 4);
    });
  };
  rationals(latOffset, [
    [31, 1],
    [57, 1],
    [4242, 100],
  ]);
  rationals(lonOffset, [
    [35, 1],
    [55, 1],
    [1234, 100],
  ]);

  return tiff;
}

function jpegSegment(marker: number, payload: Buffer): Buffer {
  const header = Buffer.from([0xff, marker, 0, 0]);
  header.writeUInt16BE(payload.length + 2, 2);
  return Buffer.concat([header, payload]);
}

/**
 * JPEG carrying EXIF+GPS, XMP, IPTC, a comment, an MPF segment and an
 * appended secondary JPEG with its own EXIF after EOI.
 */
export function buildJpegWithMetadata(
  width = 1200,
  height = 1600,
  orientation = 6,
): Buffer {
  const plain = buildJpeg(width, height, 7);
  const soi = plain.subarray(0, 2);
  const app0 = plain.subarray(2, 20);
  const rest = plain.subarray(20);

  const exif = jpegSegment(
    0xe1,
    Buffer.concat([
      Buffer.from('Exif\0\0', 'binary'),
      buildExifTiff(orientation),
    ]),
  );
  const xmp = jpegSegment(
    0xe1,
    Buffer.from(
      `http://ns.adobe.com/xap/1.0/\0<x:xmpmeta><exif:GPSLatitude>${SECRET_LOCATION}</exif:GPSLatitude></x:xmpmeta>`,
      'binary',
    ),
  );
  const mpf = jpegSegment(0xe2, Buffer.from(`MPF\0${SECRET_CAMERA}`, 'binary'));
  const iptc = jpegSegment(
    0xed,
    Buffer.from(`Photoshop 3.0\0${SECRET_LOCATION}`, 'binary'),
  );
  const comment = jpegSegment(0xfe, Buffer.from(SECRET_LOCATION, 'ascii'));
  const secondaryImage = Buffer.concat([soi, exif, rest]);

  return Buffer.concat([
    soi,
    app0,
    exif,
    xmp,
    mpf,
    iptc,
    comment,
    rest,
    secondaryImage,
  ]);
}

export function buildPngWithMetadata(): Buffer {
  const plain = buildPng(3, 3, 11);
  const iend = plain.subarray(plain.length - 12);
  const body = plain.subarray(0, plain.length - 12);

  return Buffer.concat([
    body.subarray(0, 33), // signature + IHDR
    pngChunk('eXIf', buildExifTiff()),
    pngChunk('tEXt', Buffer.from(`Location\0${SECRET_LOCATION}`, 'latin1')),
    pngChunk('iTXt', Buffer.from(`Camera\0\0\0\0\0${SECRET_CAMERA}`, 'utf8')),
    pngChunk('tIME', Buffer.from([0x07, 0xea, 11, 28, 10, 0, 0])),
    body.subarray(33), // IDAT
    iend,
    Buffer.from(SECRET_LOCATION, 'ascii'), // trailing data after IEND
  ]);
}

function webpChunk(type: string, data: Buffer): Buffer {
  const header = Buffer.alloc(8);
  header.write(type, 0, 'ascii');
  header.writeUInt32LE(data.length, 4);
  const padding = data.length % 2 === 1 ? Buffer.alloc(1) : Buffer.alloc(0);
  return Buffer.concat([header, data, padding]);
}

export function buildWebpWithMetadata(width = 800, height = 600): Buffer {
  const vp8x = Buffer.alloc(10);
  vp8x[0] = 0x08 | 0x04; // EXIF + XMP flags
  vp8x.writeUIntLE(width - 1, 4, 3);
  vp8x.writeUIntLE(height - 1, 7, 3);

  const body = Buffer.concat([
    webpChunk('VP8X', vp8x),
    webpChunk(
      'VP8L',
      Buffer.from([0x2f, (width - 1) & 0xff, ((width - 1) >> 8) & 0x3f, 0, 0]),
    ),
    webpChunk(
      'EXIF',
      Buffer.concat([Buffer.from('Exif\0\0', 'binary'), buildExifTiff()]),
    ),
    webpChunk('XMP ', Buffer.from(`<x:xmpmeta>${SECRET_LOCATION}</x:xmpmeta>`)),
  ]);

  const header = Buffer.alloc(12);
  header.write('RIFF', 0, 'ascii');
  header.writeUInt32LE(4 + body.length, 4);
  header.write('WEBP', 8, 'ascii');

  return Buffer.concat([header, body]);
}
