import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_payment_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transaction_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-11 payment details integration', () {
    test(
      'rental paid payment resolves through MOB-11 and MOB-10 consistently',
      () async {
        const String contractId = 'rental-contract-003';
        const String paymentId = 'rental-contract-003-payment-1';
        const String paymentNumber = 'RNT-1003-P001';
        const String transactionId = 'rental-contract-003-transaction-1';

        final DateTime periodStart = DateTime(2026, 5, 1);
        final DateTime periodEnd = DateTime(2026, 5, 31);
        final DateTime scheduledDate = DateTime(2026, 5, 1);
        final DateTime paidAt = DateTime(2026, 5, 1, 10);

        final RentalContractDetailsPaymentRecord rentalPayment =
            RentalContractDetailsPaymentRecord(
              paymentId: paymentId,
              paymentNumber: paymentNumber,
              sequence: 1,
              periodStart: periodStart,
              periodEnd: periodEnd,
              scheduledDate: scheduledDate,
              amount: 300,
              status: RentalContractDetailsPaymentStatus.paid,
              transactionId: transactionId,
              paidAt: paidAt,
            );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            rentalContractDetailsPaymentsLoaderProvider.overrideWithValue((
              String requestedContractId,
            ) async {
              expect(requestedContractId, contractId);

              return RentalContractDetailsPayments(
                contractId: contractId,
                payments: <RentalContractDetailsPaymentRecord>[rentalPayment],
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        final WalletPaymentDetails paymentDetails = await container.read(
          walletPaymentDetailsProvider(paymentId).future,
        );

        expect(paymentDetails.paymentId, paymentId);
        expect(paymentDetails.paymentNumber, paymentNumber);
        expect(paymentDetails.amount, 300);
        expect(paymentDetails.normalizedCurrencyCode, 'JOD');
        expect(paymentDetails.status, WalletPaymentStatus.paid);

        expect(paymentDetails.dueDate, scheduledDate);
        expect(paymentDetails.paidAt, paidAt);

        expect(paymentDetails.normalizedTransactionId, transactionId);

        expect(paymentDetails.source.module, WalletTransactionModule.rentals);

        expect(paymentDetails.source.objectId, contractId);

        expect(paymentDetails.canOpenSourceDetails, isTrue);

        expect(paymentDetails.canOpenTransactionDetails, isTrue);

        expect(paymentDetails.coverage, isA<WalletRentalPaymentCoverage>());

        final WalletRentalPaymentCoverage coverage =
            paymentDetails.coverage as WalletRentalPaymentCoverage;

        expect(coverage.periodStart, periodStart);
        expect(coverage.periodEnd, periodEnd);

        final transactionDetails = await container.read(
          walletTransactionDetailsProvider(transactionId).future,
        );

        expect(transactionDetails.transaction.transactionId, transactionId);

        expect(transactionDetails.transaction.paymentId, paymentId);

        expect(transactionDetails.transaction.amount, paymentDetails.amount);

        expect(transactionDetails.transaction.sourceObjectId, contractId);

        expect(
          transactionDetails.transaction.sourceDisplayName,
          paymentDetails.source.displayName,
        );

        expect(
          transactionDetails.transaction.status,
          WalletTransactionStatus.completed,
        );

        expect(
          transactionDetails.normalizedCurrencyCode,
          paymentDetails.normalizedCurrencyCode,
        );

        expect(transactionDetails.isConsistent, isTrue);

        expect(paymentDetails.isConsistent, isTrue);
      },
    );

    test(
      'wallet payment keeps its payment and transaction identities aligned',
      () async {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);

        const String paymentId = 'wallet-payment-2000';

        final WalletPaymentDetails paymentDetails = await container.read(
          walletPaymentDetailsProvider(paymentId).future,
        );

        expect(paymentDetails.paymentId, paymentId);

        expect(paymentDetails.canOpenTransactionDetails, isTrue);

        expect(paymentDetails.isConsistent, isTrue);

        final String transactionId = paymentDetails.normalizedTransactionId!;

        final transactionDetails = await container.read(
          walletTransactionDetailsProvider(transactionId).future,
        );

        expect(transactionDetails.transaction.transactionId, transactionId);

        expect(transactionDetails.transaction.paymentId, paymentId);

        expect(transactionDetails.transaction.amount, paymentDetails.amount);

        expect(
          transactionDetails.transaction.sourceObjectId,
          paymentDetails.source.objectId,
        );

        expect(
          transactionDetails.transaction.sourceDisplayName,
          paymentDetails.source.displayName,
        );

        expect(
          transactionDetails.normalizedCurrencyCode,
          paymentDetails.normalizedCurrencyCode,
        );

        expect(transactionDetails.isConsistent, isTrue);
      },
    );
  });
}
