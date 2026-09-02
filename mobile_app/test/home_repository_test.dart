import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/home/data/home_repository.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeRepository', () {
    test('GET home summary decodes authoritative response', () async {
      late RequestOptions capturedRequest;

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
                    data: {
                      'success': true,
                      'code': 'HOME_SUMMARY_RETRIEVED',
                      'message': 'Home summary retrieved successfully.',
                      'data': {
                        'displayName': 'Rana Khalil',
                        'activeJam3eteCycles': 2,
                        'rentalPaymentsDueSoon': 1,
                        'unreadNotifications': 3,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final HomeRepository repository = DioHomeRepository(ApiClient(dio));

      final HomeSummary summary = await repository.getSummary();

      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.path, 'home/summary');

      expect(summary.displayName, 'Rana Khalil');
      expect(summary.activeJam3eteCycles, 2);
      expect(summary.rentalPaymentsDueSoon, 1);
      expect(summary.unreadNotifications, 3);
      expect(summary.isConsistent, isTrue);
    });

    test('rejects inconsistent authoritative counts', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'code': 'HOME_SUMMARY_RETRIEVED',
                      'message': 'Home summary retrieved successfully.',
                      'data': {
                        'displayName': 'Rana Khalil',
                        'activeJam3eteCycles': -1,
                        'rentalPaymentsDueSoon': 0,
                        'unreadNotifications': 0,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final HomeRepository repository = DioHomeRepository(ApiClient(dio));

      await expectLater(
        repository.getSummary(),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });

    test('rejects malformed home summary payload', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: {
                      'success': true,
                      'code': 'HOME_SUMMARY_RETRIEVED',
                      'message': 'Home summary retrieved successfully.',
                      'data': {
                        'displayName': 'Rana Khalil',
                        'activeJam3eteCycles': '2',
                        'rentalPaymentsDueSoon': 1,
                        'unreadNotifications': 3,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final HomeRepository repository = DioHomeRepository(ApiClient(dio));

      await expectLater(
        repository.getSummary(),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });
  });
}
