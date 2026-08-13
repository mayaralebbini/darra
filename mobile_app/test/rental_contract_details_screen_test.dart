import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('RNT-07 Rental Contract Details Screen', () {
    testWidgets(
      'shows APPROVED tenant contract without locally promoting it to ACTIVE',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(
          tester,
          approved: true,
        );
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Contract Details'), findsOneWidget);
        expect(find.text('Dabouq Home Rental'), findsOneWidget);
        expect(find.text('RNT-1002'), findsOneWidget);
        expect(find.text('Approved'), findsOneWidget);
        expect(find.text('Tenant'), findsOneWidget);
        expect(find.text('Revision 2'), findsOneWidget);

        expect(find.text('Lina Haddad'), findsOneWidget);

        expect(
          find.textContaining('APPROVED remains distinct from ACTIVE'),
          findsOneWidget,
        );

        expect(find.text('Active'), findsNothing);

        expect(
          find.byKey(const Key('rental-contract-details-training-notice')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'pre-agreement contract does not fabricate persisted payment data',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(tester);
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Waiting for Tenant Review'), findsOneWidget);

        expect(
          find.textContaining(
            'Persisted payment configuration is not available',
          ),
          findsOneWidget,
        );

        expect(
          find.text('No payment records are available yet.'),
          findsOneWidget,
        );

        expect(
          find.textContaining(
            'DARRA does not create an authoritative payment schedule locally',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'latest payment row renders every PAY-013 field including paid date',
      (WidgetTester tester) async {
        final RentalContractDetails details = _contractFixture(
          status: RentalContractStatus.active,
          role: RentalContractRole.tenant,
          permissions: const RentalContractDetailsPermissions.readOnly(),
        );

        final RentalContractDetailsPaymentRecord payment =
            RentalContractDetailsPaymentRecord(
              paymentId: 'payment-paid-001',
              paymentNumber: 'RNT-WIDGET-P001',
              sequence: 1,
              periodStart: DateTime(2026, 7, 1),
              periodEnd: DateTime(2026, 7, 31),
              scheduledDate: DateTime(2026, 8, 1),
              amount: 550,
              status: RentalContractDetailsPaymentStatus.paid,
              transactionId: 'transaction-paid-001',
              paidAt: DateTime(2026, 8, 1, 10, 30),
            );

        final ProviderContainer container = _containerForDetailsWithPayments(
          details: details,
          payments: <RentalContractDetailsPaymentRecord>[payment],
        );

        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: details.contractId,
        );

        final Finder row = find.byKey(
          const Key('rental-contract-details-payment-row-payment-paid-001'),
        );

        expect(row, findsOneWidget);

        expect(
          find.byKey(
            const Key(
              'rental-contract-details-payment-number-payment-paid-001',
            ),
          ),
          findsOneWidget,
        );
        expect(find.text('Payment RNT-WIDGET-P001'), findsOneWidget);

        expect(find.text('Covered Jul 1, 2026 – Jul 31, 2026'), findsOneWidget);
        expect(find.text('Due Aug 1, 2026'), findsOneWidget);
        expect(find.text('JOD 550.00'), findsOneWidget);
        expect(
          find.descendant(of: row, matching: find.text('PAID')),
          findsOneWidget,
        );
        expect(find.text('Paid Aug 1, 2026 • 10:30 AM'), findsOneWidget);
      },
    );

    testWidgets('DUE payment row does not fabricate a paid timestamp', (
      WidgetTester tester,
    ) async {
      final RentalContractDetails details = _contractFixture(
        status: RentalContractStatus.active,
        role: RentalContractRole.tenant,
        permissions: const RentalContractDetailsPermissions.readOnly(),
      );

      final RentalContractDetailsPaymentRecord payment =
          RentalContractDetailsPaymentRecord(
            paymentId: 'payment-due-001',
            paymentNumber: 'RNT-WIDGET-P002',
            sequence: 2,
            periodStart: DateTime(2026, 8, 1),
            periodEnd: DateTime(2026, 8, 31),
            scheduledDate: DateTime(2026, 8, 12),
            amount: 550,
            status: RentalContractDetailsPaymentStatus.due,
            transactionId: null,
          );

      final ProviderContainer container = _containerForDetailsWithPayments(
        details: details,
        payments: <RentalContractDetailsPaymentRecord>[payment],
      );

      addTearDown(container.dispose);

      await _pumpScreen(
        tester,
        container: container,
        contractId: details.contractId,
      );

      final Finder row = find.byKey(
        const Key('rental-contract-details-payment-row-payment-due-001'),
      );

      expect(row, findsOneWidget);
      expect(find.text('Payment RNT-WIDGET-P002'), findsOneWidget);
      expect(find.text('Covered Aug 1, 2026 – Aug 31, 2026'), findsOneWidget);
      expect(find.text('Due Aug 12, 2026'), findsOneWidget);
      expect(find.text('JOD 550.00'), findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text('DUE')),
        findsOneWidget,
      );
      expect(
        find.byKey(
          const Key('rental-contract-details-payment-paid-at-payment-due-001'),
        ),
        findsNothing,
      );
      expect(find.textContaining('Paid Aug 12, 2026'), findsNothing);
    });

    testWidgets(
      'approved contract exposes authoritative schedule and can expand it',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(
          tester,
          approved: true,
        );
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        final Finder scheduleSection = find.text('Full Payment Schedule');

        await tester.ensureVisible(scheduleSection);
        await tester.tap(scheduleSection);
        await tester.pumpAndSettle();

        final Finder toggle = find.byKey(
          const Key('rental-contract-details-toggle-schedule'),
        );

        expect(toggle, findsOneWidget);

        await tester.ensureVisible(toggle);

        expect(find.textContaining('VIEW FULL SCHEDULE'), findsOneWidget);

        await tester.tap(toggle);
        await tester.pumpAndSettle();

        expect(find.text('SHOW LESS'), findsOneWidget);
      },
    );

    testWidgets(
      'contract history loads independently and exposes safe history',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(
          tester,
          approved: true,
        );
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        final Finder historySection = find.text('Review & Contract History');

        await tester.ensureVisible(historySection);
        await tester.tap(historySection);
        await tester.pumpAndSettle();

        expect(find.text('Contract Approved'), findsOneWidget);
        expect(find.text('Tenant Linked'), findsOneWidget);
        expect(find.text('Contract Created'), findsOneWidget);
      },
    );

    testWidgets(
      'Payments failure stays section-scoped and keeps contract visible',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(
          tester,
          paymentsFailure: RentalContractDetailsFailure.network(),
        );
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Contract Details'), findsOneWidget);
        expect(find.text('Dabouq Home Rental'), findsOneWidget);

        final Finder error = find.byKey(
          const Key('rental-contract-details-payments-error'),
        );

        await tester.ensureVisible(error);

        expect(error, findsOneWidget);

        expect(
          find.textContaining('We could not connect to DARRA'),
          findsOneWidget,
        );

        expect(find.text('RETRY'), findsOneWidget);
      },
    );

    testWidgets(
      'History failure stays section-scoped and keeps contract visible',
      (WidgetTester tester) async {
        final ProviderContainer container = await _mockUiContainer(
          tester,
          historyFailure: RentalContractDetailsFailure.unavailable(),
        );
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Dabouq Home Rental'), findsOneWidget);

        final Finder historySection = find.text('Review & Contract History');

        await tester.ensureVisible(historySection);
        await tester.tap(historySection);
        await tester.pumpAndSettle();

        final Finder error = find.byKey(
          const Key('rental-contract-details-history-error'),
        );

        expect(error, findsOneWidget);

        expect(
          find.text('We could not load the contract details.'),
          findsOneWidget,
        );

        expect(find.text('RETRY'), findsOneWidget);
      },
    );

    testWidgets('authentication-required hides all protected contract data', (
      WidgetTester tester,
    ) async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          rentalContractDetailsLoaderProvider.overrideWithValue((
            String contractId,
          ) async {
            throw RentalContractDetailsFailure.authenticationRequired();
          }),
        ],
      );

      addTearDown(container.dispose);

      await _pumpScreen(
        tester,
        container: container,
        contractId: 'rental-contract-002',
      );

      expect(find.text('Session Required'), findsOneWidget);

      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );

      expect(find.text('Dabouq Home Rental'), findsNothing);
      expect(find.text('Lina Haddad'), findsNothing);
      expect(find.text('Payment Configuration'), findsNothing);
      expect(find.text('Latest 6 Payments'), findsNothing);

      expect(
        find.byKey(const Key('rental-contract-details-retry-button')),
        findsNothing,
      );
    });

    testWidgets(
      'permission-denied and not-found responses do not expose contract data',
      (WidgetTester tester) async {
        final ProviderContainer forbiddenContainer = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalContractDetailsFailure.permissionDenied();
            }),
          ],
        );

        addTearDown(forbiddenContainer.dispose);

        await _pumpScreen(
          tester,
          container: forbiddenContainer,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Access Not Available'), findsOneWidget);
        expect(find.text('Dabouq Home Rental'), findsNothing);
        expect(find.text('Lina Haddad'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final ProviderContainer notFoundContainer = ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              throw RentalContractDetailsFailure.notFound();
            }),
          ],
        );

        addTearDown(notFoundContainer.dispose);

        await _pumpScreen(
          tester,
          container: notFoundContainer,
          contractId: 'rental-contract-002',
        );

        expect(find.text('Contract Not Found'), findsOneWidget);
        expect(find.text('Dabouq Home Rental'), findsNothing);
        expect(find.text('Lina Haddad'), findsNothing);
      },
    );

    testWidgets(
      'termination requester cannot review their own pending request',
      (WidgetTester tester) async {
        final RentalContractDetails details = _contractFixture(
          status: RentalContractStatus.terminationRequested,
          role: RentalContractRole.tenant,
          permissions: const RentalContractDetailsPermissions(
            canEdit: false,
            canRequestTermination: false,
            canReviewTermination: false,
          ),
          termination: RentalContractDetailsTerminationSummary(
            requestId: 'termination-request-001',
            status: 'PENDING',
            requestedAt: DateTime(2026, 8, 11, 10),
            requestedByRole: RentalContractRole.tenant,
          ),
        );

        final ProviderContainer container = _containerForDetails(details);
        addTearDown(container.dispose);

        await _pumpScreen(
          tester,
          container: container,
          contractId: details.contractId,
        );

        await tester.ensureVisible(
          find.byKey(const Key('rental-contract-details-termination-pending')),
        );

        expect(
          find.textContaining('Your termination request is pending'),
          findsOneWidget,
        );

        expect(
          find.byKey(
            const Key('rental-contract-details-review-termination-button'),
          ),
          findsNothing,
        );

        expect(
          find.byKey(
            const Key('rental-contract-details-request-termination-button'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'termination request and review actions use the dedicated RNT-08 and '
      'RNT-09 routes',
      (WidgetTester tester) async {
        final RentalContractDetails requestDetails = _contractFixture(
          status: RentalContractStatus.active,
          role: RentalContractRole.landlord,
          permissions: const RentalContractDetailsPermissions(
            canEdit: false,
            canRequestTermination: true,
            canReviewTermination: false,
          ),
        );

        final ProviderContainer requestContainer = _containerForDetails(
          requestDetails,
        );

        addTearDown(requestContainer.dispose);

        await _pumpRoutedScreen(
          tester,
          container: requestContainer,
          details: requestDetails,
        );

        final Finder requestButton = find.byKey(
          const Key('rental-contract-details-request-termination-button'),
        );

        await tester.ensureVisible(requestButton);
        await tester.tap(requestButton);
        await tester.pumpAndSettle();

        expect(find.text('TEST RNT-08'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();

        final RentalContractDetails reviewDetails = _contractFixture(
          status: RentalContractStatus.terminationRequested,
          role: RentalContractRole.tenant,
          permissions: const RentalContractDetailsPermissions(
            canEdit: false,
            canRequestTermination: false,
            canReviewTermination: true,
          ),
          termination: RentalContractDetailsTerminationSummary(
            requestId: 'termination-request-777',
            status: 'PENDING',
            requestedAt: DateTime(2026, 8, 11, 10),
            requestedByRole: RentalContractRole.landlord,
          ),
        );

        final ProviderContainer reviewContainer = _containerForDetails(
          reviewDetails,
        );

        addTearDown(reviewContainer.dispose);

        await _pumpRoutedScreen(
          tester,
          container: reviewContainer,
          details: reviewDetails,
        );

        final Finder reviewButton = find.byKey(
          const Key('rental-contract-details-review-termination-button'),
        );

        await tester.ensureVisible(reviewButton);
        await tester.tap(reviewButton);
        await tester.pumpAndSettle();

        expect(find.text('TEST RNT-09'), findsOneWidget);
        expect(find.text('termination-request-777'), findsOneWidget);
      },
    );

    testWidgets('terminated contract is historical read-only', (
      WidgetTester tester,
    ) async {
      final RentalContractDetails details = _contractFixture(
        status: RentalContractStatus.terminated,
        role: RentalContractRole.landlord,
        permissions: const RentalContractDetailsPermissions.readOnly(),
        termination: RentalContractDetailsTerminationSummary(
          requestId: 'termination-request-closed',
          status: 'APPROVED',
          requestedAt: DateTime(2026, 8, 1, 10),
          requestedByRole: RentalContractRole.landlord,
        ),
      );

      final ProviderContainer container = _containerForDetails(details);
      addTearDown(container.dispose);

      await _pumpScreen(
        tester,
        container: container,
        contractId: details.contractId,
      );

      expect(find.text('Terminated'), findsOneWidget);

      expect(find.textContaining('historical read-only record'), findsWidgets);

      expect(
        find.byKey(const Key('rental-contract-details-edit-button')),
        findsNothing,
      );

      expect(
        find.byKey(
          const Key('rental-contract-details-request-termination-button'),
        ),
        findsNothing,
      );

      expect(
        find.byKey(
          const Key('rental-contract-details-review-termination-button'),
        ),
        findsNothing,
      );
    });
  });
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required ProviderContainer container,
  required String contractId,
}) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: RentalContractDetailsScreen(contractId: contractId),
      ),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> _pumpRoutedScreen(
  WidgetTester tester, {
  required ProviderContainer container,
  required RentalContractDetails details,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: '/rentals/${details.contractId}',
    routes: <RouteBase>[
      GoRoute(
        path: '/rentals/:contractId',
        builder: (BuildContext context, GoRouterState state) {
          return RentalContractDetailsScreen(
            contractId: state.pathParameters['contractId'] ?? '',
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'edit',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(
                body: Center(child: Text('TEST RNT-02 EDIT')),
              );
            },
          ),
          GoRoute(
            path: 'termination',
            builder: (BuildContext context, GoRouterState state) {
              return const Scaffold(
                body: Center(child: Text('TEST TERMINATION')),
              );
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'request',
                builder: (BuildContext context, GoRouterState state) {
                  return const Scaffold(
                    body: Center(child: Text('TEST RNT-08')),
                  );
                },
              ),
              GoRoute(
                path: ':requestId/review',
                builder: (BuildContext context, GoRouterState state) {
                  return Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Text('TEST RNT-09'),
                          Text(state.pathParameters['requestId'] ?? ''),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/rentals',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Center(child: Text('TEST RENTALS HOME')));
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pumpAndSettle();
}

void _seedRentalHome(ProviderContainer container) {
  final RentalHomeData data = RentalMockCatalog.homeData(
    DateTime(2026, 8, 12, 14),
  );

  container.read(rentalHomeStoreProvider.notifier).save(data);
}

Future<ProviderContainer> _mockUiContainer(
  WidgetTester tester, {
  bool approved = false,
  RentalContractDetailsFailure? paymentsFailure,
  RentalContractDetailsFailure? historyFailure,
}) async {
  final ProviderContainer? result = await tester.runAsync<ProviderContainer>(
    () async {
      final ProviderContainer source = ProviderContainer();

      try {
        _seedRentalHome(source);

        if (approved) {
          final bool synchronized = source
              .read(rentalHomeStoreProvider.notifier)
              .synchronizeTenantContractReviewDecision(
                contractId: 'rental-contract-002',
                contractStatus: RentalContractStatus.approved,
              );

          expect(
            synchronized,
            isTrue,
            reason:
                'RNT-07 widget fixture could not prepare the approved '
                'RNT-06 synchronized state.',
          );
        }

        final RentalContractDetails details = await source.read(
          rentalContractDetailsProvider('rental-contract-002').future,
        );

        final RentalContractDetailsPayments payments = await source.read(
          rentalContractDetailsPaymentsProvider('rental-contract-002').future,
        );

        final RentalContractDetailsHistory history = await source.read(
          rentalContractDetailsHistoryProvider('rental-contract-002').future,
        );

        return ProviderContainer(
          overrides: [
            rentalContractDetailsLoaderProvider.overrideWithValue(
              (String contractId) async => details,
            ),
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              if (paymentsFailure != null) {
                throw paymentsFailure;
              }

              return payments;
            }),
            rentalContractDetailsHistoryLoaderProvider.overrideWithValue((
              String contractId,
            ) async {
              if (historyFailure != null) {
                throw historyFailure;
              }

              return history;
            }),
          ],
        );
      } finally {
        source.dispose();
      }
    },
  );

  if (result == null) {
    throw StateError(
      'Could not prepare the RNT-07 widget-test provider container.',
    );
  }

  return result;
}

ProviderContainer _containerForDetailsWithPayments({
  required RentalContractDetails details,
  required List<RentalContractDetailsPaymentRecord> payments,
}) {
  return ProviderContainer(
    overrides: [
      rentalContractDetailsLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return details;
      }),
      rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return RentalContractDetailsPayments(
          contractId: details.contractId,
          payments: List<RentalContractDetailsPaymentRecord>.unmodifiable(
            payments,
          ),
        );
      }),
      rentalContractDetailsHistoryLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return RentalContractDetailsHistory(
          contractId: details.contractId,
          items: const <RentalContractDetailsHistoryItem>[],
        );
      }),
    ],
  );
}

ProviderContainer _containerForDetails(RentalContractDetails details) {
  return ProviderContainer(
    overrides: [
      rentalContractDetailsLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return details;
      }),
      rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return RentalContractDetailsPayments(
          contractId: details.contractId,
          payments: const <RentalContractDetailsPaymentRecord>[],
        );
      }),
      rentalContractDetailsHistoryLoaderProvider.overrideWithValue((
        String contractId,
      ) async {
        return RentalContractDetailsHistory(
          contractId: details.contractId,
          items: const <RentalContractDetailsHistoryItem>[],
        );
      }),
    ],
  );
}

RentalContractDetails _contractFixture({
  required RentalContractStatus status,
  required RentalContractRole role,
  required RentalContractDetailsPermissions permissions,
  RentalContractDetailsTerminationSummary? termination,
}) {
  return RentalContractDetails(
    contractId: 'rental-contract-widget-test',
    displayId: 'RNT-WIDGET-001',
    contractName: 'Widget Test Rental',
    role: role,
    status: status,
    revisionNumber: 2,
    landlord: const RentalContractDetailsParty(
      userId: 'landlord-widget',
      fullName: 'Widget Landlord',
    ),
    tenant: const RentalContractDetailsParty(
      userId: 'tenant-widget',
      fullName: 'Widget Tenant',
    ),
    property: const RentalContractDetailsProperty(
      name: 'Widget Test Property',
      type: RentalPropertyType.house,
      governorate: 'Amman',
      cityArea: 'Dabouq',
      detailedAddress: 'Training address only',
      buildingNumber: '10',
      floorNumber: '1',
      unitNumber: 'A',
      rooms: 4,
      bathrooms: 3,
      approximateAreaSqM: 200,
      furnished: false,
      description: 'Synthetic property used only for widget testing.',
    ),
    startDate: DateTime(2026, 1, 1),
    endDate: DateTime(2026, 12, 31),
    description: 'Synthetic contract for RNT-07 widget testing.',
    terms: 'Training terms only.',
    notes: 'Training landlord notes only.',
    payment: null,
    termination: termination,
    permissions: permissions,
  );
}
