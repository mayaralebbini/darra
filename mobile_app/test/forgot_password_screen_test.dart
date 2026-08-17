import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_provider.dart';
import 'package:darra_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-04 Forgot Password screen', () {
    testWidgets('renders approved privacy-safe recovery surface', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await _pumpForgotPassword(tester);

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.text('Forgot Password'), findsOneWidget);
      expect(find.text('Email or Mobile Number'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);
      expect(find.textContaining('does not confirm whether'), findsOneWidget);

      expect(find.text('Send Reset Instructions'), findsNothing);
      expect(find.text('Check your inbox!'), findsNothing);
      expect(find.text('Try another email'), findsNothing);
      expect(find.textContaining('OTP'), findsNothing);
      expect(find.textContaining('SMS code'), findsNothing);
    });

    testWidgets('invalid identifier shows validation and does not submit', (
      WidgetTester tester,
    ) async {
      int calls = 0;

      await _pumpForgotPassword(
        tester,
        executor: (ForgotPasswordRequest request) async {
          calls++;
          return _result();
        },
      );

      await tester.enterText(
        find.byKey(const Key('forgot-password-identifier-field')),
        'bad value',
      );

      await tester.tap(
        find.byKey(const Key('forgot-password-continue-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a valid email address or mobile number.'),
        findsOneWidget,
      );
      expect(calls, 0);
    });

    testWidgets('privacy-safe success opens MOB-05 reset route', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpForgotPassword(
        tester,
        executor: (ForgotPasswordRequest request) async => _result(),
      );

      await tester.enterText(
        find.byKey(const Key('forgot-password-identifier-field')),
        'unknown@example.com',
      );

      await tester.tap(
        find.byKey(const Key('forgot-password-continue-button')),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.resetPassword);
      expect(find.text('Reset Password Destination'), findsOneWidget);
    });

    testWidgets('network failure remains on screen and exposes safe message', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpForgotPassword(
        tester,
        executor: (ForgotPasswordRequest request) async {
          throw PasswordRecoveryFailure.network();
        },
      );

      await tester.enterText(
        find.byKey(const Key('forgot-password-identifier-field')),
        'demo@example.com',
      );

      await tester.tap(
        find.byKey(const Key('forgot-password-continue-button')),
      );
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.forgotPassword);
      expect(
        find.textContaining('Check your connection and try again'),
        findsOneWidget,
      );
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('back button returns to Login', (WidgetTester tester) async {
      final GoRouter router = await _pumpForgotPassword(tester);

      await tester.tap(find.byKey(const Key('forgot-password-back-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.login);
      expect(find.text('Login Destination'), findsOneWidget);
    });
  });
}

Future<GoRouter> _pumpForgotPassword(
  WidgetTester tester, {
  ForgotPasswordExecutor? executor,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.forgotPassword,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (BuildContext context, GoRouterState state) {
          return const ForgotPasswordScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(
            body: Center(child: Text('Reset Password Destination')),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('Login Destination')));
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (executor != null)
          forgotPasswordExecutorProvider.overrideWithValue(executor),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();

  return router;
}

ForgotPasswordResult _result() {
  return ForgotPasswordResult(
    recoveryContext: PasswordRecoveryContext(
      recoveryId: 'training-recovery-screen-test',
      issuedAt: DateTime(2026, 8, 17, 16),
      isTraining: true,
    ),
  );
}
