import {
  isApiErrorEnvelope,
  type ApiErrorEnvelope,
  type ApiFieldError,
} from "@/lib/api/api-types";

export class AdminApiError extends Error {
  readonly status: number;
  readonly code: string;
  readonly errors: ApiFieldError[];

  constructor(input: {
    status: number;
    code: string;
    message: string;
    errors?: ApiFieldError[];
  }) {
    super(input.message);
    this.name = "AdminApiError";
    this.status = input.status;
    this.code = input.code;
    this.errors = input.errors ?? [];
  }

  static fromResponse(status: number, payload: unknown): AdminApiError {
    if (isApiErrorEnvelope(payload)) {
      return new AdminApiError({
        status,
        code: payload.code,
        message: payload.message,
        errors: payload.errors,
      });
    }

    return new AdminApiError({
      status,
      code: "ADMIN_API_REQUEST_FAILED",
      message: "The Administration API request failed.",
      errors: [],
    });
  }

  static unavailable(): AdminApiError {
    return new AdminApiError({
      status: 503,
      code: "ADMIN_API_UNAVAILABLE",
      message: "The Administration API is temporarily unavailable.",
      errors: [],
    });
  }

  static invalidResponse(): AdminApiError {
    return new AdminApiError({
      status: 502,
      code: "ADMIN_API_RESPONSE_INVALID",
      message: "The Administration API returned an invalid response.",
      errors: [],
    });
  }
}

export function toApiErrorEnvelope(error: AdminApiError): ApiErrorEnvelope {
  return {
    success: false,
    code: error.code,
    message: error.message,
    errors: error.errors,
  };
}
