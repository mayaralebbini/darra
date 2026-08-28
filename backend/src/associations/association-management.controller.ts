import {
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationManagementService } from './association-management.service';

@ApiTags('Associations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('associations')
export class AssociationManagementController {
  constructor(
    private readonly managementService: AssociationManagementService,
  ) {}

  @Get(':associationId/management')
  @ApiOperation({
    summary: 'Load Jam3ete owner-management data',
  })
  @SuccessResponse(
    'ASSOCIATION_MANAGEMENT_LOADED',
    'Jam3ete management data loaded successfully.',
  )
  getManagement(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
  ) {
    return this.managementService.getManagement(associationId, user.id);
  }
}
