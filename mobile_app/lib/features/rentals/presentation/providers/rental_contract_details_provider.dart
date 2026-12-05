import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// -----------------------------------------------------------------------------
// RNT-07 - Contract Details Providers
// -----------------------------------------------------------------------------
//
// RNT-07 is intentionally implemented as three independent read boundaries:
//
// GET /api/rentals/contracts/:contractId
// GET /api/rentals/contracts/:contractId/payments?limit=6
// GET /api/rentals/contracts/:contractId/history
//
// The main contract response is required for the screen.
//
// Payments and History are independent sections. A retryable Payments or
// History failure must not discard an already-authorized Contract Details
// response.
//
// Authentication / authorization / not-found failures remain protected-data
// failures and the screen must not keep exposing protected contract data.
//
// The temporary mock implementation below consumes the current Rental Home
// snapshot only to keep the training client coherent across RNT-01 / RNT-05 /
// RNT-06.
//
// This is NOT the permanent source of truth.
//
// Once NestJS + Dio is integrated, the three loader providers below are
// replaced by repository calls and the backend response becomes the only
// authoritative source.
// -----------------------------------------------------------------------------

typedef RentalContractDetailsLoader =
    Future<RentalContractDetails> Function(String contractId);

typedef RentalContractDetailsPaymentsLoader =
    Future<RentalContractDetailsPayments> Function(String contractId);

typedef RentalContractDetailsHistoryLoader =
    Future<RentalContractDetailsHistory> Function(String contractId);

// -----------------------------------------------------------------------------
// Repository-backed loader boundaries
// -----------------------------------------------------------------------------

final rentalContractDetailsLoaderProvider =
    Provider<RentalContractDetailsLoader>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.getContractDetails;
    });

final rentalContractDetailsPaymentsLoaderProvider =
    Provider<RentalContractDetailsPaymentsLoader>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.getContractPayments;
    });

final rentalContractDetailsHistoryLoaderProvider =
    Provider<RentalContractDetailsHistoryLoader>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.getContractHistory;
    });

// -----------------------------------------------------------------------------
// Main Contract Details
// -----------------------------------------------------------------------------

final rentalContractDetailsProvider = FutureProvider.autoDispose
    .family<RentalContractDetails, String>((ref, contractId) async {
      final String normalizedContractId = contractId.trim();

      if (normalizedContractId.isEmpty) {
        throw RentalContractDetailsFailure.notFound();
      }

      final RentalContractDetailsLoader loader = ref.watch(
        rentalContractDetailsLoaderProvider,
      );

      try {
        final RentalContractDetails details = await loader(
          normalizedContractId,
        );

        _validateContractDetails(
          requestedContractId: normalizedContractId,
          details: details,
        );

        return details;
      } on RentalContractDetailsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapContractDetailsApiFailure(error);
      } on FormatException {
        throw RentalContractDetailsFailure.inconsistentResponse();
      } catch (_) {
        throw RentalContractDetailsFailure.unexpected();
      }
    }, retry: (int retryCount, Object error) => null);

// -----------------------------------------------------------------------------
// Latest Six Payment Records
// -----------------------------------------------------------------------------

final rentalContractDetailsPaymentsProvider = FutureProvider.autoDispose
    .family<RentalContractDetailsPayments, String>((ref, contractId) async {
      final String normalizedContractId = contractId.trim();

      if (normalizedContractId.isEmpty) {
        throw RentalContractDetailsFailure.notFound();
      }

      final RentalContractDetailsPaymentsLoader loader = ref.watch(
        rentalContractDetailsPaymentsLoaderProvider,
      );

      try {
        final RentalContractDetailsPayments payments = await loader(
          normalizedContractId,
        );

        _validateLatestPayments(
          requestedContractId: normalizedContractId,
          payments: payments,
        );

        return payments;
      } on RentalContractDetailsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapContractDetailsApiFailure(error);
      } on FormatException {
        throw RentalContractDetailsFailure.inconsistentResponse();
      } catch (_) {
        throw RentalContractDetailsFailure.unexpected();
      }
    }, retry: (int retryCount, Object error) => null);

// -----------------------------------------------------------------------------
// Contract History
// -----------------------------------------------------------------------------

final rentalContractDetailsHistoryProvider = FutureProvider.autoDispose
    .family<RentalContractDetailsHistory, String>((ref, contractId) async {
      final String normalizedContractId = contractId.trim();

      if (normalizedContractId.isEmpty) {
        throw RentalContractDetailsFailure.notFound();
      }

      final RentalContractDetailsHistoryLoader loader = ref.watch(
        rentalContractDetailsHistoryLoaderProvider,
      );

      try {
        final RentalContractDetailsHistory history = await loader(
          normalizedContractId,
        );

        _validateContractHistory(
          requestedContractId: normalizedContractId,
          history: history,
        );

        return history;
      } on RentalContractDetailsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapContractDetailsApiFailure(error);
      } on FormatException {
        throw RentalContractDetailsFailure.inconsistentResponse();
      } catch (_) {
        throw RentalContractDetailsFailure.unexpected();
      }
    }, retry: (int retryCount, Object error) => null);

// -----------------------------------------------------------------------------
// Main Contract Validation
// -----------------------------------------------------------------------------

void _validateContractDetails({
  required String requestedContractId,
  required RentalContractDetails details,
}) {
  if (details.contractId.trim() != requestedContractId.trim()) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  if (details.contractId.trim().isEmpty ||
      details.displayId.trim().isEmpty ||
      details.contractName.trim().isEmpty ||
      details.revisionNumber <= 0) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  if (!details.landlord.hasValidIdentity) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  final RentalContractDetailsParty? tenant = details.tenant;

  if (tenant != null && !tenant.hasValidIdentity) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // An authenticated tenant can only be a contract party after a tenant
  // relationship exists.
  if (details.role == RentalContractRole.tenant && tenant == null) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  if (!rentalEndDateIsValid(
    details.payment?.pricingUnit ?? RentalPricingUnit.month,
    details.startDate,
    details.endDate,
  )) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  _validateProperty(details.property);

  final RentalContractDetailsPaymentConfiguration? payment = details.payment;

  if (payment != null) {
    _validatePaymentConfiguration(
      payment: payment,
      contractStartDate: details.startDate,
      contractEndDate: details.endDate,
    );
  }

  final RentalContractDetailsTerminationSummary? termination =
      details.termination;

  if (termination != null) {
    if (termination.requestId.trim().isEmpty ||
        termination.status.trim().isEmpty) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  }

  // Contract editing belongs to the landlord side.
  if (details.permissions.canEdit &&
      details.role != RentalContractRole.landlord) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // A new termination request cannot be offered while a pending request
  // already exists.
  if (details.hasPendingTermination &&
      details.permissions.canRequestTermination) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // Review Termination only makes sense when a pending request exists.
  if (details.permissions.canReviewTermination &&
      !details.hasPendingTermination) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // The requester must never review their own pending request.
  if (details.isCurrentUserTerminationRequester &&
      details.permissions.canReviewTermination) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // Terminated and expired records are historical read-only records.
  if (details.isHistoricalReadOnly && details.permissions.hasAnyAction) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }
}

void _validateProperty(RentalContractDetailsProperty property) {
  if (property.name.trim().isEmpty ||
      property.governorate.trim().isEmpty ||
      property.cityArea.trim().isEmpty ||
      property.detailedAddress.trim().isEmpty ||
      !rentalPropertyColumnsAreConsistent(
        asset: property.asset,
        rooms: property.rooms,
        bathrooms: property.bathrooms,
        approximateAreaSqM: property.approximateAreaSqM,
        minimumRooms: 1,
      )) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }
}

void _validatePaymentConfiguration({
  required RentalContractDetailsPaymentConfiguration payment,
  required DateTime contractStartDate,
  required DateTime contractEndDate,
}) {
  if (payment.monthlyRent <= 0 || payment.scheduledPaymentAmount <= 0) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  final RentalPaymentFrequency? frequency = payment.paymentFrequency;

  if (payment.pricingUnit == RentalPricingUnit.month) {
    if (frequency == null ||
        !_sameMoney(
          payment.scheduledPaymentAmount,
          payment.monthlyRent * frequency.months,
        )) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  }

  final RentalContractDetailsUpfront upfront = payment.upfront;

  if (upfront.amount < 0 ||
      upfront.fullMonthsCovered < 0 ||
      upfront.remainderAmount < 0) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  if (!upfront.received) {
    if (!_sameMoney(upfront.amount, 0) ||
        upfront.fullMonthsCovered != 0 ||
        !_sameMoney(upfront.remainderAmount, 0)) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  } else if (upfront.amount <= 0) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  final DateTime? firstDeductionDate = upfront.firstDeductionDate;

  if (firstDeductionDate != null) {
    if (_dateOnly(firstDeductionDate).isBefore(_dateOnly(contractStartDate)) ||
        _dateOnly(firstDeductionDate).isAfter(_dateOnly(contractEndDate))) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  }

  final Set<int> sequences = <int>{};

  for (final RentalContractDetailsScheduleItem item in payment.schedule) {
    if (item.sequence <= 0 ||
        !sequences.add(item.sequence) ||
        item.status.trim().isEmpty ||
        item.amount <= 0 ||
        item.periodEnd.isBefore(item.periodStart)) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    if (_dateOnly(item.periodStart).isBefore(_dateOnly(contractStartDate)) ||
        _dateOnly(item.periodEnd).isAfter(_dateOnly(contractEndDate))) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  }

  if (!rentalScheduleAmountsAreConsistent(
    unit: payment.pricingUnit,
    regularAmount: payment.scheduledPaymentAmount,
    amounts: payment.schedule
        .map((RentalContractDetailsScheduleItem item) => item.amount)
        .toList(growable: false),
  )) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }
}

// -----------------------------------------------------------------------------
// Latest Payments Validation
// -----------------------------------------------------------------------------

void _validateLatestPayments({
  required String requestedContractId,
  required RentalContractDetailsPayments payments,
}) {
  if (payments.contractId.trim() != requestedContractId.trim()) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  // The approved initial RNT-07 contract explicitly requests limit=6.
  if (payments.payments.length > 6) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  final Set<String> paymentIds = <String>{};
  DateTime? previousScheduledDate;

  for (final RentalContractDetailsPaymentRecord payment in payments.payments) {
    if (payment.paymentId.trim().isEmpty ||
        payment.paymentNumber.trim().isEmpty ||
        !paymentIds.add(payment.paymentId.trim()) ||
        payment.sequence <= 0 ||
        payment.amount <= 0 ||
        payment.periodEnd.isBefore(payment.periodStart)) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    final String? transactionId = payment.transactionId;

    if (transactionId != null && transactionId.trim().isEmpty) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    final DateTime? paidAt = payment.paidAt;

    if (paidAt != null &&
        payment.status != RentalContractDetailsPaymentStatus.paid) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    // API contract: newest first.
    if (previousScheduledDate != null &&
        payment.scheduledDate.isAfter(previousScheduledDate)) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    previousScheduledDate = payment.scheduledDate;
  }
}

// -----------------------------------------------------------------------------
// History Validation
// -----------------------------------------------------------------------------

void _validateContractHistory({
  required String requestedContractId,
  required RentalContractDetailsHistory history,
}) {
  if (history.contractId.trim() != requestedContractId.trim()) {
    throw RentalContractDetailsFailure.inconsistentResponse();
  }

  for (final RentalContractDetailsHistoryItem item in history.items) {
    if (item.title.trim().isEmpty || item.description.trim().isEmpty) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    final int? revisionNumber = item.revisionNumber;

    if (revisionNumber != null && revisionNumber <= 0) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
  }
}

RentalContractDetailsFailure _mapContractDetailsApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return RentalContractDetailsFailure.authenticationRequired();

    case 'RENTAL_CONTRACT_FORBIDDEN':
      return RentalContractDetailsFailure.permissionDenied();

    case 'RENTAL_CONTRACT_NOT_FOUND':
      return RentalContractDetailsFailure.notFound();

    case 'RENTAL_CONTRACT_UNAVAILABLE':
      return RentalContractDetailsFailure.unavailable();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      RentalContractDetailsFailure.authenticationRequired(),

    ApiFailureType.forbidden => RentalContractDetailsFailure.permissionDenied(),

    ApiFailureType.notFound => RentalContractDetailsFailure.notFound(),

    ApiFailureType.network ||
    ApiFailureType.timeout => RentalContractDetailsFailure.network(),

    ApiFailureType.server => RentalContractDetailsFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => RentalContractDetailsFailure.unavailable(),

    ApiFailureType.invalidResponse || ApiFailureType.badResponse =>
      RentalContractDetailsFailure.inconsistentResponse(),

    _ => RentalContractDetailsFailure.unexpected(),
  };
}

bool _sameMoney(double left, double right) {
  return (left - right).abs() <= 0.000001;
}

DateTime _dateOnly(DateTime value) {
  if (value.isUtc) {
    return DateTime.utc(value.year, value.month, value.day);
  }

  return DateTime(value.year, value.month, value.day);
}
