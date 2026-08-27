import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AssociationsController } from './associations.controller';
import { AssociationsRepository } from './associations.repository';
import { AssociationsService } from './associations.service';

@Module({
  imports: [AuthTokenModule],
  controllers: [AssociationsController],
  providers: [AssociationsRepository, AssociationsService],
  exports: [AssociationsRepository, AssociationsService],
})
export class AssociationsModule {}
