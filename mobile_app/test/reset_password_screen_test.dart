import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';
import 'package:darra_app/features/auth/presentation/providers/password_recovery_provider.dart';
import 'package:darra_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-05 Reset Password screen', () {
    testWidgets('direct entry without context blocks the form', (
      WidgetTester tester,
    ) async {
      await _pumpResetPassword(tester, seedContext: false);

      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(
        find.text('This recovery step is no longer valid. Start again.'),
        findsOneWidget,
      );
      expect(find.text('Return to Login'), findsOneWidget);
      expect(find.byType(TextFormField), findsNothing);
    });

    testWidgets('valid context renders approved reset form', (
      WidgetTester tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await _pumpResetPassword(tester);

      expect(find.text('Set a New Password'), findsOneWidget);
      expect(find.text('New Password'), findsOneWidget);
      expect(find.text('Confirm New Password'), findsOneWidget);
      expect(find.text('Password requirements'), findsOneWidget);
      expect(find.text('At least 8 characters'), findsOneWidget);
      expect(find.text('Contains at least one letter'), findsOneWidget);
      expect(find.text('Contains at least one number'), findsOneWidget);
      expect(find.text('Update Password'), findsOneWidget);
      expect(find.text('Back to Login'), findsOneWidget);

      expect(find.text('END-TO-END ENCRYPTED'), findsNothing);
      expect(find.textContaining('financial data'), findsNothing);
    });

    testWidgets('live checklist reflects entered password', (
      WidgetTester tester,
    ) async {
      await _pumpResetPassword(tester);

      await tester.enterText(
        find.byKey(const Key('reset-password-new-field')),
        'Password1',
      );
      await tester.pump();

      final Finder checklist = find.byKey(
        const Key('reset-password-checklist'),
      );

      expect(
        find.descendant(
          of: checklist,
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets('mismatch shows exact validation and does not submit', (
      WidgetTester tester,
    ) async {
      int calls = 0;

      await _pumpResetPassword(
        tester,
        executor: (ResetPasswordRequest request) async {
          calls++;
          return const ResetPasswordResult();
        },
      );

      await tester.enterText(
        find.byKey(const Key('reset-password-new-field')),
        'Password1',
      );
      await tester.enterText(
        find.byKey(const Key('reset-password-confirm-field')),
        'Password2',
      );

      await _tapResetSubmit(tester);
      await tester.pumpAndSettle();

      expect(find.text('The passwords do not match.'), findsOneWidget);
      expect(calls, 0);
    });

    testWidgets('successful update clears context and returns to Login', (
      WidgetTester tester,
    ) async {
      final _PumpResult result = await _pumpResetPassword(
        tester,
        executor: (ResetPasswordRequest request) async {
          return const ResetPasswordResult();
        },
      );

      await tester.enterText(
        find.byKey(const Key('reset-password-new-field')),
        'Password1',
      );
      await tester.enterText(
        find.byKey(const Key('reset-password-confirm-field')),
        'Password1',
      );

      await _tapResetSubmit(tester);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(result.router.state.uri.path, AppRoutes.login);
      expect(find.text('Login Destination'), findsOneWidget);
      expect(result.container.read(passwordRecoveryContextProvider), isNull);
    });

    testWidgets('network failure stays on screen and exposes Try Again', (
      WidgetTester tester,
    ) async {
      final _PumpResult result = await _pumpResetPassword(
        tester,
        executor: (ResetPasswordRequest request) async {
          throw PasswordRecoveryFailure.network();
        },
      );

      await tester.enterText(
        find.byKey(const Key('reset-password-new-field')),
        'Password1',
      );
      await tester.enterText(
        find.byKey(const Key('reset-password-confirm-field')),
        'Password1',
      );

      await _tapResetSubmit(tester);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(result.router.state.uri.path, AppRoutes.resetPassword);
      expect(
        find.textContaining('Check your connection and try again'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('back returns to Login and discards recovery context', (
      WidgetTester tester,
    ) async {
      final _PumpResult result = await _pumpResetPassword(tester);

      await tester.enterText(
        find.byKey(const Key('reset-password-new-field')),
        'Password1',
      );

      await tester.tap(find.byKey(const Key('reset-password-back-button')));
      await tester.pumpAndSettle();

      expect(result.router.state.uri.path, AppRoutes.login);
      expect(result.container.read(passwordRecoveryContextProvider), isNull);
    });
  });
}

Future<void> _tapResetSubmit(WidgetTester tester) async {
  final Finder submitButton = find.byKey(
    const Key('reset-password-submit-button'),
  );

  await tester.ensureVisible(submitButton);
  await tester.pumpAndSettle();
  await tester.tap(submitButton);
}

Future<_PumpResult> _pumpResetPassword(
  WidgetTester tester, {
  bool seedContext = true,
  ResetPasswordExecutor? executor,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.resetPassword,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (BuildContext context, GoRouterState state) {
          return const ResetPasswordScreen();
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

  final ProviderContainer container = ProviderContainer(
    overrides: [
      if (executor != null)
        resetPasswordExecutorProvider.overrideWithValue(executor),
    ],
  );
  addTearDown(container.dispose);

  if (seedContext) {
    container
        .read(passwordRecoveryContextProvider.notifier)
        .setAuthoritativeContext(
          PasswordRecoveryContext(
            recoveryId: 'training-screen-reset',
            issuedAt: DateTime(2026, 8, 17, 18),
            isTraining: true,
          ),
        );
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();

  return _PumpResult(router: router, container: container);
}

class _PumpResult {
  const _PumpResult({required this.router, required this.container});

  final GoRouter router;
  final ProviderContainer container;
}
