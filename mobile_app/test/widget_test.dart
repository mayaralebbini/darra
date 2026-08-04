import 'package:darra_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DARRA application starts successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DarraApp()));

    expect(find.bySemanticsLabel('DARRA logo'), findsOneWidget);
  });
}
