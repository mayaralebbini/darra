import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_transaction_details_models.dart';

typedef WalletTransactionDetailsLoader =
    Future<WalletTransactionDetails> Function(String transactionId);

final walletTransactionDetailsLoaderProvider =
    Provider<WalletTransactionDetailsLoader>((ref) {
      final RentalContractDetailsPaymentsLoader rentalPaymentsLoader = ref
          .watch(rentalContractDetailsPaymentsLoaderProvider);

      final RentalContractDetailsLoader rentalDetailsLoader = ref.watch(
        rentalContractDetailsLoaderProvider,
      );

      return (String transactionId) {
        return _mockLoadWalletTransactionDetails(
          transactionId,
          rentalPaymentsLoader: rentalPaymentsLoader,
          rentalDetailsLoader: rentalDetailsLoader,
        );
      };
    });

final walletTransactionDetailsProvider =
    FutureProvider.family<WalletTransactionDetails, String>((
      ref,
      String transactionId,
    ) async {
      final String normalizedTransactionId = transactionId.trim();

      if (normalizedTransactionId.isEmpty) {
        throw WalletTransactionDetailsFailure.inconsistentResponse();
      }

      final WalletTransactionDetailsLoader loader = ref.watch(
        walletTransactionDetailsLoaderProvider,
      );

      try {
        final WalletTransactionDetails details = await loader(
          normalizedTransactionId,
        );

        _validateTransactionDetails(
          requestedTransactionId: normalizedTransactionId,
          details: details,
        );

        return details;
      } on WalletTransactionDetailsFailure {
        rethrow;
      } catch (_) {
        throw WalletTransactionDetailsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

void _validateTransactionDetails({
  required String requestedTransactionId,
  required WalletTransactionDetails details,
}) {
  if (!details.isConsistent) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  if (details.transaction.transactionId.trim() != requestedTransactionId) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }
}

Future<WalletTransactionDetails> _mockLoadWalletTransactionDetails(
  String transactionId, {
  required RentalContractDetailsPaymentsLoader rentalPaymentsLoader,
  required RentalContractDetailsLoader rentalDetailsLoader,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 220));

  final int? walletIndex = _mockTransactionIndex(transactionId);

  if (walletIndex != null) {
    return WalletTransactionDetails(
      transaction: _mockTransaction(walletIndex),
      currencyCode: 'JOD',
    );
  }

  if (_looksLikeRentalTransactionId(transactionId)) {
    return _loadRentalTransactionDetails(
      transactionId,
      rentalPaymentsLoader: rentalPaymentsLoader,
      rentalDetailsLoader: rentalDetailsLoader,
    );
  }

  throw WalletTransactionDetailsFailure.notFound();
}

bool _looksLikeRentalTransactionId(String transactionId) {
  return transactionId.startsWith('rental-contract-') &&
      transactionId.contains('-transaction-');
}

Future<WalletTransactionDetails> _loadRentalTransactionDetails(
  String transactionId, {
  required RentalContractDetailsPaymentsLoader rentalPaymentsLoader,
  required RentalContractDetailsLoader rentalDetailsLoader,
}) async {
  final _RentalTransactionIdentity? identity = _parseRentalTransactionIdentity(
    transactionId,
  );

  if (identity == null) {
    throw WalletTransactionDetailsFailure.notFound();
  }

  final RentalContractDetailsPayments payments = await rentalPaymentsLoader(
    identity.contractId,
  );

  RentalContractDetailsPaymentRecord? matchedPayment;

  for (final RentalContractDetailsPaymentRecord payment in payments.payments) {
    if (payment.transactionId?.trim() == transactionId) {
      matchedPayment = payment;
      break;
    }
  }

  if (matchedPayment == null) {
    throw WalletTransactionDetailsFailure.notFound();
  }

  if (matchedPayment.sequence != identity.sequence) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  if (matchedPayment.status != RentalContractDetailsPaymentStatus.paid) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  final DateTime? paidAt = matchedPayment.paidAt;

  if (paidAt == null) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  final RentalContractDetails contractDetails = await rentalDetailsLoader(
    identity.contractId,
  );

  if (contractDetails.contractId.trim() != identity.contractId) {
    throw WalletTransactionDetailsFailure.inconsistentResponse();
  }

  final WalletTransactionType type = switch (contractDetails.role) {
    RentalContractRole.landlord => WalletTransactionType.rentalReceived,
    RentalContractRole.tenant => WalletTransactionType.rentalPaid,
  };

  return WalletTransactionDetails(
    transaction: WalletTransactionRecord(
      transactionId: transactionId,
      paymentId: matchedPayment.paymentId,
      type: type,
      status: WalletTransactionStatus.completed,
      title: type.displayLabel,
      sourceObjectId: contractDetails.contractId,
      sourceDisplayName: contractDetails.contractName,
      canOpenSource: true,
      amount: matchedPayment.amount,
      occurredAt: paidAt,
    ),
    currencyCode: 'JOD',
  );
}

_RentalTransactionIdentity? _parseRentalTransactionIdentity(
  String transactionId,
) {
  const String marker = '-transaction-';

  final int markerIndex = transactionId.lastIndexOf(marker);

  if (markerIndex <= 0) {
    return null;
  }

  final String contractId = transactionId.substring(0, markerIndex).trim();

  final String sequencePart = transactionId
      .substring(markerIndex + marker.length)
      .trim();

  if (!contractId.startsWith('rental-contract-')) {
    return null;
  }

  final int? sequence = int.tryParse(sequencePart);

  if (sequence == null || sequence <= 0) {
    return null;
  }

  return _RentalTransactionIdentity(contractId: contractId, sequence: sequence);
}

int? _mockTransactionIndex(String transactionId) {
  const String prefix = 'wallet-transaction-';

  if (!transactionId.startsWith(prefix)) {
    return null;
  }

  final int? numericId = int.tryParse(transactionId.substring(prefix.length));

  if (numericId == null) {
    return null;
  }

  final int index = numericId - 1000;

  if (index < 0 || index >= 36) {
    return null;
  }

  return index;
}

WalletTransactionRecord _mockTransaction(int index) {
  final DateTime now = DateTime.now();

  final WalletTransactionType type =
      WalletTransactionType.values[index % WalletTransactionType.values.length];

  final WalletTransactionStatus status = switch (index % 7) {
    2 => WalletTransactionStatus.pending,
    5 => WalletTransactionStatus.failed,
    _ => WalletTransactionStatus.completed,
  };

  final List<_MockSource> rentalSources = <_MockSource>[
    const _MockSource(
      sourceObjectId: 'rental-contract-001',
      displayName: 'Dabouq Apartment',
    ),
    const _MockSource(
      sourceObjectId: 'rental-contract-002',
      displayName: 'Um Uthaina House',
    ),
    const _MockSource(
      sourceObjectId: 'rental-contract-003',
      displayName: 'Khalda Apartment',
    ),
  ];

  final List<_MockSource> jam3eteSources = <_MockSource>[
    const _MockSource(
      sourceObjectId: 'association-001',
      displayName: 'Family Circle',
    ),
    const _MockSource(
      sourceObjectId: 'association-002',
      displayName: 'Friends Circle',
    ),
    const _MockSource(
      sourceObjectId: 'association-003',
      displayName: 'Team Savings',
    ),
  ];

  final bool isRental = type.module == WalletTransactionModule.rentals;

  final _MockSource source = isRental
      ? rentalSources[index % rentalSources.length]
      : jam3eteSources[index % jam3eteSources.length];

  final bool hasPaymentId = switch (type) {
    WalletTransactionType.rentalReceived ||
    WalletTransactionType.rentalPaid ||
    WalletTransactionType.jam3eteContribution => index % 3 != 1,
    WalletTransactionType.jam3etePayout => false,
  };

  final double amount = switch (type) {
    WalletTransactionType.rentalReceived => 850 + ((index % 4) * 175),
    WalletTransactionType.rentalPaid => 450 + ((index % 3) * 125),
    WalletTransactionType.jam3etePayout => 1000 + ((index % 5) * 250),
    WalletTransactionType.jam3eteContribution => 100 + ((index % 4) * 50),
  }.toDouble();

  return WalletTransactionRecord(
    transactionId: 'wallet-transaction-${1000 + index}',
    paymentId: hasPaymentId ? 'wallet-payment-${2000 + index}' : null,
    type: type,
    status: status,
    title: type.displayLabel,
    sourceObjectId: source.sourceObjectId,
    sourceDisplayName: source.displayName,
    canOpenSource: index % 8 != 7,
    amount: amount,
    occurredAt: now.subtract(Duration(hours: (index * 7) + 2)),
  );
}

class _RentalTransactionIdentity {
  const _RentalTransactionIdentity({
    required this.contractId,
    required this.sequence,
  });

  final String contractId;
  final int sequence;
}

class _MockSource {
  const _MockSource({required this.sourceObjectId, required this.displayName});

  final String sourceObjectId;
  final String displayName;
}
