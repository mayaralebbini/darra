import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationManagementService } from './association-management.service';
import { WithdrawAssociationSharesDto } from './dto/withdraw-association-shares.dto';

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
    summary: 'Load authoritative role-aware Jam3ete management data',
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

  @Patch(':associationId/withdraw-shares')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Withdraw selected owned Jam3ete shares before the official start date',
  })
  @SuccessResponse(
    'ASSOCIATION_SHARES_WITHDRAWN',
    'Selected shares withdrawn successfully.',
  )
  withdrawShares(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
    @Body() dto: WithdrawAssociationSharesDto,
  ) {
    return this.managementService.withdrawShares(associationId, dto, user.id);
  }

  @Patch(':associationId/cancel')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Cancel an owned Jam3ete before its official start date',
  })
  @SuccessResponse(
    'ASSOCIATION_CANCELLED',
    'Association cancelled successfully.',
  )
  cancelAssociation(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
  ) {
    return this.managementService.cancelAssociation(associationId, user.id);
  }
}
