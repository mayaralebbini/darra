import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/auth/presentation/screens/register_screen.dart';
import 'package:darra_app/features/legal/data/legal_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('MOB-03 displays approved English-only registration content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: RegisterScreen())),
    );

    expect(find.text('Create Account'), findsWidgets);

    expect(find.text('Join the DARRA community today'), findsOneWidget);

    expect(find.text('DEMO / MOCK PAYMENT DATA'), findsOneWidget);

    expect(
      find.textContaining('A synthetic mock card is generated automatically'),
      findsOneWidget,
    );

    expect(find.text('CVV'), findsNothing);
    expect(find.text('CVC'), findsNothing);

    expect(find.textContaining('8891'), findsNothing);
    expect(find.text('12/28'), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('Create Account requires valid fields and terms acceptance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: RegisterScreen())),
    );

    FilledButton button = tester.widget<FilledButton>(
      find.byKey(const Key('register_create_button')),
    );

    expect(button.onPressed, isNull);

    await _enterValidRegistrationFields(tester);

    button = tester.widget<FilledButton>(
      find.byKey(const Key('register_create_button')),
    );

    expect(button.onPressed, isNull);

    await _acceptTerms(tester);

    button = tester.widget<FilledButton>(
      find.byKey(const Key('register_create_button')),
    );

    expect(button.onPressed, isNotNull);
  });

  testWidgets(
    'Create Account enforces backend password letter and number policy',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: RegisterScreen())),
      );

      await _enterRegistrationIdentityFields(tester);

      await tester.enterText(
        find.byKey(const Key('register_password')),
        'abcdefgh',
      );

      await tester.enterText(
        find.byKey(const Key('register_confirm_password')),
        'abcdefgh',
      );

      await _acceptTerms(tester);

      FilledButton button = tester.widget<FilledButton>(
        find.byKey(const Key('register_create_button')),
      );

      expect(button.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('register_password')),
        '12345678',
      );

      await tester.enterText(
        find.byKey(const Key('register_confirm_password')),
        '12345678',
      );

      await tester.pump();

      button = tester.widget<FilledButton>(
        find.byKey(const Key('register_create_button')),
      );

      expect(button.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('register_password')),
        'Demo1234',
      );

      await tester.enterText(
        find.byKey(const Key('register_confirm_password')),
        'Demo1234',
      );

      await tester.pump();

      button = tester.widget<FilledButton>(
        find.byKey(const Key('register_create_button')),
      );

      expect(button.onPressed, isNotNull);
    },
  );

  testWidgets(
    'successful registration sends only approved backend fields and opens modules',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        registerResult: _buildSessionResult(),
      );

      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: storage,
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(
        tester,
        username: 'Ahmad_Darra',
        email: '  AHMAD@EXAMPLE.COM  ',
      );

      await _acceptTerms(tester);

      await _tapCreateAccount(tester);

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);
      expect(repository.lastRegisterRequest, isNotNull);

      final RegisterRequest request = repository.lastRegisterRequest!;

      expect(request.fullName, 'Ahmad Al-Zoubi');
      expect(request.username, 'ahmad_darra');
      expect(request.mobileNumber, '+962791234567');
      expect(request.email, 'ahmad@example.com');
      expect(request.password, 'Demo1234');
      expect(request.confirmPassword, 'Demo1234');
      expect(request.termsAccepted, isTrue);

      expect(request.termsVersion, LegalContent.termsVersion);

      final Map<String, dynamic> payload = request.toJson();

      expect(payload.keys.toSet(), <String>{
        'fullName',
        'username',
        'mobileNumber',
        'email',
        'password',
        'confirmPassword',
        'termsAccepted',
        'termsVersion',
      });

      expect(payload.containsKey('acceptedTerms'), isFalse);

      expect(payload.containsKey('termsAcceptedAt'), isFalse);

      expect(payload.containsKey('mockCardProfile'), isFalse);

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);

      expect(storage.writeCalls, 0);
      expect(storage.clearCalls, 1);
    },
  );

  testWidgets(
    'duplicate username stays on registration with backend conflict message',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        registerFailure: const ApiFailure(
          type: ApiFailureType.conflict,
          code: 'USERNAME_ALREADY_EXISTS',
          message: 'This username is already in use.',
        ),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: _FakeAuthSessionStorage(),
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(tester);
      await _acceptTerms(tester);
      await _tapCreateAccount(tester);

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);

      expect(find.text('This username is already in use.'), findsOneWidget);

      expect(find.text('TEST MODULE SELECTION'), findsNothing);
    },
  );

  testWidgets(
    'duplicate email stays on registration with backend conflict message',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        registerFailure: const ApiFailure(
          type: ApiFailureType.conflict,
          code: 'EMAIL_ALREADY_EXISTS',
          message: 'This email address is already in use.',
        ),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: _FakeAuthSessionStorage(),
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(tester);
      await _acceptTerms(tester);
      await _tapCreateAccount(tester);

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);

      expect(
        find.text('This email address is already in use.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'duplicate mobile stays on registration with backend conflict message',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        registerFailure: const ApiFailure(
          type: ApiFailureType.conflict,
          code: 'MOBILE_NUMBER_ALREADY_EXISTS',
          message: 'This mobile number is already in use.',
        ),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: _FakeAuthSessionStorage(),
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(tester);
      await _acceptTerms(tester);
      await _tapCreateAccount(tester);

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);

      expect(
        find.text('This mobile number is already in use.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'terms version mismatch stays on registration with approved message',
    (WidgetTester tester) async {
      final _FakeAuthRepository repository = _FakeAuthRepository(
        registerFailure: const ApiFailure(
          type: ApiFailureType.validation,
          code: 'TERMS_VERSION_MISMATCH',
          message: 'The current Terms and Conditions must be accepted.',
        ),
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: _FakeAuthSessionStorage(),
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(tester);
      await _acceptTerms(tester);
      await _tapCreateAccount(tester);

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);

      expect(
        find.text('The current Terms and Conditions must be accepted.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('registration failure can be corrected and retried', (
    WidgetTester tester,
  ) async {
    final _RetryAuthRepository repository = _RetryAuthRepository(
      successfulResult: _buildSessionResult(),
    );

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildRoutedRegister(
        router: router,
        repository: repository,
        storage: _FakeAuthSessionStorage(),
      ),
    );

    await tester.pumpAndSettle();

    await _enterValidRegistrationFields(tester);
    await _acceptTerms(tester);
    await _tapCreateAccount(tester);

    await tester.pumpAndSettle();

    expect(repository.registerCalls, 1);

    expect(find.text('This username is already in use.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('register_username')),
      'available_user',
    );

    await tester.pump();

    await _tapCreateAccount(tester);

    await tester.pumpAndSettle();

    expect(repository.registerCalls, 2);

    expect(find.text('TEST MODULE SELECTION'), findsOneWidget);
  });

  testWidgets(
    'Create Account prevents duplicate submissions while request is in flight',
    (WidgetTester tester) async {
      final Completer<AuthSessionResult> completer =
          Completer<AuthSessionResult>();

      final _FakeAuthRepository repository = _FakeAuthRepository(
        pendingRegister: completer.future,
      );

      final GoRouter router = _buildRouter();

      addTearDown(router.dispose);

      await tester.pumpWidget(
        _buildRoutedRegister(
          router: router,
          repository: repository,
          storage: _FakeAuthSessionStorage(),
        ),
      );

      await tester.pumpAndSettle();

      await _enterValidRegistrationFields(tester);
      await _acceptTerms(tester);

      final Finder button = find.byKey(const Key('register_create_button'));

      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();

      expect(repository.registerCalls, 1);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      final FilledButton loadingButton = tester.widget<FilledButton>(button);

      expect(loadingButton.onPressed, isNull);

      await tester.tap(button);
      await tester.pump();

      expect(repository.registerCalls, 1);

      completer.complete(_buildSessionResult());

      await tester.pumpAndSettle();

      expect(repository.registerCalls, 1);

      expect(find.text('TEST MODULE SELECTION'), findsOneWidget);
    },
  );

  testWidgets('network registration failure shows safe retryable message', (
    WidgetTester tester,
  ) async {
    final _FakeAuthRepository repository = _FakeAuthRepository(
      registerFailure: const ApiFailure(
        type: ApiFailureType.network,
        code: 'NETWORK_ERROR',
        message: 'Synthetic network failure.',
      ),
    );

    final GoRouter router = _buildRouter();

    addTearDown(router.dispose);

    await tester.pumpWidget(
      _buildRoutedRegister(
        router: router,
        repository: repository,
        storage: _FakeAuthSessionStorage(),
      ),
    );

    await tester.pumpAndSettle();

    await _enterValidRegistrationFields(tester);
    await _acceptTerms(tester);
    await _tapCreateAccount(tester);

    await tester.pumpAndSettle();

    expect(
      find.text(
        'We could not create your account. '
        'Check your connection and try again.',
      ),
      findsOneWidget,
    );

    expect(find.text('TEST MODULE SELECTION'), findsNothing);
  });
}

Widget _buildRoutedRegister({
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
    initialLocation: AppRoutes.register,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.register,
        builder: (BuildContext context, GoRouterState state) {
          return const RegisterScreen();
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
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST LOGIN')));
        },
      ),
    ],
  );
}

Future<void> _enterRegistrationIdentityFields(
  WidgetTester tester, {
  String fullName = 'Ahmad Al-Zoubi',
  String username = 'ahmad_darra',
  String mobile = '791234567',
  String email = 'ahmad@example.com',
}) async {
  await tester.enterText(find.byKey(const Key('register_full_name')), fullName);

  await tester.enterText(find.byKey(const Key('register_username')), username);

  await tester.enterText(find.byKey(const Key('register_mobile')), mobile);

  await tester.enterText(find.byKey(const Key('register_email')), email);

  await tester.pump();
}

Future<void> _enterValidRegistrationFields(
  WidgetTester tester, {
  String fullName = 'Ahmad Al-Zoubi',
  String username = 'ahmad_darra',
  String mobile = '791234567',
  String email = 'ahmad@example.com',
  String password = 'Demo1234',
}) async {
  await _enterRegistrationIdentityFields(
    tester,
    fullName: fullName,
    username: username,
    mobile: mobile,
    email: email,
  );

  await tester.enterText(find.byKey(const Key('register_password')), password);

  await tester.enterText(
    find.byKey(const Key('register_confirm_password')),
    password,
  );

  await tester.pump();
}

Future<void> _acceptTerms(WidgetTester tester) async {
  final Finder checkbox = find.byKey(const Key('register_terms_checkbox'));

  await tester.ensureVisible(checkbox);
  await tester.tap(checkbox);
  await tester.pump();
}

Future<void> _tapCreateAccount(WidgetTester tester) async {
  final Finder button = find.byKey(const Key('register_create_button'));

  expect(button, findsOneWidget);

  final FilledButton currentButton = tester.widget<FilledButton>(button);

  expect(
    currentButton.onPressed,
    isNotNull,
    reason: 'Create Account must be enabled before submission.',
  );

  currentButton.onPressed!();

  await tester.pump();
}

AuthSessionResult _buildSessionResult() {
  return AuthSessionResult(
    user: const AuthUser(
      id: 'register-user-test-001',
      fullName: 'Ahmad Al-Zoubi',
      username: 'ahmad_darra',
      mobileNumber: '+962791234567',
      email: 'ahmad@example.com',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: 'synthetic-register-access-token',
      refreshToken: 'synthetic-register-refresh-token',
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
    ),
    requiresTermsAcceptance: false,
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.registerResult,
    this.registerFailure,
    this.pendingRegister,
  });

  final AuthSessionResult? registerResult;
  final Object? registerFailure;
  final Future<AuthSessionResult>? pendingRegister;

  int registerCalls = 0;
  RegisterRequest? lastRegisterRequest;

  @override
  Future<AuthSessionResult> register(RegisterRequest request) async {
    registerCalls += 1;
    lastRegisterRequest = request;

    final Future<AuthSessionResult>? pending = pendingRegister;

    if (pending != null) {
      return pending;
    }

    final Object? failure = registerFailure;

    if (failure != null) {
      throw failure;
    }

    final AuthSessionResult? result = registerResult;

    if (result == null) {
      throw StateError('No fake registration result was configured.');
    }

    return result;
  }

  @override
  Future<AuthSessionResult> login(LoginRequest request) {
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

  int registerCalls = 0;

  @override
  Future<AuthSessionResult> register(RegisterRequest request) async {
    registerCalls += 1;

    if (registerCalls == 1) {
      throw const ApiFailure(
        type: ApiFailureType.conflict,
        code: 'USERNAME_ALREADY_EXISTS',
        message: 'This username is already in use.',
      );
    }

    return successfulResult;
  }

  @override
  Future<AuthSessionResult> login(LoginRequest request) {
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
