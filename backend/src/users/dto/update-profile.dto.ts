import { ApiProperty } from '@nestjs/swagger';

export class UpdateProfileDto {
  @ApiProperty({
    example: 'Rana Ahmad Khalil',
    description: 'Normalized display name for the authenticated user.',
  })
  fullName!: string;

  @ApiProperty({
    example: 'rana.updated',
    description: 'Normalized unique username without a leading @.',
  })
  username!: string;
}
