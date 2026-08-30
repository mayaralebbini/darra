import {
  IsIn,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';

const ADMIN_ASSOCIATION_STATUSES = [
  'OPEN_FOR_JOINING',
  'FULL',
  'READY_TO_START',
  'ACTIVE',
  'COMPLETED',
  'SUSPENDED',
  'CANCELLED',
] as const;

export class AdminAssociationsQueryDto {
  @IsOptional()
  @IsString()
  @MaxLength(160)
  search?: string;

  @IsOptional()
  @IsIn(['PUBLIC', 'PRIVATE'])
  visibility?: 'PUBLIC' | 'PRIVATE';

  @IsOptional()
  @IsIn(ADMIN_ASSOCIATION_STATUSES)
  status?:
    | 'OPEN_FOR_JOINING'
    | 'FULL'
    | 'READY_TO_START'
    | 'ACTIVE'
    | 'COMPLETED'
    | 'SUSPENDED'
    | 'CANCELLED';

  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/)
  startFrom?: string;

  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/)
  startTo?: string;

  @IsOptional()
  @Matches(/^[1-9]\d*$/)
  page?: string;

  @IsOptional()
  @Matches(/^[1-9]\d*$/)
  pageSize?: string;
}
