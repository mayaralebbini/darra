import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/mock_payment_card_repository.dart';
import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockPaymentCardRepository', () {
    test(
      'GET users/me/mock-payment-card decodes authoritative active card',
      () async {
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
                      data: _successEnvelope(
                        code: 'MOCK_PAYMENT_CARD_RETRIEVED',
                        data: <String, dynamic>{'card': _cardJson()},
                      ),
                    ),
                  );
                },
          ),
        );

        addTearDown(() {
          dio.close(force: true);
        });

        final MockPaymentCardRepository repository =
            DioMockPaymentCardRepository(ApiClient(dio));

        final MockPaymentCard? card = await repository.getMyMockPaymentCard();

        expect(capturedRequest.method, 'GET');
        expect(capturedRequest.path, 'users/me/mock-payment-card');

        expect(card, isNotNull);
        expect(card!.mockCardId, 'mock-card-001');
        expect(card.status, MockPaymentCardStatus.active);
        expect(card.last4, '4242');
        expect(card.expiryMonth, 9);
        expect(card.expiryYear, 2029);
        expect(card.isConsistent, isTrue);
      },
    );

    test(
      'GET users/me/mock-payment-card supports authoritative no-card state',
      () async {
        final Dio dio = _singleResponseDio(
          method: 'GET',
          statusCode: 200,
          response: _successEnvelope(
            code: 'MOCK_PAYMENT_CARD_RETRIEVED',
            data: <String, dynamic>{'card': null},
          ),
        );

        addTearDown(() {
          dio.close(force: true);
        });

        final MockPaymentCardRepository repository =
            DioMockPaymentCardRepository(ApiClient(dio));

        expect(await repository.getMyMockPaymentCard(), isNull);
      },
    );

    test('POST users/me/mock-payment-card sends no client card data', () async {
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
                    statusCode: 201,
                    data: _successEnvelope(
                      code: 'MOCK_PAYMENT_CARD_CREATED',
                      data: <String, dynamic>{
                        'card': _cardJson(
                          mockCardId: 'mock-card-002',
                          last4: '9090',
                        ),
                      },
                    ),
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final MockPaymentCardRepository repository = DioMockPaymentCardRepository(
        ApiClient(dio),
      );

      final MockPaymentCard card = await repository.createMyMockPaymentCard();

      expect(capturedRequest.method, 'POST');
      expect(capturedRequest.path, 'users/me/mock-payment-card');

      expect(capturedRequest.data, const <String, dynamic>{});

      expect(card.mockCardId, 'mock-card-002');
      expect(card.last4, '9090');
    });

    test(
      'DELETE users/me/mock-payment-card verifies removed card identity',
      () async {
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
                      data: _successEnvelope(
                        code: 'MOCK_PAYMENT_CARD_REMOVED',
                        data: <String, dynamic>{'mockCardId': 'mock-card-001'},
                      ),
                    ),
                  );
                },
          ),
        );

        addTearDown(() {
          dio.close(force: true);
        });

        final MockPaymentCardRepository repository =
            DioMockPaymentCardRepository(ApiClient(dio));

        await repository.removeMyMockPaymentCard('mock-card-001');

        expect(capturedRequest.method, 'DELETE');
        expect(capturedRequest.path, 'users/me/mock-payment-card');
      },
    );

    test('rejects malformed or sensitive authoritative card payload', () async {
      final Map<String, dynamic> card = _cardJson();

      card['cardNumber'] = '4111111111111111';

      final Dio dio = _singleResponseDio(
        method: 'GET',
        statusCode: 200,
        response: _successEnvelope(
          code: 'MOCK_PAYMENT_CARD_RETRIEVED',
          data: <String, dynamic>{'card': card},
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final MockPaymentCardRepository repository = DioMockPaymentCardRepository(
        ApiClient(dio),
      );

      await expectLater(
        repository.getMyMockPaymentCard(),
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

Dio _singleResponseDio({
  required String method,
  required int statusCode,
  required Map<String, dynamic> response,
}) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        expect(options.method, method);

        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            statusCode: statusCode,
            data: response,
          ),
        );
      },
    ),
  );

  return dio;
}

Map<String, dynamic> _successEnvelope({
  required String code,
  required Map<String, dynamic> data,
}) {
  return <String, dynamic>{
    'success': true,
    'code': code,
    'message': 'Operation completed successfully.',
    'data': data,
  };
}

Map<String, dynamic> _cardJson({
  String mockCardId = 'mock-card-001',
  String last4 = '4242',
}) {
  return <String, dynamic>{
    'mockCardId': mockCardId,
    'status': 'ACTIVE',
    'last4': last4,
    'expiryMonth': 9,
    'expiryYear': 2029,
    'createdAt': '2026-09-07T08:00:00.000Z',
  };
}
