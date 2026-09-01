import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthSessionController refresh lifecycle', () {
    test('concurrent refresh calls share one backend refresh', () async {
      final _RefreshAuthRepository repository = _RefreshAuthRepository();

      final _RefreshSessionStorage storage = _RefreshSessionStorage();

      final ProviderContainer container = _container(
        repository: repository,
        storage: storage,
      );

      addTearDown(container.dispose);

      final AuthSessionController controller = await _login(container);

      final Future<AuthTokenSet?> first = controller.refreshAccessToken();

      final Future<AuthTokenSet?> second = controller.refreshAccessToken();

      await Future<void>.delayed(Duration.zero);

      expect(repository.refreshCalls, 1);

      repository.completeRefresh(
        _tokens(
          accessToken: 'fresh-access-token',
          refreshToken: 'fresh-refresh-token',
        ),
      );

      final List<AuthTokenSet?> results = await Future.wait<AuthTokenSet?>(
        <Future<AuthTokenSet?>>[first, second],
      );

      expect(results[0]!.accessToken, 'fresh-access-token');

      expect(results[1]!.accessToken, 'fresh-access-token');

      expect(repository.refreshCalls, 1);

      expect(controller.accessToken, 'fresh-access-token');
    });

    test('invalid refresh clears authenticated session', () async {
      final _RefreshAuthRepository repository = _RefreshAuthRepository(
        refreshFailure: const ApiFailure(
          type: ApiFailureType.authenticationRequired,
          code: 'INVALID_REFRESH_TOKEN',
          message: 'Synthetic invalid refresh token.',
        ),
      );

      final _RefreshSessionStorage storage = _RefreshSessionStorage();

      final ProviderContainer container = _container(
        repository: repository,
        storage: storage,
      );

      addTearDown(container.dispose);

      final AuthSessionController controller = await _login(container);

      final AuthTokenSet? result = await controller.refreshAccessToken();

      expect(result, isNull);
      expect(repository.refreshCalls, 1);

      expect(controller.currentSession, isNull);

      expect(controller.isAuthenticated, isFalse);
    });

    test('refresh completing after logout cannot resurrect session', () async {
      final _RefreshAuthRepository repository = _RefreshAuthRepository();

      final _RefreshSessionStorage storage = _RefreshSessionStorage();

      final ProviderContainer container = _container(
        repository: repository,
        storage: storage,
      );

      addTearDown(container.dispose);

      final AuthSessionController controller = await _login(container);

      final Future<AuthTokenSet?> refreshFuture = controller
          .refreshAccessToken();

      await Future<void>.delayed(Duration.zero);

      expect(repository.refreshCalls, 1);

      await controller.logout();

      expect(controller.currentSession, isNull);

      repository.completeRefresh(
        _tokens(
          accessToken: 'must-not-resurrect-access',
          refreshToken: 'must-not-resurrect-refresh',
        ),
      );

      final AuthTokenSet? refreshResult = await refreshFuture;

      expect(refreshResult, isNull);

      expect(controller.currentSession, isNull);

      expect(controller.isAuthenticated, isFalse);
    });
  });
}

ProviderContainer _container({
  required _RefreshAuthRepository repository,
  required _RefreshSessionStorage storage,
}) {
  return ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      authSessionStorageProvider.overrideWithValue(storage),
    ],
  );
}

Future<AuthSessionController> _login(ProviderContainer container) async {
  await container.read(authSessionProvider.future);

  final AuthSessionController controller = container.read(
    authSessionProvider.notifier,
  );

  await controller.login(
    const LoginRequest(
      identifier: 'demo@darra.app',
      password: 'Demo@123',
      rememberMe: true,
    ),
  );

  return controller;
}

AuthSessionResult _loginResult() {
  return AuthSessionResult(
    user: const AuthUser(
      id: 'refresh-test-user',
      fullName: 'DARRA Refresh Test',
      username: 'refresh_test',
      mobileNumber: '+962791234567',
      email: 'demo@darra.app',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: _tokens(
      accessToken: 'initial-access-token',
      refreshToken: 'initial-refresh-token',
    ),
    requiresTermsAcceptance: false,
  );
}

AuthTokenSet _tokens({
  required String accessToken,
  required String refreshToken,
}) {
  return AuthTokenSet(
    accessToken: accessToken,
    refreshToken: refreshToken,
    tokenType: 'Bearer',
    accessTokenExpiresIn: 900,
    refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
  );
}

class _RefreshAuthRepository implements AuthRepository {
  _RefreshAuthRepository({this.refreshFailure});

  final Object? refreshFailure;

  final Completer<AuthTokenSet> _refreshCompleter = Completer<AuthTokenSet>();

  int refreshCalls = 0;
  int logoutCalls = 0;

  void completeRefresh(AuthTokenSet tokens) {
    if (!_refreshCompleter.isCompleted) {
      _refreshCompleter.complete(tokens);
    }
  }

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    return _loginResult();
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) async {
    refreshCalls += 1;

    final Object? failure = refreshFailure;

    if (failure != null) {
      throw failure;
    }

    return _refreshCompleter.future;
  }

  @override
  Future<void> logout(String refreshToken) async {
    logoutCalls += 1;
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }
}

class _RefreshSessionStorage implements AuthSessionStorage {
  PersistedAuthSession? persistedSession;

  @override
  Future<PersistedAuthSession?> readSession() async {
    return persistedSession;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {
    persistedSession = session;
  }

  @override
  Future<void> clearSession() async {
    persistedSession = null;
  }
}
