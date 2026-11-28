import 'package:darra_app/core/localization/l10n.dart';
import 'package:dio/dio.dart';

enum ApiFailureType {
  network,
  timeout,
  cancelled,
  authenticationRequired,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  server,
  unavailable,
  badResponse,
  invalidResponse,
  unknown,
}

class ApiFieldError {
  const ApiFieldError({required this.message, this.field});

  final String? field;
  final String message;
}

class ApiFailure implements Exception {
  const ApiFailure({
    required this.type,
    required this.code,
    required this.message,
    this.statusCode,
    this.errors = const <ApiFieldError>[],
  });

  final ApiFailureType type;
  final int? statusCode;
  final String code;
  final String message;
  final List<ApiFieldError> errors;

  bool get isRetryable {
    return switch (type) {
      ApiFailureType.network ||
      ApiFailureType.timeout ||
      ApiFailureType.rateLimited ||
      ApiFailureType.server ||
      ApiFailureType.unavailable ||
      ApiFailureType.unknown => true,
      _ => false,
    };
  }

  bool get shouldHideProtectedData {
    return type == ApiFailureType.authenticationRequired ||
        type == ApiFailureType.forbidden;
  }

  factory ApiFailure.invalidResponse() {
    return ApiFailure(
      type: ApiFailureType.invalidResponse,
      code: 'INVALID_API_RESPONSE',
      message: L10n.current.errorInvalidServerResponse,
    );
  }

  factory ApiFailure.fromDioException(DioException exception) {
    final Object? originalError = exception.error;

    if (originalError is ApiFailure) {
      return originalError;
    }

    if (exception.type == DioExceptionType.cancel) {
      return ApiFailure(
        type: ApiFailureType.cancelled,
        code: 'REQUEST_CANCELLED',
        message: L10n.current.errorRequestCancelled,
      );
    }

    if (exception.type == DioExceptionType.connectionTimeout ||
        exception.type == DioExceptionType.sendTimeout ||
        exception.type == DioExceptionType.receiveTimeout) {
      return ApiFailure(
        type: ApiFailureType.timeout,
        code: 'REQUEST_TIMEOUT',
        message: L10n.current.errorRequestTimedOut,
      );
    }

    if (exception.type == DioExceptionType.connectionError ||
        exception.type == DioExceptionType.badCertificate) {
      return ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_UNAVAILABLE',
        message: L10n.current.errorNetworkUnavailable,
      );
    }

    final int? statusCode = exception.response?.statusCode;
    final _ApiErrorPayload? payload = _parseErrorPayload(
      exception.response?.data,
    );

    if (statusCode != null) {
      final ApiFailureType type = _typeForStatus(statusCode);

      return ApiFailure(
        type: type,
        statusCode: statusCode,
        code: payload?.code ?? _fallbackCode(type, statusCode),
        message: _displayMessage(payload?.message, type),
        errors: payload?.errors ?? const <ApiFieldError>[],
      );
    }

    return ApiFailure(
      type: ApiFailureType.unknown,
      code: 'REQUEST_FAILED',
      message: L10n.current.errorRequestNotCompletedRetry,
    );
  }

  @override
  String toString() {
    return 'ApiFailure('
        'type: $type, '
        'statusCode: $statusCode, '
        'code: $code, '
        'message: $message'
        ')';
  }
}

ApiFailureType _typeForStatus(int statusCode) {
  return switch (statusCode) {
    401 => ApiFailureType.authenticationRequired,
    403 => ApiFailureType.forbidden,
    404 => ApiFailureType.notFound,
    409 => ApiFailureType.conflict,
    400 || 422 => ApiFailureType.validation,
    429 => ApiFailureType.rateLimited,
    503 => ApiFailureType.unavailable,
    >= 500 => ApiFailureType.server,
    _ => ApiFailureType.badResponse,
  };
}

String _fallbackCode(ApiFailureType type, int statusCode) {
  return switch (type) {
    ApiFailureType.authenticationRequired => 'AUTHENTICATION_REQUIRED',
    ApiFailureType.forbidden => 'FORBIDDEN',
    ApiFailureType.notFound => 'NOT_FOUND',
    ApiFailureType.conflict => 'CONFLICT',
    ApiFailureType.validation => 'VALIDATION_FAILED',
    ApiFailureType.rateLimited => 'TOO_MANY_REQUESTS',
    ApiFailureType.server => 'INTERNAL_SERVER_ERROR',
    ApiFailureType.unavailable => 'SERVICE_UNAVAILABLE',
    _ => 'HTTP_$statusCode',
  };
}

/// The backend returns English-only messages. They are shown unchanged in
/// English; in other app languages the localized generic message for the same
/// failure type is shown instead. The failure type, status and code (which
/// drive all error handling) are never altered.
String _displayMessage(String? serverMessage, ApiFailureType type) {
  if (serverMessage == null || !L10n.isArabic) {
    return serverMessage ?? _fallbackMessage(type);
  }

  return _fallbackMessage(type);
}

String _fallbackMessage(ApiFailureType type) {
  return switch (type) {
    ApiFailureType.authenticationRequired => L10n.current.errorSessionInvalid,
    ApiFailureType.forbidden => L10n.current.errorNotAuthorized,
    ApiFailureType.notFound => L10n.current.errorNotFound,
    ApiFailureType.conflict => L10n.current.errorConflict,
    ApiFailureType.validation => L10n.current.errorValidation,
    ApiFailureType.rateLimited => L10n.current.errorRateLimited,
    ApiFailureType.server => L10n.current.errorServer,
    ApiFailureType.unavailable => L10n.current.errorServiceUnavailable,
    _ => L10n.current.errorRequestNotCompleted,
  };
}

_ApiErrorPayload? _parseErrorPayload(Object? value) {
  if (value is! Map<String, dynamic>) {
    return null;
  }

  if (value['success'] != false) {
    return null;
  }

  final Object? rawCode = value['code'];
  final Object? rawMessage = value['message'];

  if (rawCode is! String ||
      rawCode.trim().isEmpty ||
      rawMessage is! String ||
      rawMessage.trim().isEmpty) {
    return null;
  }

  final List<ApiFieldError> errors = <ApiFieldError>[];
  final Object? rawErrors = value['errors'];

  if (rawErrors is List) {
    for (final Object? rawError in rawErrors) {
      if (rawError is! Map<String, dynamic>) {
        continue;
      }

      final Object? rawErrorMessage = rawError['message'];

      if (rawErrorMessage is! String || rawErrorMessage.trim().isEmpty) {
        continue;
      }

      final Object? rawField = rawError['field'];

      errors.add(
        ApiFieldError(
          field: rawField is String && rawField.trim().isNotEmpty
              ? rawField.trim()
              : null,
          message: rawErrorMessage.trim(),
        ),
      );
    }
  }

  return _ApiErrorPayload(
    code: rawCode.trim(),
    message: rawMessage.trim(),
    errors: List<ApiFieldError>.unmodifiable(errors),
  );
}

class _ApiErrorPayload {
  const _ApiErrorPayload({
    required this.code,
    required this.message,
    required this.errors,
  });

  final String code;
  final String message;
  final List<ApiFieldError> errors;
}
