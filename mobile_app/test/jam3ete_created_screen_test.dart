import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_share_provider.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_created_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ASC-07 Jam3ete Created Screen', () {
    testWidgets('shows the successful private Jam3ete result', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester, result: _privateResult());

      expect(find.text('Jam3ete Created'), findsOneWidget);

      expect(
        find.text('Future Builders was created successfully.'),
        findsOneWidget,
      );

      // The status appears in both the success header
      // and the created summary card.
      expect(find.text('Open for Joining'), findsNWidgets(2));

      expect(find.text('Join Code'), findsOneWidget);

      expect(find.text('DRX9B2'), findsOneWidget);

      expect(find.byKey(const Key('copy-join-code-button')), findsOneWidget);

      expect(find.byKey(const Key('share-invitation-button')), findsOneWidget);
    });

    testWidgets('shows the authoritative creation summary', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester, result: _privateResult());

      expect(find.text('Created Summary'), findsOneWidget);

      expect(find.text('Monthly Contribution'), findsOneWidget);

      expect(find.text('50 JOD'), findsOneWidget);

      expect(find.text('Available Shares'), findsOneWidget);

      expect(find.text('9'), findsOneWidget);

      expect(find.text('September 5, 2026'), findsOneWidget);
    });

    testWidgets('copies the private join code', (WidgetTester tester) async {
      String? copiedText;

      await _pumpScreen(
        tester,
        result: _privateResult(),
        clipboardExecutor: (String text) async {
          copiedText = text;
        },
      );

      final Finder copyButtonFinder = find.byKey(
        const Key('copy-join-code-button'),
      );

      expect(copyButtonFinder, findsOneWidget);

      await tester.ensureVisible(copyButtonFinder);
      await tester.pumpAndSettle();

      await tester.tap(copyButtonFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(copiedText, 'DRX9B2');

      expect(find.text('Copied'), findsOneWidget);

      expect(find.text('Jam3ete code copied.'), findsOneWidget);

      // Complete the temporary copied-feedback timer.
      await tester.pump(const Duration(seconds: 2));

      await tester.pump();
    });

    testWidgets('shows public directory sharing without a join code', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester, result: _publicResult());

      expect(find.text('Public Jam3ete'), findsOneWidget);

      expect(
        find.textContaining('Members can find this Jam3ete'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('share-public-jam3ete-button')),
        findsOneWidget,
      );

      expect(find.text('Join Code'), findsNothing);

      expect(find.byKey(const Key('copy-join-code-button')), findsNothing);
    });

    testWidgets(
      'disables private invitation actions when the code is unavailable',
      (WidgetTester tester) async {
        await _pumpScreen(
          tester,
          result: _privateResult(
            privateAccess: const Jam3etePrivateAccess(
              joinCode: '',
              joinCodeAvailable: false,
              invitationsAvailable: false,
            ),
          ),
        );

        expect(
          find.text('The join code is currently unavailable.'),
          findsOneWidget,
        );

        final OutlinedButton copyButton = tester.widget<OutlinedButton>(
          find.byKey(const Key('copy-join-code-button')),
        );

        final FilledButton shareButton = tester.widget<FilledButton>(
          find.byKey(const Key('share-invitation-button')),
        );

        expect(copyButton.onPressed, isNull);

        expect(shareButton.onPressed, isNull);
      },
    );

    testWidgets('shows a safe recovery state when creation result is missing', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester, result: null);

      expect(find.text('Creation Result Not Available'), findsOneWidget);

      expect(
        find.textContaining('The creation result is no longer available'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('missing-result-home-button')),
        findsOneWidget,
      );

      expect(find.text('DRX9B2'), findsNothing);
    });

    testWidgets('shows the simulated activity notice', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester, result: _privateResult());

      expect(
        find.textContaining('Training mode: all payments and wallet activity'),
        findsOneWidget,
      );
    });
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required Jam3eteCreationResult? result,
  Jam3eteClipboardExecutor? clipboardExecutor,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (clipboardExecutor != null)
          jam3eteClipboardExecutorProvider.overrideWithValue(clipboardExecutor),
      ],
      child: MaterialApp(home: Jam3eteCreatedScreen(result: result)),
    ),
  );

  await tester.pumpAndSettle();
}

Jam3eteCreationResult _privateResult({Jam3etePrivateAccess? privateAccess}) {
  return Jam3eteCreationResult(
    associationId: 'association-success-001',
    displayId: 'DR-9002',
    name: 'Future Builders',
    type: Jam3eteCreationType.privateGroup,
    status: Jam3eteCreatedLifecycleStatus.openForJoining,
    monthlyReceivingAmount: 500.0,
    monthlyContributionPerShare: 50.0,
    totalShares: 10,
    monthlyCycles: 10,
    filledShares: 1,
    availableShares: 9,
    ownerReceivingTurn: 1,
    startDate: DateTime(2026, 9, 5),
    createdAt: DateTime(2026, 8, 6, 9),
    privateAccess:
        privateAccess ??
        const Jam3etePrivateAccess(
          joinCode: 'DRX9B2',
          joinCodeAvailable: true,
          invitationsAvailable: true,
        ),
  );
}

Jam3eteCreationResult _publicResult() {
  return Jam3eteCreationResult(
    associationId: 'association-success-002',
      displayId: 'DR-9002',
    name: 'Community Circle',
    type: Jam3eteCreationType.publicGroup,
    status: Jam3eteCreatedLifecycleStatus.openForJoining,
    monthlyReceivingAmount: 400.0,
    monthlyContributionPerShare: 40.0,
    totalShares: 10,
    monthlyCycles: 10,
    filledShares: 1,
    availableShares: 9,
    ownerReceivingTurn: 1,
    startDate: DateTime(2026, 10, 5),
    createdAt: DateTime(2026, 8, 6, 9),
  );
}
