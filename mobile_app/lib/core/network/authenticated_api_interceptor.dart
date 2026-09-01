import 'package:dio/dio.dart';

import 'api_failure.dart';

typedef AccessTokenReader = String? Function();
typedef AccessTokenRefresher = Future<String?> Function();

class AuthenticatedApiInterceptor extends Interceptor {
  AuthenticatedApiInterceptor(
    this._dio,
    this._readAccessToken,
    this._refreshAccessToken,
  );

  static const String _requestAccessTokenKey = 'darra.auth.requestAccessToken';

  static const String _retryAttemptedKey = 'darra.auth.retryAttempted';

  final Dio _dio;
  final AccessTokenReader _readAccessToken;
  final AccessTokenRefresher _refreshAccessToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? accessToken = _normalizeToken(_readAccessToken());

    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';

      options.extra[_requestAccessTokenKey] = accessToken;
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions request = err.requestOptions;

    if (err.response?.statusCode != 401 ||
        request.extra[_retryAttemptedKey] == true) {
      handler.next(err);
      return;
    }

    final String? requestAccessToken = _normalizeToken(
      request.extra[_requestAccessTokenKey],
    );

    if (requestAccessToken == null) {
      handler.next(err);
      return;
    }

    try {
      final String? currentAccessToken = _normalizeToken(_readAccessToken());

      final String? retryAccessToken;

      if (currentAccessToken != null &&
          currentAccessToken != requestAccessToken) {
        retryAccessToken = currentAccessToken;
      } else {
        retryAccessToken = _normalizeToken(await _refreshAccessToken());
      }

      if (retryAccessToken == null) {
        handler.next(err);
        return;
      }

      final Map<String, dynamic> retryHeaders = Map<String, dynamic>.from(
        request.headers,
      );

      retryHeaders['Authorization'] = 'Bearer $retryAccessToken';

      final Map<String, dynamic> retryExtra = Map<String, dynamic>.from(
        request.extra,
      );

      retryExtra[_retryAttemptedKey] = true;
      retryExtra[_requestAccessTokenKey] = retryAccessToken;

      final RequestOptions retryRequest = request.copyWith(
        headers: retryHeaders,
        extra: retryExtra,
      );

      final Response<Object?> response = await _dio.fetch<Object?>(
        retryRequest,
      );

      handler.resolve(response);
    } on ApiFailure catch (failure) {
      handler.reject(
        DioException(
          requestOptions: request,
          response: err.response,
          type: DioExceptionType.unknown,
          error: failure,
          message: failure.message,
        ),
      );
    } on DioException catch (retryError) {
      handler.next(retryError);
    } catch (_) {
      handler.next(err);
    }
  }
}

String? _normalizeToken(Object? value) {
  if (value is! String) {
    return null;
  }

  final String normalized = value.trim();

  return normalized.isEmpty ? null : normalized;
}
