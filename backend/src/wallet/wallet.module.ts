import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { WalletObligationsRepository } from './wallet-obligations.repository';
import { WalletObligationsService } from './wallet-obligations.service';
import { WalletTransactionsController } from './wallet-transactions.controller';
import { WalletController } from './wallet.controller';
import { WalletRepository } from './wallet.repository';
import { WalletService } from './wallet.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [WalletController, WalletTransactionsController],

  providers: [
    WalletRepository,
    WalletService,
    WalletObligationsRepository,
    WalletObligationsService,
  ],

  exports: [
    WalletRepository,
    WalletService,
    WalletObligationsRepository,
    WalletObligationsService,
  ],
})
export class WalletModule {}
