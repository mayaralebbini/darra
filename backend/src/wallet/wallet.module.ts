import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { PaymentExecutionRepository } from './payment-execution.repository';
import { PaymentExecutionService } from './payment-execution.service';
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
    PaymentExecutionRepository,
    PaymentExecutionService,
  ],

  exports: [
    WalletRepository,
    WalletService,
    WalletObligationsRepository,
    WalletObligationsService,
    PaymentExecutionRepository,
    PaymentExecutionService,
  ],
})
export class WalletModule {}
