import { Transform } from 'class-transformer';
import {
  Equals,
  IsBoolean,
  IsEmail,
  IsString,
  Length,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';

function normalizeFullName(value: unknown): unknown {
  if (typeof value !== 'string') {
    return value;
  }

  return value.trim().replace(/\s+/g, ' ');
}

function normalizeLowercase(value: unknown): unknown {
  if (typeof value !== 'string') {
    return value;
  }

  return value.trim().toLowerCase();
}

function normalizeMobileNumber(value: unknown): unknown {
  if (typeof value !== 'string') {
    return value;
  }

  return value.trim().replace(/[\s-]+/g, '');
}

function trimString(value: unknown): unknown {
  if (typeof value !== 'string') {
    return value;
  }

  return value.trim();
}

export class RegisterDto {
  @Transform(({ value }: { value: unknown }) => normalizeFullName(value))
  @IsString()
  @Length(2, 100)
  fullName!: string;

  @Transform(({ value }: { value: unknown }) => normalizeLowercase(value))
  @IsString()
  @Length(3, 30)
  @Matches(/^[a-z0-9._]+$/)
  username!: string;

  @Transform(({ value }: { value: unknown }) => normalizeMobileNumber(value))
  @IsString()
  @Matches(/^\+?[0-9]{8,15}$/)
  mobileNumber!: string;

  @Transform(({ value }: { value: unknown }) => normalizeLowercase(value))
  @IsEmail()
  @MaxLength(254)
  email!: string;

  @IsString()
  @MinLength(8)
  @MaxLength(72)
  @Matches(/[A-Za-z]/)
  @Matches(/[0-9]/)
  password!: string;

  @IsString()
  @MinLength(8)
  @MaxLength(72)
  confirmPassword!: string;

  @IsBoolean()
  @Equals(true)
  termsAccepted!: boolean;

  @Transform(({ value }: { value: unknown }) => trimString(value))
  @IsString()
  @Length(1, 50)
  termsVersion!: string;
}
