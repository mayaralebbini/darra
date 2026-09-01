import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('MOB-02 renders approved English-only content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Enter your email or mobile number'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('Log In is disabled until required fields have values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );

    FilledButton button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Log In'),
    );

    expect(button.onPressed, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'demo@darra.app');

    await tester.enterText(find.byType(TextFormField).last, 'Demo@123');

    await tester.pump();

    button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Log In'),
    );

    expect(button.onPressed, isNotNull);
  });

  testWidgets(
    'successful login sends real request and opens module selection',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        loginResult: _buildSessionResult(),
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedLogin(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterCredentials(
        tester,
        identifier: '  DEMO@DARRA.APP  ',
        password: 'Demo@123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 1);
      expect(repository.lastLoginRequest, isNotNull);

      expect(repository.lastLoginRequest!.identifier, 'demo@darra.app');

      expect(repository.lastLoginRequest!.password, 'Demo@123');

      expect(repository.lastLoginRequest!.rememberMe, isFalse);

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);

      expect(storage.lastWrittenSession, isNull);
      expect(storage.clearCalls, greaterThanOrEqualTo(1));
    },
  );

  testWidgets(
    'login requiring current terms opens Terms before protected modules',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        loginResult: _buildSessionResult(
          requiresTermsAcceptance: true,
          termsVersion: '1.0',
        ),
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedLogin(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterCredentials(
        tester,
        identifier: 'demo@darra.app',
        password: 'Demo@123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 1);

      expect(
        find.text('TEST TERMS source=login section=terms'),
        findsOneWidget,
      );

      expect(find.text('TEST MODULE SELECTION'), findsNothing);
    },
  );

  testWidgets('invalid credentials stay on Login and clear only the password', (
    WidgetTester tester,
  ) async {
    final _FakeAuthRepository repository = _FakeAuthRepository(
      loginFailure: const ApiFailure(
        type: ApiFailureType.authenticationRequired,
        code: 'INVALID_CREDENTIALS',
        message: 'The email/mobile or password is incorrect.',
      ),
    );

    final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildRoutedLogin(
        router: router,
        repository: repository,
        storage: storage,
      ),
    );

    await tester.pumpAndSettle();

    await _enterCredentials(
      tester,
      identifier: 'demo@darra.app',
      password: 'Wrong@123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));

    await tester.pumpAndSettle();

    expect(repository.loginCalls, 1);

    expect(
      find.text('The email/mobile or password is incorrect.'),
      findsOneWidget,
    );

    expect(find.text('Welcome back'), findsOneWidget);

    expect(find.text('TEST MODULE SELECTION'), findsNothing);

    final List<TextFormField> fields = tester
        .widgetList<TextFormField>(find.byType(TextFormField))
        .toList();

    expect(fields[0].controller?.text, 'demo@darra.app');

    expect(fields[1].controller?.text, isEmpty);
  });

  testWidgets(
    'invalid credentials can be corrected and retried without leaving Login',
    (WidgetTester tester) async {
      final _RetryAuthRepository repository = _RetryAuthRepository(
        successfulResult: _buildSessionResult(),
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedLogin(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterCredentials(
        tester,
        identifier: 'demo@darra.app',
        password: 'Wrong@123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 1);

      expect(
        find.text('The email/mobile or password is incorrect.'),
        findsOneWidget,
      );

      expect(find.text('Welcome back'), findsOneWidget);

      final List<TextFormField> fields = tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .toList();

      expect(fields[0].controller?.text, 'demo@darra.app');

      expect(fields[1].controller?.text, isEmpty);

      await tester.enterText(find.byType(TextFormField).last, 'Demo@123');

      await tester.pump();

      await tester.tap(find.byKey(const Key('login_submit_button')));

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 2);

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);
    },
  );

  testWidgets('inactive account stays on Login with approved account message', (
    WidgetTester tester,
  ) async {
    final _FakeAuthRepository repository = _FakeAuthRepository(
      loginFailure: const ApiFailure(
        type: ApiFailureType.forbidden,
        code: 'ACCOUNT_INACTIVE',
        message:
            'This account is inactive. '
            'Contact the training administrator.',
      ),
    );

    final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildRoutedLogin(
        router: router,
        repository: repository,
        storage: storage,
      ),
    );

    await tester.pumpAndSettle();

    await _enterCredentials(
      tester,
      identifier: 'inactive@darra.app',
      password: 'Demo@123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));

    await tester.pumpAndSettle();

    expect(repository.loginCalls, 1);

    expect(
      find.text(
        'This account is inactive. '
        'Contact the training administrator.',
      ),
      findsOneWidget,
    );

    expect(find.text('Welcome back'), findsOneWidget);

    expect(find.text('TEST MODULE SELECTION'), findsNothing);
  });

  testWidgets(
    'Remember me is sent to backend and persists the authenticated session',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        loginResult: _buildSessionResult(),
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedLogin(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterCredentials(
        tester,
        identifier: '+962 (79) 123-4567',
        password: 'Demo@123',
      );

      await tester.tap(find.byType(Checkbox));

      await tester.pump();

      await tester.tap(find.byKey(const Key('login_submit_button')));

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 1);
      expect(repository.lastLoginRequest, isNotNull);

      expect(repository.lastLoginRequest!.identifier, '+962791234567');

      expect(repository.lastLoginRequest!.rememberMe, isTrue);

      expect(storage.writeCalls, 1);
      expect(storage.lastWrittenSession, isNotNull);

      expect(storage.lastWrittenSession!.rememberMe, isTrue);

      expect(storage.lastWrittenSession!.user.email, 'demo@darra.app');

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);
    },
  );

  testWidgets(
    'Log In prevents duplicate submission while request is in flight',
    (WidgetTester tester) async {
      final Completer<AuthSessionResult> loginCompleter =
          Completer<AuthSessionResult>();

      final _FakeAuthRepository repository = _FakeAuthRepository(
        pendingLogin: loginCompleter.future,
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedLogin(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterCredentials(
        tester,
        identifier: 'demo@darra.app',
        password: 'Demo@123',
      );

      final Finder submitButton = find.byKey(const Key('login_submit_button'));

      await tester.tap(submitButton);

      await tester.pump();

      expect(repository.loginCalls, 1);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final FilledButton loadingButton = tester.widget<FilledButton>(
        submitButton,
      );

      expect(loadingButton.onPressed, isNull);

      await tester.tap(submitButton);

      await tester.pump();

      expect(repository.loginCalls, 1);

      loginCompleter.complete(_buildSessionResult());

      await tester.pumpAndSettle();

      expect(repository.loginCalls, 1);

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);
    },
  );

  testWidgets('unexpected login failure shows safe retryable message', (
    WidgetTester tester,
  ) async {
    final _FakeAuthRepository repository = _FakeAuthRepository(
      loginFailure: const ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_ERROR',
        message: 'Synthetic transport failure.',
      ),
    );

    final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildRoutedLogin(
        router: router,
        repository: repository,
        storage: storage,
      ),
    );

    await tester.pumpAndSettle();

    await _enterCredentials(
      tester,
      identifier: 'demo@darra.app',
      password: 'Demo@123',
    );

    await tester.tap(find.byKey(const Key('login_submit_button')));

    await tester.pumpAndSettle();

    expect(
      find.text(
        'We could not load this information. '
        'Check your connection and try again.',
      ),
      findsOneWidget,
    );

    expect(find.text('Welcome back'), findsOneWidget);

    expect(find.text('TEST MODULE SELECTION'), findsNothing);
  });
}

Widget _buildRoutedLogin({
  required GoRouter router,
  required AuthRepository repository,
  required AuthSessionStorage storage,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      authSessionStorageProvider.overrideWithValue(storage),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.login,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const LoginScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.modules,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(
            body: Center(child: Text('TEST MODULE SELECTION')),
          );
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

Future<void> _enterCredentials(
  WidgetTester tester, {
  required String identifier,
  required String password,
}) async {
  final Finder fields = find.byType(TextFormField);

  await tester.enterText(fields.first, identifier);

  await tester.enterText(fields.last, password);

  await tester.pump();
}

AuthSessionResult _buildSessionResult({
  bool requiresTermsAcceptance = false,
  String? termsVersion,
}) {
  return AuthSessionResult(
    user: const AuthUser(
      id: 'user-login-test-001',
      fullName: 'DARRA Test User',
      username: 'darra_test',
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
    requiresTermsAcceptance: requiresTermsAcceptance,
    termsVersion: termsVersion,
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.loginResult, this.loginFailure, this.pendingLogin});

  final AuthSessionResult? loginResult;
  final Object? loginFailure;
  final Future<AuthSessionResult>? pendingLogin;

  int loginCalls = 0;
  LoginRequest? lastLoginRequest;

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    loginCalls += 1;
    lastLoginRequest = request;

    final Future<AuthSessionResult>? pending = pendingLogin;

    if (pending != null) {
      return pending;
    }

    final Object? failure = loginFailure;

    if (failure != null) {
      throw failure;
    }

    final AuthSessionResult? result = loginResult;

    if (result == null) {
      throw StateError('No fake login result was configured.');
    }

    return result;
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
  Future<void> logout(String refreshToken) async {}
}

class _RetryAuthRepository implements AuthRepository {
  _RetryAuthRepository({required this.successfulResult});

  final AuthSessionResult successfulResult;

  int loginCalls = 0;

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    loginCalls += 1;

    if (loginCalls == 1) {
      throw const ApiFailure(
        type: ApiFailureType.authenticationRequired,
        code: 'INVALID_CREDENTIALS',
        message: 'The email/mobile or password is incorrect.',
      );
    }

    return successfulResult;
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
  Future<void> logout(String refreshToken) async {}
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
  PersistedAuthSession? persistedSession;
  PersistedAuthSession? lastWrittenSession;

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
    lastWrittenSession = session;
  }

  @override
  Future<void> clearSession() async {
    clearCalls += 1;
    persistedSession = null;
  }
}
