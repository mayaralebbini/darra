import {
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { NotificationsService } from './notifications.service';

@ApiTags('Notifications')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly service: NotificationsService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Read the authenticated user notification inbox',
  })
  @SuccessResponse(
    'NOTIFICATIONS_RETRIEVED',
    'Notifications retrieved successfully.',
  )
  listNotifications(
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: unknown,
  ) {
    return this.service.listNotifications(user.id, query);
  }

  @Patch('read-all')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Mark all authenticated user notifications as read',
  })
  @SuccessResponse(
    'ALL_NOTIFICATIONS_MARKED_READ',
    'All notifications marked as read.',
  )
  markAllRead(@CurrentUser() user: AuthenticatedUser) {
    return this.service.markAllRead(user.id);
  }

  @Patch(':notificationId/read')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Mark one authenticated user notification as read',
  })
  @SuccessResponse('NOTIFICATION_MARKED_READ', 'Notification marked as read.')
  markRead(
    @CurrentUser() user: AuthenticatedUser,
    @Param('notificationId')
    notificationId: string,
  ) {
    return this.service.markNotificationRead(user.id, notificationId);
  }
}
