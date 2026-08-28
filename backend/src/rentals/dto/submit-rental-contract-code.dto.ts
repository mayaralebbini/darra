import { ApiProperty } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class SubmitRentalContractCodeDto {
  @ApiProperty({
    type: String,
    example: 'RNT9K2',
    minLength: 6,
    maxLength: 6,
    description: 'Six-character Rental Contract Code.',
  })
  @Allow()
  code!: unknown;
}
