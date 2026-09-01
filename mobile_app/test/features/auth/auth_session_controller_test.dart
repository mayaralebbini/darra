import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/storage/secure_storage_service.dart';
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
  group('AuthSessionController', () {
    late _FakeAuthRepository repository;
    late _MemorySecureStorage secureStorage;
    late AuthSessionStorage sessionStorage;
    late ProviderContainer container;

    setUp(() {
      repository = _FakeAuthRepository();
      secureStorage = _MemorySecureStorage();
      sessionStorage = AuthSessionStorage(secureStorage);

      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          authSessionStorageProvider.overrideWithValue(sessionStorage),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('starts unauthenticated when no persisted session exists', () async {
      expect(await container.read(authSessionProvider.future), isNull);
    });

    test('remembered login persists the authenticated session', () async {
      repository.loginResult = _authResult();

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.login(
        const LoginRequest(
          identifier: 'synthetic@example.test',
          password: 'Password123',
          rememberMe: true,
        ),
      );

      final PersistedAuthSession? current = controller.currentSession;

      expect(current, isNotNull);
      expect(current?.rememberMe, isTrue);

      final PersistedAuthSession? persisted = await sessionStorage
          .readSession();

      expect(persisted, isNotNull);
      expect(persisted?.tokens.refreshToken, 'refresh-token-1');
    });

    test('non-remembered login stays in memory only', () async {
      repository.loginResult = _authResult();

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.login(
        const LoginRequest(
          identifier: 'synthetic@example.test',
          password: 'Password123',
          rememberMe: false,
        ),
      );

      expect(controller.currentSession, isNotNull);

      expect(await sessionStorage.readSession(), isNull);
    });

    test('registration creates an in-memory non-remembered session', () async {
      repository.registerResult = _authResult();

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.register(
        const RegisterRequest(
          fullName: 'Synthetic User',
          username: 'synthetic_user',
          mobileNumber: '+962790000000',
          email: 'synthetic@example.test',
          password: 'Password123',
          confirmPassword: 'Password123',
          termsAccepted: true,
          termsVersion: '1.0',
        ),
      );

      expect(controller.currentSession, isNotNull);
      expect(controller.currentSession?.rememberMe, isFalse);

      expect(await sessionStorage.readSession(), isNull);
    });

    test('restores and rotates a remembered session on startup', () async {
      await sessionStorage.writeSession(_persistedSession(rememberMe: true));

      repository.refreshResult = _tokens(
        accessToken: 'restored-access',
        refreshToken: 'restored-refresh',
      );

      final PersistedAuthSession? restored = await container.read(
        authSessionProvider.future,
      );

      expect(restored, isNotNull);

      expect(repository.refreshCalls, <String>['refresh-token-1']);

      expect(restored?.tokens.accessToken, 'restored-access');

      final PersistedAuthSession? persisted = await sessionStorage
          .readSession();

      expect(persisted?.tokens.refreshToken, 'restored-refresh');
    });

    test('does not restore a non-remembered persisted session', () async {
      await sessionStorage.writeSession(_persistedSession(rememberMe: false));

      expect(await container.read(authSessionProvider.future), isNull);

      expect(repository.refreshCalls, isEmpty);

      expect(await sessionStorage.readSession(), isNull);
    });

    test(
      'coalesces concurrent refresh requests into one backend call',
      () async {
        repository.loginResult = _authResult();

        await container.read(authSessionProvider.future);

        final AuthSessionController controller = container.read(
          authSessionProvider.notifier,
        );

        await controller.login(
          const LoginRequest(
            identifier: 'synthetic@example.test',
            password: 'Password123',
            rememberMe: true,
          ),
        );

        final Completer<AuthTokenSet> completer = Completer<AuthTokenSet>();

        repository.refreshCompleter = completer;

        final Future<AuthTokenSet?> first = controller.refreshAccessToken();

        final Future<AuthTokenSet?> second = controller.refreshAccessToken();

        final Future<AuthTokenSet?> third = controller.refreshAccessToken();

        expect(repository.refreshCalls, hasLength(1));

        completer.complete(
          _tokens(
            accessToken: 'rotated-access',
            refreshToken: 'rotated-refresh',
          ),
        );

        final List<AuthTokenSet?> results = await Future.wait<AuthTokenSet?>(
          <Future<AuthTokenSet?>>[first, second, third],
        );

        expect(
          results.map((AuthTokenSet? item) => item?.accessToken),
          everyElement('rotated-access'),
        );

        expect(repository.refreshCalls, hasLength(1));

        expect(
          controller.currentSession?.tokens.refreshToken,
          'rotated-refresh',
        );

        expect(
          (await sessionStorage.readSession())?.tokens.refreshToken,
          'rotated-refresh',
        );
      },
    );

    test('invalid refresh clears the local authenticated session', () async {
      repository.loginResult = _authResult();

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.login(
        const LoginRequest(
          identifier: 'synthetic@example.test',
          password: 'Password123',
          rememberMe: true,
        ),
      );

      repository.refreshFailure = const ApiFailure(
        type: ApiFailureType.authenticationRequired,
        statusCode: 401,
        code: 'INVALID_REFRESH_TOKEN',
        message: 'The refresh token is invalid or expired.',
      );

      expect(await controller.refreshAccessToken(), isNull);

      expect(controller.currentSession, isNull);

      expect(await sessionStorage.readSession(), isNull);
    });

    test('logout clears the local session after backend revocation', () async {
      repository.loginResult = _authResult();

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.login(
        const LoginRequest(
          identifier: 'synthetic@example.test',
          password: 'Password123',
          rememberMe: true,
        ),
      );

      await controller.logout();

      expect(repository.logoutCalls, <String>['refresh-token-1']);

      expect(controller.currentSession, isNull);

      expect(await sessionStorage.readSession(), isNull);
    });
  });
}

AuthSessionResult _authResult() {
  return AuthSessionResult(
    user: const AuthUser(
      id: 'user-1',
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+962790000000',
      email: 'synthetic@example.test',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: _tokens(),
    requiresTermsAcceptance: false,
    termsVersion: '1.0',
  );
}

PersistedAuthSession _persistedSession({required bool rememberMe}) {
  return PersistedAuthSession(
    user: const AuthUser(
      id: 'user-1',
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+962790000000',
      email: 'synthetic@example.test',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: _tokens(),
    requiresTermsAcceptance: false,
    rememberMe: rememberMe,
    termsVersion: '1.0',
  );
}

AuthTokenSet _tokens({
  String accessToken = 'access-token-1',
  String refreshToken = 'refresh-token-1',
}) {
  return AuthTokenSet(
    accessToken: accessToken,
    refreshToken: refreshToken,
    tokenType: 'Bearer',
    accessTokenExpiresIn: 900,
    refreshTokenExpiresAt: DateTime.now().toUtc().add(const Duration(days: 30)),
  );
}

class _FakeAuthRepository implements AuthRepository {
  AuthSessionResult? loginResult;
  AuthSessionResult? registerResult;

  AuthTokenSet? refreshResult;
  ApiFailure? refreshFailure;
  Completer<AuthTokenSet>? refreshCompleter;

  final List<String> refreshCalls = <String>[];
  final List<String> logoutCalls = <String>[];

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    final AuthSessionResult? result = loginResult;

    if (result == null) {
      throw StateError('loginResult was not configured.');
    }

    return result;
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) async {
    final AuthSessionResult? result = registerResult;

    if (result == null) {
      throw StateError('registerResult was not configured.');
    }

    return result;
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) async {
    refreshCalls.add(refreshToken);

    final ApiFailure? failure = refreshFailure;

    if (failure != null) {
      throw failure;
    }

    final Completer<AuthTokenSet>? completer = refreshCompleter;

    if (completer != null) {
      return completer.future;
    }

    final AuthTokenSet? result = refreshResult;

    if (result == null) {
      throw StateError('refreshResult was not configured.');
    }

    return result;
  }

  @override
  Future<void> logout(String refreshToken) async {
    logoutCalls.add(refreshToken);
  }
}

class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async {
    return _values[key];
  }

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _values.clear();
  }
}
