import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Put,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationScheduleService } from './association-schedule.service';
import { UpdateAssociationScheduleDto } from './dto/update-association-schedule.dto';

@ApiTags('Associations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('associations')
export class AssociationScheduleController {
  constructor(private readonly service: AssociationScheduleService) {}

  @Get(':associationId/management/schedule')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Get the authoritative Jam3ete receiving schedule',
  })
  @SuccessResponse(
    'ASSOCIATION_SCHEDULE_RETRIEVED',
    'Receiving schedule retrieved successfully.',
  )
  getManagementSchedule(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
  ) {
    return this.service.getManagementSchedule(associationId, user.id);
  }

  @Put(':associationId/management/schedule')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Replace the editable Jam3ete receiving-turn assignments atomically',
  })
  @SuccessResponse(
    'ASSOCIATION_SCHEDULE_UPDATED',
    'Receiving schedule saved successfully.',
  )
  updateManagementSchedule(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
    @Body() dto: UpdateAssociationScheduleDto,
  ) {
    return this.service.updateManagementSchedule(associationId, dto, user.id);
  }
}
