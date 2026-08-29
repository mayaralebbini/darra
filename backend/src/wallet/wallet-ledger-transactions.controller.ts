import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Query,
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
@Controller('transactions')
export class WalletLedgerTransactionsController {
  constructor(private readonly service: WalletLedgerService) {}

  @Get('filter-options')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read authorized Wallet transaction source filter options',
  })
  @SuccessResponse(
    'WALLET_TRANSACTION_FILTER_OPTIONS_RETRIEVED',
    'Transaction filter options retrieved successfully.',
  )
  getFilterOptions(@CurrentUser() user: AuthenticatedUser) {
    return this.service.getTransactionFilterOptions(user.id);
  }

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Read recent Wallet transactions or the filtered cursor-paginated ledger',
  })
  @SuccessResponse(
    'WALLET_TRANSACTIONS_RETRIEVED',
    'Wallet transactions retrieved successfully.',
  )
  getTransactions(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: Record<string, unknown>,
  ) {
    return this.service.getTransactions(user.id, query);
  }

  @Get(':transactionId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read one authorized Wallet transaction by identifier',
  })
  @SuccessResponse(
    'WALLET_TRANSACTION_RETRIEVED',
    'Transaction retrieved successfully.',
  )
  getTransactionDetails(
    @CurrentUser() user: AuthenticatedUser,
    @Param('transactionId') transactionId: string,
  ) {
    return this.service.getTransactionDetails(user.id, transactionId);
  }
}
