import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import { RentalContractEditRepository } from './rental-contract-edit.repository';
import { RentalContractEditService } from './rental-contract-edit.service';
import { RentalsController } from './rentals.controller';
import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [RentalsController],

  providers: [
    RentalContractCalculatorService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalsRepository,
    RentalsService,
  ],

  exports: [
    RentalContractCalculatorService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalsRepository,
    RentalsService,
  ],
})
export class RentalsModule {}
