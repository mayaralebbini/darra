import {
  BadRequestException,
  Body,
  CallHandler,
  Controller,
  Delete,
  ExecutionContext,
  Get,
  Headers,
  HttpCode,
  HttpException,
  HttpStatus,
  Injectable,
  NestInterceptor,
  Param,
  ParseUUIDPipe,
  PayloadTooLargeException,
  Post,
  Put,
  Query,
  Res,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import {
  ApiBearerAuth,
  ApiBody,
  ApiConsumes,
  ApiHeader,
  ApiOperation,
  ApiProduces,
  ApiTags,
} from '@nestjs/swagger';
import type { Response } from 'express';
import { memoryStorage } from 'multer';
import { catchError, Observable, throwError } from 'rxjs';

import { CurrentUser } from '../auth/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../auth/interfaces/authenticated-user.interface';
import { AccessTokenGuard } from '../auth/security/access-token.guard';
import { SuccessResponse } from '../common/decorators/success-response.decorator';
import {
  ListRentalContractAttachmentsQueryDto,
  ReorderRentalContractAttachmentsDto,
  UploadRentalContractAttachmentDto,
} from './dto/rental-contract-attachment.dto';
import { RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES } from './rental-attachment-image.validator';
import {
  RentalContractAttachmentsService,
  UploadedAttachmentFile,
} from './rental-contract-attachments.service';

const uuidPipe = () => new ParseUUIDPipe({ version: '4' });

/**
 * Converts raw multer errors (size limit, unexpected fields) into the
 * application error envelope used by the rest of the API.
 */
@Injectable()
export class RentalAttachmentUploadErrorInterceptor implements NestInterceptor {
  intercept(
    _context: ExecutionContext,
    next: CallHandler,
  ): Observable<unknown> {
    return next.handle().pipe(
      catchError((error: unknown) => {
        if (error instanceof HttpException) {
          const response = error.getResponse();

          const hasCode =
            typeof response === 'object' &&
            response !== null &&
            'code' in response;

          if (!hasCode && error instanceof PayloadTooLargeException) {
            return throwError(
              () =>
                new PayloadTooLargeException({
                  code: 'RENTAL_ATTACHMENT_TOO_LARGE',
                  message:
                    'The selected image is too large. The maximum size is 5 MB.',
                  errors: [],
                }),
            );
          }

          if (!hasCode && error instanceof BadRequestException) {
            return throwError(
              () =>
                new BadRequestException({
                  code: 'INVALID_RENTAL_ATTACHMENT_REQUEST',
                  message: 'Upload exactly one image in the "file" field.',
                  errors: [],
                }),
            );
          }
        }

        return throwError(() => error);
      }),
    );
  }
}

@ApiTags('Rentals')
@ApiBearerAuth()
@UseGuards(AccessTokenGuard)
@Controller('rentals/contracts/:contractId/attachments')
export class RentalContractAttachmentsController {
  constructor(private readonly service: RentalContractAttachmentsService) {}

  @Get()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'List the ordered contract images of a revision (landlord or verified tenant)',
    description:
      'Returns metadata only. Landlords additionally receive staged images for the next revision while the contract is Returned With Notes.',
  })
  @SuccessResponse(
    'RENTAL_ATTACHMENTS_LOADED',
    'Contract attachments loaded successfully.',
  )
  list(
    @Param('contractId', uuidPipe()) contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Query() query: ListRentalContractAttachmentsQueryDto,
  ) {
    return this.service.list(contractId, user.id, query.revisionNumber);
  }

  @Post()
  @HttpCode(HttpStatus.CREATED)
  @UseInterceptors(
    RentalAttachmentUploadErrorInterceptor,
    FileInterceptor('file', {
      storage: memoryStorage(),
      limits: {
        fileSize: RENTAL_ATTACHMENT_MAX_FILE_SIZE_BYTES,
        files: 1,
        fields: 2,
        parts: 3,
      },
    }),
  )
  @ApiConsumes('multipart/form-data')
  @ApiBody({ type: UploadRentalContractAttachmentDto })
  @ApiHeader({
    name: 'Idempotency-Key',
    required: true,
    description:
      'Unique per selected image. Retrying with the same key and file returns the existing attachment instead of creating a duplicate.',
  })
  @ApiOperation({
    summary: 'Upload one contract page image (landlord, editable states only)',
  })
  @SuccessResponse(
    'RENTAL_ATTACHMENT_UPLOADED',
    'Contract image uploaded successfully.',
  )
  upload(
    @Param('contractId', uuidPipe()) contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Headers('idempotency-key') idempotencyKey: string | undefined,
    @UploadedFile() file: UploadedAttachmentFile | undefined,
    @Body() dto: UploadRentalContractAttachmentDto,
  ) {
    return this.service.upload(
      contractId,
      user.id,
      file,
      idempotencyKey,
      dto.replaceAttachmentId,
    );
  }

  @Put('order')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Reorder the editable contract images (landlord only)',
  })
  @SuccessResponse(
    'RENTAL_ATTACHMENTS_REORDERED',
    'Contract image order updated.',
  )
  reorder(
    @Param('contractId', uuidPipe()) contractId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: ReorderRentalContractAttachmentsDto,
  ) {
    return this.service.reorder(contractId, user.id, dto.attachmentIds);
  }

  @Delete(':attachmentId')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary:
      'Remove an image from the editable set (landlord only; submitted revisions are never modified)',
  })
  @SuccessResponse('RENTAL_ATTACHMENT_REMOVED', 'Contract image removed.')
  remove(
    @Param('contractId', uuidPipe()) contractId: string,
    @Param('attachmentId', uuidPipe()) attachmentId: string,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.service.remove(contractId, user.id, attachmentId);
  }

  @Get(':attachmentId/content')
  @ApiProduces('image/jpeg', 'image/png', 'image/webp')
  @ApiOperation({
    summary:
      'Stream a contract image through the backend after authorization (no public URLs)',
  })
  async content(
    @Param('contractId', uuidPipe()) contractId: string,
    @Param('attachmentId', uuidPipe()) attachmentId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Res() response: Response,
  ): Promise<void> {
    const content = await this.service.getContent(
      contractId,
      user.id,
      attachmentId,
    );

    const asciiName = content.filename.replace(/[^\x20-\x7e]|["\\]/g, '_');

    response.status(HttpStatus.OK);
    response.setHeader('Content-Type', content.mimeType);
    response.setHeader('Content-Length', content.body.length.toString());
    response.setHeader('Cache-Control', 'private, no-store, max-age=0');
    response.setHeader('X-Content-Type-Options', 'nosniff');
    response.setHeader(
      'Content-Disposition',
      `inline; filename="${asciiName}"; filename*=UTF-8''${encodeURIComponent(content.filename)}`,
    );
    response.end(content.body);
  }
}
