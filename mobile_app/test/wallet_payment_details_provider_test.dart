import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_payment_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('walletPaymentDetailsProvider', () {
    test('loads a valid payment by requested id', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            expect(paymentId, 'wallet-payment-2001');

            return _details(paymentId: 'wallet-payment-2001');
          }),
        ],
      );
      addTearDown(container.dispose);

      final WalletPaymentDetails details = await container.read(
        walletPaymentDetailsProvider('wallet-payment-2001').future,
      );

      expect(details.paymentId, 'wallet-payment-2001');
      expect(details.normalizedCurrencyCode, 'JOD');
      expect(details.isConsistent, isTrue);
    });

    test('trims the requested payment id before loading', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            expect(paymentId, 'wallet-payment-2002');

            return _details(paymentId: 'wallet-payment-2002');
          }),
        ],
      );
      addTearDown(container.dispose);

      final WalletPaymentDetails details = await container.read(
        walletPaymentDetailsProvider('  wallet-payment-2002  ').future,
      );

      expect(details.paymentId, 'wallet-payment-2002');
    });

    test('rejects an empty requested payment id', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            fail('Loader must not be called for an empty payment id.');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(walletPaymentDetailsProvider('   ').future),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('preserves backend not-found failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            throw WalletPaymentDetailsFailure.notFound();
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-missing').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.notFound,
          ),
        ),
      );
    });

    test('preserves backend forbidden failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            throw WalletPaymentDetailsFailure.forbidden();
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-2003').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.forbidden,
          ),
        ),
      );
    });

    test('rejects mismatched payment identity from backend', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            return _details(paymentId: 'wallet-payment-other');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-2004').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects unsupported currency from backend', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            return _details(paymentId: paymentId, currencyCode: 'USD');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-2005').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('rejects coverage that does not match source module', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            return _details(
              paymentId: paymentId,
              coverage: const WalletJam3etePaymentCoverage(
                cycleNumber: 1,
                shareNumber: 1,
              ),
            );
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-2006').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('wraps unexpected loader errors as unknown failure', () async {
      final ProviderContainer container = ProviderContainer(
        overrides: [
          walletPaymentDetailsLoaderProvider.overrideWithValue((
            String paymentId,
          ) async {
            throw StateError('unexpected');
          }),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(
          walletPaymentDetailsProvider('wallet-payment-2007').future,
        ),
        throwsA(
          isA<WalletPaymentDetailsFailure>().having(
            (WalletPaymentDetailsFailure failure) => failure.type,
            'type',
            WalletPaymentDetailsFailureType.unknown,
          ),
        ),
      );
    });
  });
}

WalletPaymentDetails _details({
  required String paymentId,
  String currencyCode = 'JOD',
  WalletPaymentCoverage? coverage,
}) {
  final DateTime dueDate = DateTime(2026, 8, 16);
  final DateTime paidAt = DateTime(2026, 8, 16, 18, 30);

  return WalletPaymentDetails(
    paymentId: paymentId,
    paymentNumber: 'RNT-1001-P001',
    source: const WalletPaymentSource(
      module: WalletTransactionModule.rentals,
      objectId: 'rental-contract-001',
      displayName: 'Dabouq Apartment',
      canOpen: true,
    ),
    amount: 1200,
    currencyCode: currencyCode,
    status: WalletPaymentStatus.paid,
    dueDate: dueDate,
    coverage:
        coverage ??
        WalletRentalPaymentCoverage(
          periodStart: DateTime(2026, 8, 1),
          periodEnd: DateTime(2026, 8, 31),
        ),
    paidAt: paidAt,
    transactionId: 'wallet-transaction-1001',
    canOpenTransaction: true,
    timeline: <WalletPaymentTimelineEvent>[
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.scheduled,
        occurredAt: DateTime(2026, 8, 9),
      ),
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.due,
        occurredAt: dueDate,
      ),
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.paid,
        occurredAt: paidAt,
      ),
    ],
  );
}
