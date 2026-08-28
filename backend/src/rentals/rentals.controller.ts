import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { SubmitRentalContractCodeDto } from './dto/submit-rental-contract-code.dto';
import { RentalsService } from './rentals.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts')
export class RentalsController {
  constructor(private readonly rentalsService: RentalsService) {}

  @Get('me')
  @ApiOperation({
    summary: 'Load Rentals Home for the authenticated user',
  })
  @SuccessResponse(
    'RENTAL_HOME_LOADED',
    'Rental contracts loaded successfully.',
  )
  getMyContracts(@CurrentUser() user: AuthenticatedUser) {
    return this.rentalsService.getHome(user.id);
  }

  @Post('link-requests/by-code')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Create a tenant verification request from a Rental Contract Code',
  })
  @SuccessResponse(
    'RENTAL_LINK_REQUEST_CREATED',
    'Your verification request was sent to the landlord.',
  )
  submitContractCode(
    @CurrentUser() user: AuthenticatedUser,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
    @Body() dto: SubmitRentalContractCodeDto,
  ) {
    return this.rentalsService.submitContractCode(user.id, dto, idempotencyKey);
  }
}
