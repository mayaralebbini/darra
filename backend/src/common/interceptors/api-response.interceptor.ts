import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { map, Observable } from 'rxjs';

import {
  DEFAULT_SUCCESS_CODE,
  DEFAULT_SUCCESS_MESSAGE,
} from '../constants/response.constants';
import {
  SUCCESS_RESPONSE_METADATA_KEY,
  SuccessResponseMetadata,
} from '../decorators/success-response.decorator';
import { ApiSuccessEnvelope } from '../interfaces/api-response.interface';

@Injectable()
export class ApiResponseInterceptor<T> implements NestInterceptor<
  T,
  ApiSuccessEnvelope<T>
> {
  constructor(private readonly reflector: Reflector) {}

  intercept(
    context: ExecutionContext,
    next: CallHandler<T>,
  ): Observable<ApiSuccessEnvelope<T>> {
    const metadata = this.reflector.getAllAndOverride<SuccessResponseMetadata>(
      SUCCESS_RESPONSE_METADATA_KEY,
      [context.getHandler(), context.getClass()],
    );

    return next.handle().pipe(
      map((data) => ({
        success: true,
        code: metadata?.code ?? DEFAULT_SUCCESS_CODE,
        message: metadata?.message ?? DEFAULT_SUCCESS_MESSAGE,
        data: data ?? null,
      })),
    );
  }
}
