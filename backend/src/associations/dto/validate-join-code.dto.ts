import { Transform } from 'class-transformer';
import { IsString, Matches } from 'class-validator';

export class ValidateJoinCodeDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim().toUpperCase() : value,
  )
  @IsString()
  @Matches(/^[A-Z0-9]{6}$/)
  code!: string;
}
