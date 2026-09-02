import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiBody, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { CreateMockPaymentCardDto } from './dto/create-mock-payment-card.dto';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UpdateSettingsDto } from './dto/update-settings.dto';
import { UsersService } from './users.service';

@ApiTags('Users')
@ApiBearerAuth()
@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @Get('me/profile')
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Get the authenticated DARRA user profile',
  })
  @SuccessResponse('PROFILE_RETRIEVED', 'User profile retrieved successfully.')
  getMyProfile(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getMyProfile(user.id);
  }

  @Patch('me/profile')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Update the authenticated DARRA user profile',
  })
  @ApiBody({
    type: UpdateProfileDto,
  })
  @SuccessResponse('PROFILE_UPDATED', 'Profile updated successfully.')
  updateMyProfile(
    @CurrentUser() user: AuthenticatedUser,
    @Body() body: unknown,
  ) {
    return this.usersService.updateMyProfile(user.id, body);
  }

  @Get('me/settings')
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Get the authenticated user settings',
  })
  @SuccessResponse('SETTINGS_RETRIEVED', 'Settings retrieved successfully.')
  getMySettings(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getMySettings(user.id);
  }

  @Patch('me/settings')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Update the in-app notification preference',
  })
  @ApiBody({
    type: UpdateSettingsDto,
  })
  @SuccessResponse('SETTINGS_UPDATED', 'Settings updated successfully.')
  updateMySettings(
    @CurrentUser() user: AuthenticatedUser,
    @Body() body: unknown,
  ) {
    return this.usersService.updateMySettings(user.id, body);
  }

  @Get('me/mock-payment-card')
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Get the authenticated user mock payment card',
  })
  @SuccessResponse(
    'MOCK_PAYMENT_CARD_RETRIEVED',
    'Mock payment card retrieved successfully.',
  )
  getMyMockPaymentCard(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.getMyMockPaymentCard(user.id);
  }

  @Post('me/mock-payment-card')
  @HttpCode(HttpStatus.CREATED)
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Create a synthetic mock payment card',
  })
  @SuccessResponse(
    'MOCK_PAYMENT_CARD_CREATED',
    'Mock payment card created successfully.',
  )
  createMyMockPaymentCard(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: CreateMockPaymentCardDto,
  ) {
    void dto;

    return this.usersService.createMyMockPaymentCard(user.id);
  }

  @Delete('me/mock-payment-card')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiOperation({
    summary: 'Remove the authenticated user mock payment card',
  })
  @SuccessResponse(
    'MOCK_PAYMENT_CARD_REMOVED',
    'Mock payment card removed successfully.',
  )
  removeMyMockPaymentCard(@CurrentUser() user: AuthenticatedUser) {
    return this.usersService.removeMyMockPaymentCard(user.id);
  }
}
