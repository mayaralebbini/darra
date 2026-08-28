import {
  Body,
  Controller,
  Get,
  Headers,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { RentalContractEditService } from './rental-contract-edit.service';
import { SubmitRentalContractCodeDto } from './dto/submit-rental-contract-code.dto';
import { RentalsService } from './rentals.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts')
export class RentalsController {
  constructor(
    private readonly rentalsService: RentalsService,
    private readonly rentalContractEditService: RentalContractEditService,
  ) {}

  @Get('me')
  @ApiOperation({
    summary: 'Load the authenticated user Rentals Home',
  })
  @SuccessResponse(
    'RENTAL_HOME_LOADED',
    'Rental contracts loaded successfully.',
  )
  getMyContracts(@CurrentUser() user: AuthenticatedUser) {
    return this.rentalsService.getHome(user.id);
  }

  @Get(':contractId/edit')
  @ApiOperation({
    summary: 'Load the latest editable Returned With Notes rental revision',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_EDIT_LOADED',
    'Rental contract edit information loaded successfully.',
  )
  getContractForEdit(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'contractId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    contractId: string,
  ) {
    return this.rentalContractEditService.getEditData(contractId, user.id);
  }

  @Post('link-requests/by-code')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Submit a Rental Contract Code for landlord verification',
  })
  @SuccessResponse(
    'RENTAL_LINK_REQUEST_CREATED',
    'Your verification request was sent to the landlord.',
  )
  submitContractCode(
    @CurrentUser() user: AuthenticatedUser,
    @Headers('idempotency-key')
    idempotencyKey: string | undefined,
    @Body() dto: SubmitRentalContractCodeDto,
  ) {
    return this.rentalsService.submitContractCode(user.id, dto, idempotencyKey);
  }
}
