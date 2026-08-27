import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AssociationCreationRepository } from './association-creation.repository';
import { AssociationCreationService } from './association-creation.service';
import { AssociationsController } from './associations.controller';
import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';

@Module({
  imports: [AuthTokenModule],
  controllers: [AssociationsController],
  providers: [
    AssociationsRepository,
    AssociationsService,
    AssociationCreationRepository,
    AssociationCreationService,
  ],
  exports: [
    AssociationsRepository,
    AssociationsService,
    AssociationCreationRepository,
    AssociationCreationService,
  ],
})
export class AssociationsModule {}
