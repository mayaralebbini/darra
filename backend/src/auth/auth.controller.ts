import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';

import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AuthService } from './auth.service';
import { LoginDto } from './dto/login.dto';
import { RefreshTokenDto } from './dto/refresh-token.dto';
import { RegisterDto } from './dto/register.dto';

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
}
