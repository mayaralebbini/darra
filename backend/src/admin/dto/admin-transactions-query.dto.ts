import {
  IsIn,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
} from 'class-validator';

export class AdminTransactionsQueryDto {
  @IsOptional()
  @IsString()
  @MaxLength(80)
  transactionId?: string;

  @IsOptional()
  @IsString()
  @MaxLength(160)
  user?: string;

  @IsOptional()
  @IsIn(['JAM3ETE', 'RENTALS'])
  module?: 'JAM3ETE' | 'RENTALS';

  @IsOptional()
  @IsIn(['CREDIT', 'DEBIT'])
  direction?: 'CREDIT' | 'DEBIT';

  @IsOptional()
  @IsIn(['COMPLETED', 'PENDING', 'FAILED'])
  status?: 'COMPLETED' | 'PENDING' | 'FAILED';

  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/)
  from?: string;

  @IsOptional()
  @Matches(/^\d{4}-\d{2}-\d{2}$/)
  to?: string;

  @IsOptional()
  @IsUUID('4')
  sourceObjectId?: string;

  @IsOptional()
  @Matches(/^[1-9]\d*$/)
  page?: string;

  @IsOptional()
  @Matches(/^[1-9]\d*$/)
  pageSize?: string;
}
