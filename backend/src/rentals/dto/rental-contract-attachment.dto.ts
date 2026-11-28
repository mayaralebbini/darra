import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Allow, IsOptional, IsString } from 'class-validator';

export class UploadRentalContractAttachmentDto {
  @ApiProperty({
    type: 'string',
    format: 'binary',
    description:
      'Contract page photograph. JPEG, PNG or WebP, at most 5 MB. The format is verified from the file contents.',
  })
  @IsOptional()
  file?: unknown;

  @ApiPropertyOptional({
    format: 'uuid',
    description:
      'Optional page of the current editable set to replace. The new image keeps the replaced page position.',
  })
  @IsOptional()
  @IsString()
  replaceAttachmentId?: string;
}

export class ReorderRentalContractAttachmentsDto {
  @ApiProperty({
    type: [String],
    format: 'uuid',
    description:
      'Every attachment ID of the current editable set, in the desired page order.',
  })
  @Allow()
  attachmentIds!: unknown;
}

export class ListRentalContractAttachmentsQueryDto {
  @ApiPropertyOptional({
    example: '1',
    description:
      'Revision to list. Defaults to the latest revision of the contract.',
  })
  @IsOptional()
  @IsString()
  revisionNumber?: string;
}
