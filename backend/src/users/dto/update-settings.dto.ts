import { ApiProperty } from '@nestjs/swagger';

export class UpdateSettingsDto {
  @ApiProperty({
    example: false,
    description:
      'Controls the authenticated user in-app notification preference.',
  })
  inAppNotificationsEnabled!: boolean;
}
