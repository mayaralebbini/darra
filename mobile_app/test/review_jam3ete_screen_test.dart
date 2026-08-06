import 'dart:async';

import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/review_jam3ete_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  late ProviderContainer container;
  late GoRouter router;

  Jam3eteCreationDraft createValidDraft({
    Jam3eteCreationType type = Jam3eteCreationType.privateGroup,
  }) {
    return Jam3eteCreationDraft.initial().copyWith(
      name: 'Future Builders',
      type: type,
      monthlyReceivingAmount: 500.0,
      totalShares: 10,
      startDate: DateTime.now().add(const Duration(days: 30)),
      ownerReceivingTurn: 3,
      description: 'A private savings group for future goals.',
      conditions: 'Members must follow the agreed monthly schedule.',
    );
  }

  Jam3eteCreationResult createSuccessResult(Jam3eteCreationDraft draft) {
    return Jam3eteCreationResult(
      associationId: 'association-success-001',
      displayId: 'DR-9001',
      name: draft.name,
      type: draft.type,
      status: Jam3eteCreatedLifecycleStatus.openForJoining,
      monthlyReceivingAmount: draft.monthlyReceivingAmount!,
      monthlyContributionPerShare: draft.monthlyContributionPerShare!,
      totalShares: draft.totalShares,
      monthlyCycles: draft.monthlyCycles,
      filledShares: 1,
      availableShares: draft.totalShares - 1,
      ownerReceivingTurn: draft.ownerReceivingTurn,
      startDate: draft.startDate!,
      createdAt: DateTime(2026, 8, 5, 14, 0),
      privateAccess: draft.type == Jam3eteCreationType.privateGroup
          ? const Jam3etePrivateAccess(
              joinCode: 'DRX9B2',

              joinCodeAvailable: true,
              invitationsAvailable: true,
            )
          : null,
    );
  }

  Widget buildApp({
    Jam3eteCreationDraft? initialDraft,
    Jam3eteCreationExecutor? executor,
  }) {
    if (executor == null) {
      container = ProviderContainer();
    } else {
      container = ProviderContainer(
        overrides: [
          jam3eteCreationExecutorProvider.overrideWithValue(executor),
        ],
      );
    }

    if (initialDraft != null) {
      container
          .read(jam3eteCreationDraftProvider.notifier)
          .replaceDraft(initialDraft);
    }

    router = GoRouter(
      initialLocation: '/associations/create/review',
      routes: <RouteBase>[
        GoRoute(
          path: '/associations/create',
          builder: (BuildContext context, GoRouterState state) {
            return const Scaffold(
              body: Center(
                child: Text(
                  'ASC-05 Create Placeholder',
                  key: Key('create_jam3ete_placeholder'),
                ),
              ),
            );
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'review',
              builder: (BuildContext context, GoRouterState state) {
                return const ReviewJam3eteScreen();
              },
            ),
            GoRoute(
              path: 'success',
              builder: (BuildContext context, GoRouterState state) {
                final Object? extra = state.extra;

                return Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text(
                          'ASC-07 Success Placeholder',
                          key: Key('success_placeholder'),
                        ),
                        if (extra is Jam3eteCreationResult) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            extra.associationId,
                            key: const Key('success_association_id'),
                          ),
                        ],
                      ],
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

  Future<void> jumpReviewToBottom(WidgetTester tester) async {
    final Finder reviewContent = find.byKey(
      const Key('review_jam3ete_content'),
    );

    expect(reviewContent, findsOneWidget);

    final Finder scrollableFinder = find.descendant(
      of: reviewContent,
      matching: find.byType(Scrollable),
    );

    expect(scrollableFinder, findsOneWidget);

    for (int attempt = 0; attempt < 3; attempt++) {
      final ScrollableState scrollableState = tester.state<ScrollableState>(
        scrollableFinder,
      );

      scrollableState.position.jumpTo(scrollableState.position.maxScrollExtent);

      await tester.pumpAndSettle();
    }
  }

  testWidgets('ASC-06 displays the complete approved creation draft', (
    WidgetTester tester,
  ) async {
    final Jam3eteCreationDraft draft = createValidDraft();

    await tester.pumpWidget(buildApp(initialDraft: draft));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('review_jam3ete_screen')), findsOneWidget);

    expect(find.text('READY FOR REVIEW'), findsOneWidget);

    expect(find.byKey(const Key('jam3ete_review_name')), findsOneWidget);

    expect(find.text('Future Builders'), findsOneWidget);

    expect(find.text('PRIVATE'), findsOneWidget);

    final Text contributionText = tester.widget<Text>(
      find.byKey(const Key('review_monthly_contribution')),
    );

    final Text receivingAmountText = tester.widget<Text>(
      find.byKey(const Key('review_receiving_amount')),
    );

    final Text totalSharesText = tester.widget<Text>(
      find.byKey(const Key('review_total_shares')),
    );

    final Text ownerTurnText = tester.widget<Text>(
      find.byKey(const Key('review_owner_receiving_turn')),
    );

    expect(contributionText.data, '50');

    expect(receivingAmountText.data, '500 JOD');

    expect(totalSharesText.data, '10 shares');

    expect(ownerTurnText.data, 'Turn 3');

    expect(
      find.text('A private savings group for future goals.'),
      findsOneWidget,
    );

    expect(
      find.text('Members must follow the agreed monthly schedule.'),
      findsOneWidget,
    );

    expect(
      find.byKey(const Key('confirm_create_jam3ete_button')),
      findsOneWidget,
    );
  });

  testWidgets('ASC-06 handles a missing creation draft', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    await tester.pumpAndSettle();

    expect(find.text('Creation Draft Not Found'), findsOneWidget);

    expect(find.text('Start Creation'), findsOneWidget);

    expect(
      find.byKey(const Key('confirm_create_jam3ete_button')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const Key('open_jam3ete_creation_form_button')),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create_jam3ete_placeholder')), findsOneWidget);
  });

  testWidgets('ASC-06 handles an incomplete creation draft', (
    WidgetTester tester,
  ) async {
    final Jam3eteCreationDraft invalidDraft = Jam3eteCreationDraft.initial()
        .copyWith(name: 'Incomplete Jam3ete');

    await tester.pumpWidget(buildApp(initialDraft: invalidDraft));

    await tester.pumpAndSettle();

    expect(find.text('Draft Needs Attention'), findsOneWidget);

    expect(find.text('Edit Draft'), findsOneWidget);

    expect(
      find.byKey(const Key('confirm_create_jam3ete_button')),
      findsNothing,
    );

    expect(container.read(jam3eteCreationDraftProvider).isValid(), isFalse);
  });

  testWidgets('ASC-06 Edit preserves the draft and returns to ASC-05', (
    WidgetTester tester,
  ) async {
    final Jam3eteCreationDraft draft = createValidDraft();

    await tester.pumpWidget(buildApp(initialDraft: draft));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit_jam3ete_draft_button')));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create_jam3ete_placeholder')), findsOneWidget);

    final Jam3eteCreationDraft preservedDraft = container.read(
      jam3eteCreationDraftProvider,
    );

    expect(preservedDraft.name, 'Future Builders');

    expect(preservedDraft.type, Jam3eteCreationType.privateGroup);

    expect(preservedDraft.ownerReceivingTurn, 3);

    expect(preservedDraft.monthlyReceivingAmount, 500.0);

    expect(preservedDraft.isValid(), isTrue);
  });

  testWidgets(
    'ASC-06 displays a retryable creation error and preserves the draft',
    (WidgetTester tester) async {
      final Jam3eteCreationDraft draft = createValidDraft();

      Future<Jam3eteCreationResult> failingExecutor(
        Jam3eteCreationDraft submittedDraft,
      ) async {
        throw Jam3eteCreationFailure.network();
      }

      await tester.pumpWidget(
        buildApp(initialDraft: draft, executor: failingExecutor),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_create_jam3ete_button')));

      await tester.pumpAndSettle();

      await jumpReviewToBottom(tester);

      expect(
        find.byKey(const Key('jam3ete_creation_error_card')),
        findsOneWidget,
      );

      expect(find.text('Connection Problem'), findsOneWidget);

      expect(
        find.byKey(const Key('retry_jam3ete_creation_button')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('confirm_create_jam3ete_button')),
        findsNothing,
      );

      expect(
        container.read(jam3eteCreationDraftProvider).name,
        'Future Builders',
      );
    },
  );

  testWidgets(
    'ASC-06 shows loading and opens ASC-07 after successful creation',
    (WidgetTester tester) async {
      final Jam3eteCreationDraft draft = createValidDraft();

      final Jam3eteCreationResult successResult = createSuccessResult(draft);

      final Completer<Jam3eteCreationResult> creationCompleter =
          Completer<Jam3eteCreationResult>();

      int creationCalls = 0;

      Future<Jam3eteCreationResult> successExecutor(
        Jam3eteCreationDraft submittedDraft,
      ) {
        creationCalls++;

        return creationCompleter.future;
      }

      await tester.pumpWidget(
        buildApp(initialDraft: draft, executor: successExecutor),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('confirm_create_jam3ete_button')));

      await tester.pump();

      expect(creationCalls, 1);

      expect(
        find.byKey(const Key('creating_jam3ete_indicator')),
        findsOneWidget,
      );

      final FilledButton confirmButton = tester.widget<FilledButton>(
        find.byKey(const Key('confirm_create_jam3ete_button')),
      );

      expect(confirmButton.onPressed, isNull);

      creationCompleter.complete(successResult);

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('success_placeholder')), findsOneWidget);

      expect(find.byKey(const Key('success_association_id')), findsOneWidget);

      expect(find.text('association-success-001'), findsOneWidget);

      expect(creationCalls, 1);

      final Jam3eteCreationSubmissionState state = container.read(
        jam3eteCreationProvider,
      );

      expect(state.isSuccess, isTrue);

      expect(state.result?.associationId, 'association-success-001');
    },
  );
}
