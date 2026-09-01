import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/password_recovery_repository.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioPasswordRecoveryRepository', () {
    test(
      'forgot password sends normalized email and decodes opaque context',
      () async {
        RequestOptions? capturedRequest;

        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
              capturedRequest = options;

              handler.resolve(
                Response<Object?>(
                  requestOptions: options,
                  statusCode: 200,
                  data: <String, dynamic>{
                    'success': true,
                    'code': 'PASSWORD_RECOVERY_CONTEXT_CREATED',
                    'message':
                        'Password recovery context created for the training flow.',
                    'data': <String, dynamic>{
                      'recoveryContext': 'synthetic-opaque-recovery-context',
                      'expiresAt': '2026-09-02T00:15:00.000Z',
                    },
                  },
                ),
              );
            },
          ),
        );

        final DioPasswordRecoveryRepository repository =
            DioPasswordRecoveryRepository(ApiClient(dio));

        final ForgotPasswordResult result = await repository.forgotPassword(
          const ForgotPasswordRequest(identifier: '  USER@EXAMPLE.COM  '),
        );

        expect(capturedRequest, isNotNull);

        expect(capturedRequest!.method, 'POST');

        expect(capturedRequest!.path, 'auth/forgot-password');

        expect(capturedRequest!.data, <String, dynamic>{
          'identifier': 'user@example.com',
        });

        expect(
          result.recoveryContext.recoveryId,
          'synthetic-opaque-recovery-context',
        );

        expect(result.recoveryContext.isTraining, isTrue);

        expect(result.message, ForgotPasswordResult.genericAcceptedMessage);
      },
    );

    test('forgot password compacts supported mobile identifier', () async {
      RequestOptions? capturedRequest;

      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
            capturedRequest = options;

            handler.resolve(
              Response<Object?>(
                requestOptions: options,
                statusCode: 200,
                data: <String, dynamic>{
                  'success': true,
                  'code': 'PASSWORD_RECOVERY_CONTEXT_CREATED',
                  'message':
                      'Password recovery context created for the training flow.',
                  'data': <String, dynamic>{
                    'recoveryContext': 'synthetic-mobile-context',
                    'expiresAt': '2026-09-02T00:15:00.000Z',
                  },
                },
              ),
            );
          },
        ),
      );

      final DioPasswordRecoveryRepository repository =
          DioPasswordRecoveryRepository(ApiClient(dio));

      await repository.forgotPassword(
        const ForgotPasswordRequest(identifier: '079 123 4567'),
      );

      expect(capturedRequest!.data, <String, dynamic>{
        'identifier': '0791234567',
      });
    });

    test(
      'reset password sends exact backend DTO and verifies success',
      () async {
        RequestOptions? capturedRequest;

        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest:
                (RequestOptions options, RequestInterceptorHandler handler) {
                  capturedRequest = options;

                  handler.resolve(
                    Response<Object?>(
                      requestOptions: options,
                      statusCode: 200,
                      data: <String, dynamic>{
                        'success': true,
                        'code': 'PASSWORD_RESET_SUCCESS',
                        'message': 'Your password has been reset successfully.',
                        'data': <String, dynamic>{'passwordReset': true},
                      },
                    ),
                  );
                },
          ),
        );

        final DioPasswordRecoveryRepository repository =
            DioPasswordRecoveryRepository(ApiClient(dio));

        final ResetPasswordResult result = await repository.resetPassword(
          ResetPasswordRequest(
            recoveryContext: PasswordRecoveryContext(
              recoveryId: 'synthetic-reset-context',
              issuedAt: DateTime.utc(2026, 9, 1),
              isTraining: true,
            ),
            newPassword: 'NewPassword123',
            confirmPassword: 'NewPassword123',
          ),
        );

        expect(capturedRequest!.path, 'auth/reset-password');

        expect(capturedRequest!.data, <String, dynamic>{
          'recoveryContext': 'synthetic-reset-context',
          'newPassword': 'NewPassword123',
          'confirmPassword': 'NewPassword123',
        });

        expect(result.message, ResetPasswordResult.successMessage);
      },
    );

    test(
      'invalid successful recovery payload becomes invalid response failure',
      () async {
        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest:
                (RequestOptions options, RequestInterceptorHandler handler) {
                  handler.resolve(
                    Response<Object?>(
                      requestOptions: options,
                      statusCode: 200,
                      data: <String, dynamic>{
                        'success': true,
                        'code': 'PASSWORD_RECOVERY_CONTEXT_CREATED',
                        'message': 'Synthetic invalid response.',
                        'data': <String, dynamic>{
                          'recoveryContext': '',
                          'expiresAt': 'invalid-date',
                        },
                      },
                    ),
                  );
                },
          ),
        );

        final DioPasswordRecoveryRepository repository =
            DioPasswordRecoveryRepository(ApiClient(dio));

        await expectLater(
          repository.forgotPassword(
            const ForgotPasswordRequest(identifier: 'demo@example.com'),
          ),
          throwsA(
            isA<ApiFailure>().having(
              (ApiFailure failure) => failure.type,
              'type',
              ApiFailureType.invalidResponse,
            ),
          ),
        );
      },
    );
  });
}
