import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('Splash opens Login when no persisted session exists', (
    WidgetTester tester,
  ) async {
    final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

    final _FakeAuthRepository repository = _FakeAuthRepository();

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildApp(router: router, storage: storage, repository: repository),
    );

    await _pumpSplashResolution(tester);

    expect(storage.readCalls, 1);
    expect(repository.refreshCalls, 0);

    expect(find.text('TEST LOGIN'), findsOneWidget);

    expect(find.text('TEST HOME'), findsNothing);
  });

  testWidgets(
    'Splash restores remembered session through refresh and opens Home',
    (WidgetTester tester) async {
      final PersistedAuthSession persisted = _buildPersistedSession();

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage(
        persistedSession: persisted,
      );

      final _FakeAuthRepository repository = _FakeAuthRepository(
        refreshedTokens: _buildRefreshedTokens(),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildApp(router: router, storage: storage, repository: repository),
      );

      await _pumpSplashResolution(tester);

      expect(storage.readCalls, 1);

      expect(repository.refreshCalls, 1);

      expect(repository.lastRefreshToken, 'persisted-refresh-token');

      expect(storage.writeCalls, 1);

      expect(
        storage.persistedSession?.tokens.accessToken,
        'refreshed-access-token',
      );

      expect(find.text('TEST HOME'), findsOneWidget);

      expect(find.text('TEST LOGIN'), findsNothing);
    },
  );

  testWidgets('Splash sends restored session requiring Terms to Terms screen', (
    WidgetTester tester,
  ) async {
    final PersistedAuthSession persisted = _buildPersistedSession(
      requiresTermsAcceptance: true,
    );

    final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage(
      persistedSession: persisted,
    );

    final _FakeAuthRepository repository = _FakeAuthRepository(
      refreshedTokens: _buildRefreshedTokens(),
    );

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildApp(router: router, storage: storage, repository: repository),
    );

    await _pumpSplashResolution(tester);

    expect(repository.refreshCalls, 1);

    expect(find.text('TEST TERMS source=login section=terms'), findsOneWidget);

    expect(find.text('TEST HOME'), findsNothing);
  });

  testWidgets(
    'Splash opens Login once when the startup refresh cannot reach the API',
    (WidgetTester tester) async {
      final PersistedAuthSession persisted = _buildPersistedSession();

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage(
        persistedSession: persisted,
      );

      final _FakeAuthRepository repository = _FakeAuthRepository(
        refreshError: const ApiFailure(
          type: ApiFailureType.timeout,
          code: 'REQUEST_TIMEOUT',
          message: 'The request timed out. Please try again.',
        ),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildApp(router: router, storage: storage, repository: repository),
      );

      await _pumpSplashResolution(tester);

      expect(find.text('TEST LOGIN'), findsOneWidget);
      expect(find.text('TEST HOME'), findsNothing);

      // The failed startup restore must not be retried in the background.
      await tester.pump(const Duration(seconds: 10));

      expect(repository.refreshCalls, 1);
      expect(storage.readCalls, 1);

      // A transport failure is not a logout: the remembered session stays
      // stored so the next launch can restore it.
      expect(storage.clearCalls, 0);
      expect(storage.persistedSession, isNotNull);
    },
  );
}

Widget _buildApp({
  required GoRouter router,
  required AuthSessionStorage storage,
  required AuthRepository repository,
}) {
  return ProviderScope(
    overrides: [
      authSessionStorageProvider.overrideWithValue(storage),
      authRepositoryProvider.overrideWithValue(repository),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST LOGIN')));
        },
      ),
      GoRoute(
        path: AppRoutes.modules,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST HOME')));
        },
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (BuildContext context, GoRouterState state) {
          final String source = state.uri.queryParameters['source'] ?? '';

          final String section = state.uri.queryParameters['section'] ?? '';

          return Scaffold(
            body: Center(
              child: Text('TEST TERMS source=$source section=$section'),
            ),
          );
        },
      ),
    ],
  );
}

Future<void> _pumpSplashResolution(WidgetTester tester) async {
  await tester.pump();

  for (int index = 0; index < 8; index += 1) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

PersistedAuthSession _buildPersistedSession({
  bool requiresTermsAcceptance = false,
}) {
  return PersistedAuthSession(
    user: const AuthUser(
      id: 'splash-user-001',
      fullName: 'DARRA Splash User',
      username: 'splash_user',
      mobileNumber: '+962791234567',
      email: 'splash@darra.test',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: 'persisted-access-token',
      refreshToken: 'persisted-refresh-token',
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
    ),
    requiresTermsAcceptance: requiresTermsAcceptance,
    rememberMe: true,
    termsVersion: '1.0',
  );
}

AuthTokenSet _buildRefreshedTokens() {
  return AuthTokenSet(
    accessToken: 'refreshed-access-token',
    refreshToken: 'refreshed-refresh-token',
    tokenType: 'Bearer',
    accessTokenExpiresIn: 900,
    refreshTokenExpiresAt: DateTime.utc(2035, 2, 1),
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({AuthTokenSet? refreshedTokens, this.refreshError})
    : refreshedTokens = refreshedTokens ?? _buildRefreshedTokens();

  final AuthTokenSet refreshedTokens;
  final Object? refreshError;

  int refreshCalls = 0;
  String? lastRefreshToken;

  @override
  Future<AuthTokenSet> refresh(String refreshToken) async {
    refreshCalls += 1;
    lastRefreshToken = refreshToken;

    final Object? error = refreshError;

    if (error != null) {
      throw error;
    }

    return refreshedTokens;
  }

  @override
  Future<AuthSessionResult> login(LoginRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout(String refreshToken) async {}
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
  _FakeAuthSessionStorage({this.persistedSession});

  PersistedAuthSession? persistedSession;

  int readCalls = 0;
  int writeCalls = 0;
  int clearCalls = 0;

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
    persistedSession = null;
  }
}
