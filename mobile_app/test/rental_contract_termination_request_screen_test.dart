import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_request_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('RNT-08 Request Contract Termination screen', () {
    testWidgets('shows contract summary, training notice, and request form', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester);

      expect(find.text('Request Contract Termination'), findsOneWidget);

      expect(find.textContaining('Training environment'), findsOneWidget);

      expect(find.text('Contract Summary'), findsOneWidget);
      expect(find.text('Jubeiha Apartment Rental'), findsOneWidget);
      expect(find.text('RNT-1001'), findsOneWidget);
      expect(find.text('Landlord'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);

      await _scrollUntilVisible(
        tester,
        find.text('Why do you want to end this rental?'),
      );

      expect(find.text('Why do you want to end this rental?'), findsOneWidget);

      await _scrollUntilVisible(tester, find.byType(TextField));

      final TextField reasonField = tester.widget<TextField>(
        find.byType(TextField),
      );

      expect(reasonField.decoration?.labelText, 'Termination Reason');

      await _scrollUntilVisible(tester, find.text('Send Termination Request'));

      expect(find.text('Send Termination Request'), findsOneWidget);
    });

    testWidgets('submit button stays disabled while reason is blank', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester);

      await _scrollUntilVisible(tester, find.byType(TextField));

      await tester.enterText(find.byType(TextField), '   ');

      await tester.pump();

      await _scrollUntilVisible(tester, find.text('Send Termination Request'));

      final Finder submitFinder = find.widgetWithText(
        FilledButton,
        'Send Termination Request',
      );

      final FilledButton submitButton = tester.widget<FilledButton>(
        submitFinder,
      );

      expect(submitButton.onPressed, isNull);
    });

    testWidgets('asks for confirmation before sending request', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester);

      await _scrollUntilVisible(tester, find.byType(TextField));

      await tester.enterText(find.byType(TextField), 'Moving to another home.');

      await tester.pump();

      await _scrollUntilVisible(tester, find.text('Send Termination Request'));

      await tester.tap(
        find.widgetWithText(FilledButton, 'Send Termination Request'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Send termination request?'), findsOneWidget);

      expect(
        find.textContaining('The contract will not be terminated unless'),
        findsOneWidget,
      );

      expect(find.text('Keep Editing'), findsOneWidget);
      expect(find.text('Send Request'), findsOneWidget);
    });

    testWidgets('successful request returns to contract details', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(
        tester,
        executor: (RentalTerminationRequestCommand command) async {
          expect(command.contractId, 'rental-contract-001');
          expect(command.reason, 'Moving to another home.');
          expect(command.idempotencyKey.trim(), isNotEmpty);

          return RentalTerminationRequestResult(
            requestId: 'rental-termination-001',
            contractId: command.contractId,
            status: RentalTerminationRequestStatus.pending,
            contractStatus: RentalContractStatus.terminationRequested,
            requestedByRole: RentalContractRole.landlord,
            requestedAt: DateTime.utc(2026, 8, 13, 8, 30),
          );
        },
      );

      await _scrollUntilVisible(tester, find.byType(TextField));

      await tester.enterText(
        find.byType(TextField),
        '  Moving to another home.  ',
      );

      await tester.pump();

      await _scrollUntilVisible(tester, find.text('Send Termination Request'));

      await tester.tap(
        find.widgetWithText(FilledButton, 'Send Termination Request'),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Send Request'));

      await tester.pumpAndSettle();

      expect(find.text('Contract Details Destination'), findsOneWidget);

      expect(find.byType(RentalContractTerminationRequestScreen), findsNothing);
    });

    testWidgets(
      'shows pending state instead of request form when one already exists',
      (WidgetTester tester) async {
        await _pumpScreen(
          tester,
          terminationContext: const RentalTerminationRequestContext(
            contractId: 'rental-contract-001',
            displayId: 'RNT-1001',
            contractName: 'Jubeiha Apartment Rental',
            role: RentalContractRole.landlord,
            contractStatus: RentalContractStatus.terminationRequested,
            otherPartyName: 'Demo Tenant',
            canRequestTermination: false,
            hasPendingTermination: true,
          ),
        );

        expect(find.text('Termination Request Pending'), findsOneWidget);

        expect(
          find.textContaining('already awaiting the other party'),
          findsOneWidget,
        );

        expect(find.byType(TextField), findsNothing);

        expect(find.text('Send Termination Request'), findsNothing);
      },
    );

    testWidgets('protected load failure hides contract request content', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(
        tester,
        loadFailure: const RentalTerminationFailure.forbidden(),
      );

      expect(find.text('Contract Unavailable'), findsOneWidget);

      expect(
        find.text(
          'You are not allowed to request termination for this contract.',
        ),
        findsOneWidget,
      );

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.text('Back to Contract'), findsOneWidget);
    });

    testWidgets('cancel with entered reason asks before discarding', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester);

      await _scrollUntilVisible(tester, find.byType(TextField));

      await tester.enterText(find.byType(TextField), 'Moving to another home.');

      await tester.pump();

      await _scrollUntilVisible(tester, find.text('Cancel'));

      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));

      await tester.pumpAndSettle();

      expect(find.text('Discard this request?'), findsOneWidget);

      expect(
        find.text('Your termination reason has not been submitted.'),
        findsOneWidget,
      );

      expect(find.text('Continue Editing'), findsOneWidget);
      expect(find.text('Discard'), findsOneWidget);
    });
  });
}

Future<void> _scrollUntilVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );

  await tester.pumpAndSettle();
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  RentalTerminationRequestContext terminationContext =
      const RentalTerminationRequestContext(
        contractId: 'rental-contract-001',
        displayId: 'RNT-1001',
        contractName: 'Jubeiha Apartment Rental',
        role: RentalContractRole.landlord,
        contractStatus: RentalContractStatus.active,
        otherPartyName: 'Demo Tenant',
        canRequestTermination: true,
        hasPendingTermination: false,
      ),
  RentalTerminationFailure? loadFailure,
  RentalTerminationRequestExecutor? executor,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: '/rentals/rental-contract-001/termination/request',
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals/:contractId/termination/request',
        builder: (BuildContext context, GoRouterState state) {
          return RentalContractTerminationRequestScreen(
            contractId: state.pathParameters['contractId'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/rentals/:contractId',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(
            body: Center(child: Text('Contract Details Destination')),
          );
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        rentalTerminationContextLoaderProvider.overrideWithValue((
          String contractId,
        ) async {
          if (loadFailure != null) {
            throw loadFailure;
          }

          return terminationContext;
        }),
        if (executor != null)
          rentalTerminationRequestExecutorProvider.overrideWithValue(executor),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pumpAndSettle();
}
