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
import {
  RentalTenantReviewDecisionDto,
  ReturnRentalTenantReviewDto,
} from './dto/rental-tenant-review-decision.dto';
import { RentalTenantReviewService } from './rental-tenant-review.service';

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts')
export class RentalTenantReviewController {
  constructor(private readonly service: RentalTenantReviewService) {}

  @Get(':contractId/review')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Load the latest backend-authoritative rental contract review for the linked tenant',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_REVIEW_LOADED',
    'Contract review loaded successfully.',
  )
  getReview(
    @Param(
      'contractId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.getReview(contractId, user.id);
  }

  @Patch(':contractId/approve')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Approve the exact latest backend-authoritative rental contract revision',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_APPROVED',
    'Contract approved successfully.',
  )
  approve(
    @Param(
      'contractId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: RentalTenantReviewDecisionDto,
  ) {
    return this.service.approve(contractId, user.id, dto);
  }

  @Patch(':contractId/return')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Return the exact latest rental contract revision to the landlord with tenant notes',
  })
  @SuccessResponse(
    'RENTAL_CONTRACT_RETURNED',
    'Contract returned to the landlord with notes.',
  )
  returnWithNotes(
    @Param(
      'contractId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: ReturnRentalTenantReviewDto,
  ) {
    return this.service.returnWithNotes(contractId, user.id, dto);
  }
}
