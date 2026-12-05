import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { StorageModule } from '../storage/storage.module';
import { RentalContractCalculatorService } from './rental-contract-calculator.service';
import { RentalContractCommandRepository } from './rental-contract-command.repository';
import { RentalContractCommandService } from './rental-contract-command.service';
import {
  RentalAttachmentUploadErrorInterceptor,
  RentalContractAttachmentsController,
} from './rental-contract-attachments.controller';
import { RentalContractAttachmentsRepository } from './rental-contract-attachments.repository';
import { RentalContractAttachmentsService } from './rental-contract-attachments.service';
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
import { RentalCategoriesController } from './rental-categories.controller';
import { RentalsController } from './rentals.controller';
import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';
import { RentalTenantReviewController } from './rental-tenant-review.controller';
import { RentalTenantReviewRepository } from './rental-tenant-review.repository';
import { RentalTenantReviewService } from './rental-tenant-review.service';

@Module({
  imports: [AuthTokenModule, StorageModule],

  controllers: [
    RentalsController,
    RentalCategoriesController,
    RentalLinkVerificationController,
    RentalTenantReviewController,
    RentalContractDetailsController,
    RentalContractAttachmentsController,
    RentalTerminationContractController,
    RentalTerminationRequestController,
  ],

  providers: [
    RentalAttachmentUploadErrorInterceptor,
    RentalContractAttachmentsRepository,
    RentalContractAttachmentsService,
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
    RentalContractAttachmentsRepository,
    RentalContractAttachmentsService,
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
