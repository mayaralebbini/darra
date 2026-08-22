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
});
