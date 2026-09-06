import { ApiProperty } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class WithdrawAssociationSharesDto {
  @ApiProperty({
    type: [String],
    description:
      'Selected owned association share UUIDs to withdraw before the official start date.',
  })
  @Allow()
  shareIds!: unknown;
}
