import { Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { APP_NAME } from '../common/constants/app.constants';
import { SuccessResponse } from '../common/decorators/success-response.decorator';

@ApiTags('Health')
@Controller('health')
export class HealthController {
  @Get()
  @SuccessResponse('HEALTH_CHECK_OK', 'Service is healthy.')
  @ApiOperation({
    summary: 'Check API process health',
  })
  @ApiOkResponse({
    description: 'The API process is healthy.',
    schema: {
      example: {
        success: true,
        code: 'HEALTH_CHECK_OK',
        message: 'Service is healthy.',
        data: {
          status: 'ok',
          service: APP_NAME,
          timestamp: '2026-08-22T14:00:00.000Z',
        },
      },
    },
  })
  getHealth() {
    return {
      status: 'ok',
      service: APP_NAME,
      timestamp: new Date().toISOString(),
    };
  }
}
