import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { HomeController } from './home.controller';
import { HomeRepository } from './home.repository';
import { HomeService } from './home.service';

@Module({
  imports: [AuthTokenModule],
  controllers: [HomeController],
  providers: [HomeRepository, HomeService],
})
export class HomeModule {}
