import 'package:darra_app/core/localization/l10n.dart';

import 'rental_category_models.dart';

export 'rental_category_models.dart';

enum RentalContractRole { landlord, tenant }

extension RentalContractRoleLabel on RentalContractRole {
  String get label {
    return switch (this) {
      RentalContractRole.landlord => L10n.current.roleLandlord,
      RentalContractRole.tenant => L10n.current.roleTenant,
    };
  }
}

enum RentalContractStatus {
  draft,
  waitingForTenantVerification,
  tenantVerificationRejected,
  waitingForTenantReview,
  returnedWithNotes,
  approved,
  readyToStart,
  active,
  expired,
  terminationRequested,
  terminationRejected,
  terminated,
  cancelled,
}

extension RentalContractStatusLabel on RentalContractStatus {
  String get label {
    return switch (this) {
      RentalContractStatus.draft => L10n.current.statusDraft,
      RentalContractStatus.waitingForTenantVerification =>
        L10n.current.statusWaitingTenantVerification,
      RentalContractStatus.tenantVerificationRejected =>
        L10n.current.statusTenantVerificationRejected,
      RentalContractStatus.waitingForTenantReview =>
        L10n.current.statusWaitingTenantReview,
      RentalContractStatus.returnedWithNotes =>
        L10n.current.statusReturnedWithNotes,
      RentalContractStatus.approved => L10n.current.statusApproved,
      RentalContractStatus.readyToStart => L10n.current.statusReadyToStart,
      RentalContractStatus.active => L10n.current.statusActive,
      RentalContractStatus.expired => L10n.current.statusExpired,
      RentalContractStatus.terminationRequested =>
        L10n.current.statusTerminationRequested,
      RentalContractStatus.terminationRejected =>
        L10n.current.statusTerminationRejected,
      RentalContractStatus.terminated => L10n.current.statusTerminated,
      RentalContractStatus.cancelled => L10n.current.statusCancelled,
    };
  }
}

enum RentalNeedsAttentionType {
  tenantVerification,
  tenantContractReview,
  returnedWithNotes,
  paymentIssue,
  terminationRequest,
}

extension RentalNeedsAttentionTypeLabel on RentalNeedsAttentionType {
  String get label {
    return switch (this) {
      RentalNeedsAttentionType.tenantVerification =>
        L10n.current.tenantVerification,
      RentalNeedsAttentionType.tenantContractReview =>
        L10n.current.contractReview,
      RentalNeedsAttentionType.returnedWithNotes =>
        L10n.current.statusReturnedWithNotes,
      RentalNeedsAttentionType.paymentIssue => L10n.current.paymentIssue,
      RentalNeedsAttentionType.terminationRequest =>
        L10n.current.terminationRequest,
    };
  }
}

enum RentalHomeFilter { all, landlord, tenant }

extension RentalHomeFilterLabel on RentalHomeFilter {
  String get label {
    return switch (this) {
      RentalHomeFilter.all => L10n.current.filterAll,
      RentalHomeFilter.landlord => L10n.current.roleLandlord,
      RentalHomeFilter.tenant => L10n.current.roleTenant,
    };
  }
}

class RentalHomeSummary {
  const RentalHomeSummary({
    required this.totalContracts,
    required this.needsAttentionCount,
  });

  const RentalHomeSummary.empty() : totalContracts = 0, needsAttentionCount = 0;

  final int totalContracts;
  final int needsAttentionCount;

  bool get hasContracts => totalContracts > 0;

  bool get hasNeedsAttention => needsAttentionCount > 0;
}

class RentalHomePermissions {
  const RentalHomePermissions({
    required this.canCreateContract,
    required this.canSubmitContractCode,
  });

  const RentalHomePermissions.none()
    : canCreateContract = false,
      canSubmitContractCode = false;

  final bool canCreateContract;
  final bool canSubmitContractCode;
}

class RentalContractPermissions {
  const RentalContractPermissions({
    required this.canOpen,
    required this.canEdit,
    required this.canReviewTenantVerification,
    required this.canReviewContract,
    required this.canRequestTermination,
    required this.canReviewTermination,
  });

  const RentalContractPermissions.none()
    : canOpen = false,
      canEdit = false,
      canReviewTenantVerification = false,
      canReviewContract = false,
      canRequestTermination = false,
      canReviewTermination = false;

  final bool canOpen;
  final bool canEdit;
  final bool canReviewTenantVerification;
  final bool canReviewContract;
  final bool canRequestTermination;
  final bool canReviewTermination;
}

class RentalContractSummary {
  const RentalContractSummary({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.role,
    required this.status,
    required this.propertyName,
    required this.otherPartyName,
    required this.monthlyRent,
    required this.paymentFrequencyMonths,
    required this.startDate,
    required this.endDate,
    required this.permissions,
    this.asset = const RentalAssetInfo.residential(),
    this.pricing,
  });

  /// Category / subtype of the latest revision (residential by default).
  final RentalAssetInfo asset;

  /// Generic pricing (absent in responses from pre-category backends).
  final RentalPricingInfo? pricing;

  RentalCategory get category => asset.category;

  RentalPricingUnit get pricingUnit =>
      pricing?.pricingUnit ?? RentalPricingUnit.month;

  final String contractId;
  final String displayId;
  final String contractName;
  final RentalContractRole role;
  final RentalContractStatus status;
  final String propertyName;

  /// Safe display name of the other linked party relative to the
  /// authenticated user.
  ///
  /// It may be null before the tenant-link verification flow is completed.
  final String? otherPartyName;

  /// Price per pricing unit (the monthly rent for MONTH pricing).
  final double monthlyRent;

  /// Months / days / weeks per installment; null for single-payment
  /// DAY / WEEK contracts.
  final int? paymentFrequencyMonths;
  final DateTime startDate;
  final DateTime endDate;
  final RentalContractPermissions permissions;

  bool get hasLinkedOtherParty {
    return otherPartyName != null && otherPartyName!.trim().isNotEmpty;
  }

  bool get isLandlord => role == RentalContractRole.landlord;

  bool get isTenant => role == RentalContractRole.tenant;
}

class RentalNeedsAttentionItem {
  const RentalNeedsAttentionItem({
    required this.type,
    required this.contractId,
    required this.requestId,
    required this.title,
    required this.createdAt,
  });

  final RentalNeedsAttentionType type;
  final String contractId;

  /// Required only when the protected action belongs to a separate
  /// request resource, such as tenant verification or termination review.
  final String? requestId;

  final String title;
  final DateTime createdAt;
}

class RentalHomeData {
  const RentalHomeData({
    required this.summary,
    required this.permissions,
    required this.needsAttention,
    required this.contracts,
  });

  const RentalHomeData.empty()
    : summary = const RentalHomeSummary.empty(),
      permissions = const RentalHomePermissions.none(),
      needsAttention = const <RentalNeedsAttentionItem>[],
      contracts = const <RentalContractSummary>[];

  final RentalHomeSummary summary;
  final RentalHomePermissions permissions;
  final List<RentalNeedsAttentionItem> needsAttention;
  final List<RentalContractSummary> contracts;

  bool get isEmpty => contracts.isEmpty;

  /// Distinct categories of the user's contracts, in registry order.
  List<RentalCategory> get categories {
    final Set<RentalCategory> present = contracts
        .map((RentalContractSummary contract) => contract.category)
        .toSet();

    return RentalCategory.values
        .where(present.contains)
        .toList(growable: false);
  }

  /// Category filter chips are only shown when contracts span more than
  /// one category.
  bool get hasMultipleCategories => categories.length > 1;

  List<RentalContractSummary> contractsFor(RentalHomeFilter filter) {
    return switch (filter) {
      RentalHomeFilter.all => List<RentalContractSummary>.unmodifiable(
        contracts,
      ),
      RentalHomeFilter.landlord => List<RentalContractSummary>.unmodifiable(
        contracts.where(
          (RentalContractSummary contract) =>
              contract.role == RentalContractRole.landlord,
        ),
      ),
      RentalHomeFilter.tenant => List<RentalContractSummary>.unmodifiable(
        contracts.where(
          (RentalContractSummary contract) =>
              contract.role == RentalContractRole.tenant,
        ),
      ),
    };
  }
}
