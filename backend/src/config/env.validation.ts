import { plainToInstance, Transform } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Max,
  Min,
  MinLength,
  validateSync,
} from 'class-validator';

class EnvironmentVariables {
  @IsOptional()
  @IsIn(['development', 'test', 'production'])
  NODE_ENV?: string;

  @IsOptional()
  @Transform(({ value }) => Number(value))
  @IsInt()
  @Min(1)
  @Max(65535)
  PORT?: number;

  @IsOptional()
  @IsString()
  CORS_ORIGINS?: string;

  @IsOptional()
  @IsString()
  @MinLength(32)
  JWT_ACCESS_SECRET?: string;

  @IsOptional()
  @IsString()
  @MinLength(32)
  JWT_REFRESH_SECRET?: string;

  @IsOptional()
  @Transform(({ value }) => Number(value))
  @IsInt()
  @Min(60)
  JWT_ACCESS_TTL_SECONDS?: number;

  @IsOptional()
  @Transform(({ value }) => Number(value))
  @IsInt()
  @Min(60)
  JWT_REFRESH_TTL_SECONDS?: number;

  @IsOptional()
  @Transform(({ value }) => Number(value))
  @IsInt()
  @Min(60)
  JWT_REMEMBER_ME_REFRESH_TTL_SECONDS?: number;

  @IsOptional()
  @Transform(({ value }: { value: unknown }) => Number(value))
  @IsInt()
  @Min(60)
  PASSWORD_RECOVERY_TTL_SECONDS?: number;

  @IsOptional()
  @IsString()
  @MinLength(1)
  TERMS_VERSION?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  RENTALS_SHARE_APP_LINK?: string;

  @IsOptional()
  @IsIn(['local', 's3'])
  ATTACHMENT_STORAGE_DRIVER?: string;

  @IsOptional()
  @IsString()
  @MinLength(1)
  ATTACHMENT_STORAGE_LOCAL_DIR?: string;

  @IsOptional()
  @IsIn(['true', 'false'])
  ATTACHMENT_S3_FORCE_PATH_STYLE?: string;
}

export function validateEnvironment(
  config: Record<string, unknown>,
): Record<string, unknown> {
  const validatedConfig = plainToInstance(EnvironmentVariables, config, {
    enableImplicitConversion: false,
  });

  const errors = validateSync(validatedConfig, {
    skipMissingProperties: false,
  });

  if (errors.length > 0) {
    const messages = errors.flatMap((error) =>
      Object.values(error.constraints ?? {}),
    );

    throw new Error(`Environment validation failed: ${messages.join('; ')}`);
  }

  return {
    ...config,
    ...validatedConfig,
  };
}
