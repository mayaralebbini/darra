import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transaction_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('walletTransactionDetailsProvider', () {
    test('loads a valid transaction by requested id', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            expect(transactionId, 'wallet-transaction-1001');

            return WalletTransactionDetails(
              transaction: _transaction(
                transactionId: 'wallet-transaction-1001',
              ),
              currencyCode: 'JOD',
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      final WalletTransactionDetails details = await container.read(
        walletTransactionDetailsProvider('wallet-transaction-1001').future,
      );

      expect(details.transaction.transactionId, 'wallet-transaction-1001');
      expect(details.normalizedCurrencyCode, 'JOD');
      expect(details.isConsistent, isTrue);
    });

    test('trims the requested transaction id before loading', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            expect(transactionId, 'wallet-transaction-1002');

            return WalletTransactionDetails(
              transaction: _transaction(
                transactionId: 'wallet-transaction-1002',
              ),
              currencyCode: 'JOD',
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      final WalletTransactionDetails details = await container.read(
        walletTransactionDetailsProvider('  wallet-transaction-1002  ').future,
      );

      expect(details.transaction.transactionId, 'wallet-transaction-1002');
    });

    test('rejects an empty requested transaction id', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            fail('Loader must not be called for an empty transaction id.');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(walletTransactionDetailsProvider('   ').future),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('preserves backend not-found failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            throw WalletTransactionDetailsFailure.notFound();
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletTransactionDetailsProvider('wallet-transaction-missing').future,
        ),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.notFound,
          ),
        ),
      );
    });

    test('preserves backend forbidden failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            throw WalletTransactionDetailsFailure.forbidden();
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletTransactionDetailsProvider('wallet-transaction-1003').future,
        ),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.forbidden,
          ),
        ),
      );
    });

    test('rejects mismatched transaction identity from backend', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            return WalletTransactionDetails(
              transaction: _transaction(
                transactionId: 'wallet-transaction-other',
              ),
              currencyCode: 'JOD',
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletTransactionDetailsProvider('wallet-transaction-1004').future,
        ),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects unsupported currency from backend', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            return WalletTransactionDetails(
              transaction: _transaction(transactionId: transactionId),
              currencyCode: 'USD',
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletTransactionDetailsProvider('wallet-transaction-1005').future,
        ),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('wraps unexpected loader errors as unknown failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletTransactionDetailsLoaderProvider.overrideWithValue((
            String transactionId,
          ) async {
            throw StateError('unexpected');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletTransactionDetailsProvider('wallet-transaction-1006').future,
        ),
        throwsA(
          isA<WalletTransactionDetailsFailure>().having(
            (WalletTransactionDetailsFailure failure) => failure.type,
            'type',
            WalletTransactionDetailsFailureType.unknown,
          ),
        ),
      );
    });
  });
}

WalletTransactionRecord _transaction({required String transactionId}) {
  return WalletTransactionRecord(
    transactionId: transactionId,
    paymentId: 'wallet-payment-2001',
    type: WalletTransactionType.rentalReceived,
    status: WalletTransactionStatus.completed,
    title: 'Rental Received',
    sourceObjectId: 'rental-contract-001',
    sourceDisplayName: 'Dabouq Apartment',
    canOpenSource: true,
    amount: 1200,
    occurredAt: DateTime(2026, 8, 16, 18, 30),
  );
}
