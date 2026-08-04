import 'package:darra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
