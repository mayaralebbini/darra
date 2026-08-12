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
  });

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
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.authenticationRequired,
      message: 'Your session is no longer available. Please sign in again.',
    );
  }

  factory RentalTenantVerificationFailure.permissionDenied() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.permissionDenied,
      message: 'You do not have access to this verification request.',
    );
  }

  factory RentalTenantVerificationFailure.notFound() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.notFound,
      message: 'This verification request could not be found.',
    );
  }

  factory RentalTenantVerificationFailure.alreadyProcessed() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.alreadyProcessed,
      message: 'This verification request has already been processed.',
    );
  }

  factory RentalTenantVerificationFailure.stateConflict() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.stateConflict,
      message:
          'This verification request is no longer available for a decision.',
    );
  }

  factory RentalTenantVerificationFailure.inconsistentResponse() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.inconsistentResponse,
      message: 'The verification response does not match the current request.',
    );
  }

  factory RentalTenantVerificationFailure.unavailable() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.unavailable,
      message:
          'We could not load this information. Check your connection and try again.',
    );
  }

  factory RentalTenantVerificationFailure.unexpected() {
    return const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.unknown,
      message: 'Something went wrong. Please try again.',
    );
  }

  @override
  String toString() {
    return message;
  }
}
