import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_payment_details_provider.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_transaction_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-10 / MOB-11 authoritative traceability', () {
    test(
      'owned payment preserves one backend transaction identity across MOB-11 and MOB-10',
      () async {
        const String paymentId = 'd1111111-1111-4111-8111-111111111111';
        const String transactionId = 'c1111111-1111-4111-8111-111111111111';
        const String contractId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';

        final WalletPaymentDetails payment = _paymentDetails(
          paymentId: paymentId,
          transactionId: transactionId,
          contractId: contractId,
          canOpenTransaction: true,
        );

        final WalletTransactionDetails transaction = WalletTransactionDetails(
          transaction: WalletTransactionRecord(
            transactionId: transactionId,
            paymentId: paymentId,
            type: WalletTransactionType.rentalPaid,
            status: WalletTransactionStatus.completed,
            title: 'Rental payment',
            sourceObjectId: contractId,
            sourceDisplayName: 'Training Rental',
            canOpenSource: true,
            amount: 450,
            occurredAt: DateTime.utc(2026, 8, 29, 10, 5),
          ),
          currencyCode: 'JOD',
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            walletPaymentDetailsLoaderProvider.overrideWithValue((
              String requestedPaymentId,
            ) async {
              expect(requestedPaymentId, paymentId);
              return payment;
            }),
            walletTransactionDetailsLoaderProvider.overrideWithValue((
              String requestedTransactionId,
            ) async {
              expect(requestedTransactionId, transactionId);
              return transaction;
            }),
          ],
        );
        addTearDown(container.dispose);

        final WalletPaymentDetails loadedPayment = await container.read(
          walletPaymentDetailsProvider(paymentId).future,
        );

        expect(loadedPayment.hasTransactionReference, isTrue);
        expect(loadedPayment.canOpenTransactionDetails, isTrue);

        final WalletTransactionDetails loadedTransaction = await container.read(
          walletTransactionDetailsProvider(transactionId).future,
        );

        expect(loadedTransaction.transaction.transactionId, transactionId);
        expect(loadedTransaction.transaction.paymentId, paymentId);
        expect(loadedTransaction.transaction.amount, loadedPayment.amount);
        expect(
          loadedTransaction.transaction.sourceObjectId,
          loadedPayment.source.objectId,
        );
        expect(loadedTransaction.isConsistent, isTrue);
        expect(loadedPayment.isConsistent, isTrue);
      },
    );

    test(
      'authorized source party keeps payment transaction reference without receiving MOB-10 permission',
      () async {
        const String paymentId = 'd2222222-2222-4222-8222-222222222222';
        const String transactionId = 'c2222222-2222-4222-8222-222222222222';

        final ProviderContainer container = ProviderContainer(
          overrides: [
            walletPaymentDetailsLoaderProvider.overrideWithValue((
              String requestedPaymentId,
            ) async {
              return _paymentDetails(
                paymentId: requestedPaymentId,
                transactionId: transactionId,
                contractId: 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
                canOpenTransaction: false,
              );
            }),
          ],
        );
        addTearDown(container.dispose);

        final WalletPaymentDetails details = await container.read(
          walletPaymentDetailsProvider(paymentId).future,
        );

        expect(details.normalizedTransactionId, transactionId);
        expect(details.hasTransactionReference, isTrue);
        expect(details.canOpenTransaction, isFalse);
        expect(details.canOpenTransactionDetails, isFalse);
        expect(details.isConsistent, isTrue);
      },
    );
  });
}

WalletPaymentDetails _paymentDetails({
  required String paymentId,
  required String transactionId,
  required String contractId,
  required bool canOpenTransaction,
}) {
  final DateTime dueDate = DateTime(2026, 8, 29);
  final DateTime paidAt = DateTime.utc(2026, 8, 29, 10, 5);

  return WalletPaymentDetails(
    paymentId: paymentId,
    paymentNumber: 'RNT-PAY-001',
    source: WalletPaymentSource(
      module: WalletTransactionModule.rentals,
      objectId: contractId,
      displayName: 'Training Rental',
      canOpen: true,
    ),
    amount: 450,
    currencyCode: 'JOD',
    status: WalletPaymentStatus.paid,
    dueDate: dueDate,
    coverage: WalletRentalPaymentCoverage(
      periodStart: DateTime(2026, 8, 1),
      periodEnd: DateTime(2026, 8, 31),
    ),
    paidAt: paidAt,
    transactionId: transactionId,
    canOpenTransaction: canOpenTransaction,
    timeline: <WalletPaymentTimelineEvent>[
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.due,
        occurredAt: DateTime.utc(2026, 8, 29, 9, 55),
      ),
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.processing,
        occurredAt: DateTime.utc(2026, 8, 29, 10),
      ),
      WalletPaymentTimelineEvent(
        status: WalletPaymentStatus.paid,
        occurredAt: paidAt,
      ),
    ],
  );
}
