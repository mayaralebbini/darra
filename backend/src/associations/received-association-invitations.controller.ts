import { Controller, Get, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationInvitationsService } from './association-invitations.service';

@ApiTags('Association Invitations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('users/me/association-invitations')
export class ReceivedAssociationInvitationsController {
  constructor(
    private readonly invitationsService: AssociationInvitationsService,
  ) {}

  @Get()
  @ApiOperation({
    summary: 'Load Jam3ete invitations received by the authenticated user',
  })
  @SuccessResponse(
    'RECEIVED_ASSOCIATION_INVITATIONS_LOADED',
    'Jam3ete invitations loaded successfully.',
  )
  getReceivedInvitations(@CurrentUser() user: AuthenticatedUser) {
    return this.invitationsService.getReceivedInvitations(user.id);
  }
}
