import {
  IsIn,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';

import {
  ADMIN_RENTAL_CATEGORIES,
  ADMIN_RENTAL_PROPERTY_TYPES,
  type AdminRentalCategory,
  ADMIN_RENTAL_STATUSES,
  type AdminRentalPropertyType,
  type AdminRentalStatus,
} from '../admin-rentals.types';

export class AdminRentalsQueryDto {
  @IsOptional()
  @IsString()
  @MaxLength(160)
  search?: string;

  @IsOptional()
  @IsIn([...ADMIN_RENTAL_STATUSES])
  status?: AdminRentalStatus;

  @IsOptional()
  @IsIn([...ADMIN_RENTAL_PROPERTY_TYPES])
  propertyType?: AdminRentalPropertyType;

  @IsOptional()
  @IsIn([...ADMIN_RENTAL_CATEGORIES])
  category?: AdminRentalCategory;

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
