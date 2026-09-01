import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_config.dart';

Dio createApiDio() {
  return Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: Map<String, dynamic>.from(ApiConfig.defaultHeaders),
      responseType: ResponseType.json,
    ),
  );
}

final Provider<Dio> apiDioProvider = Provider<Dio>((Ref ref) {
  final Dio dio = createApiDio();

  ref.onDispose(() {
    dio.close(force: true);
  });

  return dio;
});

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((Ref ref) {
  return ApiClient(ref.watch(apiDioProvider));
});
