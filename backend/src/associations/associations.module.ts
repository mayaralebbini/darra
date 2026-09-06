import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AssociationCreationRepository } from './association-creation.repository';
import { AssociationCreationService } from './association-creation.service';
import { AssociationHomeController } from './association-home.controller';
import { AssociationHomeRepository } from './association-home.repository';
import { AssociationHomeService } from './association-home.service';
import { AssociationInvitationsController } from './association-invitations.controller';
import { AssociationInvitationsRepository } from './association-invitations.repository';
import { AssociationInvitationsService } from './association-invitations.service';
import { AssociationJoinRequestsController } from './association-join-requests.controller';
import { AssociationJoinRequestsRepository } from './association-join-requests.repository';
import { AssociationJoinRequestsService } from './association-join-requests.service';
import { AssociationManagementController } from './association-management.controller';
import { AssociationManagementRepository } from './association-management.repository';
import { AssociationManagementService } from './association-management.service';
import { AssociationMembersController } from './association-members.controller';
import { AssociationMembersRepository } from './association-members.repository';
import { AssociationMembersService } from './association-members.service';
import { AssociationScheduleController } from './association-schedule.controller';
import { AssociationScheduleRepository } from './association-schedule.repository';
import { AssociationScheduleService } from './association-schedule.service';
import { AssociationsController } from './associations.controller';
import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';
import { ReceivedAssociationInvitationsController } from './received-association-invitations.controller';

@Module({
  imports: [AuthTokenModule],

  controllers: [
    AssociationsController,
    AssociationHomeController,
    AssociationJoinRequestsController,
    AssociationInvitationsController,
    ReceivedAssociationInvitationsController,
    AssociationMembersController,
    AssociationScheduleController,
    AssociationManagementController,
  ],

  providers: [
    AssociationsRepository,
    AssociationsService,

    AssociationHomeRepository,
    AssociationHomeService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,

    AssociationInvitationsRepository,
    AssociationInvitationsService,

    AssociationMembersRepository,
    AssociationMembersService,

    AssociationScheduleRepository,
    AssociationScheduleService,

    AssociationManagementRepository,
    AssociationManagementService,
  ],

  exports: [
    AssociationsRepository,
    AssociationsService,

    AssociationHomeRepository,
    AssociationHomeService,

    AssociationCreationRepository,
    AssociationCreationService,

    AssociationJoinRequestsRepository,
    AssociationJoinRequestsService,

    AssociationInvitationsRepository,
    AssociationInvitationsService,

    AssociationMembersRepository,
    AssociationMembersService,

    AssociationScheduleRepository,
    AssociationScheduleService,

    AssociationManagementRepository,
    AssociationManagementService,
  ],
})
export class AssociationsModule {}
