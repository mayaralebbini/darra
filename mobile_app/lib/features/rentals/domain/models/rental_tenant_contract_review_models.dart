import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'rental_contract_types.dart';
import 'rental_home_models.dart';

enum RentalTenantContractReviewDecision { approve, returnWithNotes }

enum RentalTenantContractRevisionDecision { approved, returnedWithNotes }

extension RentalTenantContractRevisionDecisionX
    on RentalTenantContractRevisionDecision {
  String get apiValue {
    return switch (this) {
      RentalTenantContractRevisionDecision.approved => 'APPROVED',
      RentalTenantContractRevisionDecision.returnedWithNotes =>
        'RETURNED_WITH_NOTES',
    };
  }

  String get label {
    return switch (this) {
      RentalTenantContractRevisionDecision.approved =>
        L10n.current.statusApproved,
      RentalTenantContractRevisionDecision.returnedWithNotes =>
        L10n.current.statusReturnedWithNotes,
    };
  }
}

class RentalTenantContractReviewLandlord {
  const RentalTenantContractReviewLandlord({
    required this.userId,
    required this.fullName,
  });

  final String userId;
  final String fullName;
}

class RentalTenantContractReviewProperty {
  const RentalTenantContractReviewProperty({
    required this.name,
    required this.type,
    required this.governorate,
    required this.cityArea,
    required this.detailedAddress,
    required this.buildingNumber,
    required this.floorNumber,
    required this.unitNumber,
    required this.rooms,
    required this.bathrooms,
    required this.approximateAreaSqM,
    required this.furnished,
    required this.description,
    this.asset = const RentalAssetInfo.residential(),
  });

  final String name;

  /// Legacy residential type; null for non-residential categories.
  final RentalPropertyType? type;
  final RentalAssetInfo asset;
  final String governorate;
  final String cityArea;
  final String detailedAddress;
  final String buildingNumber;
  final String floorNumber;
  final String unitNumber;
  final int? rooms;
  final int? bathrooms;
  final double? approximateAreaSqM;
  final bool furnished;
  final String description;

  bool get hasBuildingNumber => buildingNumber.trim().isNotEmpty;

  bool get hasFloorNumber => floorNumber.trim().isNotEmpty;

  bool get hasUnitNumber => unitNumber.trim().isNotEmpty;

  bool get hasDescription => description.trim().isNotEmpty;

  String get locationLabel {
    final List<String> parts = <String>[
      governorate.trim(),
      cityArea.trim(),
    ].where((String value) => value.isNotEmpty).toList();

    return parts.join(', ');
  }
}

class RentalTenantContractReviewUpfront {
  const RentalTenantContractReviewUpfront({
    required this.received,
    required this.amount,
    required this.fullMonthsCovered,
    required this.remainderAmount,
    required this.firstDeductionDate,
  });

  final bool received;
  final double amount;
  final int fullMonthsCovered;
  final double remainderAmount;
  final DateTime? firstDeductionDate;

  bool get hasUpfrontPayment => received && amount > 0;

  bool get hasRemainder => remainderAmount.abs() > 0.000001;

  bool get hasFirstDeductionDate => firstDeductionDate != null;
}

class RentalTenantContractReviewScheduleItem {
  const RentalTenantContractReviewScheduleItem({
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
  /// The current RNT-06 API contract does not define a dedicated
  /// RNT-06 schedule-status enumeration, so the mobile domain model
  /// intentionally preserves the backend value instead of inventing
  /// additional lifecycle values.
  final String status;
}

class RentalTenantContractRevisionHistoryItem {
  const RentalTenantContractRevisionHistoryItem({
    required this.revisionNumber,
    required this.submittedAt,
    required this.tenantDecision,
    required this.tenantNotes,
    required this.decidedAt,
  });

  final int revisionNumber;
  final DateTime submittedAt;
  final RentalTenantContractRevisionDecision tenantDecision;
  final String? tenantNotes;
  final DateTime? decidedAt;

  bool get hasTenantNotes {
    return tenantNotes != null && tenantNotes!.trim().isNotEmpty;
  }

  bool get wasApproved {
    return tenantDecision == RentalTenantContractRevisionDecision.approved;
  }

  bool get wasReturnedWithNotes {
    return tenantDecision ==
        RentalTenantContractRevisionDecision.returnedWithNotes;
  }
}

class RentalTenantContractReviewPermissions {
  const RentalTenantContractReviewPermissions({
    required this.canApprove,
    required this.canReturnWithNotes,
  });

  const RentalTenantContractReviewPermissions.readOnly()
    : canApprove = false,
      canReturnWithNotes = false;

  final bool canApprove;
  final bool canReturnWithNotes;

  bool get canDecide => canApprove || canReturnWithNotes;
}

class RentalTenantContractReview {
  const RentalTenantContractReview({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.status,
    required this.revisionNumber,
    required this.landlord,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.monthlyRent,
    required this.paymentFrequency,
    required this.scheduledPaymentAmount,
    required this.upfront,
    required this.terms,
    required this.notes,
    required this.property,
    required this.schedule,
    required this.revisionHistory,
    required this.permissions,
    this.attachments = const <RentalContractAttachment>[],
    this.pricing,
    this.requiresDrivingLicenseConfirmation = false,
  });

  /// Generic pricing (absent in responses from pre-category backends).
  final RentalPricingInfo? pricing;

  /// Vehicle contracts: the tenant must confirm holding a valid driving
  /// license before Approve is enabled (not required to return).
  final bool requiresDrivingLicenseConfirmation;

  RentalPricingUnit get pricingUnit =>
      pricing?.pricingUnit ?? RentalPricingUnit.month;

  RentalAssetInfo get asset => property.asset;

  /// Ordered contract page images of the revision under review.
  final List<RentalContractAttachment> attachments;

  final String contractId;
  final String displayId;
  final String contractName;

  final RentalContractStatus status;

  /// Backend-authoritative revision currently displayed to the tenant.
  ///
  /// Approve and Return With Notes must submit this exact revision number.
  final int revisionNumber;

  final RentalTenantContractReviewLandlord landlord;

  final String description;

  final DateTime startDate;
  final DateTime endDate;

  /// Price per pricing unit (the monthly rent for MONTH pricing).
  final double monthlyRent;

  /// MONTH billing frequency; null for DAY / WEEK pricing.
  final RentalPaymentFrequency? paymentFrequency;

  /// Backend-calculated amount for one configured payment-frequency period.
  final double scheduledPaymentAmount;

  final RentalTenantContractReviewUpfront upfront;

  final String terms;

  /// Latest landlord contract notes.
  ///
  /// This is not the tenant's Return-With-Notes value.
  final String notes;

  final RentalTenantContractReviewProperty property;

  /// Backend-authoritative persisted simulated payment schedule.
  ///
  /// RNT-06 must never rebuild this list from RentalSchedulePreview.
  final List<RentalTenantContractReviewScheduleItem> schedule;

  /// Prior revisions only, newest prior revision first.
  final List<RentalTenantContractRevisionHistoryItem> revisionHistory;

  final RentalTenantContractReviewPermissions permissions;

  bool get isWaitingForTenantReview {
    return status == RentalContractStatus.waitingForTenantReview;
  }

  bool get isApproved {
    return status == RentalContractStatus.approved;
  }

  bool get isReturnedWithNotes {
    return status == RentalContractStatus.returnedWithNotes;
  }

  bool get isProcessedReview {
    return isApproved || isReturnedWithNotes;
  }

  bool get canApprove {
    return isWaitingForTenantReview && permissions.canApprove;
  }

  bool get canReturnWithNotes {
    return isWaitingForTenantReview && permissions.canReturnWithNotes;
  }

  bool get canDecide => canApprove || canReturnWithNotes;

  bool get isReadOnly => !canDecide;

  bool get hasDescription => description.trim().isNotEmpty;

  bool get hasTerms => terms.trim().isNotEmpty;

  bool get hasLandlordNotes => notes.trim().isNotEmpty;

  bool get hasSchedule => schedule.isNotEmpty;

  bool get hasRevisionHistory => revisionHistory.isNotEmpty;

  List<RentalTenantContractReviewScheduleItem> get firstThreeScheduleItems {
    if (schedule.length <= 3) {
      return schedule;
    }

    return List<RentalTenantContractReviewScheduleItem>.unmodifiable(
      schedule.take(3),
    );
  }

  bool get hasMoreThanThreeScheduleItems => schedule.length > 3;

  int get remainingScheduleItemsAfterFirstThree {
    if (schedule.length <= 3) {
      return 0;
    }

    return schedule.length - 3;
  }

  RentalTenantContractReview copyWith({
    RentalContractStatus? status,
    int? revisionNumber,
    RentalTenantContractReviewPermissions? permissions,
  }) {
    return RentalTenantContractReview(
      contractId: contractId,
      displayId: displayId,
      contractName: contractName,
      status: status ?? this.status,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      landlord: landlord,
      description: description,
      startDate: startDate,
      endDate: endDate,
      monthlyRent: monthlyRent,
      paymentFrequency: paymentFrequency,
      scheduledPaymentAmount: scheduledPaymentAmount,
      upfront: upfront,
      terms: terms,
      notes: notes,
      property: property,
      schedule: schedule,
      revisionHistory: revisionHistory,
      permissions: permissions ?? this.permissions,
      attachments: attachments,
      pricing: pricing,
      requiresDrivingLicenseConfirmation: requiresDrivingLicenseConfirmation,
    );
  }
}

class RentalTenantContractReviewApproveResult {
  const RentalTenantContractReviewApproveResult({
    required this.contractId,
    required this.status,
    required this.revisionNumber,
    required this.approvedAt,
  });

  final String contractId;
  final RentalContractStatus status;
  final int revisionNumber;
  final DateTime approvedAt;
}

class RentalTenantContractReviewReturnResult {
  const RentalTenantContractReviewReturnResult({
    required this.contractId,
    required this.status,
    required this.revisionNumber,
    required this.returnedAt,
  });

  final String contractId;
  final RentalContractStatus status;
  final int revisionNumber;
  final DateTime returnedAt;
}

enum RentalTenantContractReviewFailureType {
  invalidDecision,
  authenticationRequired,
  permissionDenied,
  notFound,
  network,
  unavailable,
  alreadyProcessed,
  revisionConflict,
  stateConflict,
  inconsistentResponse,
  server,
  unexpected,
}

class RentalTenantContractReviewFailure implements Exception {
  const RentalTenantContractReviewFailure({
    required this.type,
    required this.message,
  });

  factory RentalTenantContractReviewFailure.invalidDecision() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.invalidDecision,
      message: L10n.current.reviewInfoTryAgain,
    );
  }

  factory RentalTenantContractReviewFailure.authenticationRequired() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
    );
  }

  factory RentalTenantContractReviewFailure.permissionDenied() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.permissionDenied,
      message: L10n.current.contractReviewNoAccess,
    );
  }

  factory RentalTenantContractReviewFailure.notFound() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.notFound,
      message: L10n.current.rentalContractNotFound,
    );
  }

  factory RentalTenantContractReviewFailure.network() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.network,
      message: L10n.current.couldNotConnectDarra,
    );
  }

  factory RentalTenantContractReviewFailure.unavailable() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.unavailable,
      message: L10n.current.couldNotLoadContractReview,
    );
  }

  factory RentalTenantContractReviewFailure.alreadyProcessed() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.alreadyProcessed,
      message: L10n.current.contractReviewAlreadyProcessed,
    );
  }

  factory RentalTenantContractReviewFailure.revisionConflict() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.revisionConflict,
      message: L10n.current.newerRevisionAvailable,
    );
  }

  factory RentalTenantContractReviewFailure.stateConflict() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.stateConflict,
      message: L10n.current.contractStateChangedLatestLoaded,
    );
  }

  factory RentalTenantContractReviewFailure.inconsistentResponse() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.inconsistentResponse,
      message: L10n.current.contractReviewDataInconsistent,
    );
  }

  factory RentalTenantContractReviewFailure.server() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.server,
      message: L10n.current.contractReviewServiceUnavailable,
    );
  }

  factory RentalTenantContractReviewFailure.unexpected() {
    return RentalTenantContractReviewFailure(
      type: RentalTenantContractReviewFailureType.unexpected,
      message: L10n.current.somethingWentWrongTry,
    );
  }

  final RentalTenantContractReviewFailureType type;
  final String message;

  bool get canRetry {
    return switch (type) {
      RentalTenantContractReviewFailureType.network ||
      RentalTenantContractReviewFailureType.unavailable ||
      RentalTenantContractReviewFailureType.server ||
      RentalTenantContractReviewFailureType.unexpected => true,

      RentalTenantContractReviewFailureType.invalidDecision ||
      RentalTenantContractReviewFailureType.authenticationRequired ||
      RentalTenantContractReviewFailureType.permissionDenied ||
      RentalTenantContractReviewFailureType.notFound ||
      RentalTenantContractReviewFailureType.alreadyProcessed ||
      RentalTenantContractReviewFailureType.revisionConflict ||
      RentalTenantContractReviewFailureType.stateConflict ||
      RentalTenantContractReviewFailureType.inconsistentResponse => false,
    };
  }

  bool get shouldReloadAuthoritativeState {
    return switch (type) {
      RentalTenantContractReviewFailureType.alreadyProcessed ||
      RentalTenantContractReviewFailureType.revisionConflict ||
      RentalTenantContractReviewFailureType.stateConflict => true,

      _ => false,
    };
  }

  bool get shouldHideProtectedData {
    return switch (type) {
      RentalTenantContractReviewFailureType.authenticationRequired ||
      RentalTenantContractReviewFailureType.permissionDenied ||
      RentalTenantContractReviewFailureType.notFound => true,

      _ => false,
    };
  }

  @override
  String toString() {
    return 'RentalTenantContractReviewFailure'
        '(type: $type, message: $message)';
  }
}
