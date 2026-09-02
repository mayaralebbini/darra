import { Controller, Get, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { HomeService } from './home.service';

@ApiTags('Home')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('home')
export class HomeController {
  constructor(private readonly service: HomeService) {}

  @Get('summary')
  @ApiOperation({
    summary: 'Get the authenticated user home summary',
  })
  @SuccessResponse(
    'HOME_SUMMARY_RETRIEVED',
    'Home summary retrieved successfully.',
  )
  getSummary(@CurrentUser() user: AuthenticatedUser) {
    return this.service.getSummary(user.id);
  }
}
