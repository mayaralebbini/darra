import { BadRequestException } from '@nestjs/common';
import { ValidationError } from 'class-validator';

import {
  VALIDATION_ERROR_CODE,
  VALIDATION_ERROR_MESSAGE,
} from '../constants/response.constants';
import { ApiErrorDetail } from '../interfaces/api-response.interface';

function flattenValidationError(
  error: ValidationError,
  parentPath?: string,
): ApiErrorDetail[] {
  const fieldPath = parentPath
    ? `${parentPath}.${error.property}`
    : error.property;

  const currentErrors = Object.values(error.constraints ?? {}).map(
    (message) => ({
      field: fieldPath,
      message,
    }),
  );

  const childErrors = (error.children ?? []).flatMap((child) =>
    flattenValidationError(child, fieldPath),
  );

  return [...currentErrors, ...childErrors];
}

export function flattenValidationErrors(
  errors: ValidationError[],
): ApiErrorDetail[] {
  return errors.flatMap((error) => flattenValidationError(error));
}

export function createValidationException(
  errors: ValidationError[],
): BadRequestException {
  return new BadRequestException({
    code: VALIDATION_ERROR_CODE,
    message: VALIDATION_ERROR_MESSAGE,
    errors: flattenValidationErrors(errors),
  });
}
