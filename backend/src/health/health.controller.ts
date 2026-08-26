import { Controller, Get, ServiceUnavailableException } from '@nestjs/common';
import {
  ApiOkResponse,
  ApiOperation,
  ApiServiceUnavailableResponse,
  ApiTags,
} from '@nestjs/swagger';

import { APP_NAME } from '../common/constants/app.constants';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { PrismaService } from '../database/prisma.service';

@ApiTags('Health')
@Controller('health')
export class HealthController {
  constructor(private readonly prismaService: PrismaService) {}

  @Get()
  @SuccessResponse('HEALTH_CHECK_OK', 'Service is healthy.')
  @ApiOperation({
    summary: 'Check API process health',
  })
  @ApiOkResponse({
    description: 'The API process is healthy.',
  })
  getHealth() {
    return {
      status: 'ok',
      service: APP_NAME,
      timestamp: new Date().toISOString(),
    };
  }

  @Get('ready')
  @SuccessResponse('READINESS_CHECK_OK', 'Service is ready.')
  @ApiOperation({
    summary: 'Check API and database readiness',
  })
  @ApiOkResponse({
    description: 'The API process and database connection are ready.',
  })
  @ApiServiceUnavailableResponse({
    description: 'The database is unavailable.',
  })
  async getReadiness() {
    const databaseHealthy = await this.prismaService.isDatabaseHealthy();

    if (!databaseHealthy) {
      throw new ServiceUnavailableException({
        code: 'DATABASE_UNAVAILABLE',
        message: 'Database is unavailable.',
        errors: [],
      });
    }

    return {
      status: 'ready',
      database: 'up',
      timestamp: new Date().toISOString(),
    };
  }
}
