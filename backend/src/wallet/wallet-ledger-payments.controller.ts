import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { WalletLedgerService } from './wallet-ledger.service';

@ApiTags('Wallet')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('payments')
export class WalletLedgerPaymentsController {
  constructor(private readonly service: WalletLedgerService) {}

  @Get(':paymentId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read one authorized simulated payment by identifier',
  })
  @SuccessResponse(
    'WALLET_PAYMENT_RETRIEVED',
    'Payment retrieved successfully.',
  )
  getPaymentDetails(
    @CurrentUser() user: AuthenticatedUser,
    @Param('paymentId') paymentId: string,
  ) {
    return this.service.getPaymentDetails(user.id, paymentId);
  }
}
