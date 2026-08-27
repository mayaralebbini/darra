import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AuthService } from './auth.service';
import { CurrentUser } from './decorators/current-user.decorator';
import { AcceptTermsDto } from './dto/accept-terms.dto';
import { ForgotPasswordDto } from './dto/forgot-password.dto';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { RegisterDto } from './dto/register.dto';
import { ResetPasswordDto } from './dto/reset-password.dto';
import type { AuthenticatedUser } from './interfaces/authenticated-user.interface';
import { AccessTokenGuard } from './security/access-token.guard';

@ApiTags('Authentication')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('register')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Create a DARRA training account',
  })
  @SuccessResponse(
    'ACCOUNT_CREATED',
    'Your account has been created successfully.',
  )
  register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @Post('login')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Authenticate a DARRA user',
  })
  @SuccessResponse('LOGIN_SUCCESS', 'Welcome back.')
  login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Refresh an authenticated DARRA session',
  })
  @SuccessResponse(
    'TOKEN_REFRESHED',
    'Authentication tokens refreshed successfully.',
  )
  refresh(@Body() dto: RefreshTokenDto) {
    return this.authService.refresh(dto);
  }

  @Post('logout')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Sign out from a DARRA session',
  })
  @SuccessResponse('LOGOUT_SUCCESS', 'You have been signed out successfully.')
  logout(@Body() dto: RefreshTokenDto) {
    return this.authService.logout(dto);
  }

  @Post('terms/accept')
  @HttpCode(HttpStatus.OK)
  @UseGuards(AccessTokenGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Accept the current Terms and Conditions after login',
  })
  @SuccessResponse(
    'TERMS_ACCEPTED',
    'Terms and Conditions accepted successfully.',
  )
  acceptTerms(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: AcceptTermsDto,
  ) {
    return this.authService.acceptTerms(user.id, dto);
  }

  @Post('forgot-password')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Create a synthetic password recovery context for training',
  })
  @SuccessResponse(
    'PASSWORD_RECOVERY_CONTEXT_CREATED',
    'Password recovery context created for the training flow.',
  )
  forgotPassword(@Body() dto: ForgotPasswordDto) {
    return this.authService.forgotPassword(dto);
  }

  @Post('reset-password')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reset a password using a synthetic training recovery context',
  })
  @SuccessResponse(
    'PASSWORD_RESET_SUCCESS',
    'Your password has been reset successfully.',
  )
  resetPassword(@Body() dto: ResetPasswordDto) {
    return this.authService.resetPassword(dto);
  }
}
