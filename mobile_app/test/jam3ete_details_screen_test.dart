import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers/fake_associations_repository.dart';

void main() {
  Widget buildScreen(String associationId) {
    final FakeAssociationsRepository repository = FakeAssociationsRepository();

    final GoRouter router = GoRouter(
      initialLocation: '/associations/$associationId',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/:associationId',
          builder: (BuildContext context, GoRouterState state) {
            return Scaffold(
              body: Jam3eteDetailsScreen(
                associationId: state.pathParameters['associationId']!,
              ),
            );
          },
        ),
      ],
    );

    addTearDown(router.dispose);

    return ProviderScope(
      overrides: [associationsRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('ASC-03 displays consistent public Jam3ete details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen('public-association-001'));

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Future Builders'), findsOneWidget);

    expect(find.text('Owner: Lina Haddad'), findsOneWidget);

    expect(find.text('100 JOD'), findsOneWidget);

    expect(find.text('4 shares available'), findsOneWidget);

    expect(
      find.byKey(const Key('select_shares_request_button')),
      findsOneWidget,
    );

    expect(find.text("Jam'iya"), findsNothing);
    expect(find.text("Jam'iyat"), findsNothing);
  });

  testWidgets('ASC-03 submits a share request without selecting a turn', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen('public-association-001'));

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    final Finder requestButton = find.byKey(
      const Key('select_shares_request_button'),
    );

    await tester.ensureVisible(requestButton);
    await tester.tap(requestButton);
    await tester.pumpAndSettle();

    expect(find.text('Select Shares'), findsOneWidget);

    expect(
      find.textContaining('Receiving turns are assigned by the Jam3ete owner'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('select_shares_increment')));
    await tester.pumpAndSettle();
    final Finder selectedSharesFinder = find.byKey(
      const Key('select_shares_selected_count'),
    );

    expect(selectedSharesFinder, findsOneWidget);

    final Text selectedSharesText = tester.widget<Text>(selectedSharesFinder);

    expect(selectedSharesText.data, '2');

    final Finder submitButton = find.byKey(
      const Key('submit_join_request_button'),
    );

    await tester.ensureVisible(submitButton);
    await tester.pumpAndSettle();

    await tester.tap(submitButton);
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(find.text('Join Request Pending'), findsOneWidget);

    expect(find.text('Requested shares: 2'), findsOneWidget);

    expect(
      find.text('Your join request was sent to the Jam3ete owner.'),
      findsOneWidget,
    );
  });

  testWidgets('ASC-03 hides joining when the Jam3ete group is full', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen('public-association-004'));

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Community Leaders'), findsOneWidget);

    expect(find.text('No Shares Available'), findsOneWidget);

    expect(find.byKey(const Key('select_shares_request_button')), findsNothing);
  });

  testWidgets('ASC-03 hides management tools from a member', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildScreen('public-association-003'));

    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Young Professionals'), findsOneWidget);

    expect(find.text('Active Member'), findsOneWidget);

    expect(
      find.textContaining('Management tools are available only to the owner'),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('open_jam3ete_management_button')),
      findsNothing,
    );
  });
}
