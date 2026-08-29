import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';

import { AssociationsModule } from './associations/associations.module';
import { AuthModule } from './auth/auth.module';
import configuration from './config/configuration';
import { validateEnvironment } from './config/env.validation';
import { DatabaseModule } from './database/database.module';
import { HealthModule } from './health/health.module';
import { RentalsModule } from './rentals/rentals.module';
import { WalletModule } from './wallet/wallet.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      cache: true,
      load: [configuration],
      validate: validateEnvironment,
    }),
    DatabaseModule,
    HealthModule,
    AuthModule,
    AssociationsModule,
    RentalsModule,
    WalletModule,
  ],
})
export class AppModule {}
