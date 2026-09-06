import { Controller, Get, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationHomeService } from './association-home.service';

@ApiTags('Associations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('users/me/associations')
export class AssociationHomeController {
  constructor(private readonly service: AssociationHomeService) {}

  @Get()
  @ApiOperation({
    summary: 'Get the authenticated user Jam3ete home data',
  })
  @SuccessResponse(
    'USER_ASSOCIATIONS_RETRIEVED',
    'Jam3ete home data retrieved successfully.',
  )
  getHome(@CurrentUser() user: AuthenticatedUser) {
    return this.service.getHome(user.id);
  }
}
