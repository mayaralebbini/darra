import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiParam,
  ApiTags,
} from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminAssociationsService } from './admin-associations.service';
import { AdminAssociationStatusDto } from './dto/admin-association-status.dto';
import { AdminAssociationsQueryDto } from './dto/admin-associations-query.dto';

interface AuthenticatedAdminRequest {
  user?: {
    id?: string;
  };
}

@ApiTags('Administration')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard, AdminAccessGuard)
@Controller('admin/associations')
export class AdminAssociationsController {
  constructor(private readonly service: AdminAssociationsService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'List public and private DARRA associations for administrator oversight',
  })
  @SuccessResponse(
    'ADMIN_ASSOCIATIONS_RETRIEVED',
    'Administration associations retrieved successfully.',
  )
  listAssociations(@Query() query: AdminAssociationsQueryDto) {
    return this.service.listAssociations(query);
  }

  @Get(':associationId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Read one DARRA association, members, shares, schedule, readiness, and simulated activity',
  })
  @ApiParam({
    name: 'associationId',
    description: 'Association UUID',
  })
  @SuccessResponse(
    'ADMIN_ASSOCIATION_RETRIEVED',
    'Administration association retrieved successfully.',
  )
  getAssociation(
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
  ) {
    return this.service.getAssociation(associationId);
  }

  @Patch(':associationId/status')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Suspend or cancel an eligible DARRA association through administrator oversight',
  })
  @ApiParam({
    name: 'associationId',
    description: 'Association UUID',
  })
  @SuccessResponse(
    'ADMIN_ASSOCIATION_STATUS_UPDATED',
    'Association status updated successfully.',
  )
  updateAssociationStatus(
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
    @Body() body: AdminAssociationStatusDto,
    @Req() request: AuthenticatedAdminRequest,
  ) {
    return this.service.updateAssociationStatus({
      actorAdminId: request.user?.id ?? '',
      associationId,
      body,
    });
  }
}
