import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class RentalTenantReviewDecisionDto {
  @ApiProperty({
    example: 2,
    description:
      'Exact latest backend-authoritative rental contract revision being reviewed.',
  })
  @Allow()
  revisionNumber!: unknown;

  @ApiPropertyOptional({
    type: [String],
    format: 'uuid',
    description:
      'Optional ordered contract image IDs the tenant reviewed. On approval they must match the latest revision exactly.',
  })
  @Allow()
  attachmentIds?: unknown;

  @ApiPropertyOptional({
    type: Boolean,
    example: true,
    description:
      'Approval only: the tenant confirms holding a valid driving license. Required (true) to approve VEHICLE contracts; ignored otherwise. No license number is collected.',
  })
  @Allow()
  drivingLicenseConfirmed?: unknown;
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
