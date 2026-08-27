import {
  Controller,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationInvitationsService } from './association-invitations.service';

@ApiTags('Associations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('association-invitations')
export class AssociationInvitationsController {
  constructor(
    private readonly invitationsService: AssociationInvitationsService,
  ) {}

  @Patch(':invitationId/cancel')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Cancel a pending Jam3ete invitation',
  })
  @SuccessResponse('ASSOCIATION_INVITATION_CANCELLED', 'Invitation cancelled.')
  cancelInvitation(
    @Param('invitationId', new ParseUUIDPipe({ version: '4' }))
    invitationId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.invitationsService.cancelInvitation(invitationId, user.id);
  }
}
