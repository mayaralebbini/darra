import { ServiceUnavailableException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';

import { APP_NAME } from '../common/constants/app.constants';
import { PrismaService } from '../database/prisma.service';
import { HealthController } from './health.controller';

describe('HealthController', () => {
  let controller: HealthController;

  const prismaService = {
    isDatabaseHealthy: jest.fn(),
  };

  beforeEach(async () => {
    prismaService.isDatabaseHealthy.mockReset();

    const module: TestingModule = await Test.createTestingModule({
      controllers: [HealthController],
      providers: [
        {
          provide: PrismaService,
          useValue: prismaService,
        },
      ],
    }).compile();

    controller = module.get<HealthController>(HealthController);
  });

  it('should report the API process as healthy', () => {
    const result = controller.getHealth();

    expect(result.status).toBe('ok');
    expect(result.service).toBe(APP_NAME);
    expect(result.timestamp).toEqual(expect.any(String));
  });

  it('should report readiness when the database is healthy', async () => {
    prismaService.isDatabaseHealthy.mockResolvedValue(true);

    const result = await controller.getReadiness();

    expect(result.status).toBe('ready');
    expect(result.database).toBe('up');
    expect(result.timestamp).toEqual(expect.any(String));
  });

  it('should reject readiness when the database is unavailable', async () => {
    prismaService.isDatabaseHealthy.mockResolvedValue(false);

    await expect(controller.getReadiness()).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
  });
});
