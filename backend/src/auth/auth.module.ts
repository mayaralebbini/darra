import { Module } from '@nestjs/common';

import { UsersModule } from '../users/users.module';
import { PasswordService } from './security/password.service';

@Module({
  imports: [UsersModule],
  providers: [PasswordService],
  exports: [PasswordService],
})
export class AuthModule {}
