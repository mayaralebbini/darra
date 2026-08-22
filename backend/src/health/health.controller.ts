import { Controller, Get } from '@nestjs/common';

import { APP_NAME } from '../common/constants/app.constants';

@Controller('health')
export class HealthController {
  @Get()
  getHealth() {
    return {
      status: 'ok',
      service: APP_NAME,
      timestamp: new Date().toISOString(),
    };
  }
}
