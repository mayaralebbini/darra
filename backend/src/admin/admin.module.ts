import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminDashboardRepository } from './admin-dashboard.repository';
import { AdminDashboardService } from './admin-dashboard.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [AdminDashboardController],

  providers: [
    AdminAccessGuard,
    AdminDashboardRepository,
    AdminDashboardService,
  ],

  exports: [AdminAccessGuard],
})
export class AdminModule {}
