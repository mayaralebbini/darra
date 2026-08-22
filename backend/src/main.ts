import { ConfigService } from '@nestjs/config';
import { NestFactory } from '@nestjs/core';

import { AppModule } from './app.module';
import { configureApplication } from './bootstrap/app.bootstrap';
import { DEFAULT_PORT } from './common/constants/app.constants';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  const configService = app.get(ConfigService);

  configureApplication(app, configService);

  const port = configService.get<number>('app.port') ?? DEFAULT_PORT;

  await app.listen(port);
}

void bootstrap();
