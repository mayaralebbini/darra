import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import { AssociationsService } from './associations.service';
import { ListAssociationsQueryDto } from './dto/list-associations-query.dto';
import { ValidateJoinCodeDto } from './dto/validate-join-code.dto';

@ApiTags('Associations')
@ApiBearerAuth()
@Controller('associations')
@UseGuards(AccessTokenGuard)
export class AssociationsController {
  constructor(private readonly associationsService: AssociationsService) {}

  @Get()
  @ApiOperation({
    summary: 'Get the authenticated public Jam3ete directory',
  })
  @SuccessResponse(
    'PUBLIC_ASSOCIATIONS_RETRIEVED',
    'Public Jam3ete records retrieved successfully.',
  )
  getPublicAssociations(@Query() query: ListAssociationsQueryDto) {
    void query;

    return this.associationsService.getPublicAssociations();
  }

  @Get(':associationId')
  @ApiOperation({
    summary: 'Get authorized Jam3ete details',
  })
  @SuccessResponse(
    'ASSOCIATION_RETRIEVED',
    'Jam3ete details retrieved successfully.',
  )
  getAssociationDetails(
    @CurrentUser() user: AuthenticatedUser,
    @Param('associationId', new ParseUUIDPipe({ version: '4' }))
    associationId: string,
  ) {
    return this.associationsService.getAssociationDetails(
      associationId,
      user.id,
    );
  }

  @Post('join-codes/validate')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Validate a private Jam3ete join code',
  })
  @SuccessResponse('JOIN_CODE_VALID', 'The Jam3ete code is valid.')
  validateJoinCode(@Body() dto: ValidateJoinCodeDto) {
    return this.associationsService.validateJoinCode(dto.code);
  }
}
