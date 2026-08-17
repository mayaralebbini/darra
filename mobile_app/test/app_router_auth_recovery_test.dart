import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens MOB-04 Forgot Password', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.forgotPassword);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(
      find.text('The password-recovery design is pending implementation.'),
      findsNothing,
    );
    expect(find.text('Page Not Found'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    appRouter.go(AppRoutes.splash);
  });

  testWidgets('real app router opens MOB-05 Reset Password', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.resetPassword);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: appRouter)),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(find.text('Reset Password'), findsOneWidget);
    expect(
      find.text('This recovery step is no longer valid. Start again.'),
      findsOneWidget,
    );
    expect(
      find.text('The Reset Password screen is the next implementation step.'),
      findsNothing,
    );
    expect(find.text('Page Not Found'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    appRouter.go(AppRoutes.splash);
  });
}
