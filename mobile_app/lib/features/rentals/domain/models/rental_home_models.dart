enum RentalContractRole {
  landlord,
  tenant,
}

extension RentalContractRoleLabel on RentalContractRole {
  String get label {
    return switch (this) {
      RentalContractRole.landlord => 'Landlord',
      RentalContractRole.tenant => 'Tenant',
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
      RentalContractStatus.draft => 'Draft',
      RentalContractStatus.waitingForTenantVerification =>
        'Waiting for Tenant Verification',
      RentalContractStatus.tenantVerificationRejected =>
        'Tenant Verification Rejected',
      RentalContractStatus.waitingForTenantReview =>
        'Waiting for Tenant Review',
      RentalContractStatus.returnedWithNotes => 'Returned with Notes',
      RentalContractStatus.approved => 'Approved',
      RentalContractStatus.readyToStart => 'Ready to Start',
      RentalContractStatus.active => 'Active',
      RentalContractStatus.expired => 'Expired',
      RentalContractStatus.terminationRequested => 'Termination Requested',
      RentalContractStatus.terminationRejected => 'Termination Rejected',
      RentalContractStatus.terminated => 'Terminated',
      RentalContractStatus.cancelled => 'Cancelled',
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
      RentalNeedsAttentionType.tenantVerification => 'Tenant Verification',
      RentalNeedsAttentionType.tenantContractReview => 'Contract Review',
      RentalNeedsAttentionType.returnedWithNotes => 'Returned with Notes',
      RentalNeedsAttentionType.paymentIssue => 'Payment Issue',
      RentalNeedsAttentionType.terminationRequest => 'Termination Request',
    };
  }
}

enum RentalHomeFilter {
  all,
  landlord,
  tenant,
}

extension RentalHomeFilterLabel on RentalHomeFilter {
  String get label {
    return switch (this) {
      RentalHomeFilter.all => 'All',
      RentalHomeFilter.landlord => 'Landlord',
      RentalHomeFilter.tenant => 'Tenant',
    };
  }
}

class RentalHomeSummary {
  const RentalHomeSummary({
    required this.totalContracts,
    required this.needsAttentionCount,
  });

  const RentalHomeSummary.empty()
    : totalContracts = 0,
      needsAttentionCount = 0;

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
  });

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

  final double monthlyRent;
  final int paymentFrequencyMonths;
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