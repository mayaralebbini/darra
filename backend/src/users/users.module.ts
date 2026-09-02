import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { WalletModule } from '../wallet/wallet.module';
import { UserProfileRepository } from './user-profile.repository';
import { UsersController } from './users.controller';
import { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

@Module({
  imports: [AuthTokenModule, WalletModule],
  controllers: [UsersController],
  providers: [UsersRepository, UserProfileRepository, UsersService],
  exports: [UsersRepository, UsersService],
})
export class UsersModule {}
