import { crc32 } from 'node:zlib';

import {
  buildExifTiff,
  buildJpeg,
  buildJpegWithMetadata,
  buildPng,
  buildPngWithMetadata,
  buildWebp,
  buildWebpWithMetadata,
  SECRET_CAMERA,
  SECRET_LOCATION,
} from '../../test/utils/rental-attachment-images';
import { validateRentalAttachmentImage } from './rental-attachment-image.validator';
import { stripImageMetadata } from './rental-attachment-metadata.sanitizer';

/** Raw GPSLatitude rationals (31/1, 57/1, 4242/100) from the fixture. */
const GPS_LATITUDE_BYTES = Buffer.from([
  0, 0, 0, 31, 0, 0, 0, 1, 0, 0, 0, 57, 0, 0, 0, 1, 0, 0, 0x10, 0x92, 0, 0, 0,
  100,
]);

function expectNoSecrets(output: Buffer): void {
  expect(output.includes(SECRET_CAMERA)).toBe(false);
  expect(output.includes(SECRET_LOCATION)).toBe(false);
  expect(output.includes(GPS_LATITUDE_BYTES)).toBe(false);
}

function jpegMarkers(buffer: Buffer): number[] {
  const markers: number[] = [];
  let offset = 2;

  while (offset + 4 <= buffer.length && buffer[offset] === 0xff) {
    const marker = buffer[offset + 1];
    markers.push(marker);

    if (marker === 0xda) {
      break;
    }

    offset += 2 + buffer.readUInt16BE(offset + 2);
  }

  return markers;
}

describe('stripImageMetadata', () => {
  it('sanity: fixtures really contain GPS and identifying metadata', () => {
    const jpeg = buildJpegWithMetadata();

    expect(jpeg.includes(SECRET_CAMERA)).toBe(true);
    expect(jpeg.includes(SECRET_LOCATION)).toBe(true);
    expect(jpeg.includes(GPS_LATITUDE_BYTES)).toBe(true);
    expect(buildExifTiff().includes(GPS_LATITUDE_BYTES)).toBe(true);
  });

  describe('JPEG', () => {
    it('removes EXIF/GPS, XMP, IPTC, MPF, comments and appended images', () => {
      const input = buildJpegWithMetadata(1200, 1600, 6);

      const output = stripImageMetadata(input, 'image/jpeg');

      expect(output).not.toBeNull();
      expectNoSecrets(output!);

      // SOI, JFIF APP0, minimal EXIF APP1, SOF0, SOS — nothing else.
      expect(jpegMarkers(output!)).toEqual([0xe0, 0xe1, 0xc0, 0xda]);

      // Exactly one image: ends with the first EOI, nothing appended.
      expect(output!.subarray(-2)).toEqual(Buffer.from([0xff, 0xd9]));
      expect(output!.indexOf(Buffer.from([0xff, 0xd8]), 2)).toBe(-1);
      expect(output!.length).toBeLessThan(input.length);

      // Still a valid JPEG with the same dimensions.
      expect(validateRentalAttachmentImage(output!)).toEqual({
        ok: true,
        image: {
          mimeType: 'image/jpeg',
          extension: 'jpg',
          width: 1200,
          height: 1600,
        },
      });
    });

    it('preserves only the Orientation tag so photos stay upright', () => {
      const output = stripImageMetadata(
        buildJpegWithMetadata(640, 480, 6),
        'image/jpeg',
      )!;

      const app1 = output.indexOf(Buffer.from('Exif\0\0', 'binary'));
      expect(app1).toBeGreaterThan(0);

      const tiff = output.subarray(app1 + 6);
      expect(tiff.toString('ascii', 0, 2)).toBe('MM');
      expect(tiff.readUInt16BE(8)).toBe(1); // a single IFD0 entry
      expect(tiff.readUInt16BE(10)).toBe(0x0112); // Orientation
      expect(tiff.readUInt16BE(18)).toBe(6);
      expect(tiff.readUInt32BE(22)).toBe(0); // no further IFDs (no GPS)

      // The GPSInfo pointer tag is gone.
      expect(output.includes(Buffer.from([0x88, 0x25]))).toBe(false);
    });

    it('writes no EXIF at all when orientation is normal', () => {
      const output = stripImageMetadata(
        buildJpegWithMetadata(640, 480, 1),
        'image/jpeg',
      )!;

      expect(output.includes(Buffer.from('Exif', 'ascii'))).toBe(false);
      expect(jpegMarkers(output)).toEqual([0xe0, 0xc0, 0xda]);
    });

    it('leaves a clean JPEG byte-for-byte identical', () => {
      const clean = buildJpeg(800, 600, 3);

      expect(stripImageMetadata(clean, 'image/jpeg')).toEqual(clean);
    });

    it('keeps the ICC colour profile and Adobe segment', () => {
      const plain = buildJpeg(10, 10, 1);
      const icc = Buffer.concat([
        Buffer.from([0xff, 0xe2, 0x00, 0x10]),
        Buffer.from('ICC_PROFILE\0\x01\x01', 'binary'),
      ]);
      const adobe = Buffer.concat([
        Buffer.from([0xff, 0xee, 0x00, 0x0e]),
        Buffer.from('Adobe\0\x64\0\0\0\0\x01', 'binary'),
      ]);
      const input = Buffer.concat([
        plain.subarray(0, 20),
        icc,
        adobe,
        plain.subarray(20),
      ]);

      expect(jpegMarkers(stripImageMetadata(input, 'image/jpeg')!)).toEqual([
        0xe0, 0xe2, 0xee, 0xc0, 0xda,
      ]);
    });

    it('rejects truncated files', () => {
      const input = buildJpegWithMetadata();

      expect(
        stripImageMetadata(input.subarray(0, input.length / 3), 'image/jpeg'),
      ).toBeNull();
    });
  });

  describe('PNG', () => {
    it('drops eXIf, text, time chunks and trailing data', () => {
      const input = buildPngWithMetadata();

      const output = stripImageMetadata(input, 'image/png')!;

      expectNoSecrets(output);
      expect(output.includes(Buffer.from('eXIf'))).toBe(false);
      expect(output.includes(Buffer.from('tEXt'))).toBe(false);
      expect(output.includes(Buffer.from('iTXt'))).toBe(false);
      expect(output.includes(Buffer.from('tIME'))).toBe(false);
      expect(output).toEqual(buildPng(3, 3, 11));

      // Every remaining chunk still has a correct CRC.
      let offset = 8;
      while (offset < output.length) {
        const length = output.readUInt32BE(offset);
        const crc = crc32(output.subarray(offset + 4, offset + 8 + length));
        expect(output.readUInt32BE(offset + 8 + length)).toBe(crc >>> 0);
        offset += 12 + length;
      }

      expect(validateRentalAttachmentImage(output).ok).toBe(true);
    });

    it('rejects a kept chunk with a corrupted CRC', () => {
      const input = Buffer.from(buildPng());
      input[29] ^= 0xff; // inside the IHDR CRC

      expect(stripImageMetadata(input, 'image/png')).toBeNull();
    });
  });

  describe('WebP', () => {
    it('drops EXIF and XMP chunks, clears their flags and fixes the size', () => {
      const input = buildWebpWithMetadata(800, 600);

      const output = stripImageMetadata(input, 'image/webp')!;

      expectNoSecrets(output);
      expect(output.includes(Buffer.from('EXIF'))).toBe(false);
      expect(output.includes(Buffer.from('XMP '))).toBe(false);
      expect(output[20] & 0x0c).toBe(0); // VP8X EXIF/XMP flags cleared
      expect(output.readUInt32LE(4)).toBe(output.length - 8);
      expect(output.includes(Buffer.from('VP8L'))).toBe(true);

      expect(validateRentalAttachmentImage(output)).toEqual({
        ok: true,
        image: {
          mimeType: 'image/webp',
          extension: 'webp',
          width: 800,
          height: 600,
        },
      });
    });

    it('leaves a clean WebP unchanged', () => {
      const clean = buildWebp(800, 600);

      expect(stripImageMetadata(clean, 'image/webp')).toEqual(clean);
    });
  });
});
