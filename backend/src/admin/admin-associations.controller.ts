import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminAssociationsService } from './admin-associations.service';
import { AdminAssociationsQueryDto } from './dto/admin-associations-query.dto';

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
}
