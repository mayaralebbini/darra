import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_providers.dart';
import 'package:darra_app/core/network/authenticated_api_interceptor.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<Dio> authenticatedApiDioProvider = Provider<Dio>((Ref ref) {
  final Dio dio = createApiDio();

  dio.interceptors.add(
    AuthenticatedApiInterceptor(
      dio,
      () {
        return ref.read(authSessionProvider.notifier).accessToken;
      },
      () async {
        final tokens = await ref
            .read(authSessionProvider.notifier)
            .refreshAccessToken();

        return tokens?.accessToken;
      },
    ),
  );

  ref.onDispose(() {
    dio.close(force: true);
  });

  return dio;
});

final Provider<ApiClient> authenticatedApiClientProvider = Provider<ApiClient>((
  Ref ref,
) {
  return ApiClient(ref.watch(authenticatedApiDioProvider));
});
