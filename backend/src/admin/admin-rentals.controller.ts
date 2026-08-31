import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Query,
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
import { AdminRentalsService } from './admin-rentals.service';
import { AdminRentalsQueryDto } from './dto/admin-rentals-query.dto';

@ApiTags('Administration')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard, AdminAccessGuard)
@Controller('admin/rentals')
export class AdminRentalsController {
  constructor(private readonly service: AdminRentalsService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'List DARRA rental contracts for read-only administrator oversight',
  })
  @SuccessResponse(
    'ADMIN_RENTALS_RETRIEVED',
    'Administration rental contracts retrieved successfully.',
  )
  listRentals(@Query() query: AdminRentalsQueryDto) {
    return this.service.listRentals(query);
  }

  @Get(':contractId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Read one rental contract, latest revision, property, schedule, simulated activity, termination history, and audit history',
  })
  @ApiParam({
    name: 'contractId',
    description: 'Rental contract UUID',
  })
  @SuccessResponse(
    'ADMIN_RENTAL_RETRIEVED',
    'Administration rental contract retrieved successfully.',
  )
  getRental(
    @Param(
      'contractId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    contractId: string,
  ) {
    return this.service.getRental(contractId);
  }
}
