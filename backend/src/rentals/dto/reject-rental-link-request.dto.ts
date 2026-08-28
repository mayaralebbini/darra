import { ApiPropertyOptional } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class RejectRentalLinkRequestDto {
  @ApiPropertyOptional({
    type: String,
    nullable: true,
    example: 'This is not the intended tenant account.',
    description:
      'Optional landlord reason for rejecting the tenant verification request.',
  })
  @Allow()
  reason?: unknown;
}
