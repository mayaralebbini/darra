import configuration from './configuration';
import { validateEnvironment } from './env.validation';

describe('validateEnvironment', () => {
  it('should accept a valid environment', () => {
    const result = validateEnvironment({
      NODE_ENV: 'development',
      PORT: '3000',
      CORS_ORIGINS: 'http://localhost:3001',
    });

    expect(result.NODE_ENV).toBe('development');
    expect(result.PORT).toBe(3000);
  });

  it('should reject an invalid port', () => {
    expect(() =>
      validateEnvironment({
        PORT: 'not-a-port',
      }),
    ).toThrow('Environment validation failed');
  });

  it('should reject an unsupported environment', () => {
    expect(() =>
      validateEnvironment({
        NODE_ENV: 'invalid',
      }),
    ).toThrow('Environment validation failed');
  });

  it('should allow an absent recovery TTL and default to 900 seconds', () => {
    expect(
      validateEnvironment({}).PASSWORD_RECOVERY_TTL_SECONDS,
    ).toBeUndefined();

    const previousValue = process.env.PASSWORD_RECOVERY_TTL_SECONDS;

    try {
      delete process.env.PASSWORD_RECOVERY_TTL_SECONDS;
      expect(configuration().passwordRecovery.ttlSeconds).toBe(900);
    } finally {
      if (previousValue === undefined) {
        delete process.env.PASSWORD_RECOVERY_TTL_SECONDS;
      } else {
        process.env.PASSWORD_RECOVERY_TTL_SECONDS = previousValue;
      }
    }
  });

  it('should accept the minimum recovery TTL and load a configured value', () => {
    expect(
      validateEnvironment({ PASSWORD_RECOVERY_TTL_SECONDS: '60' })
        .PASSWORD_RECOVERY_TTL_SECONDS,
    ).toBe(60);

    const previousValue = process.env.PASSWORD_RECOVERY_TTL_SECONDS;

    try {
      process.env.PASSWORD_RECOVERY_TTL_SECONDS = '1200';
      expect(configuration().passwordRecovery.ttlSeconds).toBe(1200);
    } finally {
      if (previousValue === undefined) {
        delete process.env.PASSWORD_RECOVERY_TTL_SECONDS;
      } else {
        process.env.PASSWORD_RECOVERY_TTL_SECONDS = previousValue;
      }
    }
  });

  it.each(['59', '0', '-60', '60.5', 'not-an-integer', ''])(
    'should reject invalid recovery TTL %p',
    (ttl) => {
      expect(() =>
        validateEnvironment({ PASSWORD_RECOVERY_TTL_SECONDS: ttl }),
      ).toThrow('Environment validation failed');
    },
  );
});
