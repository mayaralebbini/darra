import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AssociationCreationRepository } from './association-creation.repository';
import { AssociationCreationService } from './association-creation.service';
import { AssociationJoinRequestsController } from './association-join-requests.controller';
import { AssociationJoinRequestsRepository } from './association-join-requests.repository';
import { AssociationJoinRequestsService } from './association-join-requests.service';
import { AssociationsController } from './associations.controller';
import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [AssociationsController, AssociationJoinRequestsController],

  providers: [
    AssociationsRepository,
    AssociationsService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,
  ],

  exports: [
    AssociationsRepository,
    AssociationsService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,
  ],
})
export class AssociationsModule {}
