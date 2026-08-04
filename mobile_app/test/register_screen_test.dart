import 'package:darra_app/features/auth/presentation/screens/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
    expect(find.textContaining('Do not enter real card data'), findsOneWidget);

    expect(find.text('CVV'), findsNothing);
    expect(find.text('CVC'), findsNothing);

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

    await tester.enterText(
      find.byKey(const Key('register_full_name')),
      'Ahmad Al-Zoubi',
    );

    await tester.enterText(
      find.byKey(const Key('register_username')),
      'ahmad_darra',
    );

    await tester.enterText(
      find.byKey(const Key('register_mobile')),
      '791234567',
    );

    await tester.enterText(
      find.byKey(const Key('register_email')),
      'ahmad@example.com',
    );

    await tester.enterText(
      find.byKey(const Key('register_password')),
      'Demo@123',
    );

    await tester.enterText(
      find.byKey(const Key('register_confirm_password')),
      'Demo@123',
    );

    await tester.pump();

    button = tester.widget<FilledButton>(
      find.byKey(const Key('register_create_button')),
    );

    expect(button.onPressed, isNull);

    await tester.ensureVisible(
      find.byKey(const Key('register_terms_checkbox')),
    );

    await tester.tap(find.byKey(const Key('register_terms_checkbox')));

    await tester.pump();

    button = tester.widget<FilledButton>(
      find.byKey(const Key('register_create_button')),
    );

    expect(button.onPressed, isNotNull);
  });
}
