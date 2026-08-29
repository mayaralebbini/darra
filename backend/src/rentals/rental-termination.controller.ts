import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import {
  CreateRentalTerminationRequestDto,
  RejectRentalTerminationRequestDto,
} from './dto/rental-termination.dto';
import { RentalTerminationService } from './rental-termination.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts')
export class RentalTerminationContractController {
  constructor(private readonly service: RentalTerminationService) {}

  @Post(':contractId/termination-requests')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Create a mutual rental termination request',
  })
  @SuccessResponse(
    'RENTAL_TERMINATION_REQUEST_CREATED',
    "Termination request sent. The contract remains active pending the other party's decision.",
  )
  createTerminationRequest(
    @Param('contractId', new ParseUUIDPipe({ version: '4' }))
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
    @Body() dto: CreateRentalTerminationRequestDto,
  ) {
    return this.service.createTerminationRequest(
      contractId,
      user.id,
      dto,
      idempotencyKey,
    );
  }

  @Get(':contractId/termination-request')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read the latest rental termination request',
  })
  @SuccessResponse(
    'RENTAL_TERMINATION_REQUEST_LOADED',
    'Termination request loaded successfully.',
  )
  getTerminationRequest(
    @Param('contractId', new ParseUUIDPipe({ version: '4' }))
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.getTerminationRequest(contractId, user.id);
  }
}

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rental-termination-requests')
export class RentalTerminationRequestController {
  constructor(private readonly service: RentalTerminationService) {}

  @Patch(':requestId/approve')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Approve a pending mutual rental termination request',
  })
  @SuccessResponse(
    'RENTAL_TERMINATION_APPROVED',
    'Contract terminated by mutual approval.',
  )
  approveTermination(
    @Param('requestId', new ParseUUIDPipe({ version: '4' }))
    requestId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.approveTermination(requestId, user.id);
  }

  @Patch(':requestId/reject')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reject a pending mutual rental termination request',
  })
  @SuccessResponse(
    'RENTAL_TERMINATION_REJECTED',
    'Termination request rejected. The contract remains active.',
  )
  rejectTermination(
    @Param('requestId', new ParseUUIDPipe({ version: '4' }))
    requestId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: RejectRentalTerminationRequestDto,
  ) {
    return this.service.rejectTermination(requestId, user.id, dto);
  }
}
