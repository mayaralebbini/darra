import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/public_jam3ete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_associations_repository.dart';

void main() {
  Widget buildScreen() {
    final FakeAssociationsRepository repository = FakeAssociationsRepository();

    return ProviderScope(
      overrides: [associationsRepositoryProvider.overrideWithValue(repository)],
      child: const MaterialApp(home: Scaffold(body: PublicJam3eteScreen())),
    );
  }

  testWidgets('ASC-02 displays approved Public Jam3ete content', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('public_jam3ete_search')), findsOneWidget);

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Starting Soon'), findsOneWidget);
    expect(find.text('Few Shares Left'), findsOneWidget);

    expect(find.text('Future Builders'), findsOneWidget);

    expect(find.text('Owner: Lina Haddad'), findsOneWidget);

    expect(find.text('OPEN FOR JOINING'), findsWidgets);

    expect(find.text("Jam'iya"), findsNothing);
    expect(find.text("Jam'iyat"), findsNothing);

    expect(find.textContaining(RegExp(r'[\u0600-\u06FF]')), findsNothing);
  });

  testWidgets('ASC-02 searches by safe owner fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('public_jam3ete_search')),
      'Lina',
    );

    await tester.pumpAndSettle();

    expect(find.text('Future Builders'), findsOneWidget);

    expect(find.text('Family Savings Circle'), findsNothing);
  });

  testWidgets('ASC-02 filters groups with few shares left', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen());

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final Finder fewSharesFilter = find.text('Few Shares Left');

    await tester.ensureVisible(fewSharesFilter);
    await tester.pumpAndSettle();

    await tester.tap(fewSharesFilter);
    await tester.pumpAndSettle();

    expect(find.text('Family Savings Circle'), findsOneWidget);

    expect(find.text('Only 1 share available'), findsOneWidget);

    expect(find.text('Future Builders'), findsNothing);
  });
}
