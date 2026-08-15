import 'dart:async';

import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:darra_app/features/wallet/presentation/screens/unified_wallet_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-08 Unified Wallet screen', () {
    testWidgets('renders the approved wallet dashboard', (
      WidgetTester tester,
    ) async {
      await _pumpWallet(tester, loader: () async => _walletData());

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('wallet-total-balance-card')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wallet-total-balance')), findsOneWidget);

      expect(find.text('1,240.00 JOD'), findsOneWidget);
      expect(find.text('Total Added'), findsOneWidget);
      expect(find.text('Total Deducted'), findsOneWidget);

      expect(find.text('This Month'), findsOneWidget);
      expect(find.text('Rental Received'), findsOneWidget);
      expect(find.text('Rental Paid'), findsOneWidget);
      expect(find.text('Jam3ete Payouts'), findsOneWidget);
      expect(find.text('Jam3ete Contributions'), findsOneWidget);

      expect(find.text('Recent Activity'), findsOneWidget);
      expect(find.text('SEE ALL'), findsOneWidget);

      expect(
        find.byKey(const Key('wallet-manage-card-action')),
        findsOneWidget,
      );

      expect(find.byKey(const Key('wallet-training-notice')), findsOneWidget);

      expect(find.textContaining('Bank Top-up'), findsNothing);
      expect(find.textContaining('Secured Account'), findsNothing);
    });

    testWidgets('shows the latest wallet transaction records', (
      WidgetTester tester,
    ) async {
      await _pumpWallet(tester, loader: () async => _walletData());

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wallet-recent-activity')), findsOneWidget);

      expect(
        find.byKey(const Key('wallet-transaction-transaction-003')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('wallet-transaction-transaction-002')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('wallet-transaction-transaction-001')),
        findsOneWidget,
      );

      expect(find.text('Rental Payment Received'), findsOneWidget);
      expect(find.text('Jam3ete Receiving Turn'), findsOneWidget);
      expect(find.text('Monthly Jam3ete Contribution'), findsOneWidget);

      expect(find.text('Rentals • Dabouq Apartment'), findsOneWidget);
      expect(find.text('Jam3ete • Family Circle'), findsWidgets);
    });

    testWidgets('shows the approved empty recent-activity state', (
      WidgetTester tester,
    ) async {
      await _pumpWallet(
        tester,
        loader: () async => _walletData(
          lifetime: WalletLifetimeSummary.zero,
          monthlySummary: const WalletMonthlySummary(
            year: 2026,
            month: 8,
            rentalReceived: 0,
            rentalPaid: 0,
            jam3etePayouts: 0,
            jam3eteContributions: 0,
          ),
          recentTransactions: const <WalletTransactionRecord>[],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wallet-empty-activity')), findsOneWidget);

      expect(find.text('No wallet activity yet'), findsOneWidget);

      expect(
        find.text(
          'Simulated Jam3ete and Rentals transactions will appear here.',
        ),
        findsOneWidget,
      );

      expect(find.text('0.00 JOD'), findsWidgets);
    });

    testWidgets('shows loading while wallet data is unresolved', (
      WidgetTester tester,
    ) async {
      final Completer<UnifiedWalletData> completer =
          Completer<UnifiedWalletData>();

      await _pumpWallet(tester, loader: () => completer.future);

      await tester.pump();

      expect(find.byKey(const Key('wallet-loading-state')), findsOneWidget);

      completer.complete(_walletData());

      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('wallet-total-balance-card')),
        findsOneWidget,
      );
    });

    testWidgets('allows explicit retry after a retryable network failure', (
      WidgetTester tester,
    ) async {
      int loadCount = 0;

      await _pumpWallet(
        tester,
        loader: () async {
          loadCount += 1;

          if (loadCount == 1) {
            throw WalletFailure.network();
          }

          return _walletData();
        },
      );

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wallet-error-state')), findsOneWidget);
      expect(find.text('Connection Problem'), findsOneWidget);
      expect(find.byKey(const Key('wallet-retry-action')), findsOneWidget);
      expect(loadCount, 1);

      await tester.tap(find.byKey(const Key('wallet-retry-action')));
      await tester.pumpAndSettle();

      expect(loadCount, 2);
      expect(
        find.byKey(const Key('wallet-total-balance-card')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wallet-error-state')), findsNothing);
    });

    testWidgets('hides wallet data when authentication is required', (
      WidgetTester tester,
    ) async {
      await _pumpWallet(
        tester,
        loader: () async {
          throw WalletFailure.authenticationRequired();
        },
      );

      await tester.pumpAndSettle();

      expect(find.byKey(const Key('wallet-error-state')), findsOneWidget);

      expect(find.text('Session Required'), findsOneWidget);
      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );

      expect(find.byKey(const Key('wallet-sign-in-action')), findsOneWidget);

      expect(find.byKey(const Key('wallet-total-balance-card')), findsNothing);

      expect(find.byKey(const Key('wallet-retry-action')), findsNothing);
    });
  });
}

Future<void> _pumpWallet(
  WidgetTester tester, {
  required WalletLoader loader,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [walletLoaderProvider.overrideWithValue(loader)],
      child: const MaterialApp(home: Scaffold(body: UnifiedWalletScreen())),
    ),
  );
}

UnifiedWalletData _walletData({
  WalletLifetimeSummary? lifetime,
  WalletMonthlySummary? monthlySummary,
  List<WalletTransactionRecord>? recentTransactions,
}) {
  return UnifiedWalletData(
    currencyCode: 'JOD',
    lifetime:
        lifetime ??
        const WalletLifetimeSummary(
          totalBalance: 1240,
          totalCredited: 4740,
          totalDeducted: 3500,
        ),
    currentMonth:
        monthlySummary ??
        const WalletMonthlySummary(
          year: 2026,
          month: 8,
          rentalReceived: 1200,
          rentalPaid: 450,
          jam3etePayouts: 1000,
          jam3eteContributions: 100,
        ),
    recentTransactions:
        recentTransactions ??
        <WalletTransactionRecord>[
          WalletTransactionRecord(
            transactionId: 'transaction-003',
            paymentId: 'rental-payment-003',
            type: WalletTransactionType.rentalReceived,
            title: 'Rental Payment Received',
            sourceObjectId: 'rental-contract-001',
            sourceDisplayName: 'Dabouq Apartment',
            amount: 1200,
            occurredAt: DateTime(2026, 8, 15, 12),
          ),
          WalletTransactionRecord(
            transactionId: 'transaction-002',
            type: WalletTransactionType.jam3etePayout,
            title: 'Jam3ete Receiving Turn',
            sourceObjectId: 'association-001',
            sourceDisplayName: 'Family Circle',
            amount: 1000,
            occurredAt: DateTime(2026, 8, 14, 12),
          ),
          WalletTransactionRecord(
            transactionId: 'transaction-001',
            paymentId: 'jam3ete-payment-001',
            type: WalletTransactionType.jam3eteContribution,
            title: 'Monthly Jam3ete Contribution',
            sourceObjectId: 'association-001',
            sourceDisplayName: 'Family Circle',
            amount: 100,
            occurredAt: DateTime(2026, 8, 13, 12),
          ),
        ],
    permissions: const WalletPermissions(canManageMockCard: true),
  );
}
