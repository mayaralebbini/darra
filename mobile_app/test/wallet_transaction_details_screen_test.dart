import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transaction_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transaction_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('WalletTransactionDetailsScreen', () {
    testWidgets('renders complete transaction details', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            return _details(
              transactionId: transactionId,
              paymentId: 'wallet-payment-2001',
              canOpenSource: true,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('ADDED'), findsOneWidget);
      expect(find.text('+1,200.00 JOD'), findsOneWidget);
      expect(find.text('Rental Received'), findsWidgets);
      expect(find.text('COMPLETED'), findsOneWidget);
      expect(find.text('Rentals'), findsOneWidget);
      expect(find.text('Dabouq Apartment'), findsOneWidget);
      expect(find.text('wallet-transaction-1001'), findsOneWidget);
      expect(find.text('wallet-payment-2001'), findsOneWidget);

      await _scrollDetailsDown(tester);

      expect(
        find.byKey(const Key('wallet-transaction-open-source')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('wallet-transaction-open-payment')),
        findsOneWidget,
      );
      expect(
        find.text(
          'This is a simulated transaction and is not financial proof.',
        ),
        findsOneWidget,
      );

      expect(find.textContaining('Download PDF'), findsNothing);
      expect(find.textContaining('Amman Branch'), findsNothing);
    });

    testWidgets('hides unavailable source and payment actions', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            return _details(
              transactionId: transactionId,
              paymentId: null,
              canOpenSource: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('wallet-transaction-open-source')),
        findsNothing,
      );
      expect(
        find.byKey(const Key('wallet-transaction-open-payment')),
        findsNothing,
      );

      expect(
        find.text('Source details are no longer available.'),
        findsOneWidget,
      );
    });

    testWidgets('network failure shows retry action', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            throw WalletTransactionDetailsFailure.network();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Connection Problem'), findsOneWidget);
      expect(
        find.text(
          'We could not load this information. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('wallet-transaction-details-retry')),
        findsOneWidget,
      );
    });

    testWidgets('not found hides transaction data and offers wallet return', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            throw WalletTransactionDetailsFailure.notFound();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Transaction Not Found'), findsOneWidget);
      expect(find.text('This transaction could not be found.'), findsOneWidget);
      expect(
        find.byKey(const Key('wallet-transaction-details-back-wallet')),
        findsOneWidget,
      );

      expect(
        find.byKey(const Key('wallet-transaction-details-content')),
        findsNothing,
      );
      expect(find.text('+1,200.00 JOD'), findsNothing);
    });

    testWidgets('forbidden hides protected transaction data', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            throw WalletTransactionDetailsFailure.forbidden();
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Access Restricted'), findsOneWidget);
      expect(
        find.text('You do not have access to this transaction.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('wallet-transaction-details-content')),
        findsNothing,
      );
      expect(find.text('Dabouq Apartment'), findsNothing);
    });

    testWidgets('authentication failure offers sign in', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          loader: (String transactionId) async {
            throw WalletTransactionDetailsFailure.authenticationRequired();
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
        find.byKey(const Key('wallet-transaction-details-sign-in')),
        findsOneWidget,
      );
    });

    testWidgets('payment and source actions navigate to the approved routes', (
      WidgetTester tester,
    ) async {
      final GoRouter router = _testRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            walletTransactionDetailsLoaderProvider.overrideWithValue((
              String transactionId,
            ) async {
              return _details(
                transactionId: transactionId,
                paymentId: 'wallet-payment-2001',
                canOpenSource: true,
              );
            }),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      await _scrollDetailsDown(tester);

      await tester.tap(
        find.byKey(const Key('wallet-transaction-open-payment')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment wallet-payment-2001'), findsOneWidget);

      router.go(AppRoutes.walletTransactionDetails('wallet-transaction-1001'));
      await tester.pumpAndSettle();

      await _scrollDetailsDown(tester);

      await tester.tap(find.byKey(const Key('wallet-transaction-open-source')));
      await tester.pumpAndSettle();

      expect(find.text('Rental rental-contract-001'), findsOneWidget);
    });
  });
}

Future<void> _scrollDetailsDown(WidgetTester tester) async {
  final Finder detailsList = find.byKey(
    const Key('wallet-transaction-details-content'),
  );

  expect(detailsList, findsOneWidget);

  await tester.drag(detailsList, const Offset(0, -520));
  await tester.pumpAndSettle();
}

Widget _testApp({required WalletTransactionDetailsLoader loader}) {
  return ProviderScope(
    overrides: [
      walletTransactionDetailsLoaderProvider.overrideWithValue(loader),
    ],
    child: const MaterialApp(
      home: Scaffold(
        body: WalletTransactionDetailsScreen(
          transactionId: 'wallet-transaction-1001',
        ),
      ),
    ),
  );
}

GoRouter _testRouter() {
  return GoRouter(
    initialLocation: AppRoutes.walletTransactionDetails(
      'wallet-transaction-1001',
    ),
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.walletTransactionDetailsPattern,
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: WalletTransactionDetailsScreen(
              transactionId: state.pathParameters['transactionId'] ?? '',
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.walletPaymentDetailsPattern,
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: Center(
              child: Text('Payment ${state.pathParameters['paymentId']}'),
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

WalletTransactionDetails _details({
  required String transactionId,
  required String? paymentId,
  required bool canOpenSource,
}) {
  return WalletTransactionDetails(
    transaction: WalletTransactionRecord(
      transactionId: transactionId,
      paymentId: paymentId,
      type: WalletTransactionType.rentalReceived,
      status: WalletTransactionStatus.completed,
      title: 'Rental Received',
      sourceObjectId: 'rental-contract-001',
      sourceDisplayName: 'Dabouq Apartment',
      canOpenSource: canOpenSource,
      amount: 1200,
      occurredAt: DateTime(2026, 8, 16, 18, 30),
    ),
    currencyCode: 'JOD',
  );
}
