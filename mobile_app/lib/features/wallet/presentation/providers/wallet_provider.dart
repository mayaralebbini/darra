import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef WalletLoader = Future<UnifiedWalletData> Function();

final walletLoaderProvider = Provider<WalletLoader>((ref) {
  return _mockLoadWallet;
});

final unifiedWalletProvider = FutureProvider<UnifiedWalletData>((ref) async {
  final WalletLoader loader = ref.watch(walletLoaderProvider);

  try {
    final UnifiedWalletData data = await loader();

    _validateWalletData(data);

    return data;
  } on WalletFailure {
    rethrow;
  } catch (_) {
    throw WalletFailure.unknown();
  }
}, retry: (int retryCount, Object error) => null);

Future<UnifiedWalletData> _mockLoadWallet() async {
  final DateTime now = DateTime.now();

  final List<WalletTransactionRecord> recentTransactions =
      <WalletTransactionRecord>[
        WalletTransactionRecord(
          transactionId: 'wallet-transaction-005',
          paymentId: 'rental-payment-005',
          type: WalletTransactionType.rentalPaid,
          title: 'Um Uthaina House Rent',
          sourceObjectId: 'rental-contract-002',
          sourceDisplayName: 'Um Uthaina House',
          amount: 450,
          occurredAt: now.subtract(const Duration(hours: 5)),
        ),
        WalletTransactionRecord(
          transactionId: 'wallet-transaction-004',
          type: WalletTransactionType.jam3etePayout,
          title: 'Jam3ete Receiving Turn',
          sourceObjectId: 'association-001',
          sourceDisplayName: 'Family Circle',
          amount: 1000,
          occurredAt: now.subtract(const Duration(days: 2)),
        ),
        WalletTransactionRecord(
          transactionId: 'wallet-transaction-003',
          paymentId: 'rental-payment-004',
          type: WalletTransactionType.rentalReceived,
          title: 'Rental Payment Received',
          sourceObjectId: 'rental-contract-001',
          sourceDisplayName: 'Dabouq Apartment',
          amount: 1200,
          occurredAt: now.subtract(const Duration(days: 5)),
        ),
        WalletTransactionRecord(
          transactionId: 'wallet-transaction-002',
          paymentId: 'jam3ete-payment-002',
          type: WalletTransactionType.jam3eteContribution,
          title: 'Monthly Jam3ete Contribution',
          sourceObjectId: 'association-002',
          sourceDisplayName: 'Friends Circle',
          amount: 100,
          occurredAt: now.subtract(const Duration(days: 8)),
        ),
        WalletTransactionRecord(
          transactionId: 'wallet-transaction-001',
          paymentId: 'jam3ete-payment-001',
          type: WalletTransactionType.jam3eteContribution,
          title: 'Monthly Jam3ete Contribution',
          sourceObjectId: 'association-001',
          sourceDisplayName: 'Family Circle',
          amount: 250,
          occurredAt: now.subtract(const Duration(days: 12)),
        ),
      ];

  return UnifiedWalletData(
    currencyCode: 'JOD',
    lifetime: const WalletLifetimeSummary(
      totalBalance: 1240,
      totalCredited: 4740,
      totalDeducted: 3500,
    ),
    currentMonth: WalletMonthlySummary(
      year: now.year,
      month: now.month,
      rentalReceived: 1200,
      rentalPaid: 450,
      jam3etePayouts: 1000,
      jam3eteContributions: 100,
    ),
    recentTransactions: recentTransactions,
    permissions: const WalletPermissions(canManageMockCard: true),
  );
}

void _validateWalletData(UnifiedWalletData data) {
  if (!data.hasValidCurrency ||
      !data.lifetime.hasValidValues ||
      !data.lifetime.isReconciled ||
      !data.currentMonth.hasValidPeriod ||
      !data.currentMonth.hasValidValues ||
      !data.hasValidRecentTransactionCount ||
      !data.hasValidTransactions ||
      !data.areRecentTransactionsNewestFirst ||
      !data.hasUniqueTransactionIds) {
    throw WalletFailure.inconsistentResponse();
  }
}
