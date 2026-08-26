import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';

import { AppModule } from '../src/app.module';
import { configureApplication } from '../src/bootstrap/app.bootstrap';
import { API_PREFIX, APP_NAME } from '../src/common/constants/app.constants';

interface HealthEnvelopeBody {
  success: boolean;
  code: string;
  message: string;
  data: {
    status: string;
    service: string;
    timestamp: string;
  };
}

interface ReadinessEnvelopeBody {
  success: boolean;
  code: string;
  message: string;
  data: {
    status: string;
    database: string;
    timestamp: string;
  };
}

interface ErrorEnvelopeBody {
  success: boolean;
  code: string;
  message: string;
  errors: unknown[];
}

describe('DARRA API foundation (e2e)', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();

    configureApplication(app, app.get(ConfigService));

    await app.init();
  });

  afterAll(async () => {
    await app.close();
  });

  it('/api/health should return the standard success envelope', async () => {
    const httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    const response = await request(httpServer)
      .get(`/${API_PREFIX}/health`)
      .expect(200);

    const body = response.body as HealthEnvelopeBody;

    expect(body.success).toBe(true);
    expect(body.code).toBe('HEALTH_CHECK_OK');
    expect(body.message).toBe('Service is healthy.');

    expect(body.data.status).toBe('ok');
    expect(body.data.service).toBe(APP_NAME);

    expect(Number.isNaN(Date.parse(body.data.timestamp))).toBe(false);
  });

  it('/api/health/ready should verify database readiness', async () => {
    const httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    const response = await request(httpServer)
      .get(`/${API_PREFIX}/health/ready`)
      .expect(200);

    const body = response.body as ReadinessEnvelopeBody;

    expect(body.success).toBe(true);
    expect(body.code).toBe('READINESS_CHECK_OK');
    expect(body.message).toBe('Service is ready.');

    expect(body.data.status).toBe('ready');
    expect(body.data.database).toBe('up');

    expect(Number.isNaN(Date.parse(body.data.timestamp))).toBe(false);
  });

  it('should return the standard error envelope for unknown routes', async () => {
    const httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    const response = await request(httpServer)
      .get(`/${API_PREFIX}/route-that-does-not-exist`)
      .expect(404);

    const body = response.body as ErrorEnvelopeBody;

    expect(body.success).toBe(false);
    expect(body.code).toBe('NOT_FOUND');
    expect(typeof body.message).toBe('string');
    expect(body.errors).toEqual([]);
  });

  it('/api/docs should expose Swagger UI', async () => {
    const httpServer = app.getHttpServer() as Parameters<typeof request>[0];

    await request(httpServer).get(`/${API_PREFIX}/docs`).expect(200);
  });
});
