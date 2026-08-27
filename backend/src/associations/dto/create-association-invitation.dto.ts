import { Transform } from 'class-transformer';
import {
  IsInt,
  IsNotEmpty,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';

export class CreateAssociationInvitationDto {
  @Transform(({ value }: { value: unknown }) => {
    if (typeof value !== 'string') {
      return value;
    }

    const trimmed = value.trim();

    return trimmed.startsWith('@') ? trimmed.slice(1).trim() : trimmed;
  })
  @IsString()
  @IsNotEmpty()
  @MaxLength(30)
  username!: string;

  @IsInt()
  @Min(1)
  @Max(50)
  requestedShares!: number;
}
