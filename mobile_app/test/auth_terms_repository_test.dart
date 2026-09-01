import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/auth_terms_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioAuthTermsRepository', () {
    test('sends Bearer token and current terms version', () async {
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
                      'code': 'TERMS_ACCEPTED',
                      'message': 'Terms and Conditions accepted successfully.',
                      'data': <String, dynamic>{
                        'termsVersion': '1.0',
                        'acceptedAt': '2026-09-01T12:00:00.000Z',
                        'requiresTermsAcceptance': false,
                      },
                    },
                  ),
                );
              },
        ),
      );

      final DioAuthTermsRepository repository = DioAuthTermsRepository(
        ApiClient(dio),
      );

      final AuthTermsAcceptanceResult result = await repository.acceptTerms(
        accessToken: ' synthetic-access-token ',
        termsVersion: ' 1.0 ',
      );

      expect(capturedRequest, isNotNull);

      expect(capturedRequest!.method, 'POST');

      expect(capturedRequest!.path, 'auth/terms/accept');

      expect(
        capturedRequest!.headers['Authorization'],
        'Bearer synthetic-access-token',
      );

      expect(capturedRequest!.data, <String, dynamic>{'termsVersion': '1.0'});

      expect(result.termsVersion, '1.0');

      expect(result.requiresTermsAcceptance, isFalse);

      expect(result.acceptedAt, DateTime.utc(2026, 9, 1, 12));
    });

    test('rejects an inconsistent successful response', () async {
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
                      'code': 'TERMS_ACCEPTED',
                      'message': 'Synthetic invalid response.',
                      'data': <String, dynamic>{
                        'termsVersion': '1.0',
                        'acceptedAt': '2026-09-01T12:00:00.000Z',
                        'requiresTermsAcceptance': true,
                      },
                    },
                  ),
                );
              },
        ),
      );

      final DioAuthTermsRepository repository = DioAuthTermsRepository(
        ApiClient(dio),
      );

      await expectLater(
        repository.acceptTerms(
          accessToken: 'synthetic-access-token',
          termsVersion: '1.0',
        ),
        throwsA(isA<ApiFailure>()),
      );
    });
  });
}
