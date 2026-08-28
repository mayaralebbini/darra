import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import { RentalContractCommandRepository } from './rental-contract-command.repository';
import { RentalContractCommandService } from './rental-contract-command.service';
import { RentalContractEditRepository } from './rental-contract-edit.repository';
import { RentalContractEditService } from './rental-contract-edit.service';
import { RentalLinkVerificationController } from './rental-link-verification.controller';
import { RentalLinkVerificationRepository } from './rental-link-verification.repository';
import { RentalLinkVerificationService } from './rental-link-verification.service';
import { RentalsController } from './rentals.controller';
import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [RentalsController, RentalLinkVerificationController],

  providers: [
    RentalContractCalculatorService,
    RentalContractCommandRepository,
    RentalContractCommandService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalLinkVerificationRepository,
    RentalLinkVerificationService,
    RentalsRepository,
    RentalsService,
  ],

  exports: [
    RentalContractCalculatorService,
    RentalContractCommandRepository,
    RentalContractCommandService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalLinkVerificationRepository,
    RentalLinkVerificationService,
    RentalsRepository,
    RentalsService,
  ],
})
export class RentalsModule {}
