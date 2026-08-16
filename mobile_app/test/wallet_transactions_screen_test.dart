import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transactions_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('WalletTransactionsScreen', () {
    testWidgets(
      'renders transactions, filters, statuses, and training notice',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _testApp(
            pageLoader: (WalletTransactionsQuery query) async {
              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'tx-1',
                    title: 'Rental Received',
                    amount: 1200,
                    status: WalletTransactionStatus.completed,
                    occurredAt: DateTime.now().subtract(
                      const Duration(hours: 1),
                    ),
                  ),
                  _transaction(
                    id: 'tx-2',
                    title: 'Jam3ete Contribution',
                    type: WalletTransactionType.jam3eteContribution,
                    sourceObjectId: 'association-001',
                    sourceDisplayName: 'Family Circle',
                    amount: 250,
                    status: WalletTransactionStatus.pending,
                    occurredAt: DateTime.now().subtract(
                      const Duration(days: 1, hours: 1),
                    ),
                  ),
                ],
                hasMore: false,
              );
            },
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Filter Transactions'), findsOneWidget);
        expect(find.text('All Modules'), findsOneWidget);
        expect(find.text('All Directions'), findsOneWidget);
        expect(find.text('All Statuses'), findsOneWidget);
        expect(find.text('Date Range'), findsOneWidget);

        expect(find.text('Rental Received'), findsOneWidget);
        expect(find.text('Jam3ete Contribution'), findsOneWidget);
        expect(find.text('+1,200.00 JOD'), findsOneWidget);
        expect(find.text('-250.00 JOD'), findsOneWidget);
        expect(find.text('COMPLETED'), findsOneWidget);
        expect(find.text('PENDING'), findsOneWidget);

        expect(
          find.textContaining('wallet transactions and amounts are simulated'),
          findsOneWidget,
        );
      },
    );

    testWidgets('selecting Jam3ete module reloads and shows source filter', (
      WidgetTester tester,
    ) async {
      final List<WalletTransactionsQuery> queries = <WalletTransactionsQuery>[];

      await tester.pumpWidget(
        _testApp(
          pageLoader: (WalletTransactionsQuery query) async {
            queries.add(query);

            if (query.filters.module ==
                WalletTransactionsModuleFilter.jam3ete) {
              return WalletTransactionsPage(
                transactions: <WalletTransactionRecord>[
                  _transaction(
                    id: 'jam3ete-1',
                    title: 'Jam3ete Payout',
                    type: WalletTransactionType.jam3etePayout,
                    sourceObjectId: 'association-001',
                    sourceDisplayName: 'Family Circle',
                    amount: 2500,
                    occurredAt: DateTime.now(),
                  ),
                ],
                hasMore: false,
              );
            }

            return const WalletTransactionsPage(
              transactions: <WalletTransactionRecord>[],
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('wallet-transactions-module-filter')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Module'), findsOneWidget);
      expect(find.text('Jam3ete'), findsOneWidget);

      await tester.tap(find.text('Jam3ete'));
      await tester.pumpAndSettle();

      expect(
        queries.last.filters.module,
        WalletTransactionsModuleFilter.jam3ete,
      );
      expect(find.text('Jam3ete'), findsOneWidget);
      expect(
        find.byKey(const Key('wallet-transactions-source-filter')),
        findsOneWidget,
      );
      expect(find.text('All Jam3ete'), findsOneWidget);
      expect(find.text('Jam3ete Payout'), findsOneWidget);
    });

    testWidgets('filtered empty state offers clear filters', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _testApp(
          pageLoader: (WalletTransactionsQuery query) async {
            return const WalletTransactionsPage(
              transactions: <WalletTransactionRecord>[],
              hasMore: false,
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('wallet-transactions-status-filter')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Failed'));
      await tester.pumpAndSettle();

      expect(find.text('No transactions match these filters'), findsOneWidget);
      expect(
        find.byKey(const Key('wallet-transactions-empty-clear-filters')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('wallet-transactions-empty-clear-filters')),
      );
      await tester.pumpAndSettle();

      expect(find.text('No transactions found'), findsOneWidget);
      expect(
        find.byKey(const Key('wallet-transactions-empty-clear-filters')),
        findsNothing,
      );
    });

    testWidgets('payment-backed row opens MOB-11 route', (
      WidgetTester tester,
    ) async {
      final GoRouter router = _testRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _providerScope(
          pageLoader: (WalletTransactionsQuery query) async {
            return WalletTransactionsPage(
              transactions: <WalletTransactionRecord>[
                _transaction(
                  id: 'tx-payment',
                  paymentId: 'payment-77',
                  occurredAt: DateTime.now(),
                ),
              ],
              hasMore: false,
            );
          },
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('wallet-transaction-tx-payment')));
      await tester.pumpAndSettle();

      expect(find.text('Payment payment-77'), findsOneWidget);
    });

    testWidgets('non-payment row opens MOB-10 route', (
      WidgetTester tester,
    ) async {
      Future<WalletTransactionsPage> loader(
        WalletTransactionsQuery query,
      ) async {
        return WalletTransactionsPage(
          transactions: <WalletTransactionRecord>[
            _transaction(id: 'tx-detail', occurredAt: DateTime.now()),
          ],
          hasMore: false,
        );
      }

      final GoRouter router = _testRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _providerScope(
          pageLoader: loader,
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('wallet-transaction-tx-detail')));
      await tester.pumpAndSettle();

      expect(find.text('Transaction tx-detail'), findsOneWidget);
    });
  });
}

Widget _testApp({required WalletTransactionsPageLoader pageLoader}) {
  return _providerScope(
    pageLoader: pageLoader,
    child: const MaterialApp(home: Scaffold(body: WalletTransactionsScreen())),
  );
}

ProviderScope _providerScope({
  required WalletTransactionsPageLoader pageLoader,
  required Widget child,
}) {
  return ProviderScope(
    overrides: [
      walletTransactionFilterOptionsLoaderProvider.overrideWithValue(
        () async => _filterOptions(),
      ),
      walletTransactionsPageLoaderProvider.overrideWithValue(pageLoader),
    ],
    child: child,
  );
}

GoRouter _testRouter() {
  return GoRouter(
    initialLocation: AppRoutes.walletTransactions,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.walletTransactions,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: WalletTransactionsScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.walletTransactionDetailsPattern,
        builder: (BuildContext context, GoRouterState state) {
          return Scaffold(
            body: Center(
              child: Text(
                'Transaction ${state.pathParameters['transactionId']}',
              ),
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
        path: '/associations/:associationId',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Jam3ete source'));
        },
      ),
      GoRoute(
        path: '/rentals/:contractId',
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Rental source'));
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Login'));
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Wallet'));
        },
      ),
    ],
  );
}

WalletTransactionFilterOptions _filterOptions() {
  return const WalletTransactionFilterOptions(
    jam3eteSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'association-001',
        module: WalletTransactionModule.jam3ete,
        displayName: 'Family Circle',
      ),
    ],
    rentalSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'rental-contract-001',
        module: WalletTransactionModule.rentals,
        displayName: 'Dabouq Apartment',
      ),
    ],
  );
}

WalletTransactionRecord _transaction({
  required String id,
  required DateTime occurredAt,
  String? paymentId,
  String title = 'Rental Received',
  WalletTransactionType type = WalletTransactionType.rentalReceived,
  WalletTransactionStatus status = WalletTransactionStatus.completed,
  String sourceObjectId = 'rental-contract-001',
  String sourceDisplayName = 'Dabouq Apartment',
  double amount = 100,
}) {
  return WalletTransactionRecord(
    transactionId: id,
    paymentId: paymentId,
    type: type,
    status: status,
    title: title,
    sourceObjectId: sourceObjectId,
    sourceDisplayName: sourceDisplayName,
    canOpenSource: true,
    amount: amount,
    occurredAt: occurredAt,
  );
}
