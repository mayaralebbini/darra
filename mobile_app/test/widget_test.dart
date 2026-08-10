import 'package:darra_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DARRA opens Splash then Login', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: DarraApp(),
      ),
    );

    // Allow the animated splash to begin so the logo becomes visible
    // and is included in the semantics tree.
    await tester.pump(const Duration(milliseconds: 150));

    expect(
      find.bySemanticsLabel('DARRA logo'),
      findsOneWidget,
    );

    // Splash session resolution + exit animation.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(
      find.text('Welcome back'),
      findsOneWidget,
    );
  });
}