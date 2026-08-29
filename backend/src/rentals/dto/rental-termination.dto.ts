import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsOptional, IsString } from 'class-validator';

export class CreateRentalTerminationRequestDto {
  @ApiProperty({
    description: 'Meaningful reason for requesting mutual termination.',
  })
  @IsString()
  reason!: string;
}

export class RejectRentalTerminationRequestDto {
  @ApiPropertyOptional({
    description: 'Optional response note when rejecting the request.',
    nullable: true,
  })
  @IsOptional()
  @IsString()
  note?: string | null;
}
