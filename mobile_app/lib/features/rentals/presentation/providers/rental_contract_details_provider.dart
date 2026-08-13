import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_types.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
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
// Temporary mock-store wiring
// -----------------------------------------------------------------------------

final _rentalContractDetailsMockStoreProvider =
    Provider<_RentalContractDetailsMockStore>((ref) {
      final RentalHomeData? synchronizedHome = ref.watch(
        rentalHomeStoreProvider,
      );

      final RentalHomeData sourceHome =
          synchronizedHome ?? RentalMockCatalog.homeData(DateTime.now());

      return _RentalContractDetailsMockStore(
        homeData: sourceHome,
        now: DateTime.now(),
      );
    });

// -----------------------------------------------------------------------------
// Replaceable loader boundaries
// -----------------------------------------------------------------------------

final rentalContractDetailsLoaderProvider =
    Provider<RentalContractDetailsLoader>((ref) {
      final _RentalContractDetailsMockStore store = ref.watch(
        _rentalContractDetailsMockStoreProvider,
      );

      return store.loadDetails;
    });

final rentalContractDetailsPaymentsLoaderProvider =
    Provider<RentalContractDetailsPaymentsLoader>((ref) {
      final _RentalContractDetailsMockStore store = ref.watch(
        _rentalContractDetailsMockStoreProvider,
      );

      return store.loadPayments;
    });

final rentalContractDetailsHistoryLoaderProvider =
    Provider<RentalContractDetailsHistoryLoader>((ref) {
      final _RentalContractDetailsMockStore store = ref.watch(
        _rentalContractDetailsMockStoreProvider,
      );

      return store.loadHistory;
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

  if (!details.endDate.isAfter(details.startDate)) {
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
      property.rooms <= 0 ||
      property.bathrooms <= 0 ||
      property.approximateAreaSqM <= 0) {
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

  final double expectedScheduledPayment =
      payment.monthlyRent * payment.paymentFrequency.months;

  if (!_sameMoney(payment.scheduledPaymentAmount, expectedScheduledPayment)) {
    throw RentalContractDetailsFailure.inconsistentResponse();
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

    if (!_sameMoney(item.amount, payment.scheduledPaymentAmount)) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }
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

// -----------------------------------------------------------------------------
// Temporary RNT-07 simulated backend store
// -----------------------------------------------------------------------------

class _RentalContractDetailsMockStore {
  const _RentalContractDetailsMockStore({
    required this.homeData,
    required this.now,
  });

  final RentalHomeData homeData;
  final DateTime now;

  Future<RentalContractDetails> loadDetails(String contractId) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    final RentalContractSummary summary = _requireContract(contractId);

    return _buildDetails(summary);
  }

  Future<RentalContractDetailsPayments> loadPayments(String contractId) async {
    await Future<void>.delayed(const Duration(milliseconds: 380));

    final RentalContractSummary summary = _requireContract(contractId);

    final RentalContractDetails details = _buildDetails(summary);
    final RentalContractDetailsPaymentConfiguration? payment = details.payment;

    if (payment == null || payment.schedule.isEmpty) {
      return RentalContractDetailsPayments(
        contractId: summary.contractId,
        payments: const <RentalContractDetailsPaymentRecord>[],
      );
    }

    // Temporary simulated backend response.
    //
    // We intentionally return the latest six persisted schedule/payment
    // records newest-first. This is not "the last six calendar months".
    final List<RentalContractDetailsScheduleItem> newestSchedule = payment
        .schedule
        .reversed
        .take(6)
        .toList(growable: false);

    final List<RentalContractDetailsPaymentRecord> records = newestSchedule
        .map((RentalContractDetailsScheduleItem item) {
          final RentalContractDetailsPaymentStatus status = _mockPaymentStatus(
            contractStatus: summary.status,
            scheduledDate: item.scheduledDate,
          );

          return RentalContractDetailsPaymentRecord(
            paymentId: '${summary.contractId}-payment-${item.sequence}',
            paymentNumber:
                '${summary.displayId}-P${item.sequence.toString().padLeft(3, '0')}',
            sequence: item.sequence,
            periodStart: item.periodStart,
            periodEnd: item.periodEnd,
            scheduledDate: item.scheduledDate,
            amount: item.amount,
            status: status,
            transactionId: status == RentalContractDetailsPaymentStatus.paid
                ? '${summary.contractId}-transaction-${item.sequence}'
                : null,
            paidAt: status == RentalContractDetailsPaymentStatus.paid
                ? item.scheduledDate.add(const Duration(hours: 10))
                : null,
          );
        })
        .toList(growable: false);

    return RentalContractDetailsPayments(
      contractId: summary.contractId,
      payments: List<RentalContractDetailsPaymentRecord>.unmodifiable(records),
    );
  }

  Future<RentalContractDetailsHistory> loadHistory(String contractId) async {
    await Future<void>.delayed(const Duration(milliseconds: 360));

    final RentalContractSummary summary = _requireContract(contractId);
    final RentalContractDetails details = _buildDetails(summary);

    final List<RentalContractDetailsHistoryItem> items =
        <RentalContractDetailsHistoryItem>[
          RentalContractDetailsHistoryItem(
            kind: RentalContractDetailsHistoryKind.contractCreated,
            title: 'Contract Created',
            description: 'The simulated rental contract was created in DARRA.',
            occurredAt: now.subtract(const Duration(days: 30)),
            revisionNumber: 1,
          ),
        ];

    if (details.tenant != null) {
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.tenantLink,
          title: 'Tenant Linked',
          description: 'The landlord approved the linked tenant account.',
          occurredAt: now.subtract(const Duration(days: 20)),
          revisionNumber: 1,
        ),
      );
    }

    if (details.revisionNumber > 1) {
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.revision,
          title: 'Contract Revision ${details.revisionNumber}',
          description:
              'A newer simulated contract revision became authoritative.',
          occurredAt: now.subtract(const Duration(days: 10)),
          revisionNumber: details.revisionNumber,
        ),
      );
    }

    _appendLifecycleHistory(items: items, details: details, now: now);

    items.sort((
      RentalContractDetailsHistoryItem a,
      RentalContractDetailsHistoryItem b,
    ) {
      return b.occurredAt.compareTo(a.occurredAt);
    });

    return RentalContractDetailsHistory(
      contractId: summary.contractId,
      items: List<RentalContractDetailsHistoryItem>.unmodifiable(items),
    );
  }

  RentalContractSummary _requireContract(String contractId) {
    final String normalizedContractId = contractId.trim();

    for (final RentalContractSummary contract in homeData.contracts) {
      if (contract.contractId.trim() == normalizedContractId) {
        return contract;
      }
    }

    throw RentalContractDetailsFailure.notFound();
  }

  RentalContractDetails _buildDetails(RentalContractSummary summary) {
    final RentalPaymentFrequency? frequency = RentalPaymentFrequency.fromMonths(
      summary.paymentFrequencyMonths,
    );

    if (frequency == null) {
      throw RentalContractDetailsFailure.inconsistentResponse();
    }

    final RentalContractDetailsParty landlord = _mockLandlord(summary);

    final RentalContractDetailsParty? tenant = _mockTenant(summary);

    final RentalContractDetailsPaymentConfiguration? payment =
        _statusSupportsPersistedPaymentData(summary.status)
        ? _buildPaymentConfiguration(summary: summary, frequency: frequency)
        : null;

    final RentalContractDetailsTerminationSummary? termination =
        _buildTermination(summary);

    final RentalContractDetailsPermissions permissions =
        summary.status == RentalContractStatus.terminated ||
            summary.status == RentalContractStatus.expired
        ? const RentalContractDetailsPermissions.readOnly()
        : RentalContractDetailsPermissions(
            canEdit: summary.permissions.canEdit,
            canRequestTermination:
                summary.permissions.canRequestTermination &&
                termination?.isPending != true,
            canReviewTermination: summary.permissions.canReviewTermination,
          );

    return RentalContractDetails(
      contractId: summary.contractId,
      displayId: summary.displayId,
      contractName: summary.contractName,
      role: summary.role,
      status: summary.status,
      revisionNumber: _mockRevisionNumber(summary),
      landlord: landlord,
      tenant: tenant,
      property: _mockProperty(summary),
      startDate: summary.startDate,
      endDate: summary.endDate,
      description: _mockContractDescription(summary),
      terms: _mockTerms(summary),
      notes: _mockNotes(summary),
      payment: payment,
      termination: termination,
      permissions: permissions,
    );
  }

  RentalContractDetailsPaymentConfiguration _buildPaymentConfiguration({
    required RentalContractSummary summary,
    required RentalPaymentFrequency frequency,
  }) {
    final double scheduledPaymentAmount =
        summary.monthlyRent * frequency.months;

    final RentalContractDetailsUpfront upfront = _mockUpfront(summary);

    final DateTime firstScheduleDate =
        upfront.firstDeductionDate ?? summary.startDate;

    final List<RentalContractDetailsScheduleItem> schedule =
        _buildAuthoritativeMockSchedule(
          contractStartDate: summary.startDate,
          contractEndDate: summary.endDate,
          firstScheduleDate: firstScheduleDate,
          frequencyMonths: frequency.months,
          scheduledPaymentAmount: scheduledPaymentAmount,
        );

    return RentalContractDetailsPaymentConfiguration(
      monthlyRent: summary.monthlyRent,
      paymentFrequency: frequency,
      scheduledPaymentAmount: scheduledPaymentAmount,
      upfront: upfront,
      schedule: schedule,
    );
  }

  RentalContractDetailsUpfront _mockUpfront(RentalContractSummary summary) {
    // Keep RNT-06's approved mock behavior for rental-contract-002:
    // no upfront amount; first deduction begins on the contract start date.
    if (summary.contractId == 'rental-contract-002') {
      return RentalContractDetailsUpfront(
        received: false,
        amount: 0,
        fullMonthsCovered: 0,
        remainderAmount: 0,
        firstDeductionDate: summary.startDate,
      );
    }

    // Preserve the existing RNT-02/RNT-03/RNT-04 training example for
    // rental-contract-001: exact two-month upfront coverage.
    //
    // The mock intentionally uses an exact multiple. It does not implement
    // the still-unresolved non-zero remainder business rule.
    if (summary.contractId == 'rental-contract-001') {
      return RentalContractDetailsUpfront(
        received: true,
        amount: summary.monthlyRent * 2,
        fullMonthsCovered: 2,
        remainderAmount: 0,
        firstDeductionDate: _addCalendarMonths(summary.startDate, 2),
      );
    }

    return RentalContractDetailsUpfront(
      received: false,
      amount: 0,
      fullMonthsCovered: 0,
      remainderAmount: 0,
      firstDeductionDate: summary.startDate,
    );
  }

  RentalContractDetailsTerminationSummary? _buildTermination(
    RentalContractSummary summary,
  ) {
    switch (summary.status) {
      case RentalContractStatus.terminationRequested:
        final RentalContractRole requestedByRole =
            summary.permissions.canReviewTermination
            ? _oppositeRole(summary.role)
            : summary.role;

        return RentalContractDetailsTerminationSummary(
          requestId: summary.contractId == 'rental-contract-004'
              ? 'rental-termination-request-001'
              : '${summary.contractId}-termination-request',
          status: 'PENDING',
          requestedAt: now.subtract(const Duration(days: 1)),
          requestedByRole: requestedByRole,
        );

      case RentalContractStatus.terminationRejected:
        return RentalContractDetailsTerminationSummary(
          requestId: '${summary.contractId}-termination-request',
          status: 'REJECTED',
          requestedAt: now.subtract(const Duration(days: 3)),
          requestedByRole: _oppositeRole(summary.role),
        );

      case RentalContractStatus.terminated:
        return RentalContractDetailsTerminationSummary(
          requestId: '${summary.contractId}-termination-request',
          status: 'APPROVED',
          requestedAt: now.subtract(const Duration(days: 5)),
          requestedByRole: _oppositeRole(summary.role),
        );

      case RentalContractStatus.draft:
      case RentalContractStatus.waitingForTenantVerification:
      case RentalContractStatus.tenantVerificationRejected:
      case RentalContractStatus.waitingForTenantReview:
      case RentalContractStatus.returnedWithNotes:
      case RentalContractStatus.approved:
      case RentalContractStatus.readyToStart:
      case RentalContractStatus.active:
      case RentalContractStatus.expired:
      case RentalContractStatus.cancelled:
        return null;
    }
  }

  RentalContractDetailsPaymentStatus _mockPaymentStatus({
    required RentalContractStatus contractStatus,
    required DateTime scheduledDate,
  }) {
    final DateTime normalizedScheduledDate = _dateOnly(scheduledDate);
    final DateTime normalizedNow = _dateOnly(now);

    final bool supportsPaymentProgress =
        contractStatus == RentalContractStatus.active ||
        contractStatus == RentalContractStatus.terminationRequested ||
        contractStatus == RentalContractStatus.terminationRejected ||
        contractStatus == RentalContractStatus.expired ||
        contractStatus == RentalContractStatus.terminated;

    if (!supportsPaymentProgress) {
      return RentalContractDetailsPaymentStatus.scheduled;
    }

    if (normalizedScheduledDate.isAtSameMomentAs(normalizedNow)) {
      return RentalContractDetailsPaymentStatus.due;
    }

    if (normalizedScheduledDate.isBefore(normalizedNow)) {
      return RentalContractDetailsPaymentStatus.paid;
    }

    return RentalContractDetailsPaymentStatus.scheduled;
  }
}

// -----------------------------------------------------------------------------
// Temporary mock fixture helpers
// -----------------------------------------------------------------------------

RentalContractDetailsParty _mockLandlord(RentalContractSummary summary) {
  if (summary.role == RentalContractRole.landlord) {
    return const RentalContractDetailsParty(
      userId: 'user-landlord-current',
      fullName: 'Demo Landlord',
    );
  }

  final String landlordName = summary.otherPartyName?.trim().isNotEmpty ?? false
      ? summary.otherPartyName!.trim()
      : summary.contractId == 'rental-contract-002'
      ? 'Lina Haddad'
      : 'Demo Landlord';

  return RentalContractDetailsParty(
    userId: summary.contractId == 'rental-contract-002'
        ? 'user-landlord-002'
        : 'user-landlord-linked',
    fullName: landlordName,
  );
}

RentalContractDetailsParty? _mockTenant(RentalContractSummary summary) {
  if (summary.role == RentalContractRole.tenant) {
    return const RentalContractDetailsParty(
      userId: 'user-tenant-current',
      fullName: 'Demo Tenant',
    );
  }

  final String? linkedTenantName = summary.otherPartyName;

  if (linkedTenantName == null || linkedTenantName.trim().isEmpty) {
    return null;
  }

  return RentalContractDetailsParty(
    userId: 'user-tenant-linked',
    fullName: linkedTenantName.trim(),
  );
}

RentalContractDetailsProperty _mockProperty(RentalContractSummary summary) {
  switch (summary.contractId) {
    case 'rental-contract-001':
      return RentalContractDetailsProperty(
        name: summary.propertyName,
        type: RentalPropertyType.apartment,
        governorate: 'Amman',
        cityArea: 'Khalda',
        detailedAddress: 'Training address only',
        buildingNumber: '12',
        floorNumber: '3',
        unitNumber: '12',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 130,
        furnished: false,
        description:
            'Synthetic property used only for the DARRA training project.',
      );

    case 'rental-contract-002':
      return RentalContractDetailsProperty(
        name: summary.propertyName,
        type: RentalPropertyType.house,
        governorate: 'Amman',
        cityArea: 'Dabouq',
        detailedAddress: 'Training address in Dabouq',
        buildingNumber: '24',
        floorNumber: '1',
        unitNumber: 'A',
        rooms: 4,
        bathrooms: 3,
        approximateAreaSqM: 220,
        furnished: false,
        description:
            'Synthetic residential property used only for DARRA training.',
      );

    case 'rental-contract-004':
      return RentalContractDetailsProperty(
        name: summary.propertyName,
        type: RentalPropertyType.studio,
        governorate: 'Amman',
        cityArea: 'Shmeisani',
        detailedAddress: 'Training address in Shmeisani',
        buildingNumber: '8',
        floorNumber: '4',
        unitNumber: '4B',
        rooms: 1,
        bathrooms: 1,
        approximateAreaSqM: 70,
        furnished: true,
        description: 'Synthetic studio property used only for DARRA training.',
      );

    default:
      return RentalContractDetailsProperty(
        name: summary.propertyName,
        type: RentalPropertyType.apartment,
        governorate: 'Amman',
        cityArea: 'Jubeiha',
        detailedAddress: 'Training address in Jubeiha',
        buildingNumber: '18',
        floorNumber: '2',
        unitNumber: '6',
        rooms: 3,
        bathrooms: 2,
        approximateAreaSqM: 145,
        furnished: false,
        description:
            'Synthetic apartment property used only for DARRA training.',
      );
  }
}

String _mockContractDescription(RentalContractSummary summary) {
  if (summary.contractId == 'rental-contract-002') {
    return 'Synthetic rental contract used for the DARRA training project.';
  }

  return 'Simulated rental contract used only for DARRA training.';
}

String _mockTerms(RentalContractSummary summary) {
  if (summary.contractId == 'rental-contract-002') {
    return 'Simulated rent follows the authoritative payment schedule '
        'shown in DARRA.';
  }

  return 'Rent follows the simulated schedule shown in DARRA.';
}

String? _mockNotes(RentalContractSummary summary) {
  if (summary.contractId == 'rental-contract-002') {
    return 'This revision was updated after the tenant feedback on the '
        'previous review.';
  }

  return null;
}

int _mockRevisionNumber(RentalContractSummary summary) {
  if (summary.contractId == 'rental-contract-002' ||
      summary.status == RentalContractStatus.active ||
      summary.status == RentalContractStatus.terminationRequested ||
      summary.status == RentalContractStatus.terminationRejected ||
      summary.status == RentalContractStatus.terminated ||
      summary.status == RentalContractStatus.expired) {
    return 2;
  }

  return 1;
}

bool _statusSupportsPersistedPaymentData(RentalContractStatus status) {
  return switch (status) {
    RentalContractStatus.approved ||
    RentalContractStatus.readyToStart ||
    RentalContractStatus.active ||
    RentalContractStatus.expired ||
    RentalContractStatus.terminationRequested ||
    RentalContractStatus.terminationRejected ||
    RentalContractStatus.terminated => true,

    RentalContractStatus.draft ||
    RentalContractStatus.waitingForTenantVerification ||
    RentalContractStatus.tenantVerificationRejected ||
    RentalContractStatus.waitingForTenantReview ||
    RentalContractStatus.returnedWithNotes ||
    RentalContractStatus.cancelled => false,
  };
}

RentalContractRole _oppositeRole(RentalContractRole role) {
  return switch (role) {
    RentalContractRole.landlord => RentalContractRole.tenant,
    RentalContractRole.tenant => RentalContractRole.landlord,
  };
}

// -----------------------------------------------------------------------------
// Authoritative mock schedule
// -----------------------------------------------------------------------------
//
// This helper exists only inside the temporary simulated backend fixture.
//
// The Flutter UI and RNT-07 provider do not calculate a persisted schedule.
// The real Dio loader will consume the schedule returned by NestJS.
//
// The helper also refuses to invent a shortened final payment period. If the
// remaining contract period cannot fit a complete configured frequency block,
// the mock stops instead of creating a partial-period payment rule.
// -----------------------------------------------------------------------------

List<RentalContractDetailsScheduleItem> _buildAuthoritativeMockSchedule({
  required DateTime contractStartDate,
  required DateTime contractEndDate,
  required DateTime firstScheduleDate,
  required int frequencyMonths,
  required double scheduledPaymentAmount,
}) {
  final List<RentalContractDetailsScheduleItem> items =
      <RentalContractDetailsScheduleItem>[];

  DateTime periodStart = _dateOnly(firstScheduleDate);

  final DateTime normalizedContractStart = _dateOnly(contractStartDate);
  final DateTime normalizedContractEnd = _dateOnly(contractEndDate);

  if (periodStart.isBefore(normalizedContractStart) ||
      periodStart.isAfter(normalizedContractEnd)) {
    return const <RentalContractDetailsScheduleItem>[];
  }

  int sequence = 1;

  while (!periodStart.isAfter(normalizedContractEnd) && sequence <= 120) {
    final DateTime nextPeriodStart = _addCalendarMonths(
      periodStart,
      frequencyMonths,
    );

    final DateTime periodEnd = nextPeriodStart.subtract(
      const Duration(days: 1),
    );

    // Do not invent a shortened final payment period.
    if (periodEnd.isAfter(normalizedContractEnd)) {
      break;
    }

    items.add(
      RentalContractDetailsScheduleItem(
        sequence: sequence,
        periodStart: periodStart,
        periodEnd: periodEnd,
        scheduledDate: periodStart,
        amount: scheduledPaymentAmount,
        status: 'SCHEDULED',
      ),
    );

    periodStart = nextPeriodStart;
    sequence += 1;
  }

  return List<RentalContractDetailsScheduleItem>.unmodifiable(items);
}

// -----------------------------------------------------------------------------
// History fixture helpers
// -----------------------------------------------------------------------------

void _appendLifecycleHistory({
  required List<RentalContractDetailsHistoryItem> items,
  required RentalContractDetails details,
  required DateTime now,
}) {
  switch (details.status) {
    case RentalContractStatus.draft:
      return;

    case RentalContractStatus.waitingForTenantVerification:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.statusChange,
          title: 'Waiting for Tenant Verification',
          description:
              'The contract is waiting for landlord verification '
              'of the intended tenant account.',
          occurredAt: now.subtract(const Duration(days: 7)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.tenantVerificationRejected:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.tenantLink,
          title: 'Tenant Verification Rejected',
          description:
              'The landlord rejected the submitted tenant-link request.',
          occurredAt: now.subtract(const Duration(days: 6)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.waitingForTenantReview:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.tenantReview,
          title: 'Waiting for Tenant Review',
          description:
              'The linked tenant can review the current contract revision.',
          occurredAt: now.subtract(const Duration(days: 5)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.returnedWithNotes:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.tenantReview,
          title: 'Returned With Notes',
          description:
              'The tenant returned the current revision to the landlord.',
          occurredAt: now.subtract(const Duration(days: 4)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.approved:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.tenantReview,
          title: 'Contract Approved',
          description:
              'The linked tenant approved the current contract revision.',
          occurredAt: now.subtract(const Duration(days: 3)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.readyToStart:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.statusChange,
          title: 'Ready to Start',
          description: 'The backend returned the contract as ready to start.',
          occurredAt: now.subtract(const Duration(days: 2)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.active:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.statusChange,
          title: 'Contract Active',
          description: 'The backend returned the contract as active.',
          occurredAt: now.subtract(const Duration(days: 2)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.expired:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.statusChange,
          title: 'Contract Expired',
          description:
              'The contract is preserved as a historical read-only record.',
          occurredAt: now.subtract(const Duration(days: 1)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.terminationRequested:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.termination,
          title: 'Termination Requested',
          description:
              'A mutual termination request is waiting for the other party.',
          occurredAt:
              details.termination?.requestedAt ??
              now.subtract(const Duration(days: 1)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.terminationRejected:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.termination,
          title: 'Termination Rejected',
          description:
              'The termination request was rejected and the contract '
              'remained in effect.',
          occurredAt: now.subtract(const Duration(days: 1)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.terminated:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.termination,
          title: 'Contract Terminated',
          description:
              'The mutual termination workflow completed and this contract '
              'is preserved as a historical record.',
          occurredAt: now.subtract(const Duration(days: 1)),
          revisionNumber: details.revisionNumber,
        ),
      );

    case RentalContractStatus.cancelled:
      items.add(
        RentalContractDetailsHistoryItem(
          kind: RentalContractDetailsHistoryKind.statusChange,
          title: 'Contract Cancelled',
          description:
              'The backend returned this simulated contract as cancelled.',
          occurredAt: now.subtract(const Duration(days: 1)),
          revisionNumber: details.revisionNumber,
        ),
      );
  }
}

// -----------------------------------------------------------------------------
// Small value helpers
// -----------------------------------------------------------------------------

bool _sameMoney(double left, double right) {
  return (left - right).abs() <= 0.000001;
}

DateTime _dateOnly(DateTime value) {
  if (value.isUtc) {
    return DateTime.utc(value.year, value.month, value.day);
  }

  return DateTime(value.year, value.month, value.day);
}

DateTime _addCalendarMonths(DateTime source, int months) {
  final int zeroBasedMonth = source.month - 1 + months;

  final int targetYear = source.year + zeroBasedMonth ~/ 12;
  final int targetMonth = zeroBasedMonth % 12 + 1;

  final int lastDay = source.isUtc
      ? DateTime.utc(targetYear, targetMonth + 1, 0).day
      : DateTime(targetYear, targetMonth + 1, 0).day;

  final int targetDay = source.day > lastDay ? lastDay : source.day;

  if (source.isUtc) {
    return DateTime.utc(targetYear, targetMonth, targetDay);
  }

  return DateTime(targetYear, targetMonth, targetDay);
}
