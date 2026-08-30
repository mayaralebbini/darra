import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiOperation,
  ApiParam,
  ApiTags,
} from '@nestjs/swagger';

import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminUsersService } from './admin-users.service';
import { AdminUserStatusDto } from './dto/admin-user-status.dto';
import { AdminUsersQueryDto } from './dto/admin-users-query.dto';

interface AuthenticatedAdminRequest {
  user?: {
    id?: string;
  };
}

@ApiTags('Administration')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard, AdminAccessGuard)
@Controller('admin/users')
export class AdminUsersController {
  constructor(private readonly service: AdminUsersService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'List registered DARRA users for administrator management',
  })
  @SuccessResponse(
    'ADMIN_USERS_RETRIEVED',
    'Administration users retrieved successfully.',
  )
  listUsers(@Query() query: AdminUsersQueryDto) {
    return this.service.listUsers(query);
  }

  @Get(':userId/summary')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Read one registered user association, mock-card, and simulated transaction summary',
  })
  @ApiParam({
    name: 'userId',
    description: 'Registered user UUID',
  })
  @SuccessResponse(
    'ADMIN_USER_SUMMARY_RETRIEVED',
    'Administration user summary retrieved successfully.',
  )
  getUserSummary(
    @Param('userId', new ParseUUIDPipe({ version: '4' }))
    userId: string,
  ) {
    return this.service.getUserSummary(userId);
  }

  @Get(':userId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read one registered DARRA user for administrator oversight',
  })
  @ApiParam({
    name: 'userId',
    description: 'Registered user UUID',
  })
  @SuccessResponse(
    'ADMIN_USER_RETRIEVED',
    'Administration user retrieved successfully.',
  )
  getUser(
    @Param('userId', new ParseUUIDPipe({ version: '4' }))
    userId: string,
  ) {
    return this.service.getUser(userId);
  }

  @Patch(':userId/status')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Activate or deactivate a registered DARRA user account',
  })
  @ApiParam({
    name: 'userId',
    description: 'Registered user UUID',
  })
  @SuccessResponse('ADMIN_USER_STATUS_UPDATED', 'User account status updated.')
  updateUserStatus(
    @Param('userId', new ParseUUIDPipe({ version: '4' }))
    userId: string,
    @Body() body: AdminUserStatusDto,
    @Req() request: AuthenticatedAdminRequest,
  ) {
    return this.service.updateUserStatus({
      actorAdminId: request.user?.id ?? '',
      targetUserId: userId,
      nextStatus: body.status,
    });
  }
}
