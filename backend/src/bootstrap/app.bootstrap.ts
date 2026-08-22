import { INestApplication, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import helmet from 'helmet';

import {
  API_PREFIX,
  DEFAULT_CORS_ORIGINS,
} from '../common/constants/app.constants';

export function configureApplication(
  app: INestApplication,
  configService: ConfigService,
): void {
  app.setGlobalPrefix(API_PREFIX);

  app.use(helmet());

  const corsOrigins = configService.get<string[]>('cors.origins') ?? [
    ...DEFAULT_CORS_ORIGINS,
  ];

  app.enableCors({
    origin: corsOrigins,
    methods: ['GET', 'HEAD', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: [
      'Accept',
      'Content-Type',
      'Authorization',
      'Idempotency-Key',
    ],
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      transformOptions: {
        enableImplicitConversion: false,
      },
    }),
  );

  app.enableShutdownHooks();
}
