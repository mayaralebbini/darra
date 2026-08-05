import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/create_jam3ete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late ProviderContainer container;
  late GoRouter router;

  Widget buildApp({Jam3eteCreationDraft? initialDraft}) {
    container = ProviderContainer();

    if (initialDraft != null) {
      container
          .read(jam3eteCreationDraftProvider.notifier)
          .replaceDraft(initialDraft);
    }

    router = GoRouter(
      initialLocation: '/associations/create',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/create',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(body: CreateJam3eteScreen());
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'review',
              builder: (BuildContext context, GoRouterState state) {
                return const Scaffold(
                  body: Center(
                    child: Text(
                      'ASC-06 Review Placeholder',
                      key: Key('review_placeholder'),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );

    addTearDown(() {
      router.dispose();
      container.dispose();
    });

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Finder createJam3eteScrollable() {
    return find.byWidgetPredicate((Widget widget) {
      if (widget is! Scrollable) {
        return false;
      }

      return widget.axisDirection == AxisDirection.down ||
          widget.axisDirection == AxisDirection.up;
    }).first;
  }

  Future<void> jumpToBottom(WidgetTester tester) async {
    final Finder scrollableFinder = createJam3eteScrollable();

    expect(scrollableFinder, findsOneWidget);

    for (int attempt = 0; attempt < 3; attempt++) {
      final ScrollableState scrollableState = tester.state<ScrollableState>(
        scrollableFinder,
      );

      scrollableState.position.jumpTo(scrollableState.position.maxScrollExtent);

      await tester.pumpAndSettle();
    }
  }

  Future<void> jumpToTop(WidgetTester tester) async {
    final Finder scrollableFinder = createJam3eteScrollable();

    expect(scrollableFinder, findsOneWidget);

    final ScrollableState scrollableState = tester.state<ScrollableState>(
      scrollableFinder,
    );

    scrollableState.position.jumpTo(scrollableState.position.minScrollExtent);

    await tester.pumpAndSettle();
  }

  List<String> contributionTexts(WidgetTester tester) {
    final Finder contributionRow = find.byKey(
      const Key('calculated_contribution_value'),
    );

    return tester
        .widgetList<Text>(
          find.descendant(of: contributionRow, matching: find.byType(Text)),
        )
        .map((Text widget) => widget.data ?? '')
        .toList();
  }

  testWidgets('ASC-05 displays the approved initial creation values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Build your Jam3ete'), findsOneWidget);

    expect(find.byKey(const Key('jam3ete_name_input')), findsOneWidget);

    expect(
      find.byKey(const Key('monthly_receiving_amount_input')),
      findsOneWidget,
    );

    final Text totalSharesText = tester.widget<Text>(
      find.byKey(const Key('total_shares_value')),
    );

    final Text monthlyCyclesText = tester.widget<Text>(
      find.byKey(const Key('monthly_cycles_value')),
    );

    expect(totalSharesText.data, '10');

    expect(monthlyCyclesText.data, '10');

    expect(
      find.byKey(const Key('contribution_calculation_placeholder')),
      findsOneWidget,
    );

    expect(
      container.read(jam3eteCreationDraftProvider).type,
      Jam3eteCreationType.publicGroup,
    );
  });

  testWidgets('ASC-05 updates contribution when amount or shares change', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final Finder amountInput = find.byKey(
      const Key('monthly_receiving_amount_input'),
    );

    await tester.enterText(amountInput, '500');

    await tester.pumpAndSettle();

    final Finder contributionValue = find.byKey(
      const Key('calculated_contribution_value'),
    );

    await tester.ensureVisible(contributionValue);
    await tester.pumpAndSettle();

    expect(contributionTexts(tester), containsAll(<String>['50', 'JOD']));

    final Finder incrementControl = find.byKey(
      const Key('increment_total_shares_button'),
    );

    final Finder incrementButton = find.descendant(
      of: incrementControl,
      matching: find.byType(IconButton),
    );

    expect(incrementButton, findsOneWidget);

    await tester.ensureVisible(incrementButton);
    await tester.pumpAndSettle();

    await tester.tap(incrementButton);
    await tester.pumpAndSettle();

    final Text totalSharesText = tester.widget<Text>(
      find.byKey(const Key('total_shares_value')),
    );

    final Text monthlyCyclesText = tester.widget<Text>(
      find.byKey(const Key('monthly_cycles_value')),
    );

    expect(totalSharesText.data, '11');

    expect(monthlyCyclesText.data, '11');

    expect(contributionTexts(tester), containsAll(<String>['45.45', 'JOD']));

    expect(
      container.read(jam3eteCreationDraftProvider).monthlyContributionPerShare,
      closeTo(45.4545, 0.001),
    );
  });

  testWidgets('ASC-05 switches between Public and Private types', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Appears in the Public Jam3ete directory'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('select_private_jam3ete_type')));

    await tester.pumpAndSettle();

    expect(
      container.read(jam3eteCreationDraftProvider).type,
      Jam3eteCreationType.privateGroup,
    );

    expect(
      find.textContaining('Hidden from the public directory'),
      findsOneWidget,
    );
  });

  testWidgets('ASC-05 blocks review and displays errors for incomplete draft', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await jumpToBottom(tester);

    final Finder reviewButton = find.byKey(const Key('review_jam3ete_button'));

    expect(reviewButton, findsOneWidget);

    await tester.ensureVisible(reviewButton);
    await tester.pumpAndSettle();

    await tester.tap(reviewButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Review the highlighted fields before continuing.'),
      findsOneWidget,
    );

    expect(find.byKey(const Key('review_placeholder')), findsNothing);

    expect(container.read(jam3eteCreationDraftProvider).isValid(), isFalse);

    await jumpToTop(tester);

    expect(find.text('Enter a Jam3ete name.'), findsOneWidget);

    expect(find.text('Enter the monthly receiving amount.'), findsOneWidget);
  });

  testWidgets('ASC-05 preserves a valid draft and opens ASC-06 review', (
    WidgetTester tester,
  ) async {
    final DateTime futureDate = DateTime.now().add(const Duration(days: 30));

    final Jam3eteCreationDraft validDraft = Jam3eteCreationDraft.initial()
        .copyWith(
          name: 'Future Builders',
          type: Jam3eteCreationType.privateGroup,
          monthlyReceivingAmount: 500.0,
          totalShares: 10,
          startDate: futureDate,
          ownerReceivingTurn: 3,
          description: 'A private savings group for future goals.',
          conditions: 'Members must follow the agreed monthly schedule.',
        );

    await tester.pumpWidget(buildApp(initialDraft: validDraft));

    await tester.pumpAndSettle();

    final TextFormField nameField = tester.widget<TextFormField>(
      find.byKey(const Key('jam3ete_name_input')),
    );

    expect(nameField.controller?.text, 'Future Builders');

    final Jam3eteCreationDraft loadedDraft = container.read(
      jam3eteCreationDraftProvider,
    );

    expect(loadedDraft.ownerReceivingTurn, 3);

    expect(loadedDraft.type, Jam3eteCreationType.privateGroup);

    expect(loadedDraft.isValid(), isTrue);

    await jumpToBottom(tester);

    final Finder reviewButton = find.byKey(const Key('review_jam3ete_button'));

    expect(reviewButton, findsOneWidget);

    await tester.ensureVisible(reviewButton);
    await tester.pumpAndSettle();

    await tester.tap(reviewButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('review_placeholder')), findsOneWidget);

    final Jam3eteCreationDraft preservedDraft = container.read(
      jam3eteCreationDraftProvider,
    );

    expect(preservedDraft.name, 'Future Builders');

    expect(preservedDraft.type, Jam3eteCreationType.privateGroup);

    expect(preservedDraft.ownerReceivingTurn, 3);

    expect(preservedDraft.isValid(), isTrue);
  });
}
