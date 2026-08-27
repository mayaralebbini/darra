import {
  Body,
  Controller,
  Get,
  Headers,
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
import { AssociationCreationService } from './association-creation.service';
import { AssociationJoinRequestsService } from './association-join-requests.service';
import { AssociationsService } from './associations.service';
import { CreateAssociationDto } from './dto/create-association.dto';
import { CreateJoinRequestDto } from './dto/create-join-request.dto';
import { ListAssociationsQueryDto } from './dto/list-associations-query.dto';
import { ValidateJoinCodeDto } from './dto/validate-join-code.dto';

@ApiTags('Associations')
@ApiBearerAuth()
@Controller('associations')
@UseGuards(AccessTokenGuard)
export class AssociationsController {
  constructor(
    private readonly associationsService: AssociationsService,
    private readonly creationService: AssociationCreationService,
    private readonly joinRequestsService: AssociationJoinRequestsService,
  ) {}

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

  @Post()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Create a Jam3ete after final owner review',
  })
  @SuccessResponse(
    'ASSOCIATION_CREATED',
    'The Jam3ete was created successfully.',
  )
  createAssociation(
    @CurrentUser() user: AuthenticatedUser,
    @Headers('idempotency-key')
    idempotencyKey: string | undefined,
    @Body() dto: CreateAssociationDto,
  ) {
    return this.creationService.createAssociation(user.id, idempotencyKey, dto);
  }

  @Post(':associationId/join-requests')
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: 'Submit an authenticated Jam3ete join request',
  })
  @SuccessResponse(
    'ASSOCIATION_JOIN_REQUEST_CREATED',
    'Join request created successfully.',
  )
  submitJoinRequest(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
    @Body() dto: CreateJoinRequestDto,
  ) {
    return this.joinRequestsService.submitJoinRequest(
      associationId,
      user.id,
      dto,
    );
  }

  @Get(':associationId/management/join-requests')
  @ApiOperation({
    summary: 'Load pending Jam3ete join requests for owner review',
  })
  @SuccessResponse(
    'ASSOCIATION_JOIN_REQUESTS_LOADED',
    'Join requests loaded successfully.',
  )
  getManagementJoinRequests(
    @CurrentUser() user: AuthenticatedUser,
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
    associationId: string,
  ) {
    return this.joinRequestsService.getManagementJoinRequests(
      associationId,
      user.id,
    );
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
    @Param(
      'associationId',
      new ParseUUIDPipe({
        version: '4',
      }),
    )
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
