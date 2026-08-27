import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Response } from 'express';

import {
  INTERNAL_SERVER_ERROR_CODE,
  INTERNAL_SERVER_ERROR_MESSAGE,
} from '../constants/response.constants';
import {
  ApiErrorDetail,
  ApiErrorEnvelope,
} from '../interfaces/api-response.interface';

const HTTP_STATUS = {
  BAD_REQUEST: Number(HttpStatus.BAD_REQUEST),
  UNAUTHORIZED: Number(HttpStatus.UNAUTHORIZED),
  FORBIDDEN: Number(HttpStatus.FORBIDDEN),
  NOT_FOUND: Number(HttpStatus.NOT_FOUND),
  CONFLICT: Number(HttpStatus.CONFLICT),
  UNPROCESSABLE_ENTITY: Number(HttpStatus.UNPROCESSABLE_ENTITY),
  TOO_MANY_REQUESTS: Number(HttpStatus.TOO_MANY_REQUESTS),
  INTERNAL_SERVER_ERROR: Number(HttpStatus.INTERNAL_SERVER_ERROR),
  SERVICE_UNAVAILABLE: Number(HttpStatus.SERVICE_UNAVAILABLE),
} as const;

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

function defaultCodeForStatus(status: number): string {
  switch (status) {
    case HTTP_STATUS.BAD_REQUEST:
      return 'BAD_REQUEST';

    case HTTP_STATUS.UNAUTHORIZED:
      return 'UNAUTHORIZED';

    case HTTP_STATUS.FORBIDDEN:
      return 'FORBIDDEN';

    case HTTP_STATUS.NOT_FOUND:
      return 'NOT_FOUND';

    case HTTP_STATUS.CONFLICT:
      return 'CONFLICT';

    case HTTP_STATUS.UNPROCESSABLE_ENTITY:
      return 'UNPROCESSABLE_ENTITY';

    case HTTP_STATUS.TOO_MANY_REQUESTS:
      return 'TOO_MANY_REQUESTS';

    default:
      return status >= HTTP_STATUS.INTERNAL_SERVER_ERROR
        ? INTERNAL_SERVER_ERROR_CODE
        : 'REQUEST_FAILED';
  }
}

function normalizeErrorDetails(value: unknown): ApiErrorDetail[] {
  if (!Array.isArray(value)) {
    return [];
  }

  return value.flatMap((item) => {
    if (typeof item === 'string') {
      return [{ message: item }];
    }

    if (!isRecord(item)) {
      return [];
    }

    const message = item.message;
    const field = item.field;

    if (typeof message !== 'string') {
      return [];
    }

    return [
      {
        ...(typeof field === 'string' ? { field } : {}),
        message,
      },
    ];
  });
}

function isExplicitApplicationErrorResponse(value: unknown): boolean {
  if (!isRecord(value)) {
    return false;
  }

  return (
    typeof value.code === 'string' &&
    value.code.length > 0 &&
    typeof value.message === 'string' &&
    value.message.length > 0 &&
    Array.isArray(value.errors)
  );
}

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const response = host.switchToHttp().getResponse<Response>();

    if (!(exception instanceof HttpException)) {
      const logMessage =
        exception instanceof Error
          ? (exception.stack ?? exception.message)
          : String(exception);

      this.logger.error(logMessage);

      response.status(HTTP_STATUS.INTERNAL_SERVER_ERROR).json({
        success: false,
        code: INTERNAL_SERVER_ERROR_CODE,
        message: INTERNAL_SERVER_ERROR_MESSAGE,
        errors: [],
      } satisfies ApiErrorEnvelope);

      return;
    }

    const status = exception.getStatus();
    const exceptionResponse: unknown = exception.getResponse();

    let code = defaultCodeForStatus(status);
    let message = exception.message;
    let errors: ApiErrorDetail[] = [];

    if (typeof exceptionResponse === 'string') {
      message = exceptionResponse;
    } else if (isRecord(exceptionResponse)) {
      if (typeof exceptionResponse.code === 'string') {
        code = exceptionResponse.code;
      }

      if (typeof exceptionResponse.message === 'string') {
        message = exceptionResponse.message;
      } else if (Array.isArray(exceptionResponse.message)) {
        errors = normalizeErrorDetails(exceptionResponse.message);
      }

      const normalizedErrors = normalizeErrorDetails(exceptionResponse.errors);

      if (normalizedErrors.length > 0) {
        errors = normalizedErrors;
      }
    }

    const isSafeApplicationServiceUnavailable =
      status === HTTP_STATUS.SERVICE_UNAVAILABLE &&
      isExplicitApplicationErrorResponse(exceptionResponse);

    if (
      status >= HTTP_STATUS.INTERNAL_SERVER_ERROR &&
      !isSafeApplicationServiceUnavailable
    ) {
      code = INTERNAL_SERVER_ERROR_CODE;
      message = INTERNAL_SERVER_ERROR_MESSAGE;
      errors = [];
    }

    response.status(status).json({
      success: false,
      code,
      message,
      errors,
    } satisfies ApiErrorEnvelope);
  }
}
