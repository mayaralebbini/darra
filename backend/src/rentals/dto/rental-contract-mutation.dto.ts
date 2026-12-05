import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class CreateRentalContractDto {
  @ApiProperty({
    type: String,
    example: 'Apartment 12 Rental',
  })
  @Allow()
  contractName!: unknown;

  @ApiProperty({
    type: String,
    example: '2026-09-01',
  })
  @Allow()
  startDate!: unknown;

  @ApiProperty({
    type: String,
    example: '2027-08-31',
  })
  @Allow()
  endDate!: unknown;

  @ApiPropertyOptional({
    type: String,
    enum: ['RESIDENTIAL', 'COMMERCIAL', 'VEHICLE', 'MACHINERY'],
    default: 'RESIDENTIAL',
    description: 'Rental category. Omitted by older clients (RESIDENTIAL).',
  })
  @Allow()
  category?: unknown;

  @ApiPropertyOptional({
    type: String,
    enum: ['DAY', 'WEEK', 'MONTH'],
    default: 'MONTH',
    description:
      'Pricing unit allowed for the category / subtype (see GET /rentals/categories).',
  })
  @Allow()
  pricingUnit?: unknown;

  @ApiPropertyOptional({
    type: Number,
    example: 450,
    description:
      'Monthly rent. Required for MONTH pricing unless unitPrice is sent; must be omitted or null for DAY / WEEK.',
  })
  @Allow()
  monthlyRent?: unknown;

  @ApiPropertyOptional({
    type: Number,
    example: 1,
    enum: [1, 3, 6, 12],
    description:
      'Monthly billing frequency (12 = commercial only). Must be omitted or null for DAY / WEEK.',
  })
  @Allow()
  paymentFrequencyMonths?: unknown;

  @ApiPropertyOptional({
    type: Number,
    example: 35,
    description:
      'Price per pricing unit in JOD (daily / weekly / monthly). Required for DAY / WEEK.',
  })
  @Allow()
  unitPrice?: unknown;

  @ApiPropertyOptional({
    type: Number,
    example: 7,
    description:
      'Units per installment: MONTH 1/3/6(/12 commercial), DAY 7/30, WEEK 1/2. Ignored for single-payment DAY (<= 30 days) and WEEK (<= 28 days) contracts.',
  })
  @Allow()
  billingEveryUnits?: unknown;

  @ApiPropertyOptional({
    type: Number,
    example: 0,
    default: 0,
    description:
      'Informational refundable security deposit in JOD. Never charged.',
  })
  @Allow()
  securityDepositAmount?: unknown;

  @ApiProperty({
    type: String,
    example: 'Training rental contract.',
  })
  @Allow()
  description!: unknown;

  @ApiProperty({
    type: String,
    example: 'Rent follows the simulated schedule shown in DARRA.',
  })
  @Allow()
  terms!: unknown;

  @ApiProperty({
    type: String,
    example: '',
  })
  @Allow()
  notes!: unknown;

  @ApiProperty({
    type: Object,
    example: {
      received: true,
      amount: 900,
    },
  })
  @Allow()
  upfront!: unknown;

  @ApiProperty({
    type: Object,
    example: {
      name: 'Al Yasmeen Apartment',
      type: 'APARTMENT',
      governorate: 'Amman',
      cityArea: 'Khalda',
      detailedAddress: 'Training address only',
      buildingNumber: '12',
      floorNumber: '3',
      unitNumber: '12',
      rooms: 3,
      bathrooms: 2,
      approximateAreaSqM: 130,
      furnished: false,
      description: 'Synthetic property used for the training project.',
    },
    description:
      'Asset information. `subtype` (canonical asset code) and `attributes` (category-specific fields validated by the backend registry) are optional for residential requests; `type` is the legacy residential type.',
  })
  @Allow()
  property!: unknown;
}

export class ResubmitRentalContractDto extends CreateRentalContractDto {
  @ApiProperty({
    type: Number,
    example: 2,
    minimum: 1,
  })
  @Allow()
  expectedRevisionNumber!: unknown;

  @ApiPropertyOptional({
    type: [String],
    format: 'uuid',
    maxItems: 5,
    description:
      'Optional exact ordered contract image set of the new revision. Each ID is either a page of the returned revision or a staged upload. When omitted, the returned revision pages are carried over unchanged and staged uploads are discarded.',
  })
  @Allow()
  attachmentIds?: unknown;
}
