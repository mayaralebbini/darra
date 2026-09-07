import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_payment_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_payment_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('WalletPaymentDetailsScreen', () {
    testWidgets('renders complete paid rental payment details', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            return _details(
              paymentId: paymentId,
              status: WalletPaymentStatus.paid,
              canOpenSource: true,
              transactionId: 'wallet-transaction-1001',
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('wallet-payment-details-content')),
        findsOneWidget,
      );

      expect(find.text('1,200.00 JOD'), findsOneWidget);
      expect(find.text('PAID'), findsOneWidget);
      expect(find.text('RNT-1001-P001'), findsWidgets);
      expect(find.text('Rentals'), findsOneWidget);
      expect(find.text('Dabouq Apartment'), findsOneWidget);

      expect(
        find.byKey(const Key('wallet-payment-details-card')),
        findsOneWidget,
      );

      expect(find.text('Covered Period'), findsOneWidget);
      expect(find.text('Paid At'), findsOneWidget);
      expect(find.text('Related Transaction'), findsOneWidget);

      await _scrollPaymentDetailsDown(tester);

      expect(
        find.byKey(const Key('wallet-payment-timeline-card')),
        findsOneWidget,
      );

      expect(find.text('Payment Status Timeline'), findsOneWidget);

      expect(
        find.byKey(const Key('wallet-payment-open-source')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-open-transaction')),
        findsOneWidget,
      );

      expect(
        find.text(
          'No real money was processed. '
          'This payment record is for training only.',
        ),
        findsOneWidget,
      );

      expect(find.textContaining('PAY NOW'), findsNothing);
      expect(find.textContaining('RETRY PAYMENT'), findsNothing);
      expect(find.textContaining('Download PDF'), findsNothing);
      expect(find.textContaining('Penalty'), findsNothing);
      expect(find.textContaining('Card Number'), findsNothing);
    });

    testWidgets(
      'keeps related transaction reference visible when MOB-10 permission is false',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _testApp(
            loader: (String paymentId) async {
              final WalletPaymentDetails details = _details(
                paymentId: paymentId,
                status: WalletPaymentStatus.paid,
                canOpenSource: true,
                transactionId: 'wallet-transaction-1001',
              );

              return WalletPaymentDetails(
                paymentId: details.paymentId,
                paymentNumber: details.paymentNumber,
                source: details.source,
                amount: details.amount,
                currencyCode: details.currencyCode,
                status: details.status,
                dueDate: details.dueDate,
                coverage: details.coverage,
                paidAt: details.paidAt,
                transactionId: details.transactionId,
                canOpenTransaction: false,
                timeline: details.timeline,
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Related Transaction'), findsOneWidget);
        expect(find.text('wallet-transaction-1001'), findsOneWidget);

        await _scrollPaymentDetailsDown(tester);

        expect(
          find.byKey(const Key('wallet-payment-open-transaction')),
          findsNothing,
        );
      },
    );

    testWidgets('renders failed payment message without payment action', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            return _details(
              paymentId: paymentId,
              status: WalletPaymentStatus.failed,
              canOpenSource: true,
              transactionId: null,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('FAILED'), findsOneWidget);

      await _scrollPaymentDetailsDown(tester);

      expect(
        find.text('This simulated payment was not completed.'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-open-transaction')),
        findsNothing,
      );

      expect(find.textContaining('RETRY PAYMENT'), findsNothing);
      expect(find.textContaining('PAY NOW'), findsNothing);
    });

    testWidgets('renders overdue payment without adding a penalty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            return _details(
              paymentId: paymentId,
              status: WalletPaymentStatus.overdue,
              canOpenSource: true,
              transactionId: null,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('OVERDUE'), findsOneWidget);

      await _scrollPaymentDetailsDown(tester);

      expect(
        find.text(
          'This simulated payment is overdue. '
          'No penalty has been added.',
        ),
        findsOneWidget,
      );

      expect(find.textContaining('Late Fee'), findsNothing);
      expect(find.textContaining('PAY NOW'), findsNothing);
    });

    testWidgets('renders Jam3ete cycle coverage correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            return _jam3eteDetails(paymentId: paymentId);
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Jam3ete'), findsOneWidget);
      expect(find.text('Family Circle'), findsOneWidget);
      expect(find.text('Jam3ete Cycle'), findsOneWidget);
      expect(find.text('Cycle 4 • Share 2'), findsOneWidget);

      await _scrollPaymentDetailsDown(tester);

      expect(find.text('VIEW JAM3ETE DETAILS'), findsOneWidget);
    });

    testWidgets('hides unavailable source and transaction actions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            return _details(
              paymentId: paymentId,
              status: WalletPaymentStatus.scheduled,
              canOpenSource: false,
              transactionId: null,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Source details are no longer available.'),
        findsOneWidget,
      );

      await _scrollPaymentDetailsDown(tester);

      expect(find.byKey(const Key('wallet-payment-open-source')), findsNothing);

      expect(
        find.byKey(const Key('wallet-payment-open-transaction')),
        findsNothing,
      );
    });

    testWidgets('network failure retries and loads payment details', (
      WidgetTester tester,
    ) async {
      int calls = 0;

      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            calls += 1;

            if (calls == 1) {
              throw WalletPaymentDetailsFailure.network();
            }

            return _details(
              paymentId: paymentId,
              status: WalletPaymentStatus.paid,
              canOpenSource: true,
              transactionId: 'wallet-transaction-1001',
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Connection Problem'), findsOneWidget);

      expect(
        find.text(
          'We could not load this information. '
          'Check your connection and try again.',
        ),
        findsOneWidget,
      );

      final Finder retryButton = find.byKey(
        const Key('wallet-payment-details-retry'),
      );

      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      expect(calls, 2);

      expect(
        find.byKey(const Key('wallet-payment-details-content')),
        findsOneWidget,
      );

      expect(find.text('1,200.00 JOD'), findsOneWidget);
    });

    testWidgets('not found hides payment data and offers wallet return', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            throw WalletPaymentDetailsFailure.notFound();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Payment Not Found'), findsOneWidget);
      expect(find.text('This payment could not be found.'), findsOneWidget);

      expect(
        find.byKey(const Key('wallet-payment-details-back-wallet')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-details-content')),
        findsNothing,
      );

      expect(find.text('1,200.00 JOD'), findsNothing);
      expect(find.text('Dabouq Apartment'), findsNothing);
    });

    testWidgets('forbidden hides protected payment data', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            throw WalletPaymentDetailsFailure.forbidden();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);

      expect(
        find.text('You do not have access to this payment.'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-details-content')),
        findsNothing,
      );

      expect(find.text('RNT-1001-P001'), findsNothing);
      expect(find.text('Dabouq Apartment'), findsNothing);
      expect(find.text('1,200.00 JOD'), findsNothing);
    });

    testWidgets('authentication failure offers sign in', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String paymentId) async {
            throw WalletPaymentDetailsFailure.authenticationRequired();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Session Required'), findsOneWidget);

      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-details-sign-in')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-payment-details-content')),
        findsNothing,
      );
    });

    testWidgets(
      'transaction and source actions navigate to the approved routes',
      (WidgetTester tester) async {
        final GoRouter router = _testRouter();
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              walletPaymentDetailsLoaderProvider.overrideWithValue((
                String paymentId,
              ) async {
                return _details(
                  paymentId: paymentId,
                  status: WalletPaymentStatus.paid,
                  canOpenSource: true,
                  transactionId: 'wallet-transaction-1001',
                );
              }),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );

        await tester.pumpAndSettle();

        await _scrollPaymentDetailsDown(tester);

        await tester.tap(
          find.byKey(const Key('wallet-payment-open-transaction')),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Transaction wallet-transaction-1001'),
          findsOneWidget,
        );

        router.go(AppRoutes.walletPaymentDetails('wallet-payment-2001'));

        await tester.pumpAndSettle();

        await _scrollPaymentDetailsDown(tester);

        await tester.tap(find.byKey(const Key('wallet-payment-open-source')));

        await tester.pumpAndSettle();

        expect(find.text('Rental rental-contract-001'), findsOneWidget);
      },
    );
  });
}

Future<void> _scrollPaymentDetailsDown(WidgetTester tester) async {
  final Finder detailsList = find.byKey(
    const Key('wallet-payment-details-content'),
  );

  expect(detailsList, findsOneWidget);

  await tester.drag(detailsList, const Offset(0, -700));

  await tester.pumpAndSettle();
}

Widget _testApp({required WalletPaymentDetailsLoader loader}) {
  return ProviderScope(
    overrides: [walletPaymentDetailsLoaderProvider.overrideWithValue(loader)],
    child: const MaterialApp(
      home: Scaffold(
        body: WalletPaymentDetailsScreen(paymentId: 'wallet-payment-2001'),
      ),
    ),
  );
}

GoRouter _testRouter() {
  return GoRouter(
    initialLocation: AppRoutes.walletPaymentDetails('wallet-payment-2001'),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.walletPaymentDetailsPattern,
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: WalletPaymentDetailsScreen(
              paymentId: state.pathParameters['paymentId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.walletTransactionDetailsPattern,
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: Center(
              child: Text(
                'Transaction '
                '${state.pathParameters['transactionId']}',
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/rentals/:contractId',
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: Center(
              child: Text('Rental ${state.pathParameters['contractId']}'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/associations/:associationId',
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: Center(
              child: Text('Jam3ete ${state.pathParameters['associationId']}'),
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Wallet'));
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Login'));
        },
      ),
    ],
  );
}

WalletPaymentDetails _details({
  required String paymentId,
  required WalletPaymentStatus status,
  required bool canOpenSource,
  required String? transactionId,
}) {
  final DateTime dueDate = DateTime(2026, 8, 16);

  final DateTime? paidAt = status == WalletPaymentStatus.paid
      ? DateTime(2026, 8, 16, 18, 30)
      : null;

  return WalletPaymentDetails(
    paymentId: paymentId,
    paymentNumber: 'RNT-1001-P001',
    source: WalletPaymentSource(
      module: WalletTransactionModule.rentals,
      objectId: 'rental-contract-001',
      displayName: 'Dabouq Apartment',
      canOpen: canOpenSource,
    ),
    amount: 1200,
    currencyCode: 'JOD',
    status: status,
    dueDate: dueDate,
    coverage: WalletRentalPaymentCoverage(
      periodStart: DateTime(2026, 8, 1),
      periodEnd: DateTime(2026, 8, 31),
    ),
    paidAt: paidAt,
    transactionId: transactionId,
    canOpenTransaction: transactionId != null,
    timeline: _timelineFor(status: status, dueDate: dueDate, paidAt: paidAt),
  );
}

WalletPaymentDetails _jam3eteDetails({required String paymentId}) {
  return WalletPaymentDetails(
    paymentId: paymentId,
    paymentNumber: 'JAM-1001-P004',
    source: const WalletPaymentSource(
      module: WalletTransactionModule.jam3ete,
      objectId: 'association-001',
      displayName: 'Family Circle',
      canOpen: true,
    ),
    amount: 150,
    currencyCode: 'JOD',
    status: WalletPaymentStatus.scheduled,
    dueDate: DateTime(2026, 9, 1),
    coverage: const WalletJam3etePaymentCoverage(
      cycleNumber: 4,
      shareNumber: 2,
    ),
    canOpenTransaction: false,
    timeline: <WalletPaymentTimelineEvent>[
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.scheduled,
        occurredAt: DateTime(2026, 8, 25),
      ),
    ],
  );
}

List<WalletPaymentTimelineEvent> _timelineFor({
  required WalletPaymentStatus status,
  required DateTime dueDate,
  required DateTime? paidAt,
}) {
  final List<WalletPaymentTimelineEvent> events = <WalletPaymentTimelineEvent>[
    WalletPaymentTimelineEvent(
      status: WalletPaymentStatus.scheduled,
      occurredAt: dueDate.subtract(const Duration(days: 7)),
    ),
  ];

  if (status == WalletPaymentStatus.scheduled) {
    return events;
  }

  events.add(
    WalletPaymentTimelineEvent(
      status: WalletPaymentStatus.due,
      occurredAt: dueDate,
    ),
  );

  if (status == WalletPaymentStatus.due) {
    return events;
  }

  switch (status) {
    case WalletPaymentStatus.processing:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.processing,
          occurredAt: dueDate.add(const Duration(minutes: 1)),
        ),
      );

    case WalletPaymentStatus.paid:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.paid,
          occurredAt: paidAt ?? dueDate.add(const Duration(minutes: 1)),
        ),
      );

    case WalletPaymentStatus.failed:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.processing,
          occurredAt: dueDate.add(const Duration(minutes: 1)),
        ),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.failed,
          occurredAt: dueDate.add(const Duration(minutes: 2)),
        ),
      );

    case WalletPaymentStatus.retrying:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.failed,
          occurredAt: dueDate.add(const Duration(minutes: 1)),
        ),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.retrying,
          occurredAt: dueDate.add(const Duration(minutes: 2)),
        ),
      );

    case WalletPaymentStatus.overdue:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.overdue,
          occurredAt: dueDate.add(const Duration(days: 1)),
        ),
      );

    case WalletPaymentStatus.scheduled:
    case WalletPaymentStatus.due:
      break;
  }

  return events;
}
