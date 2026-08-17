import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_payment_details_models.dart';
import '../../domain/models/wallet_transaction_details_models.dart';
import 'wallet_transaction_details_provider.dart';

typedef WalletPaymentDetailsLoader =
    Future<WalletPaymentDetails> Function(String paymentId);

final walletPaymentDetailsLoaderProvider = Provider<WalletPaymentDetailsLoader>(
  (ref) {
    final WalletTransactionDetailsLoader transactionLoader = ref.watch(
      walletTransactionDetailsLoaderProvider,
    );

    final RentalContractDetailsPaymentsLoader rentalPaymentsLoader = ref.watch(
      rentalContractDetailsPaymentsLoaderProvider,
    );

    final RentalContractDetailsLoader rentalDetailsLoader = ref.watch(
      rentalContractDetailsLoaderProvider,
    );

    return (String paymentId) {
      return _mockLoadWalletPaymentDetails(
        paymentId,
        transactionLoader: transactionLoader,
        rentalPaymentsLoader: rentalPaymentsLoader,
        rentalDetailsLoader: rentalDetailsLoader,
      );
    };
  },
);

final walletPaymentDetailsProvider =
    FutureProvider.family<WalletPaymentDetails, String>((
      ref,
      String paymentId,
    ) async {
      final String normalizedPaymentId = paymentId.trim();

      if (normalizedPaymentId.isEmpty) {
        throw WalletPaymentDetailsFailure.inconsistentResponse();
      }

      final WalletPaymentDetailsLoader loader = ref.watch(
        walletPaymentDetailsLoaderProvider,
      );

      try {
        final WalletPaymentDetails details = await loader(normalizedPaymentId);

        _validatePaymentDetails(
          requestedPaymentId: normalizedPaymentId,
          details: details,
        );

        return details;
      } on WalletPaymentDetailsFailure {
        rethrow;
      } catch (_) {
        throw WalletPaymentDetailsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

void _validatePaymentDetails({
  required String requestedPaymentId,
  required WalletPaymentDetails details,
}) {
  if (!details.isConsistent) {
    throw WalletPaymentDetailsFailure.inconsistentResponse();
  }

  if (details.normalizedPaymentId != requestedPaymentId) {
    throw WalletPaymentDetailsFailure.inconsistentResponse();
  }
}

Future<WalletPaymentDetails> _mockLoadWalletPaymentDetails(
  String paymentId, {
  required WalletTransactionDetailsLoader transactionLoader,
  required RentalContractDetailsPaymentsLoader rentalPaymentsLoader,
  required RentalContractDetailsLoader rentalDetailsLoader,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 220));

  if (paymentId.startsWith('wallet-payment-')) {
    return _loadWalletBackedPayment(
      paymentId,
      transactionLoader: transactionLoader,
    );
  }

  if (paymentId.startsWith('rental-contract-') &&
      paymentId.contains('-payment-')) {
    return _loadRentalContractPayment(
      paymentId,
      rentalPaymentsLoader: rentalPaymentsLoader,
      rentalDetailsLoader: rentalDetailsLoader,
    );
  }

  throw WalletPaymentDetailsFailure.notFound();
}

Future<WalletPaymentDetails> _loadWalletBackedPayment(
  String paymentId, {
  required WalletTransactionDetailsLoader transactionLoader,
}) async {
  final int? paymentIndex = _walletPaymentIndex(paymentId);

  if (paymentIndex == null) {
    throw WalletPaymentDetailsFailure.notFound();
  }

  final String transactionId = 'wallet-transaction-${1000 + paymentIndex}';

  final WalletTransactionDetails transactionDetails = await transactionLoader(
    transactionId,
  );

  final WalletTransactionRecord transaction = transactionDetails.transaction;

  if (transaction.paymentId?.trim() != paymentId) {
    throw WalletPaymentDetailsFailure.notFound();
  }

  final WalletPaymentStatus status = _walletPaymentStatusFromTransaction(
    transaction.status,
  );

  final DateTime dueDate = _dateOnly(transaction.occurredAt);

  final WalletPaymentCoverage coverage =
      transaction.type.module == WalletTransactionModule.rentals
      ? WalletRentalPaymentCoverage(
          periodStart: _monthStart(dueDate),
          periodEnd: _monthEnd(dueDate),
        )
      : WalletJam3etePaymentCoverage(
          cycleNumber: (paymentIndex % 12) + 1,
          shareNumber: (paymentIndex % 3) + 1,
        );

  final DateTime? paidAt = status == WalletPaymentStatus.paid
      ? transaction.occurredAt
      : null;

  return WalletPaymentDetails(
    paymentId: paymentId,
    paymentNumber: 'PAY-${2000 + paymentIndex}',
    source: WalletPaymentSource(
      module: transaction.type.module,
      objectId: transaction.sourceObjectId,
      displayName: transaction.sourceDisplayName,
      canOpen: transaction.canOpenSource,
    ),
    amount: transaction.amount,
    currencyCode: transactionDetails.currencyCode,
    status: status,
    dueDate: dueDate,
    coverage: coverage,
    paidAt: paidAt,
    transactionId: transaction.transactionId,
    timeline: _buildPaymentTimeline(
      status: status,
      dueDate: dueDate,
      terminalAt: transaction.occurredAt,
      paidAt: paidAt,
    ),
  );
}

int? _walletPaymentIndex(String paymentId) {
  const String prefix = 'wallet-payment-';

  if (!paymentId.startsWith(prefix)) {
    return null;
  }

  final int? numericId = int.tryParse(paymentId.substring(prefix.length));

  if (numericId == null) {
    return null;
  }

  final int index = numericId - 2000;

  if (index < 0 || index >= 36) {
    return null;
  }

  return index;
}

WalletPaymentStatus _walletPaymentStatusFromTransaction(
  WalletTransactionStatus transactionStatus,
) {
  switch (transactionStatus) {
    case WalletTransactionStatus.completed:
      return WalletPaymentStatus.paid;

    case WalletTransactionStatus.pending:
      return WalletPaymentStatus.processing;

    case WalletTransactionStatus.failed:
      return WalletPaymentStatus.failed;
  }
}

Future<WalletPaymentDetails> _loadRentalContractPayment(
  String paymentId, {
  required RentalContractDetailsPaymentsLoader rentalPaymentsLoader,
  required RentalContractDetailsLoader rentalDetailsLoader,
}) async {
  final String? contractId = _rentalContractIdFromPaymentId(paymentId);

  if (contractId == null) {
    throw WalletPaymentDetailsFailure.notFound();
  }

  final RentalContractDetailsPayments payments = await rentalPaymentsLoader(
    contractId,
  );

  RentalContractDetailsPaymentRecord? matchedPayment;

  for (final RentalContractDetailsPaymentRecord payment in payments.payments) {
    if (payment.paymentId.trim() == paymentId) {
      matchedPayment = payment;
      break;
    }
  }

  if (matchedPayment == null) {
    throw WalletPaymentDetailsFailure.notFound();
  }

  final RentalContractDetails contractDetails = await rentalDetailsLoader(
    contractId,
  );

  if (contractDetails.contractId.trim() != contractId) {
    throw WalletPaymentDetailsFailure.inconsistentResponse();
  }

  final WalletPaymentStatus status = _walletPaymentStatusFromRental(
    matchedPayment.status,
  );

  final DateTime? paidAt = matchedPayment.paidAt;

  return WalletPaymentDetails(
    paymentId: matchedPayment.paymentId,
    paymentNumber: matchedPayment.paymentNumber,
    source: WalletPaymentSource(
      module: WalletTransactionModule.rentals,
      objectId: contractDetails.contractId,
      displayName: contractDetails.contractName,
      canOpen: true,
    ),
    amount: matchedPayment.amount,
    currencyCode: 'JOD',
    status: status,
    dueDate: matchedPayment.scheduledDate,
    coverage: WalletRentalPaymentCoverage(
      periodStart: matchedPayment.periodStart,
      periodEnd: matchedPayment.periodEnd,
    ),
    paidAt: paidAt,
    transactionId: matchedPayment.transactionId,
    timeline: _buildPaymentTimeline(
      status: status,
      dueDate: matchedPayment.scheduledDate,
      terminalAt: paidAt ?? matchedPayment.scheduledDate,
      paidAt: paidAt,
    ),
  );
}

String? _rentalContractIdFromPaymentId(String paymentId) {
  const String marker = '-payment-';

  final int markerIndex = paymentId.lastIndexOf(marker);

  if (markerIndex <= 0) {
    return null;
  }

  final String contractId = paymentId.substring(0, markerIndex).trim();
  final String sequencePart = paymentId
      .substring(markerIndex + marker.length)
      .trim();

  if (!contractId.startsWith('rental-contract-')) {
    return null;
  }

  final int? sequence = int.tryParse(sequencePart);

  if (sequence == null || sequence <= 0) {
    return null;
  }

  return contractId;
}

WalletPaymentStatus _walletPaymentStatusFromRental(
  RentalContractDetailsPaymentStatus rentalStatus,
) {
  switch (rentalStatus) {
    case RentalContractDetailsPaymentStatus.scheduled:
      return WalletPaymentStatus.scheduled;

    case RentalContractDetailsPaymentStatus.due:
      return WalletPaymentStatus.due;

    case RentalContractDetailsPaymentStatus.processing:
      return WalletPaymentStatus.processing;

    case RentalContractDetailsPaymentStatus.paid:
      return WalletPaymentStatus.paid;

    case RentalContractDetailsPaymentStatus.failed:
      return WalletPaymentStatus.failed;

    case RentalContractDetailsPaymentStatus.retrying:
      return WalletPaymentStatus.retrying;

    case RentalContractDetailsPaymentStatus.overdue:
      return WalletPaymentStatus.overdue;
  }
}

List<WalletPaymentTimelineEvent> _buildPaymentTimeline({
  required WalletPaymentStatus status,
  required DateTime dueDate,
  required DateTime terminalAt,
  required DateTime? paidAt,
}) {
  final DateTime scheduledAt = dueDate.subtract(const Duration(days: 7));

  final List<WalletPaymentTimelineEvent> events = <WalletPaymentTimelineEvent>[
    WalletPaymentTimelineEvent(
      status: WalletPaymentStatus.scheduled,
      occurredAt: scheduledAt,
    ),
  ];

  if (status == WalletPaymentStatus.scheduled) {
    return List<WalletPaymentTimelineEvent>.unmodifiable(events);
  }

  events.add(
    WalletPaymentTimelineEvent(
      status: WalletPaymentStatus.due,
      occurredAt: dueDate,
    ),
  );

  if (status == WalletPaymentStatus.due) {
    return List<WalletPaymentTimelineEvent>.unmodifiable(events);
  }

  switch (status) {
    case WalletPaymentStatus.processing:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.processing,
          occurredAt: _notBefore(
            terminalAt,
            dueDate.add(const Duration(minutes: 1)),
          ),
        ),
      );

    case WalletPaymentStatus.paid:
      final DateTime effectivePaidAt =
          paidAt ??
          _notBefore(terminalAt, dueDate.add(const Duration(minutes: 1)));

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.paid,
          occurredAt: effectivePaidAt,
        ),
      );

    case WalletPaymentStatus.failed:
      final DateTime failedAt = _notBefore(
        terminalAt,
        dueDate.add(const Duration(minutes: 2)),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.processing,
          occurredAt: failedAt.subtract(const Duration(minutes: 1)),
        ),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.failed,
          occurredAt: failedAt,
        ),
      );

    case WalletPaymentStatus.retrying:
      final DateTime retryingAt = _notBefore(
        terminalAt,
        dueDate.add(const Duration(minutes: 2)),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.failed,
          occurredAt: retryingAt.subtract(const Duration(minutes: 1)),
        ),
      );

      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.retrying,
          occurredAt: retryingAt,
        ),
      );

    case WalletPaymentStatus.overdue:
      events.add(
        WalletPaymentTimelineEvent(
          status: WalletPaymentStatus.overdue,
          occurredAt: _notBefore(
            terminalAt,
            dueDate.add(const Duration(days: 1)),
          ),
        ),
      );

    case WalletPaymentStatus.scheduled:
    case WalletPaymentStatus.due:
      break;
  }

  return List<WalletPaymentTimelineEvent>.unmodifiable(events);
}

DateTime _notBefore(DateTime value, DateTime minimum) {
  if (value.isBefore(minimum)) {
    return minimum;
  }

  return value;
}

DateTime _dateOnly(DateTime value) {
  if (value.isUtc) {
    return DateTime.utc(value.year, value.month, value.day);
  }

  return DateTime(value.year, value.month, value.day);
}

DateTime _monthStart(DateTime value) {
  if (value.isUtc) {
    return DateTime.utc(value.year, value.month, 1);
  }

  return DateTime(value.year, value.month, 1);
}

DateTime _monthEnd(DateTime value) {
  if (value.isUtc) {
    return DateTime.utc(
      value.year,
      value.month + 1,
      1,
    ).subtract(const Duration(days: 1));
  }

  return DateTime(
    value.year,
    value.month + 1,
    1,
  ).subtract(const Duration(days: 1));
}
