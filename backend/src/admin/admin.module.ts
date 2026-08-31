import { Module } from '@nestjs/common';

import { AuthTokenModule } from '../auth/security/auth-token.module';

import { AdminAccessGuard } from './admin-access.guard';

import { AdminAssociationsController } from './admin-associations.controller';
import { AdminAssociationsRepository } from './admin-associations.repository';
import { AdminAssociationsService } from './admin-associations.service';

import { AdminDashboardController } from './admin-dashboard.controller';
import { AdminDashboardRepository } from './admin-dashboard.repository';
import { AdminDashboardService } from './admin-dashboard.service';

import { AdminRentalsController } from './admin-rentals.controller';
import { AdminRentalsRepository } from './admin-rentals.repository';
import { AdminRentalsService } from './admin-rentals.service';

import { AdminTransactionsController } from './admin-transactions.controller';
import { AdminTransactionsRepository } from './admin-transactions.repository';
import { AdminTransactionsService } from './admin-transactions.service';

import { AdminUsersController } from './admin-users.controller';
import { AdminUsersRepository } from './admin-users.repository';
import { AdminUsersService } from './admin-users.service';

@Module({
  imports: [AuthTokenModule],

  controllers: [
    AdminDashboardController,
    AdminUsersController,
    AdminAssociationsController,
    AdminRentalsController,
    AdminTransactionsController,
  ],

  providers: [
    AdminAccessGuard,

    AdminDashboardRepository,
    AdminDashboardService,

    AdminUsersRepository,
    AdminUsersService,

    AdminAssociationsRepository,
    AdminAssociationsService,

    AdminRentalsRepository,
    AdminRentalsService,

    AdminTransactionsRepository,
    AdminTransactionsService,
  ],

  exports: [AdminAccessGuard],
})
export class AdminModule {}
