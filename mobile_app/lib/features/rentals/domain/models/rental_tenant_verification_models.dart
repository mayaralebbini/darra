import 'rental_category_models.dart';
import 'package:darra_app/core/localization/l10n.dart';

enum RentalTenantVerificationStatus { pending, approved, rejected }

extension RentalTenantVerificationStatusDetails
    on RentalTenantVerificationStatus {
  String get label {
    return switch (this) {
      RentalTenantVerificationStatus.pending => 'PENDING',
      RentalTenantVerificationStatus.approved => 'APPROVED',
      RentalTenantVerificationStatus.rejected => 'REJECTED',
    };
  }

  bool get isPending {
    return this == RentalTenantVerificationStatus.pending;
  }

  bool get isApproved {
    return this == RentalTenantVerificationStatus.approved;
  }

  bool get isRejected {
    return this == RentalTenantVerificationStatus.rejected;
  }

  bool get isProcessed {
    return !isPending;
  }
}

class RentalTenantVerificationRequester {
  const RentalTenantVerificationRequester({
    required this.userId,
    required this.username,
    required this.fullName,
    required this.initials,
  });

  final String userId;
  final String username;
  final String fullName;
  final String initials;

  String get usernameLabel {
    final String normalizedUsername = username.trim();

    if (normalizedUsername.isEmpty) {
      return '';
    }

    return normalizedUsername.startsWith('@')
        ? normalizedUsername
        : '@$normalizedUsername';
  }
}

class RentalTenantVerificationPermissions {
  const RentalTenantVerificationPermissions({
    required this.canApprove,
    required this.canReject,
  });

  const RentalTenantVerificationPermissions.readOnly()
    : canApprove = false,
      canReject = false;

  final bool canApprove;
  final bool canReject;

  bool get canDecide {
    return canApprove || canReject;
  }
}

class RentalTenantVerificationRequest {
  const RentalTenantVerificationRequest({
    required this.requestId,
    required this.contractId,
    required this.contractDisplayId,
    required this.contractName,
    required this.propertyName,
    required this.requester,
    required this.status,
    required this.requestedAt,
    required this.permissions,
    this.category = RentalCategory.residential,
  });

  final RentalCategory category;

  final String requestId;
  final String contractId;
  final String contractDisplayId;
  final String contractName;
  final String propertyName;
  final RentalTenantVerificationRequester requester;
  final RentalTenantVerificationStatus status;
  final DateTime requestedAt;
  final RentalTenantVerificationPermissions permissions;

  bool get isPending {
    return status.isPending;
  }

  bool get isApproved {
    return status.isApproved;
  }

  bool get isRejected {
    return status.isRejected;
  }

  bool get isReadOnly {
    return status.isProcessed || !permissions.canDecide;
  }

  bool get canApprove {
    return status.isPending && permissions.canApprove;
  }

  bool get canReject {
    return status.isPending && permissions.canReject;
  }

  RentalTenantVerificationRequest copyWith({
    String? requestId,
    String? contractId,
    String? contractDisplayId,
    String? contractName,
    String? propertyName,
    RentalTenantVerificationRequester? requester,
    RentalTenantVerificationStatus? status,
    DateTime? requestedAt,
    RentalTenantVerificationPermissions? permissions,
  }) {
    return RentalTenantVerificationRequest(
      requestId: requestId ?? this.requestId,
      contractId: contractId ?? this.contractId,
      contractDisplayId: contractDisplayId ?? this.contractDisplayId,
      contractName: contractName ?? this.contractName,
      propertyName: propertyName ?? this.propertyName,
      requester: requester ?? this.requester,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      permissions: permissions ?? this.permissions,
      category: category,
    );
  }
}

class RentalTenantVerificationTenant {
  const RentalTenantVerificationTenant({
    required this.userId,
    required this.username,
    required this.fullName,
  });

  final String userId;
  final String username;
  final String fullName;
}

class RentalTenantVerificationApproveResult {
  const RentalTenantVerificationApproveResult({
    required this.requestId,
    required this.contractId,
    required this.requestStatus,
    required this.contractStatus,
    required this.tenant,
  });

  final String requestId;
  final String contractId;
  final RentalTenantVerificationStatus requestStatus;
  final String contractStatus;
  final RentalTenantVerificationTenant tenant;
}

class RentalTenantVerificationRejectResult {
  const RentalTenantVerificationRejectResult({
    required this.requestId,
    required this.contractId,
    required this.requestStatus,
    required this.contractStatus,
  });

  final String requestId;
  final String contractId;
  final RentalTenantVerificationStatus requestStatus;
  final String contractStatus;
}

enum RentalTenantVerificationFailureType {
  authenticationRequired,
  permissionDenied,
  notFound,
  alreadyProcessed,
  stateConflict,
  inconsistentResponse,
  unavailable,
  unknown,
}

class RentalTenantVerificationFailure implements Exception {
  const RentalTenantVerificationFailure({
    required this.type,
    required this.message,
  });

  final RentalTenantVerificationFailureType type;
  final String message;

  bool get shouldHideProtectedData {
    return switch (type) {
      RentalTenantVerificationFailureType.authenticationRequired ||
      RentalTenantVerificationFailureType.permissionDenied ||
      RentalTenantVerificationFailureType.notFound => true,
      _ => false,
    };
  }

  bool get shouldReloadAuthoritativeState {
    return switch (type) {
      RentalTenantVerificationFailureType.alreadyProcessed ||
      RentalTenantVerificationFailureType.stateConflict => true,
      _ => false,
    };
  }

  bool get canRetry {
    return switch (type) {
      RentalTenantVerificationFailureType.unavailable ||
      RentalTenantVerificationFailureType.unknown => true,
      _ => false,
    };
  }

  factory RentalTenantVerificationFailure.authenticationRequired() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.authenticationRequired,
      message: L10n.current.errorSessionNoLongerAvailable,
    );
  }

  factory RentalTenantVerificationFailure.permissionDenied() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.permissionDenied,
      message: L10n.current.verificationNoAccess,
    );
  }

  factory RentalTenantVerificationFailure.notFound() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.notFound,
      message: L10n.current.verificationNotFound,
    );
  }

  factory RentalTenantVerificationFailure.alreadyProcessed() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.alreadyProcessed,
      message: L10n.current.verificationAlreadyProcessed,
    );
  }

  factory RentalTenantVerificationFailure.stateConflict() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.stateConflict,
      message: L10n.current.verificationNoLongerAvailable,
    );
  }

  factory RentalTenantVerificationFailure.inconsistentResponse() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.inconsistentResponse,
      message: L10n.current.verificationResponseMismatch,
    );
  }

  factory RentalTenantVerificationFailure.unavailable() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.unavailable,
      message: L10n.current.errorLoadInfoConnection,
    );
  }

  factory RentalTenantVerificationFailure.unexpected() {
    return RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.unknown,
      message: L10n.current.somethingWentWrongTryAgain,
    );
  }

  @override
  String toString() {
    return message;
  }
}
