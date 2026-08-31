import { IsIn } from 'class-validator';

export class AdminAssociationStatusDto {
  @IsIn(['SUSPENDED', 'CANCELLED'])
  status!: 'SUSPENDED' | 'CANCELLED';
}
