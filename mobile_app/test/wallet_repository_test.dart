import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WalletRepository', () {
    test(
      'loads MOB-08 summary and exactly five recent-ledger records',
      () async {
        final List<RequestOptions> requests = <RequestOptions>[];
        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest:
                (RequestOptions options, RequestInterceptorHandler handler) {
                  requests.add(options);

                  if (options.path == 'wallet') {
                    handler.resolve(
                      Response<Object?>(
                        requestOptions: options,
                        statusCode: 200,
                        data: _envelope(
                          code: 'WALLET_SUMMARY_RETRIEVED',
                          data: _walletSummary(),
                        ),
                      ),
                    );
                    return;
                  }

                  if (options.path == 'transactions') {
                    expect(options.queryParameters, <String, dynamic>{
                      'limit': '5',
                    });

                    handler.resolve(
                      Response<Object?>(
                        requestOptions: options,
                        statusCode: 200,
                        data: _envelope(
                          code: 'WALLET_TRANSACTIONS_RETRIEVED',
                          data: <String, dynamic>{
                            'transactions': <Object?>[
                              _transaction(
                                transactionId:
                                    'c1111111-1111-4111-8111-111111111111',
                                paymentId:
                                    'd1111111-1111-4111-8111-111111111111',
                              ),
                            ],
                          },
                        ),
                      ),
                    );
                    return;
                  }

                  fail('Unexpected request path: ${options.path}');
                },
          ),
        );
        addTearDown(() => dio.close(force: true));

        final WalletRepository repository = DioWalletRepository(ApiClient(dio));
        final UnifiedWalletData data = await repository.getUnifiedWallet();

        expect(requests.map((RequestOptions item) => item.path).toSet(), {
          'wallet',
          'transactions',
        });
        expect(data.currencyCode, 'JOD');
        expect(data.lifetime.totalBalance, 999);
        expect(data.lifetime.totalCredited, 1000);
        expect(data.lifetime.totalDeducted, 200);
        expect(data.recentTransactions, hasLength(1));
        expect(
          data.recentTransactions.single.transactionId,
          'c1111111-1111-4111-8111-111111111111',
        );
        expect(data.recentTransactions.single.canOpenSource, isTrue);
      },
    );

    test(
      'maps MOB-09 filters and opaque cursor to the ledger endpoint',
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
                      data: _envelope(
                        code: 'WALLET_TRANSACTIONS_RETRIEVED',
                        data: <String, dynamic>{
                          'transactions': <Object?>[
                            _transaction(
                              transactionId:
                                  'c2222222-2222-4222-8222-222222222222',
                              type: 'RENTAL_PAID',
                              status: 'FAILED',
                            ),
                          ],
                          'hasMore': true,
                          'nextCursor': 'opaque-next-cursor',
                        },
                      ),
                    ),
                  );
                },
          ),
        );
        addTearDown(() => dio.close(force: true));

        final WalletRepository repository = DioWalletRepository(ApiClient(dio));

        final WalletTransactionsPage page = await repository.getTransactions(
          WalletTransactionsQuery(
            filters: WalletTransactionFilters(
              module: WalletTransactionsModuleFilter.rentals,
              direction: WalletTransactionsDirectionFilter.deducted,
              status: WalletTransactionsStatusFilter.failed,
              dateRange: WalletTransactionDateRange(
                from: DateTime(2026, 8, 1),
                to: DateTime(2026, 8, 31),
              ),
              source: const WalletTransactionSourceOption(
                sourceObjectId: 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
                module: WalletTransactionModule.rentals,
                displayName: 'Training Rental',
              ),
            ),
            cursor: 'opaque-current-cursor',
          ),
        );

        expect(capturedRequest.path, 'transactions');
        expect(capturedRequest.queryParameters, <String, dynamic>{
          'limit': '20',
          'module': 'RENTALS',
          'direction': 'DEBIT',
          'status': 'FAILED',
          'from': '2026-08-01',
          'to': '2026-08-31',
          'sourceObjectId': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
          'cursor': 'opaque-current-cursor',
        });
        expect(page.transactions, hasLength(1));
        expect(page.hasMore, isTrue);
        expect(page.nextCursor, 'opaque-next-cursor');
      },
    );

    test(
      'decodes MOB-10 transaction details from the owner-only endpoint',
      () async {
        late RequestOptions capturedRequest;
        final Dio dio = _singleResponseDio((RequestOptions options) {
          capturedRequest = options;
          return _envelope(
            code: 'WALLET_TRANSACTION_RETRIEVED',
            data: <String, dynamic>{
              ..._transaction(
                transactionId: 'c3333333-3333-4333-8333-333333333333',
                paymentId: 'd3333333-3333-4333-8333-333333333333',
              ),
              'currencyCode': 'JOD',
            },
          );
        });
        addTearDown(() => dio.close(force: true));

        final WalletRepository repository = DioWalletRepository(ApiClient(dio));
        final details = await repository.getTransactionDetails(
          'c3333333-3333-4333-8333-333333333333',
        );

        expect(
          capturedRequest.path,
          'transactions/c3333333-3333-4333-8333-333333333333',
        );
        expect(details.transaction.paymentId, isNotNull);
        expect(details.normalizedCurrencyCode, 'JOD');
        expect(details.isConsistent, isTrue);
      },
    );

    test(
      'decodes MOB-11 transaction traceability permission separately from transaction identity',
      () async {
        late RequestOptions capturedRequest;
        final Dio dio = _singleResponseDio((RequestOptions options) {
          capturedRequest = options;
          return _envelope(
            code: 'WALLET_PAYMENT_RETRIEVED',
            data: _payment(canOpenTransaction: false),
          );
        });
        addTearDown(() => dio.close(force: true));

        final WalletRepository repository = DioWalletRepository(ApiClient(dio));
        final WalletPaymentDetails details = await repository.getPaymentDetails(
          'd4444444-4444-4444-8444-444444444444',
        );

        expect(
          capturedRequest.path,
          'payments/d4444444-4444-4444-8444-444444444444',
        );
        expect(details.normalizedTransactionId, isNotNull);
        expect(details.hasTransactionReference, isTrue);
        expect(details.canOpenTransaction, isFalse);
        expect(details.canOpenTransactionDetails, isFalse);
        expect(details.isConsistent, isTrue);
      },
    );

    test('fails closed when MOB-11 omits canOpenTransaction', () async {
      final Map<String, dynamic> payment = _payment(canOpenTransaction: true);
      payment.remove('canOpenTransaction');

      final Dio dio = _singleResponseDio((RequestOptions options) {
        return _envelope(code: 'WALLET_PAYMENT_RETRIEVED', data: payment);
      });
      addTearDown(() => dio.close(force: true));

      final WalletRepository repository = DioWalletRepository(ApiClient(dio));

      await expectLater(
        repository.getPaymentDetails('d4444444-4444-4444-8444-444444444444'),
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

Dio _singleResponseDio(
  Map<String, dynamic> Function(RequestOptions options) responseBuilder,
) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            statusCode: 200,
            data: responseBuilder(options),
          ),
        );
      },
    ),
  );

  return dio;
}

Map<String, dynamic> _envelope({
  required String code,
  required Map<String, dynamic> data,
}) {
  return <String, dynamic>{
    'success': true,
    'code': code,
    'message': 'OK',
    'data': data,
  };
}

Map<String, dynamic> _walletSummary() {
  return <String, dynamic>{
    'currencyCode': 'JOD',
    'lifetime': <String, dynamic>{
      'totalBalance': 999,
      'totalCredited': 1000,
      'totalDeducted': 200,
    },
    'currentMonth': <String, dynamic>{
      'year': 2026,
      'month': 9,
      'rentalReceived': 500,
      'rentalPaid': 100,
      'jam3etePayouts': 300,
      'jam3eteContributions': 100,
    },
    'permissions': <String, dynamic>{'canManageMockCard': true},
  };
}

Map<String, dynamic> _transaction({
  required String transactionId,
  String? paymentId,
  String type = 'RENTAL_RECEIVED',
  String status = 'COMPLETED',
}) {
  return <String, dynamic>{
    'transactionId': transactionId,
    'paymentId': paymentId,
    'type': type,
    'status': status,
    'title': 'Training transaction',
    'sourceObjectId': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
    'sourceDisplayName': 'Training Rental',
    'canOpenSource': true,
    'amount': 450,
    'occurredAt': '2026-08-29T10:05:00.000Z',
  };
}

Map<String, dynamic> _payment({required bool canOpenTransaction}) {
  return <String, dynamic>{
    'paymentId': 'd4444444-4444-4444-8444-444444444444',
    'paymentNumber': 'RNT-PAY-001',
    'source': <String, dynamic>{
      'module': 'RENTALS',
      'objectId': 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      'displayName': 'Training Rental',
      'canOpen': true,
    },
    'amount': 450,
    'currencyCode': 'JOD',
    'status': 'PAID',
    'dueDate': '2026-08-29',
    'coverage': <String, dynamic>{
      'periodStart': '2026-08-01',
      'periodEnd': '2026-08-31',
    },
    'paidAt': '2026-08-29T10:05:00.000Z',
    'transactionId': 'c4444444-4444-4444-8444-444444444444',
    'canOpenTransaction': canOpenTransaction,
    'timeline': <Object?>[
      <String, dynamic>{
        'status': 'DUE',
        'occurredAt': '2026-08-29T09:55:00.000Z',
      },
      <String, dynamic>{
        'status': 'PROCESSING',
        'occurredAt': '2026-08-29T10:00:00.000Z',
      },
      <String, dynamic>{
        'status': 'PAID',
        'occurredAt': '2026-08-29T10:05:00.000Z',
      },
    ],
  };
}
