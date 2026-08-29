export type ApiFieldError = {
  field?: string;
  message?: string;
  code?: string;
  [key: string]: unknown;
};

export type ApiSuccessEnvelope<T> = {
  success: true;
  code: string;
  message: string;
  data: T;
};

export type ApiErrorEnvelope = {
  success: false;
  code: string;
  message: string;
  errors: ApiFieldError[];
};

export type ApiEnvelope<T> = ApiSuccessEnvelope<T> | ApiErrorEnvelope;

export function isApiSuccessEnvelope<T>(
  value: unknown,
): value is ApiSuccessEnvelope<T> {
  if (!isRecord(value)) {
    return false;
  }

  return (
    value.success === true &&
    typeof value.code === "string" &&
    typeof value.message === "string" &&
    "data" in value
  );
}

export function isApiErrorEnvelope(value: unknown): value is ApiErrorEnvelope {
  if (!isRecord(value)) {
    return false;
  }

  return (
    value.success === false &&
    typeof value.code === "string" &&
    typeof value.message === "string" &&
    Array.isArray(value.errors)
  );
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}
