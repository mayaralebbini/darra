import { buildPgPoolConfig } from './prisma.service';

describe('buildPgPoolConfig', () => {
  it('pins the pg session time zone to UTC', () => {
    expect(
      buildPgPoolConfig('postgresql://u:p@localhost:5432/darra_test'),
    ).toEqual({
      connectionString: 'postgresql://u:p@localhost:5432/darra_test',
      options: '-c TimeZone=UTC',
    });
  });

  it('keeps existing connection options and lets UTC win', () => {
    const url =
      'postgresql://u:p@localhost:5432/db?options=-c%20statement_timeout%3D5000%20-c%20TimeZone%3DAsia%2FAmman';

    expect(buildPgPoolConfig(url).options).toBe(
      '-c statement_timeout=5000 -c TimeZone=Asia/Amman -c TimeZone=UTC',
    );
  });
});
