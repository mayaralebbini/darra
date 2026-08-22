import { SetMetadata } from '@nestjs/common';

export const SUCCESS_RESPONSE_METADATA_KEY = 'darra:success-response';

export interface SuccessResponseMetadata {
  code: string;
  message: string;
}

export function SuccessResponse(code: string, message: string) {
  return SetMetadata(SUCCESS_RESPONSE_METADATA_KEY, {
    code,
    message,
  } satisfies SuccessResponseMetadata);
}
