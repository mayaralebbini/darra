import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminDashboardService } from './admin-dashboard.service';

@ApiTags('Administration')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard, AdminAccessGuard)
@Controller('admin')
export class AdminDashboardController {
  constructor(private readonly service: AdminDashboardService) {}

  @Get('dashboard')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Read administrator-authorized DARRA dashboard counts and recent simulated activity',
  })
  @SuccessResponse(
    'ADMIN_DASHBOARD_RETRIEVED',
    'Administration dashboard retrieved successfully.',
  )
  getDashboard() {
    return this.service.getDashboard();
  }
}
