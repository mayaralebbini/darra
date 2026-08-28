import { ApiProperty } from '@nestjs/swagger';
import { Allow } from 'class-validator';

export class UpdateAssociationScheduleDto {
  @ApiProperty({
    example: 1,
    description:
      'Authoritative schedule version returned by the latest schedule read.',
  })
  @Allow()
  version!: unknown;

  @ApiProperty({
    type: 'array',
    description:
      'Complete receiving-turn assignment set. Every turn must appear exactly once.',
    example: [
      {
        turnNumber: 1,
        memberId: '11111111-1111-4111-8111-111111111111',
      },
      {
        turnNumber: 2,
        memberId: null,
      },
    ],
  })
  @Allow()
  assignments!: unknown;
}
