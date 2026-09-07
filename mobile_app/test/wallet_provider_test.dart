import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-08 Unified Wallet provider', () {
    test('loads a consistent simulated wallet dashboard', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(
            () async => _defaultWalletData(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final UnifiedWalletData data = await container.read(
        unifiedWalletProvider.future,
      );

      expect(data.currencyCode, 'JOD');

      expect(data.lifetime.totalBalance, 1240);
      expect(data.lifetime.totalCredited, 4740);
      expect(data.lifetime.totalDeducted, 3500);
      expect(data.lifetime.isReconciled, isTrue);

      expect(data.currentMonth.year, DateTime.now().year);
      expect(data.currentMonth.month, DateTime.now().month);

      expect(data.currentMonth.rentalReceived, 1200);
      expect(data.currentMonth.rentalPaid, 450);
      expect(data.currentMonth.jam3etePayouts, 1000);
      expect(data.currentMonth.jam3eteContributions, 100);

      expect(data.recentTransactions, hasLength(5));
      expect(data.areRecentTransactionsNewestFirst, isTrue);
      expect(data.hasUniqueTransactionIds, isTrue);
      expect(data.isConsistent, isTrue);

      expect(
        data.recentTransactions
            .map((WalletTransactionRecord item) => item.module)
            .toSet(),
        containsAll(<WalletTransactionModule>{
          WalletTransactionModule.rentals,
          WalletTransactionModule.jam3ete,
        }),
      );

      expect(
        data.recentTransactions.any(
          (WalletTransactionRecord item) =>
              item.title.toLowerCase().contains('bank') ||
              item.title.toLowerCase().contains('top-up'),
        ),
        isFalse,
      );
    });

    test('keeps transaction amounts absolute and direction explicit', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(
            () async => _defaultWalletData(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final UnifiedWalletData data = await container.read(
        unifiedWalletProvider.future,
      );

      for (final WalletTransactionRecord item in data.recentTransactions) {
        expect(item.amount, greaterThan(0));

        if (item.direction == WalletTransactionDirection.credit) {
          expect(item.signedAmount, greaterThan(0));
        } else {
          expect(item.signedAmount, lessThan(0));
        }
      }
    });

    test('preserves transaction and payment detail identities', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(
            () async => _defaultWalletData(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final UnifiedWalletData data = await container.read(
        unifiedWalletProvider.future,
      );

      expect(
        data.recentTransactions.every(
          (WalletTransactionRecord item) => item.canOpenTransactionDetails,
        ),
        isTrue,
      );

      expect(
        data.recentTransactions.any(
          (WalletTransactionRecord item) => item.canOpenPaymentDetails,
        ),
        isTrue,
      );
    });

    test(
      'accepts backend-authoritative total balance without recalculating it',
      () async {
        final ProviderContainer container = ProviderContainer(
          overrides: [
            walletLoaderProvider.overrideWithValue(() async {
              return _validWalletData(
                lifetime: const WalletLifetimeSummary(
                  totalBalance: 999,
                  totalCredited: 1000,
                  totalDeducted: 200,
                ),
              );
            }),
          ],
        );

        addTearDown(container.dispose);

        final UnifiedWalletData data = await container.read(
          unifiedWalletProvider.future,
        );

        expect(data.lifetime.totalBalance, 999);
        expect(data.lifetime.isReconciled, isFalse);
        expect(data.isConsistent, isTrue);
      },
    );

    test('rejects more than five recent transactions', () async {
      final List<WalletTransactionRecord> transactions =
          List<WalletTransactionRecord>.generate(
            6,
            (int index) => WalletTransactionRecord(
              transactionId: 'transaction-$index',
              type: WalletTransactionType.rentalPaid,
              title: 'Rental Payment $index',
              sourceObjectId: 'rental-contract-$index',
              sourceDisplayName: 'Rental Contract $index',
              amount: 100 + index.toDouble(),
              occurredAt: DateTime(
                2026,
                8,
                15,
                12,
              ).subtract(Duration(hours: index)),
            ),
          );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(() async {
            return _validWalletData(recentTransactions: transactions);
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(unifiedWalletProvider.future),
        throwsA(
          isA<WalletFailure>().having(
            (WalletFailure failure) => failure.type,
            'type',
            WalletFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects recent transactions that are not newest first', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(() async {
            return _validWalletData(
              recentTransactions: <WalletTransactionRecord>[
                WalletTransactionRecord(
                  transactionId: 'transaction-old',
                  type: WalletTransactionType.rentalPaid,
                  title: 'Older Payment',
                  sourceObjectId: 'rental-contract-001',
                  sourceDisplayName: 'Rental Contract',
                  amount: 100,
                  occurredAt: DateTime(2026, 8, 14, 12),
                ),
                WalletTransactionRecord(
                  transactionId: 'transaction-new',
                  type: WalletTransactionType.jam3etePayout,
                  title: 'Newer Payout',
                  sourceObjectId: 'association-001',
                  sourceDisplayName: 'Family Circle',
                  amount: 500,
                  occurredAt: DateTime(2026, 8, 15, 12),
                ),
              ],
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(unifiedWalletProvider.future),
        throwsA(
          isA<WalletFailure>().having(
            (WalletFailure failure) => failure.type,
            'type',
            WalletFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects duplicate transaction identifiers', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(() async {
            return _validWalletData(
              recentTransactions: <WalletTransactionRecord>[
                WalletTransactionRecord(
                  transactionId: 'duplicate-id',
                  type: WalletTransactionType.rentalReceived,
                  title: 'Rental Received',
                  sourceObjectId: 'rental-contract-001',
                  sourceDisplayName: 'Dabouq Apartment',
                  amount: 500,
                  occurredAt: DateTime(2026, 8, 15, 12),
                ),
                WalletTransactionRecord(
                  transactionId: 'duplicate-id',
                  type: WalletTransactionType.jam3eteContribution,
                  title: 'Jam3ete Contribution',
                  sourceObjectId: 'association-001',
                  sourceDisplayName: 'Family Circle',
                  amount: 100,
                  occurredAt: DateTime(2026, 8, 14, 12),
                ),
              ],
            );
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(unifiedWalletProvider.future),
        throwsA(
          isA<WalletFailure>().having(
            (WalletFailure failure) => failure.type,
            'type',
            WalletFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('preserves retryable network failures from the loader', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletLoaderProvider.overrideWithValue(() async {
            throw WalletFailure.network();
          }),
        ],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(unifiedWalletProvider.future),
        throwsA(
          isA<WalletFailure>()
              .having(
                (WalletFailure failure) => failure.type,
                'type',
                WalletFailureType.network,
              )
              .having(
                (WalletFailure failure) => failure.canRetry,
                'canRetry',
                isTrue,
              ),
        ),
      );
    });

    test('marks authentication failure as protected and non-retryable', () {
      final WalletFailure failure = WalletFailure.authenticationRequired();

      expect(failure.type, WalletFailureType.authenticationRequired);
      expect(failure.shouldHideProtectedData, isTrue);
      expect(failure.canRetry, isFalse);
      expect(
        failure.message,
        'Your session has expired. Please sign in again.',
      );
    });
  });
}

UnifiedWalletData _defaultWalletData() {
  final DateTime now = DateTime.now();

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
    recentTransactions: <WalletTransactionRecord>[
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
    ],
    permissions: const WalletPermissions(canManageMockCard: true),
  );
}

UnifiedWalletData _validWalletData({
  WalletLifetimeSummary? lifetime,
  List<WalletTransactionRecord>? recentTransactions,
}) {
  return UnifiedWalletData(
    currencyCode: 'JOD',
    lifetime:
        lifetime ??
        const WalletLifetimeSummary(
          totalBalance: 800,
          totalCredited: 1000,
          totalDeducted: 200,
        ),
    currentMonth: const WalletMonthlySummary(
      year: 2026,
      month: 8,
      rentalReceived: 500,
      rentalPaid: 100,
      jam3etePayouts: 300,
      jam3eteContributions: 100,
    ),
    recentTransactions:
        recentTransactions ??
        <WalletTransactionRecord>[
          WalletTransactionRecord(
            transactionId: 'transaction-002',
            paymentId: 'payment-002',
            type: WalletTransactionType.rentalReceived,
            title: 'Rental Payment Received',
            sourceObjectId: 'rental-contract-001',
            sourceDisplayName: 'Dabouq Apartment',
            amount: 500,
            occurredAt: DateTime(2026, 8, 15, 12),
          ),
          WalletTransactionRecord(
            transactionId: 'transaction-001',
            paymentId: 'payment-001',
            type: WalletTransactionType.jam3eteContribution,
            title: 'Jam3ete Contribution',
            sourceObjectId: 'association-001',
            sourceDisplayName: 'Family Circle',
            amount: 100,
            occurredAt: DateTime(2026, 8, 14, 12),
          ),
        ],
    permissions: const WalletPermissions(canManageMockCard: true),
  );
}
