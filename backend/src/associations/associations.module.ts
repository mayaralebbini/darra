import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AssociationCreationRepository } from './association-creation.repository';
import { AssociationCreationService } from './association-creation.service';
import { AssociationInvitationsController } from './association-invitations.controller';
import { AssociationInvitationsRepository } from './association-invitations.repository';
import { AssociationInvitationsService } from './association-invitations.service';
import { AssociationJoinRequestsController } from './association-join-requests.controller';
import { AssociationJoinRequestsRepository } from './association-join-requests.repository';
import { AssociationJoinRequestsService } from './association-join-requests.service';
import { AssociationsController } from './associations.controller';
import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';
import { ReceivedAssociationInvitationsController } from './received-association-invitations.controller';

@Module({
  imports: [AuthTokenModule],

  controllers: [
    AssociationsController,
    AssociationJoinRequestsController,
    AssociationInvitationsController,
    ReceivedAssociationInvitationsController,
  ],

  providers: [
    AssociationsRepository,
    AssociationsService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,

    AssociationInvitationsRepository,
    AssociationInvitationsService,
  ],

  exports: [
    AssociationsRepository,
    AssociationsService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,

    AssociationInvitationsRepository,
    AssociationInvitationsService,
  ],
})
export class AssociationsModule {}
