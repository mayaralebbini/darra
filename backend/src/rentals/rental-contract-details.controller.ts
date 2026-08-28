import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { RentalContractDetailsService } from './rental-contract-details.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts')
export class RentalContractDetailsController {
  constructor(private readonly service: RentalContractDetailsService) {}

  @Get(':contractId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read the authorized rental contract details',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_LOADED',
    'Contract details loaded successfully.',
  )
  getContractDetails(
    @Param('contractId', new ParseUUIDPipe({ version: '4' }))
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.getContractDetails(contractId, user.id);
  }

  @Get(':contractId/payments')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read the latest six persisted rental payment records',
  })
  @SuccessResponse(
    'RENTAL_PAYMENTS_LOADED',
    'Rental payment records loaded successfully.',
  )
  getLatestPayments(
    @Param('contractId', new ParseUUIDPipe({ version: '4' }))
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.getLatestPayments(contractId, user.id);
  }

  @Get(':contractId/history')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read the authorized rental contract history',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_HISTORY_LOADED',
    'Contract history loaded successfully.',
  )
  getContractHistory(
    @Param('contractId', new ParseUUIDPipe({ version: '4' }))
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.getContractHistory(contractId, user.id);
  }
}
