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
  group('AuthSessionController secure logout', () {
    test(
      'logout sends current refresh token and clears authenticated session',
      () async {
        final _FakeAuthRepository repository = _FakeAuthRepository(
          loginResult: _sessionResult(),
        );
        final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repository),
            authSessionStorageProvider.overrideWithValue(storage),
          ],
        );

        addTearDown(container.dispose);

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

        expect(controller.isAuthenticated, isTrue);
        expect(storage.writeCalls, 1);

        await controller.logout();

        expect(repository.logoutCalls, 1);
        expect(repository.lastLogoutRefreshToken, 'synthetic-refresh-token');

        expect(storage.clearCalls, 1);
        expect(storage.persistedSession, isNull);

        expect(controller.currentSession, isNull);
        expect(controller.accessToken, isNull);
        expect(controller.isAuthenticated, isFalse);
      },
    );

    test(
      'backend logout failure still clears local authenticated session',
      () async {
        final _FakeAuthRepository repository = _FakeAuthRepository(
          loginResult: _sessionResult(),
          logoutFailure: const ApiFailure(
            type: ApiFailureType.network,
            code: 'NETWORK_ERROR',
            message: 'Synthetic logout transport failure.',
          ),
        );
        final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repository),
            authSessionStorageProvider.overrideWithValue(storage),
          ],
        );

        addTearDown(container.dispose);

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

        expect(controller.isAuthenticated, isTrue);

        await expectLater(
          controller.logout(),
          throwsA(
            isA<ApiFailure>().having(
              (ApiFailure failure) => failure.code,
              'code',
              'NETWORK_ERROR',
            ),
          ),
        );

        expect(repository.logoutCalls, 1);
        expect(repository.lastLogoutRefreshToken, 'synthetic-refresh-token');

        expect(storage.clearCalls, 1);
        expect(storage.persistedSession, isNull);

        expect(controller.currentSession, isNull);
        expect(controller.accessToken, isNull);
        expect(controller.isAuthenticated, isFalse);
      },
    );

    test(
      'local state is invalidated even when secure-storage cleanup fails',
      () async {
        final _FakeAuthRepository repository = _FakeAuthRepository(
          loginResult: _sessionResult(),
        );
        final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repository),
            authSessionStorageProvider.overrideWithValue(storage),
          ],
        );

        addTearDown(container.dispose);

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

        expect(controller.isAuthenticated, isTrue);

        storage.failClear = true;

        await expectLater(
          controller.clearLocalSession(),
          throwsA(isA<StateError>()),
        );

        expect(storage.clearCalls, 1);

        // Authentication must already be invalidated in memory even if
        // deleting the persisted secure-storage value fails.
        expect(controller.currentSession, isNull);
        expect(controller.accessToken, isNull);
        expect(controller.isAuthenticated, isFalse);
      },
    );
  });
}

AuthSessionResult _sessionResult() {
  return AuthSessionResult(
    user: const AuthUser(
      id: 'logout-test-user-001',
      fullName: 'DARRA Logout Test',
      username: 'logout_test',
      mobileNumber: '+962791234567',
      email: 'demo@darra.app',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: 'synthetic-access-token',
      refreshToken: 'synthetic-refresh-token',
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
    ),
    requiresTermsAcceptance: false,
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({required this.loginResult, this.logoutFailure});

  final AuthSessionResult loginResult;
  final Object? logoutFailure;

  int logoutCalls = 0;
  String? lastLogoutRefreshToken;

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    return loginResult;
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout(String refreshToken) async {
    logoutCalls += 1;
    lastLogoutRefreshToken = refreshToken;

    final Object? failure = logoutFailure;

    if (failure != null) {
      throw failure;
    }
  }
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
  PersistedAuthSession? persistedSession;

  int readCalls = 0;
  int writeCalls = 0;
  int clearCalls = 0;

  bool failClear = false;

  @override
  Future<PersistedAuthSession?> readSession() async {
    readCalls += 1;
    return persistedSession;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {
    writeCalls += 1;
    persistedSession = session;
  }

  @override
  Future<void> clearSession() async {
    clearCalls += 1;

    if (failClear) {
      throw StateError('Synthetic secure-storage cleanup failure.');
    }

    persistedSession = null;
  }
}
