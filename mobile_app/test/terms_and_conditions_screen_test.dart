import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('MOB-06 displays approved English-only legal content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: TermsAndConditionsScreen(source: 'register')),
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

  testWidgets('Registration receives true after terms acceptance', (
    WidgetTester tester,
  ) async {
    bool? acceptanceResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async {
                    acceptanceResult = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) =>
                            const TermsAndConditionsScreen(source: 'register'),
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
    );

    await tester.tap(find.text('Open Terms'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I Accept and Continue'));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(acceptanceResult, isTrue);
  });

  testWidgets('Settings mode uses Done without Decline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: TermsAndConditionsScreen(source: 'settings')),
    );

    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Decline'), findsNothing);
  });
}
