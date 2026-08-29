import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Query,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiQuery,
  ApiTags,
} from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { WalletService } from './wallet.service';

@ApiTags('Wallet')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('transactions')
export class WalletTransactionsController {
  constructor(private readonly walletService: WalletService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Get the authenticated user simulated Wallet transactions',
  })
  @ApiQuery({
    name: 'limit',
    required: false,
    type: Number,
    minimum: 1,
    maximum: 20,
    description:
      'Maximum number of records. MOB-08 uses 5; the boundary allows up to 20 for the later MOB-09 collection.',
  })
  @SuccessResponse(
    'WALLET_TRANSACTIONS_RETRIEVED',
    'Wallet transactions retrieved successfully.',
  )
  getTransactions(
    @CurrentUser() user: AuthenticatedUser,
    @Query('limit') limit: string | undefined,
  ) {
    return this.walletService.getTransactions(user.id, limit);
  }
}
