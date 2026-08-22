export interface ApiErrorDetail {
  field?: string;
  message: string;
}

export interface ApiSuccessEnvelope<T> {
  success: true;
  code: string;
  message: string;
  data: T | null;
}

export interface ApiErrorEnvelope {
  success: false;
  code: string;
  message: string;
  errors: ApiErrorDetail[];
}
