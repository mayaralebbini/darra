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
import { AssociationJoinRequestsService } from './association-join-requests.service';

@ApiTags('Association Join Requests')
@ApiBearerAuth()
@Controller('association-join-requests')
@UseGuards(AccessTokenGuard)
export class AssociationJoinRequestsController {
  constructor(private readonly service: AssociationJoinRequestsService) {}

  @Patch(':requestId/cancel')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Cancel the authenticated applicant join request',
  })
  @SuccessResponse(
    'ASSOCIATION_JOIN_REQUEST_CANCELLED',
    'Join request cancelled successfully.',
  )
  cancelJoinRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'requestId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    requestId: string,
  ) {
    return this.service.cancelJoinRequest(requestId, user.id);
  }

  @Patch(':requestId/approve')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Approve a pending Jam3ete join request',
  })
  @SuccessResponse(
    'ASSOCIATION_JOIN_REQUEST_APPROVED',
    'Join request approved successfully.',
  )
  approveJoinRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'requestId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    requestId: string,
  ) {
    return this.service.approveJoinRequest(requestId, user.id);
  }

  @Patch(':requestId/reject')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reject a pending Jam3ete join request',
  })
  @SuccessResponse(
    'ASSOCIATION_JOIN_REQUEST_REJECTED',
    'Join request rejected.',
  )
  rejectJoinRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'requestId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    requestId: string,
  ) {
    return this.service.rejectJoinRequest(requestId, user.id);
  }
}
