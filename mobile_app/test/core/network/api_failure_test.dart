import 'package:darra_app/core/network/api_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiFailure', () {
    test('maps a backend 401 envelope to authenticationRequired', () {
      final RequestOptions requestOptions = RequestOptions(
        path: 'users/me/profile',
      );

      final DioException exception = DioException(
        requestOptions: requestOptions,
        response: Response<Object?>(
          requestOptions: requestOptions,
          statusCode: 401,
          data: <String, dynamic>{
            'success': false,
            'code': 'INVALID_ACCESS_TOKEN',
            'message': 'The access token is invalid or expired.',
            'errors': <Object?>[],
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final ApiFailure failure = ApiFailure.fromDioException(exception);

      expect(failure.type, ApiFailureType.authenticationRequired);
      expect(failure.statusCode, 401);
      expect(failure.code, 'INVALID_ACCESS_TOKEN');
      expect(failure.message, 'The access token is invalid or expired.');
      expect(failure.shouldHideProtectedData, isTrue);
      expect(failure.isRetryable, isFalse);
    });

    test('preserves validation field errors from the backend', () {
      final RequestOptions requestOptions = RequestOptions(
        path: 'auth/register',
      );

      final DioException exception = DioException(
        requestOptions: requestOptions,
        response: Response<Object?>(
          requestOptions: requestOptions,
          statusCode: 400,
          data: <String, dynamic>{
            'success': false,
            'code': 'VALIDATION_FAILED',
            'message': 'One or more fields are invalid.',
            'errors': <Object?>[
              <String, dynamic>{
                'field': 'email',
                'message': 'email must be an email',
              },
            ],
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final ApiFailure failure = ApiFailure.fromDioException(exception);

      expect(failure.type, ApiFailureType.validation);
      expect(failure.code, 'VALIDATION_FAILED');
      expect(failure.errors, hasLength(1));
      expect(failure.errors.single.field, 'email');
      expect(failure.errors.single.message, 'email must be an email');
    });

    test('maps connection errors to retryable network failure', () {
      final DioException exception = DioException(
        requestOptions: RequestOptions(path: 'health'),
        type: DioExceptionType.connectionError,
      );

      final ApiFailure failure = ApiFailure.fromDioException(exception);

      expect(failure.type, ApiFailureType.network);
      expect(failure.code, 'NETWORK_UNAVAILABLE');
      expect(failure.isRetryable, isTrue);
    });

    test('maps service unavailable to retryable unavailable failure', () {
      final RequestOptions requestOptions = RequestOptions(path: 'wallet');

      final DioException exception = DioException(
        requestOptions: requestOptions,
        response: Response<Object?>(
          requestOptions: requestOptions,
          statusCode: 503,
          data: <String, dynamic>{
            'success': false,
            'code': 'WALLET_UNAVAILABLE',
            'message': 'Wallet is temporarily unavailable.',
            'errors': <Object?>[],
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final ApiFailure failure = ApiFailure.fromDioException(exception);

      expect(failure.type, ApiFailureType.unavailable);
      expect(failure.code, 'WALLET_UNAVAILABLE');
      expect(failure.isRetryable, isTrue);
    });
  });
}
