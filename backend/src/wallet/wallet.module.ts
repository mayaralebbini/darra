import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { PaymentExecutionRepository } from './payment-execution.repository';
import { PaymentExecutionService } from './payment-execution.service';
import { WalletLedgerPaymentsController } from './wallet-ledger-payments.controller';
import { WalletLedgerRepository } from './wallet-ledger.repository';
import { WalletLedgerService } from './wallet-ledger.service';
import { WalletLedgerTransactionsController } from './wallet-ledger-transactions.controller';
import { WalletObligationsRepository } from './wallet-obligations.repository';
import { WalletObligationsService } from './wallet-obligations.service';
import { WalletController } from './wallet.controller';
import { WalletRepository } from './wallet.repository';
import { WalletService } from './wallet.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [
    WalletController,
    WalletLedgerTransactionsController,
    WalletLedgerPaymentsController,
  ],

  providers: [
    WalletRepository,
    WalletService,
    WalletObligationsRepository,
    WalletObligationsService,
    PaymentExecutionRepository,
    PaymentExecutionService,
    WalletLedgerRepository,
    WalletLedgerService,
  ],

  exports: [
    WalletRepository,
    WalletService,
    WalletObligationsRepository,
    WalletObligationsService,
    PaymentExecutionRepository,
    PaymentExecutionService,
    WalletLedgerRepository,
    WalletLedgerService,
  ],
})
export class WalletModule {}
