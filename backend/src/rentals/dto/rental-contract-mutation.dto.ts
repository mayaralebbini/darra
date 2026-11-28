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

  @ApiProperty({
    type: Number,
    example: 450,
  })
  @Allow()
  monthlyRent!: unknown;

  @ApiProperty({
    type: Number,
    example: 1,
    enum: [1, 3, 6],
  })
  @Allow()
  paymentFrequencyMonths!: unknown;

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
