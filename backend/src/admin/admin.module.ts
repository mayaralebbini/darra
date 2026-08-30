import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';
import { AdminAccessGuard } from './admin-access.guard';
import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminDashboardRepository } from './admin-dashboard.repository';
import { AdminDashboardService } from './admin-dashboard.service';
import { AdminUsersController } from './admin-users.controller';
import { AdminUsersRepository } from './admin-users.repository';
import { AdminUsersService } from './admin-users.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [AdminDashboardController, AdminUsersController],

  providers: [
    AdminAccessGuard,
    AdminDashboardRepository,
    AdminDashboardService,
    AdminUsersRepository,
    AdminUsersService,
  ],

  exports: [AdminAccessGuard],
})
export class AdminModule {}
