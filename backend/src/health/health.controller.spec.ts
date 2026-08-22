import { Test, TestingModule } from '@nestjs/testing';

import { APP_NAME } from '../common/constants/app.constants';
import { HealthController } from './health.controller';

describe('HealthController', () => {
  let controller: HealthController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [HealthController],
    }).compile();

    controller = module.get<HealthController>(HealthController);
  });

  it('should report the service as healthy', () => {
    const result = controller.getHealth();

    expect(result.status).toBe('ok');
    expect(result.service).toBe(APP_NAME);
    expect(result.timestamp).toEqual(expect.any(String));

    expect(Number.isNaN(Date.parse(result.timestamp))).toBe(false);
  });
});
