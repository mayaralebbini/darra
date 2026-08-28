import { ApiProperty } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class RentalTenantReviewDecisionDto {
  @ApiProperty({
    example: 2,
    description:
      'Exact latest backend-authoritative rental contract revision being reviewed.',
  })
  @Allow()
  revisionNumber!: unknown;
}

export class ReturnRentalTenantReviewDto extends RentalTenantReviewDecisionDto {
  @ApiProperty({
    example: 'Please correct the property floor information.',
    description:
      'Meaningful tenant notes describing the requested contract changes.',
  })
  @Allow()
  notes!: unknown;
}
