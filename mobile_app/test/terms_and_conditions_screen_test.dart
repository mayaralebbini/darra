import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/data/auth_terms_repository.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_terms_repository_provider.dart';
import 'package:darra_app/features/legal/data/legal_content.dart';
import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('MOB-06 displays approved English-only legal content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: TermsAndConditionsScreen(source: 'register')),
      ),
    );

    expect(find.text('Terms and Conditions'), findsOneWidget);

    expect(find.text('TRAINING ENVIRONMENT'), findsOneWidget);

    expect(
      find.textContaining('All data and financial activity'),
      findsOneWidget,
    );

    expect(find.textContaining('Jam3ete'), findsWidgets);

    expect(find.textContaining("Jam'iya"), findsNothing);

    expect(find.textContaining('October 24, 2023'), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('registration receives true after local terms acceptance', (
    WidgetTester tester,
  ) async {
    bool? acceptanceResult;

    final _FakeAuthTermsRepository termsRepository = _FakeAuthTermsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authTermsRepositoryProvider.overrideWithValue(termsRepository),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () async {
                      acceptanceResult = await Navigator.of(context).push<bool>(
                        MaterialPageRoute<bool>(
                          builder: (_) => const TermsAndConditionsScreen(
                            source: 'register',
                          ),
                        ),
                      );
                    },
                    child: const Text('Open Terms'),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Terms'));

    await tester.pumpAndSettle();

    await tester.tap(find.text('I Accept and Continue'));

    await tester.pumpAndSettle();

    expect(acceptanceResult, isTrue);

    expect(termsRepository.acceptCalls, 0);
  });

  testWidgets('Settings mode uses Done without Decline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: TermsAndConditionsScreen(source: 'settings')),
      ),
    );

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Decline'), findsNothing);
  });

  testWidgets(
    'login onboarding accepts current terms through backend repository',
    (WidgetTester tester) async {
      final _OnboardingHarness harness = await _pumpAuthenticatedTerms(tester);

      await tester.tap(find.text('I Accept and Continue'));

      await tester.pumpAndSettle();

      expect(harness.termsRepository.acceptCalls, 1);

      expect(harness.termsRepository.lastAccessToken, 'synthetic-access-token');

      expect(
        harness.termsRepository.lastTermsVersion,
        LegalContent.termsVersion,
      );

      expect(harness.router.state.uri.path, AppRoutes.modules);

      final PersistedAuthSession? session = harness.container
          .read(authSessionProvider.notifier)
          .currentSession;

      expect(session, isNotNull);

      expect(session!.requiresTermsAcceptance, isFalse);

      expect(session.termsVersion, LegalContent.termsVersion);
    },
  );

  testWidgets(
    'backend acceptance failure stays on Terms with retryable message',
    (WidgetTester tester) async {
      final _FakeAuthTermsRepository termsRepository = _FakeAuthTermsRepository(
        failure: const ApiFailure(
          type: ApiFailureType.network,
          code: 'NETWORK_ERROR',
          message: 'Synthetic network failure.',
        ),
      );

      final _OnboardingHarness harness = await _pumpAuthenticatedTerms(
        tester,
        termsRepository: termsRepository,
      );

      await tester.tap(find.text('I Accept and Continue'));

      await tester.pumpAndSettle();

      expect(harness.router.state.uri.path, AppRoutes.terms);

      expect(
        find.textContaining('Check your connection and try again'),
        findsOneWidget,
      );

      expect(
        harness.container
            .read(authSessionProvider.notifier)
            .currentSession!
            .requiresTermsAcceptance,
        isTrue,
      );
    },
  );

  testWidgets('declining required terms logs out and returns to Login', (
    WidgetTester tester,
  ) async {
    final _OnboardingHarness harness = await _pumpAuthenticatedTerms(tester);

    await tester.tap(find.widgetWithText(TextButton, 'Decline'));

    await tester.pumpAndSettle();

    final Finder confirmButton = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, 'Decline'),
    );

    expect(confirmButton, findsOneWidget);

    await tester.tap(confirmButton);

    await tester.pumpAndSettle();

    expect(harness.authRepository.logoutCalls, 1);

    expect(harness.router.state.uri.path, AppRoutes.login);

    expect(
      harness.container.read(authSessionProvider.notifier).currentSession,
      isNull,
    );
  });
}

Future<_OnboardingHarness> _pumpAuthenticatedTerms(
  WidgetTester tester, {
  _FakeAuthTermsRepository? termsRepository,
}) async {
  final _FakeAuthRepository authRepository = _FakeAuthRepository();

  final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

  final _FakeAuthTermsRepository resolvedTermsRepository =
      termsRepository ?? _FakeAuthTermsRepository();

  final ProviderContainer container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(authRepository),
      authSessionStorageProvider.overrideWithValue(storage),
      authTermsRepositoryProvider.overrideWithValue(resolvedTermsRepository),
    ],
  );

  addTearDown(container.dispose);

  await container.read(authSessionProvider.future);

  await container
      .read(authSessionProvider.notifier)
      .login(
        const LoginRequest(
          identifier: 'demo@darra.app',
          password: 'Demo@123',
          rememberMe: false,
        ),
      );

  final GoRouter router = GoRouter(
    initialLocation: Uri(
      path: AppRoutes.terms,
      queryParameters: const <String, String>{
        'source': 'login',
        'section': 'terms',
      },
    ).toString(),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.terms,
        builder: (BuildContext context, GoRouterState state) {
          return TermsAndConditionsScreen(
            source: state.uri.queryParameters['source'] ?? 'login',
            initialSection: state.uri.queryParameters['section'] ?? 'terms',
          );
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

  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pumpAndSettle();

  return _OnboardingHarness(
    container: container,
    router: router,
    authRepository: authRepository,
    termsRepository: resolvedTermsRepository,
  );
}

class _OnboardingHarness {
  const _OnboardingHarness({
    required this.container,
    required this.router,
    required this.authRepository,
    required this.termsRepository,
  });

  final ProviderContainer container;
  final GoRouter router;
  final _FakeAuthRepository authRepository;
  final _FakeAuthTermsRepository termsRepository;
}

class _FakeAuthTermsRepository implements AuthTermsRepository {
  _FakeAuthTermsRepository({this.failure});

  final Object? failure;

  int acceptCalls = 0;
  String? lastAccessToken;
  String? lastTermsVersion;

  @override
  Future<AuthTermsAcceptanceResult> acceptTerms({
    required String accessToken,
    required String termsVersion,
  }) async {
    acceptCalls += 1;
    lastAccessToken = accessToken;
    lastTermsVersion = termsVersion;

    final Object? resolvedFailure = failure;

    if (resolvedFailure != null) {
      throw resolvedFailure;
    }

    return AuthTermsAcceptanceResult(
      termsVersion: termsVersion,
      acceptedAt: DateTime.utc(2026, 9, 1, 12),
      requiresTermsAcceptance: false,
    );
  }
}

class _FakeAuthRepository implements AuthRepository {
  int logoutCalls = 0;

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    return AuthSessionResult(
      user: const AuthUser(
        id: 'terms-test-user',
        fullName: 'DARRA Terms Test',
        username: 'terms_test',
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
      requiresTermsAcceptance: true,
      termsVersion: LegalContent.termsVersion,
    );
  }

  @override
  Future<void> logout(String refreshToken) async {
    logoutCalls += 1;
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) {
    throw UnimplementedError();
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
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
