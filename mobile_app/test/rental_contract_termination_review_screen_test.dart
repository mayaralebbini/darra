import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_termination_review_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('RNT-09 Review Contract Termination screen', () {
    testWidgets(
      'shows pending request, contract context, reason, and decision actions',
      (WidgetTester tester) async {
        await _pumpScreen(tester);

        expect(find.text('Review Contract Termination'), findsOneWidget);

        expect(find.textContaining('Training environment'), findsOneWidget);

        expect(find.text('Contract Summary'), findsOneWidget);

        expect(find.text('Termination Requested'), findsOneWidget);

        await _scrollUntilVisible(tester, find.text('Termination Request'));

        expect(find.text('Termination Request'), findsOneWidget);

        expect(find.text('Pending'), findsOneWidget);

        expect(
          find.textContaining(
            'The parties want to end the simulated rental relationship early.',
          ),
          findsOneWidget,
        );

        expect(
          find.widgetWithText(OutlinedButton, 'Reject Request'),
          findsOneWidget,
        );

        expect(
          find.widgetWithText(FilledButton, 'Approve Termination'),
          findsOneWidget,
        );
      },
    );

    testWidgets('asks for confirmation before approving termination', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(tester);

      await tester.tap(
        find.widgetWithText(FilledButton, 'Approve Termination'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Approve termination?'), findsOneWidget);

      expect(
        find.textContaining(
          'Approving this request will end the simulated rental contract.',
        ),
        findsOneWidget,
      );

      expect(find.text('Cancel'), findsOneWidget);

      expect(
        find.widgetWithText(FilledButton, 'Approve Termination'),
        findsWidgets,
      );
    });

    testWidgets('successful approval returns to Contract Details', (
      WidgetTester tester,
    ) async {
      RentalTerminationApproveCommand? capturedCommand;

      await _pumpScreen(
        tester,
        approveExecutor: (RentalTerminationApproveCommand command) async {
          capturedCommand = command;

          return RentalTerminationApprovalResult(
            requestId: command.requestId,
            contractId: 'rental-contract-004',
            requestStatus: RentalTerminationRequestStatus.approved,
            contractStatus: RentalContractStatus.terminated,
            effectiveAt: DateTime.utc(2026, 8, 13, 12),
          );
        },
      );

      await tester.tap(
        find.widgetWithText(FilledButton, 'Approve Termination'),
      );

      await tester.pumpAndSettle();

      final Finder confirmationButton = find.widgetWithText(
        FilledButton,
        'Approve Termination',
      );

      await tester.tap(confirmationButton.last);

      await tester.pumpAndSettle();

      expect(capturedCommand, isNotNull);

      expect(capturedCommand!.requestId, 'rental-termination-request-001');

      expect(find.text('Contract Details Destination'), findsOneWidget);

      expect(find.byType(RentalContractTerminationReviewScreen), findsNothing);
    });

    testWidgets(
      'reject dialog sends normalized optional note and returns to Contract Details',
      (WidgetTester tester) async {
        RentalTerminationRejectCommand? capturedCommand;

        await _pumpScreen(
          tester,
          rejectExecutor: (RentalTerminationRejectCommand command) async {
            capturedCommand = command;

            return RentalTerminationRejectionResult(
              requestId: command.requestId,
              contractId: 'rental-contract-004',
              requestStatus: RentalTerminationRequestStatus.rejected,
              contractStatus: RentalContractStatus.terminationRejected,
              decidedAt: DateTime.utc(2026, 8, 13, 12),
            );
          },
        );

        await tester.tap(find.widgetWithText(OutlinedButton, 'Reject Request'));

        await tester.pumpAndSettle();

        expect(find.text('Reject termination request?'), findsOneWidget);

        expect(find.text('Rejection Note (Optional)'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          '   The simulated contract should continue.   ',
        );

        await tester.tap(find.widgetWithText(FilledButton, 'Reject Request'));

        await tester.pumpAndSettle();

        expect(capturedCommand, isNotNull);

        expect(capturedCommand!.requestId, 'rental-termination-request-001');

        expect(
          capturedCommand!.note,
          'The simulated contract should continue.',
        );

        expect(find.text('Contract Details Destination'), findsOneWidget);
      },
    );

    testWidgets(
      'termination requester is read-only and cannot review own request',
      (WidgetTester tester) async {
        await _pumpScreen(
          tester,
          contractId: 'rental-contract-001',
          requestId: 'rental-contract-001-termination-request',
          homeData: _selfRequesterHomeData(),
        );

        await _scrollUntilVisible(tester, find.text('Awaiting Other Party'));

        expect(find.text('Awaiting Other Party'), findsOneWidget);

        expect(
          find.textContaining('You requested this termination.'),
          findsOneWidget,
        );

        expect(
          find.widgetWithText(FilledButton, 'Approve Termination'),
          findsNothing,
        );

        expect(
          find.widgetWithText(OutlinedButton, 'Reject Request'),
          findsNothing,
        );

        expect(find.text('Back to Contract Details'), findsOneWidget);
      },
    );

    testWidgets(
      'protected load failure hides termination request data and retry',
      (WidgetTester tester) async {
        await _pumpScreen(
          tester,
          loadFailure: RentalTerminationReviewFailure.forbidden(),
        );

        expect(find.text('Termination Request Unavailable'), findsOneWidget);

        expect(
          find.text('You are not allowed to review this termination request.'),
          findsOneWidget,
        );

        expect(find.text('Contract Summary'), findsNothing);

        expect(find.text('Try Again'), findsNothing);

        expect(find.text('Back to Contract'), findsOneWidget);
      },
    );

    testWidgets('retryable load failure exposes Try Again', (
      WidgetTester tester,
    ) async {
      await _pumpScreen(
        tester,
        loadFailure: RentalTerminationReviewFailure.network(),
      );

      expect(find.text('Could Not Load Termination Request'), findsOneWidget);

      expect(
        find.textContaining('We could not connect to DARRA.'),
        findsOneWidget,
      );

      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets(
      'failed decision requires status refresh instead of direct mutation retry',
      (WidgetTester tester) async {
        int approveCalls = 0;

        await _pumpScreen(
          tester,
          approveExecutor: (RentalTerminationApproveCommand command) async {
            approveCalls += 1;

            throw RentalTerminationReviewFailure.network();
          },
        );

        await tester.tap(
          find.widgetWithText(FilledButton, 'Approve Termination'),
        );

        await tester.pumpAndSettle();

        final Finder confirmationButton = find.widgetWithText(
          FilledButton,
          'Approve Termination',
        );

        await tester.tap(confirmationButton.last);

        await tester.pumpAndSettle();

        expect(approveCalls, 1);

        await _scrollUntilVisible(tester, find.text('Refresh Status'));

        expect(find.text('Refresh Status'), findsOneWidget);

        expect(
          find.textContaining(
            'Refresh the latest status before attempting another decision.',
          ),
          findsOneWidget,
        );

        expect(
          find.widgetWithText(FilledButton, 'Approve Termination'),
          findsNothing,
        );

        expect(
          find.widgetWithText(OutlinedButton, 'Reject Request'),
          findsNothing,
        );
      },
    );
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
  String contractId = 'rental-contract-004',
  String requestId = 'rental-termination-request-001',
  RentalHomeData? homeData,
  RentalTerminationReviewFailure? loadFailure,
  RentalTerminationReviewApproveExecutor? approveExecutor,
  RentalTerminationReviewRejectExecutor? rejectExecutor,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: '/rentals/$contractId/termination/$requestId/review',
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals/:contractId/termination/:requestId/review',
        builder: (BuildContext context, GoRouterState state) {
          return RentalContractTerminationReviewScreen(
            contractId: state.pathParameters['contractId'] ?? '',
            requestId: state.pathParameters['requestId'] ?? '',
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

  final ProviderContainer container = ProviderContainer(
    overrides: [
      if (loadFailure != null)
        rentalTerminationReviewRequestLoaderProvider.overrideWithValue((
          String contractId,
        ) async {
          throw loadFailure;
        }),
      if (approveExecutor != null)
        rentalTerminationReviewApproveExecutorProvider.overrideWithValue(
          approveExecutor,
        ),
      if (rejectExecutor != null)
        rentalTerminationReviewRejectExecutorProvider.overrideWithValue(
          rejectExecutor,
        ),
    ],
  );

  addTearDown(container.dispose);

  container
      .read(rentalHomeStoreProvider.notifier)
      .save(homeData ?? RentalMockCatalog.homeData(DateTime(2026, 8, 10, 12)));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pumpAndSettle();
}

RentalHomeData _selfRequesterHomeData() {
  final RentalContractSummary contract = RentalContractSummary(
    contractId: 'rental-contract-001',
    displayId: 'RNT-1001',
    contractName: 'Jubeiha Apartment Rental',
    role: RentalContractRole.landlord,
    status: RentalContractStatus.terminationRequested,
    propertyName: 'Jubeiha Apartment',
    otherPartyName: 'Demo Tenant',
    monthlyRent: 450,
    paymentFrequencyMonths: 1,
    startDate: DateTime(2026, 8, 1),
    endDate: DateTime(2027, 7, 31),
    permissions: const RentalContractPermissions(
      canOpen: true,
      canEdit: false,
      canReviewTenantVerification: false,
      canReviewContract: false,
      canRequestTermination: false,
      canReviewTermination: false,
    ),
  );

  return RentalHomeData(
    summary: const RentalHomeSummary(totalContracts: 1, needsAttentionCount: 0),
    permissions: const RentalHomePermissions(
      canCreateContract: true,
      canSubmitContractCode: true,
    ),
    needsAttention: const <RentalNeedsAttentionItem>[],
    contracts: <RentalContractSummary>[contract],
  );
}
