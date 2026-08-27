import { ApiProperty } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class UpdateAssociationMemberSharesDto {
  @ApiProperty({
    type: Number,
    example: 2,
    minimum: 1,
    description: 'New total number of shares owned by the selected member.',
  })
  @Allow()
  sharesCount!: unknown;
}
