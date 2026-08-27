import {
  Body,
  Controller,
  Delete,
  Get,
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
import { AssociationMembersService } from './association-members.service';
import { UpdateAssociationMemberSharesDto } from './dto/update-association-member-shares.dto';

@ApiTags('Associations')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('associations')
export class AssociationMembersController {
  constructor(private readonly membersService: AssociationMembersService) {}

  @Get(':associationId/management/members')
  @ApiOperation({
    summary: 'Get Jam3ete members and share management data',
  })
  @SuccessResponse(
    'ASSOCIATION_MEMBERS_LOADED',
    'Jam3ete members loaded successfully.',
  )
  getManagementMembers(
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.membersService.getManagementMembers(associationId, user.id);
  }

  @Patch(':associationId/members/:memberId/shares')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Update a Jam3ete member share count',
  })
  @SuccessResponse(
    'ASSOCIATION_MEMBER_SHARES_UPDATED',
    'Member shares updated successfully.',
  )
  updateMemberShares(
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
    @Param('memberId', new ParseUUIDPipe({ version: '4' }))
    memberId: string,
    @Body() dto: UpdateAssociationMemberSharesDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.membersService.updateMemberShares(
      associationId,
      memberId,
      dto,
      user.id,
    );
  }

  @Delete(':associationId/members/:memberId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Remove an approved Jam3ete member',
  })
  @SuccessResponse('ASSOCIATION_MEMBER_REMOVED', 'Member removed successfully.')
  removeMember(
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
    @Param('memberId', new ParseUUIDPipe({ version: '4' }))
    memberId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.membersService.removeMember(associationId, memberId, user.id);
  }
}
