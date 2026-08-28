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

import { ApiBearerAuth, ApiBody, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { RejectRentalLinkRequestDto } from './dto/reject-rental-link-request.dto';
import { RentalLinkVerificationService } from './rental-link-verification.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/link-requests')
export class RentalLinkVerificationController {
  constructor(
    private readonly verificationService: RentalLinkVerificationService,
  ) {}

  @Get(':requestId')
  @ApiOperation({
    summary: 'Load a landlord tenant-verification request',
  })
  @SuccessResponse(
    'RENTAL_LINK_REQUEST_LOADED',
    'Tenant verification request loaded successfully.',
  )
  getVerificationRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param('requestId', new ParseUUIDPipe({ version: '4' }))
    requestId: string,
  ) {
    return this.verificationService.getRequest(user.id, requestId);
  }

  @Patch(':requestId/approve')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Approve the tenant account that submitted the Rental Contract Code',
  })
  @SuccessResponse('RENTAL_TENANT_VERIFIED', 'Tenant verified successfully.')
  approveVerificationRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param('requestId', new ParseUUIDPipe({ version: '4' }))
    requestId: string,
  ) {
    return this.verificationService.approveRequest(user.id, requestId);
  }

  @Patch(':requestId/reject')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Reject the tenant account that submitted the Rental Contract Code',
  })
  @ApiBody({
    required: false,
    type: RejectRentalLinkRequestDto,
  })
  @SuccessResponse(
    'RENTAL_TENANT_VERIFICATION_REJECTED',
    'Tenant verification request rejected.',
  )
  rejectVerificationRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param('requestId', new ParseUUIDPipe({ version: '4' }))
    requestId: string,
    @Body() dto?: RejectRentalLinkRequestDto,
  ) {
    return this.verificationService.rejectRequest(
      user.id,
      requestId,
      dto?.reason,
    );
  }
}
