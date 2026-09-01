import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:darra_app/core/network/authenticated_api_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthenticatedApiInterceptor', () {
    test('adds current Bearer token to authenticated requests', () async {
      RequestOptions? capturedRequest;

      final _CallbackHttpClientAdapter adapter = _CallbackHttpClientAdapter(
        onRequest: (RequestOptions options) {
          capturedRequest = options;

          return _jsonResponse(200, <String, dynamic>{'success': true});
        },
      );

      final Dio dio = _buildDio(
        adapter: adapter,
        readAccessToken: () => 'synthetic-access-token',
        refreshAccessToken: () async {
          fail('Refresh must not run for a successful request.');
        },
      );

      addTearDown(() {
        dio.close(force: true);
      });

      await dio.get<Object?>('protected');

      expect(capturedRequest, isNotNull);

      expect(
        capturedRequest!.headers['Authorization'],
        'Bearer synthetic-access-token',
      );

      expect(adapter.requestCount, 1);
    });

    test('401 refreshes token and retries original request once', () async {
      String currentToken = 'expired-access-token';
      int refreshCalls = 0;

      final List<String?> authorizationHeaders = <String?>[];

      final _CallbackHttpClientAdapter adapter = _CallbackHttpClientAdapter(
        onRequest: (RequestOptions options) {
          final String? authorization =
              options.headers['Authorization'] as String?;

          authorizationHeaders.add(authorization);

          if (authorization == 'Bearer fresh-access-token') {
            return _jsonResponse(200, <String, dynamic>{'success': true});
          }

          return _jsonResponse(401, <String, dynamic>{
            'success': false,
            'code': 'INVALID_ACCESS_TOKEN',
            'message': 'The access token is invalid or expired.',
            'errors': <Object?>[],
          });
        },
      );

      final Dio dio = _buildDio(
        adapter: adapter,
        readAccessToken: () => currentToken,
        refreshAccessToken: () async {
          refreshCalls += 1;
          currentToken = 'fresh-access-token';

          return currentToken;
        },
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final Response<Object?> response = await dio.get<Object?>('protected');

      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
      expect(adapter.requestCount, 2);

      expect(authorizationHeaders, <String?>[
        'Bearer expired-access-token',
        'Bearer fresh-access-token',
      ]);
    });

    test(
      'request without authenticated token does not trigger refresh',
      () async {
        int refreshCalls = 0;

        final _CallbackHttpClientAdapter adapter = _CallbackHttpClientAdapter(
          onRequest: (RequestOptions options) {
            return _jsonResponse(401, <String, dynamic>{
              'success': false,
              'code': 'AUTHENTICATION_REQUIRED',
              'message': 'Authentication is required.',
              'errors': <Object?>[],
            });
          },
        );

        final Dio dio = _buildDio(
          adapter: adapter,
          readAccessToken: () => null,
          refreshAccessToken: () async {
            refreshCalls += 1;
            return 'unexpected-token';
          },
        );

        addTearDown(() {
          dio.close(force: true);
        });

        await expectLater(
          dio.get<Object?>('protected'),
          throwsA(isA<DioException>()),
        );

        expect(refreshCalls, 0);
        expect(adapter.requestCount, 1);
      },
    );

    test('second 401 after retry does not create a refresh loop', () async {
      String currentToken = 'expired-token';
      int refreshCalls = 0;

      final _CallbackHttpClientAdapter adapter = _CallbackHttpClientAdapter(
        onRequest: (RequestOptions options) {
          return _jsonResponse(401, <String, dynamic>{
            'success': false,
            'code': 'INVALID_ACCESS_TOKEN',
            'message': 'Synthetic persistent unauthorized response.',
            'errors': <Object?>[],
          });
        },
      );

      final Dio dio = _buildDio(
        adapter: adapter,
        readAccessToken: () => currentToken,
        refreshAccessToken: () async {
          refreshCalls += 1;
          currentToken = 'fresh-token';
          return currentToken;
        },
      );

      addTearDown(() {
        dio.close(force: true);
      });

      await expectLater(
        dio.get<Object?>('protected'),
        throwsA(isA<DioException>()),
      );

      expect(refreshCalls, 1);
      expect(adapter.requestCount, 2);
    });
  });
}

Dio _buildDio({
  required HttpClientAdapter adapter,
  required AccessTokenReader readAccessToken,
  required AccessTokenRefresher refreshAccessToken,
}) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'http://localhost/api/',
      responseType: ResponseType.json,
    ),
  );

  dio.httpClientAdapter = adapter;

  dio.interceptors.add(
    AuthenticatedApiInterceptor(dio, readAccessToken, refreshAccessToken),
  );

  return dio;
}

ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );
}

class _CallbackHttpClientAdapter implements HttpClientAdapter {
  _CallbackHttpClientAdapter({required this.onRequest});

  final FutureOr<ResponseBody> Function(RequestOptions options) onRequest;

  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount += 1;

    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}
