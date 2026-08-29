import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import { RentalContractCommandRepository } from './rental-contract-command.repository';
import { RentalContractCommandService } from './rental-contract-command.service';
import { RentalContractDetailsController } from './rental-contract-details.controller';
import { RentalContractDetailsRepository } from './rental-contract-details.repository';
import { RentalContractDetailsService } from './rental-contract-details.service';
import { RentalContractEditRepository } from './rental-contract-edit.repository';
import { RentalContractEditService } from './rental-contract-edit.service';
import { RentalLinkVerificationController } from './rental-link-verification.controller';
import { RentalLinkVerificationRepository } from './rental-link-verification.repository';
import { RentalLinkVerificationService } from './rental-link-verification.service';
import {
  RentalTerminationContractController,
  RentalTerminationRequestController,
} from './rental-termination.controller';
import { RentalTerminationRepository } from './rental-termination.repository';
import { RentalTerminationService } from './rental-termination.service';
import { RentalsController } from './rentals.controller';
import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';
import { RentalTenantReviewController } from './rental-tenant-review.controller';
import { RentalTenantReviewRepository } from './rental-tenant-review.repository';
import { RentalTenantReviewService } from './rental-tenant-review.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [
    RentalsController,
    RentalLinkVerificationController,
    RentalTenantReviewController,
    RentalContractDetailsController,
    RentalTerminationContractController,
    RentalTerminationRequestController,
  ],

  providers: [
    RentalContractCalculatorService,
    RentalContractCommandRepository,
    RentalContractCommandService,
    RentalContractDetailsRepository,
    RentalContractDetailsService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalLinkVerificationRepository,
    RentalLinkVerificationService,
    RentalTerminationRepository,
    RentalTerminationService,
    RentalsRepository,
    RentalsService,
    RentalTenantReviewRepository,
    RentalTenantReviewService,
  ],

  exports: [
    RentalContractCalculatorService,
    RentalContractCommandRepository,
    RentalContractCommandService,
    RentalContractDetailsRepository,
    RentalContractDetailsService,
    RentalContractEditRepository,
    RentalContractEditService,
    RentalLinkVerificationRepository,
    RentalLinkVerificationService,
    RentalTerminationRepository,
    RentalTerminationService,
    RentalsRepository,
    RentalsService,
    RentalTenantReviewRepository,
    RentalTenantReviewService,
  ],
})
export class RentalsModule {}
