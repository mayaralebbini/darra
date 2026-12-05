import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'rental_contract_types.dart';
import 'rental_home_models.dart';

// -----------------------------------------------------------------------------
// RNT-07 - Contract Details
// -----------------------------------------------------------------------------
//
// This file contains the domain models used by the RNT-07 Contract Details
// feature.
//
// Important architecture rules:
//
// - NestJS remains authoritative for contract lifecycle and permissions.
// - RNT-07 does not infer APPROVED -> READY_TO_START -> ACTIVE.
// - Payment and schedule values are backend-authoritative.
// - Latest payments are loaded independently from the main contract.
// - Contract history is loaded independently from the main contract.
// - A pending termination request does not mean that the contract is
//   terminated.
// - No partial payment, overpayment, payment splitting, interest, penalties,
//   or late fees are represented by these models.
// - All financial information remains simulated training data.
//
// The RNT-07 backend boundaries are:
//
// GET /api/rentals/contracts/:contractId
// GET /api/rentals/contracts/:contractId/payments?limit=6
// GET /api/rentals/contracts/:contractId/history
//
// The history entry model below is intentionally a mobile-domain projection.
// It does not define or assume the final NestJS history wire format. A mapper
// can be added once that response schema is formally documented.
// -----------------------------------------------------------------------------

class RentalContractDetailsParty {
  const RentalContractDetailsParty({
    required this.userId,
    required this.fullName,
  });

  final String userId;
  final String fullName;

  bool get hasValidIdentity {
    return userId.trim().isNotEmpty && fullName.trim().isNotEmpty;
  }
}

class RentalContractDetailsProperty {
  const RentalContractDetailsProperty({
    required this.name,
    required this.type,
    required this.governorate,
    required this.cityArea,
    required this.detailedAddress,
    required this.rooms,
    required this.bathrooms,
    required this.approximateAreaSqM,
    required this.furnished,
    this.buildingNumber,
    this.floorNumber,
    this.unitNumber,
    this.description,
    this.asset = const RentalAssetInfo.residential(),
  });

  final String name;

  /// Legacy residential type; null for non-residential categories.
  final RentalPropertyType? type;
  final RentalAssetInfo asset;

  final String governorate;
  final String cityArea;
  final String detailedAddress;

  final String? buildingNumber;
  final String? floorNumber;
  final String? unitNumber;

  final int? rooms;
  final int? bathrooms;
  final double? approximateAreaSqM;
  final bool furnished;

  final String? description;

  bool get hasBuildingNumber {
    return buildingNumber != null && buildingNumber!.trim().isNotEmpty;
  }

  bool get hasFloorNumber {
    return floorNumber != null && floorNumber!.trim().isNotEmpty;
  }

  bool get hasUnitNumber {
    return unitNumber != null && unitNumber!.trim().isNotEmpty;
  }

  bool get hasDescription {
    return description != null && description!.trim().isNotEmpty;
  }

  String get locationLabel {
    final List<String> parts = <String>[
      governorate.trim(),
      cityArea.trim(),
    ].where((String value) => value.isNotEmpty).toList();

    return parts.join(', ');
  }
}

class RentalContractDetailsUpfront {
  const RentalContractDetailsUpfront({
    required this.received,
    required this.amount,
    required this.fullMonthsCovered,
    required this.remainderAmount,
    required this.firstDeductionDate,
  });

  final bool received;
  final double amount;

  /// Backend-calculated full-month coverage.
  final int fullMonthsCovered;

  /// Backend-calculated remainder.
  ///
  /// Flutter displays this value only. It does not decide how the remainder
  /// affects future deductions because that business rule remains unresolved.
  final double remainderAmount;

  final DateTime? firstDeductionDate;

  bool get hasUpfrontPayment {
    return received && amount > 0;
  }

  bool get hasRemainder {
    return remainderAmount.abs() > 0.000001;
  }

  bool get hasFirstDeductionDate {
    return firstDeductionDate != null;
  }
}

class RentalContractDetailsScheduleItem {
  const RentalContractDetailsScheduleItem({
    required this.sequence,
    required this.periodStart,
    required this.periodEnd,
    required this.scheduledDate,
    required this.amount,
    required this.status,
  });

  final int sequence;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime scheduledDate;
  final double amount;

  /// Backend-authoritative persisted schedule status.
  ///
  /// RNT-07 intentionally keeps this as the backend value instead of
  /// inventing another client-side schedule lifecycle.
  final String status;
}

class RentalContractDetailsPaymentConfiguration {
  const RentalContractDetailsPaymentConfiguration({
    required this.monthlyRent,
    required this.paymentFrequency,
    required this.scheduledPaymentAmount,
    required this.upfront,
    required this.schedule,
    this.pricing,
  });

  /// Price per pricing unit (the monthly rent for MONTH pricing).
  final double monthlyRent;

  /// MONTH billing frequency; null for DAY / WEEK pricing.
  final RentalPaymentFrequency? paymentFrequency;
  final double scheduledPaymentAmount;

  /// Generic pricing (absent in responses from pre-category backends).
  final RentalPricingInfo? pricing;

  RentalPricingUnit get pricingUnit =>
      pricing?.pricingUnit ?? RentalPricingUnit.month;

  double get securityDepositAmount => pricing?.securityDepositAmount ?? 0;

  int? get billingEveryUnits =>
      pricing?.billingEveryUnits ?? paymentFrequency?.months;

  final RentalContractDetailsUpfront upfront;

  /// Full authoritative persisted schedule returned for the contract.
  final List<RentalContractDetailsScheduleItem> schedule;

  bool get hasSchedule {
    return schedule.isNotEmpty;
  }

  List<RentalContractDetailsScheduleItem> get firstThreeScheduleItems {
    if (schedule.length <= 3) {
      return schedule;
    }

    return List<RentalContractDetailsScheduleItem>.unmodifiable(
      schedule.take(3),
    );
  }

  bool get hasMoreThanThreeScheduleItems {
    return schedule.length > 3;
  }

  int get remainingScheduleItemsAfterFirstThree {
    if (schedule.length <= 3) {
      return 0;
    }

    return schedule.length - 3;
  }
}

class RentalContractDetailsTerminationSummary {
  const RentalContractDetailsTerminationSummary({
    required this.requestId,
    required this.status,
    required this.requestedAt,
    this.requestedByRole,
  });

  final String requestId;

  /// Backend-authoritative termination-request status.
  ///
  /// This remains a String because the RNT-07 read contract does not define
  /// a dedicated RNT-07 termination-summary status catalogue.
  final String status;

  final DateTime requestedAt;

  /// Optional contextual projection used only when the backend exposes the
  /// requester role to RNT-07.
  final RentalContractRole? requestedByRole;

  bool get isPending {
    return status.trim().toUpperCase() == 'PENDING';
  }

  bool requestedBy(RentalContractRole role) {
    return requestedByRole == role;
  }
}

class RentalContractDetailsPermissions {
  const RentalContractDetailsPermissions({
    required this.canEdit,
    required this.canRequestTermination,
    required this.canReviewTermination,
  });

  const RentalContractDetailsPermissions.readOnly()
    : canEdit = false,
      canRequestTermination = false,
      canReviewTermination = false;

  final bool canEdit;
  final bool canRequestTermination;
  final bool canReviewTermination;

  bool get hasAnyAction {
    return canEdit || canRequestTermination || canReviewTermination;
  }
}

class RentalContractDetails {
  const RentalContractDetails({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.role,
    required this.status,
    required this.revisionNumber,
    required this.landlord,
    required this.tenant,
    required this.property,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.terms,
    required this.notes,
    required this.payment,
    required this.termination,
    required this.permissions,
    this.attachments = const <RentalContractAttachment>[],
  });

  final String contractId;
  final String displayId;
  final String contractName;

  /// Ordered contract page images of the displayed revision.
  final List<RentalContractAttachment> attachments;

  /// Contextual role for the authenticated user in this specific contract.
  final RentalContractRole role;

  /// Backend-authoritative contract lifecycle status.
  final RentalContractStatus status;

  final int revisionNumber;

  final RentalContractDetailsParty landlord;

  /// Null when no tenant is currently linked or when the current authorized
  /// response intentionally does not expose a tenant yet.
  final RentalContractDetailsParty? tenant;

  final RentalContractDetailsProperty property;

  final DateTime startDate;
  final DateTime endDate;

  /// Optional persisted contract text.
  ///
  /// These values may be absent when the applicable backend response does
  /// not expose them.
  final String? description;
  final String? terms;
  final String? notes;

  /// May be omitted by an authoritative pre-agreement response when payment
  /// information is not applicable to the current lifecycle state.
  final RentalContractDetailsPaymentConfiguration? payment;

  /// Null when there is no current/latest termination summary applicable to
  /// the RNT-07 response.
  final RentalContractDetailsTerminationSummary? termination;

  /// Action permissions come from the backend and must not be reconstructed
  /// from status values by Flutter.
  final RentalContractDetailsPermissions permissions;

  bool get hasTenant {
    return tenant != null;
  }

  bool get hasDescription {
    return description != null && description!.trim().isNotEmpty;
  }

  bool get hasTerms {
    return terms != null && terms!.trim().isNotEmpty;
  }

  bool get hasLandlordNotes {
    return notes != null && notes!.trim().isNotEmpty;
  }

  bool get hasPaymentConfiguration {
    return payment != null;
  }

  bool get hasPendingTermination {
    return termination?.isPending ?? false;
  }

  bool get isCurrentUserTerminationRequester {
    final RentalContractDetailsTerminationSummary? currentTermination =
        termination;

    if (currentTermination == null) {
      return false;
    }

    return currentTermination.requestedBy(role);
  }

  /// Defensive UI helper only.
  ///
  /// The backend permission remains authoritative. The local pending check
  /// prevents presenting an obviously contradictory duplicate action.
  bool get canOpenTerminationRequest {
    return permissions.canRequestTermination && !hasPendingTermination;
  }

  /// Defensive UI helper only.
  ///
  /// The requesting party must not review its own termination request.
  bool get canOpenTerminationReview {
    return permissions.canReviewTermination &&
        hasPendingTermination &&
        !isCurrentUserTerminationRequester;
  }

  /// RNT-07 explicitly treats terminated and expired contracts as historical
  /// read-only records. Final action availability still comes from
  /// [permissions].
  bool get isHistoricalReadOnly {
    return status == RentalContractStatus.terminated ||
        status == RentalContractStatus.expired;
  }

  /// Useful for ensuring that APPROVED remains visibly distinct from ACTIVE.
  bool get isApproved {
    return status == RentalContractStatus.approved;
  }

  bool get isActive {
    return status == RentalContractStatus.active;
  }
}

// -----------------------------------------------------------------------------
// Latest Rental Payments
// GET /api/rentals/contracts/:contractId/payments?limit=6
// -----------------------------------------------------------------------------

enum RentalContractDetailsPaymentStatus {
  scheduled,
  due,
  processing,
  paid,
  failed,
  retrying,
  overdue;

  String get apiValue {
    return switch (this) {
      RentalContractDetailsPaymentStatus.scheduled => 'SCHEDULED',
      RentalContractDetailsPaymentStatus.due => 'DUE',
      RentalContractDetailsPaymentStatus.processing => 'PROCESSING',
      RentalContractDetailsPaymentStatus.paid => 'PAID',
      RentalContractDetailsPaymentStatus.failed => 'FAILED',
      RentalContractDetailsPaymentStatus.retrying => 'RETRYING',
      RentalContractDetailsPaymentStatus.overdue => 'OVERDUE',
    };
  }

  String get label {
    return switch (this) {
      RentalContractDetailsPaymentStatus.scheduled =>
        L10n.current.paymentStatusScheduled,
      RentalContractDetailsPaymentStatus.due => L10n.current.paymentStatusDue,
      RentalContractDetailsPaymentStatus.processing =>
        L10n.current.paymentStatusProcessing,
      RentalContractDetailsPaymentStatus.paid => L10n.current.paymentStatusPaid,
      RentalContractDetailsPaymentStatus.failed => L10n.current.statusFailed,
      RentalContractDetailsPaymentStatus.retrying =>
        L10n.current.paymentStatusRetrying,
      RentalContractDetailsPaymentStatus.overdue =>
        L10n.current.paymentStatusOverdue,
    };
  }

  static RentalContractDetailsPaymentStatus? fromApiValue(String? value) {
    if (value == null) {
      return null;
    }

    return switch (value.trim().toUpperCase()) {
      'SCHEDULED' => RentalContractDetailsPaymentStatus.scheduled,
      'DUE' => RentalContractDetailsPaymentStatus.due,
      'PROCESSING' => RentalContractDetailsPaymentStatus.processing,
      'PAID' => RentalContractDetailsPaymentStatus.paid,
      'FAILED' => RentalContractDetailsPaymentStatus.failed,
      'RETRYING' => RentalContractDetailsPaymentStatus.retrying,
      'OVERDUE' => RentalContractDetailsPaymentStatus.overdue,
      _ => null,
    };
  }
}

class RentalContractDetailsPaymentRecord {
  const RentalContractDetailsPaymentRecord({
    required this.paymentId,
    required this.paymentNumber,
    required this.sequence,
    required this.periodStart,
    required this.periodEnd,
    required this.scheduledDate,
    required this.amount,
    required this.status,
    required this.transactionId,
    this.paidAt,
  });

  final String paymentId;

  /// Backend-authoritative user-facing simulated payment number.
  ///
  /// This is distinct from [paymentId], which is the internal identifier used
  /// for object identity and future navigation.
  final String paymentNumber;

  final int sequence;

  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime scheduledDate;

  final double amount;
  final RentalContractDetailsPaymentStatus status;

  /// Null until or unless the backend provides a related transaction.
  ///
  /// RNT-07 retains the identifier for future MOB-10 integration but does not
  /// invent transaction navigation before that shared screen is implemented.
  final String? transactionId;

  /// Backend-authoritative timestamp of the successful simulated payment.
  ///
  /// This is optional because a historical payment record may not always have
  /// a payment timestamp available. It must not be fabricated from
  /// [scheduledDate].
  ///
  /// Non-paid records normally return null.
  final DateTime? paidAt;

  bool get hasTransaction {
    return transactionId != null && transactionId!.trim().isNotEmpty;
  }
}

class RentalContractDetailsPayments {
  const RentalContractDetailsPayments({
    required this.contractId,
    required this.payments,
  });

  final String contractId;

  /// The provider must validate that this contains at most six records and
  /// that the backend ordering is newest first.
  final List<RentalContractDetailsPaymentRecord> payments;

  bool get isEmpty {
    return payments.isEmpty;
  }

  bool get isNotEmpty {
    return payments.isNotEmpty;
  }
}

// -----------------------------------------------------------------------------
// Contract History
// GET /api/rentals/contracts/:contractId/history
// -----------------------------------------------------------------------------

enum RentalContractDetailsHistoryKind {
  contractCreated,
  tenantLink,
  tenantReview,
  revision,
  statusChange,
  termination,
  paymentStatus,
  other;

  String get label {
    return switch (this) {
      RentalContractDetailsHistoryKind.contractCreated =>
        L10n.current.historyContractCreated,
      RentalContractDetailsHistoryKind.tenantLink =>
        L10n.current.historyTenantLink,
      RentalContractDetailsHistoryKind.tenantReview =>
        L10n.current.historyTenantReview,
      RentalContractDetailsHistoryKind.revision =>
        L10n.current.historyContractRevision,
      RentalContractDetailsHistoryKind.statusChange =>
        L10n.current.historyStatusChange,
      RentalContractDetailsHistoryKind.termination =>
        L10n.current.historyTermination,
      RentalContractDetailsHistoryKind.paymentStatus =>
        L10n.current.historyPaymentStatus,
      RentalContractDetailsHistoryKind.other =>
        L10n.current.historyContractActivity,
    };
  }
}

/// Mobile-domain projection for one safe, user-visible history entry.
///
/// This does not define the final NestJS wire response. The backend may use a
/// different event structure and must later be mapped into this safe
/// presentation model.
///
/// Security-sensitive audit metadata and another user's unrelated activity
/// must never be mapped into this object.
class RentalContractDetailsHistoryItem {
  const RentalContractDetailsHistoryItem({
    required this.kind,
    required this.title,
    required this.description,
    required this.occurredAt,
    this.revisionNumber,
  });

  final RentalContractDetailsHistoryKind kind;
  final String title;
  final String description;
  final DateTime occurredAt;

  final int? revisionNumber;

  bool get hasRevisionNumber {
    return revisionNumber != null;
  }
}

class RentalContractDetailsHistory {
  const RentalContractDetailsHistory({
    required this.contractId,
    required this.items,
  });

  final String contractId;
  final List<RentalContractDetailsHistoryItem> items;

  bool get isEmpty {
    return items.isEmpty;
  }

  bool get isNotEmpty {
    return items.isNotEmpty;
  }
}

// -----------------------------------------------------------------------------
// Failures
// -----------------------------------------------------------------------------

enum RentalContractDetailsFailureType {
  authenticationRequired,
  permissionDenied,
  notFound,
  network,
  unavailable,
  inconsistentResponse,
  server,
  unexpected,
}

class RentalContractDetailsFailure implements Exception {
  const RentalContractDetailsFailure({
    required this.type,
    required this.message,
  });

  factory RentalContractDetailsFailure.authenticationRequired() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
    );
  }

  factory RentalContractDetailsFailure.permissionDenied() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.permissionDenied,
      message: L10n.current.contractNoAccess,
    );
  }

  factory RentalContractDetailsFailure.notFound() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.notFound,
      message: L10n.current.rentalContractNotFound,
    );
  }

  factory RentalContractDetailsFailure.network() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.network,
      message: L10n.current.couldNotConnectDarra,
    );
  }

  factory RentalContractDetailsFailure.unavailable() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.unavailable,
      message: L10n.current.couldNotLoadContractDetails,
    );
  }

  factory RentalContractDetailsFailure.inconsistentResponse() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.inconsistentResponse,
      message: L10n.current.contractDetailsInconsistent,
    );
  }

  factory RentalContractDetailsFailure.server() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.server,
      message: L10n.current.contractDetailsServiceUnavailable,
    );
  }

  factory RentalContractDetailsFailure.unexpected() {
    return RentalContractDetailsFailure(
      type: RentalContractDetailsFailureType.unexpected,
      message: L10n.current.couldNotLoadContractDetails,
    );
  }

  final RentalContractDetailsFailureType type;
  final String message;

  bool get canRetry {
    return switch (type) {
      RentalContractDetailsFailureType.network ||
      RentalContractDetailsFailureType.unavailable ||
      RentalContractDetailsFailureType.server ||
      RentalContractDetailsFailureType.unexpected => true,

      RentalContractDetailsFailureType.authenticationRequired ||
      RentalContractDetailsFailureType.permissionDenied ||
      RentalContractDetailsFailureType.notFound ||
      RentalContractDetailsFailureType.inconsistentResponse => false,
    };
  }

  bool get shouldHideProtectedData {
    return switch (type) {
      RentalContractDetailsFailureType.authenticationRequired ||
      RentalContractDetailsFailureType.permissionDenied ||
      RentalContractDetailsFailureType.notFound => true,

      _ => false,
    };
  }

  @override
  String toString() {
    return 'RentalContractDetailsFailure'
        '(type: $type, message: $message)';
  }
}
