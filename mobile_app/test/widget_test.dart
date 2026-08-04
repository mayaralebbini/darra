import 'package:darra_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DARRA opens Splash then Login', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DarraApp()));

    expect(find.bySemanticsLabel('DARRA logo'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
