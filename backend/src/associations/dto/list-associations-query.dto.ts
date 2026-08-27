import { IsIn, IsString } from 'class-validator';

export class ListAssociationsQueryDto {
  @IsString()
  @IsIn(['PUBLIC'])
  visibility!: 'PUBLIC';
}
