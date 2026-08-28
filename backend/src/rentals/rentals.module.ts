import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { RentalsController } from './rentals.controller';
import { RentalsRepository } from './rentals.repository';
import { RentalsService } from './rentals.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [RentalsController],

  providers: [RentalsRepository, RentalsService],

  exports: [RentalsRepository, RentalsService],
})
export class RentalsModule {}
