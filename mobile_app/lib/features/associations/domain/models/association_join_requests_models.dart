import 'association_details_models.dart';

enum AssociationJoinRequestSource { publicListing, privateCode }

extension AssociationJoinRequestSourceX on AssociationJoinRequestSource {
  String get label {
    return switch (this) {
      AssociationJoinRequestSource.publicListing => 'PUBLIC',
      AssociationJoinRequestSource.privateCode => 'PRIVATE CODE',
    };
  }
}

enum AssociationJoinRequestStatus { pending, approved, rejected, cancelled }

extension AssociationJoinRequestStatusX on AssociationJoinRequestStatus {
  String get label {
    return switch (this) {
      AssociationJoinRequestStatus.pending => 'PENDING',
      AssociationJoinRequestStatus.approved => 'APPROVED',
      AssociationJoinRequestStatus.rejected => 'REJECTED',
      AssociationJoinRequestStatus.cancelled => 'CANCELLED',
    };
  }
}

class AssociationJoinRequestPermissions {
  const AssociationJoinRequestPermissions({
    required this.canManage,
    required this.canReviewJoinRequests,
  });

  final bool canManage;
  final bool canReviewJoinRequests;

  bool get canReview {
    return canManage && canReviewJoinRequests;
  }
}

class AssociationJoinRequestSummary {
  const AssociationJoinRequestSummary({
    required this.requestId,
    required this.userId,
    required this.fullName,
    required this.initials,
    required this.requestedShares,
    required this.requestedAt,
    required this.source,
    required this.status,
    this.avatarUrl,
  });

  final String requestId;
  final String userId;

  final String fullName;
  final String initials;
  final String? avatarUrl;

  final int requestedShares;
  final DateTime requestedAt;

  final AssociationJoinRequestSource source;
  final AssociationJoinRequestStatus status;

  bool get isPending {
    return status == AssociationJoinRequestStatus.pending;
  }

  AssociationJoinRequestSummary copyWith({
    String? requestId,
    String? userId,
    String? fullName,
    String? initials,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    int? requestedShares,
    DateTime? requestedAt,
    AssociationJoinRequestSource? source,
    AssociationJoinRequestStatus? status,
  }) {
    return AssociationJoinRequestSummary(
      requestId: requestId ?? this.requestId,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      avatarUrl: clearAvatarUrl ? null : avatarUrl ?? this.avatarUrl,
      requestedShares: requestedShares ?? this.requestedShares,
      requestedAt: requestedAt ?? this.requestedAt,
      source: source ?? this.source,
      status: status ?? this.status,
    );
  }
}

enum AssociationJoinRequestsDataIssue {
  invalidShareTotals,
  duplicateRequestId,
  invalidRequest,
  invalidPermissions,
}

extension AssociationJoinRequestsDataIssueX
    on AssociationJoinRequestsDataIssue {
  String get message {
    return switch (this) {
      AssociationJoinRequestsDataIssue.invalidShareTotals =>
        'The Jam3ete share totals are inconsistent.',
      AssociationJoinRequestsDataIssue.duplicateRequestId =>
        'Duplicate join-request identifiers were returned.',
      AssociationJoinRequestsDataIssue.invalidRequest =>
        'One or more join requests contain invalid data.',
      AssociationJoinRequestsDataIssue.invalidPermissions =>
        'Join-request permissions are inconsistent.',
    };
  }
}

class AssociationJoinRequestsData {
  const AssociationJoinRequestsData({
    required this.associationId,
    required this.displayId,
    required this.status,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.permissions,
    required this.requests,
  });

  final String associationId;
  final String displayId;

  final AssociationLifecycleStatus status;

  final int totalShares;
  final int filledShares;
  final int availableShares;

  final AssociationJoinRequestPermissions permissions;

  final List<AssociationJoinRequestSummary> requests;

  List<AssociationJoinRequestSummary> get pendingRequests {
    return requests
        .where((AssociationJoinRequestSummary request) {
          return request.isPending;
        })
        .toList(growable: false);
  }

  int get pendingRequestsCount {
    return pendingRequests.length;
  }

  bool get hasPendingRequests {
    return pendingRequestsCount > 0;
  }

  bool get isReadOnly {
    return switch (status) {
      AssociationLifecycleStatus.active ||
      AssociationLifecycleStatus.suspended ||
      AssociationLifecycleStatus.cancelled ||
      AssociationLifecycleStatus.completed => true,

      AssociationLifecycleStatus.draft ||
      AssociationLifecycleStatus.openForJoining ||
      AssociationLifecycleStatus.full ||
      AssociationLifecycleStatus.readyToStart => false,
    };
  }

  bool get canReview {
    return permissions.canReview && !isReadOnly;
  }

  List<AssociationJoinRequestsDataIssue> get dataIssues {
    final List<AssociationJoinRequestsDataIssue> issues =
        <AssociationJoinRequestsDataIssue>[];

    if (totalShares <= 0 ||
        filledShares < 0 ||
        availableShares < 0 ||
        filledShares > totalShares ||
        availableShares > totalShares ||
        filledShares + availableShares != totalShares) {
      issues.add(AssociationJoinRequestsDataIssue.invalidShareTotals);
    }

    final Set<String> requestIds = <String>{};

    for (final AssociationJoinRequestSummary request in requests) {
      if (!requestIds.add(request.requestId)) {
        issues.add(AssociationJoinRequestsDataIssue.duplicateRequestId);
        break;
      }
    }

    final bool hasInvalidRequest = requests.any((
      AssociationJoinRequestSummary request,
    ) {
      return request.requestId.trim().isEmpty ||
          request.userId.trim().isEmpty ||
          request.fullName.trim().isEmpty ||
          request.initials.trim().isEmpty ||
          request.requestedShares <= 0;
    });

    if (hasInvalidRequest) {
      issues.add(AssociationJoinRequestsDataIssue.invalidRequest);
    }

    if (!permissions.canManage && permissions.canReviewJoinRequests) {
      issues.add(AssociationJoinRequestsDataIssue.invalidPermissions);
    }

    return List<AssociationJoinRequestsDataIssue>.unmodifiable(issues);
  }

  bool get hasInconsistentData {
    return dataIssues.isNotEmpty;
  }

  AssociationJoinRequestSummary? requestById(String requestId) {
    for (final AssociationJoinRequestSummary request in requests) {
      if (request.requestId == requestId) {
        return request;
      }
    }

    return null;
  }

  AssociationJoinRequestsData copyWith({
    String? associationId,
    String? displayId,
    AssociationLifecycleStatus? status,
    int? totalShares,
    int? filledShares,
    int? availableShares,
    AssociationJoinRequestPermissions? permissions,
    List<AssociationJoinRequestSummary>? requests,
  }) {
    return AssociationJoinRequestsData(
      associationId: associationId ?? this.associationId,
      displayId: displayId ?? this.displayId,
      status: status ?? this.status,
      totalShares: totalShares ?? this.totalShares,
      filledShares: filledShares ?? this.filledShares,
      availableShares: availableShares ?? this.availableShares,
      permissions: permissions ?? this.permissions,
      requests: requests ?? this.requests,
    );
  }
}

enum AssociationJoinRequestsFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  unavailable,
  inconsistentData,
  unknown,
}

class AssociationJoinRequestsFailure implements Exception {
  const AssociationJoinRequestsFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const AssociationJoinRequestsFailure.notFound()
    : type = AssociationJoinRequestsFailureType.notFound,
      message = 'This Jam3ete could not be found.',
      canRetry = false;

  const AssociationJoinRequestsFailure.permissionDenied()
    : type = AssociationJoinRequestsFailureType.permissionDenied,
      message = 'Only the Jam3ete owner can review join requests.',
      canRetry = false;

  const AssociationJoinRequestsFailure.managementDisabled()
    : type = AssociationJoinRequestsFailureType.managementDisabled,
      message = 'Join-request management is currently unavailable.',
      canRetry = false;

  const AssociationJoinRequestsFailure.unavailable()
    : type = AssociationJoinRequestsFailureType.unavailable,
      message = 'Join requests are temporarily unavailable.',
      canRetry = true;

  const AssociationJoinRequestsFailure.inconsistentData()
    : type = AssociationJoinRequestsFailureType.inconsistentData,
      message = 'Join-request data is currently inconsistent.',
      canRetry = true;

  const AssociationJoinRequestsFailure.unknown()
    : type = AssociationJoinRequestsFailureType.unknown,
      message = 'Something went wrong while loading join requests.',
      canRetry = true;

  final AssociationJoinRequestsFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

enum AssociationJoinRequestActionType { approve, reject }

enum AssociationJoinRequestActionStatus { idle, working, success, failure }

enum AssociationJoinRequestActionFailureType {
  validation,
  forbidden,
  notFound,
  insufficientCapacity,
  conflict,
  lifecycleReadOnly,
  unavailable,
  unknown,
}

class AssociationJoinRequestActionFailure implements Exception {
  const AssociationJoinRequestActionFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const AssociationJoinRequestActionFailure.validation()
    : type = AssociationJoinRequestActionFailureType.validation,
      message = 'The join request is not valid.',
      canRetry = false;

  const AssociationJoinRequestActionFailure.forbidden()
    : type = AssociationJoinRequestActionFailureType.forbidden,
      message = 'You are not allowed to process this join request.',
      canRetry = false;

  const AssociationJoinRequestActionFailure.notFound()
    : type = AssociationJoinRequestActionFailureType.notFound,
      message = 'This join request no longer exists.',
      canRetry = false;

  const AssociationJoinRequestActionFailure.insufficientCapacity()
    : type = AssociationJoinRequestActionFailureType.insufficientCapacity,
      message = 'There are not enough available shares for this request.',
      canRetry = false;

  const AssociationJoinRequestActionFailure.conflict()
    : type = AssociationJoinRequestActionFailureType.conflict,
      message =
          'The Jam3ete changed while this request was being processed. Refresh and try again.',
      canRetry = true;

  const AssociationJoinRequestActionFailure.lifecycleReadOnly()
    : type = AssociationJoinRequestActionFailureType.lifecycleReadOnly,
      message = 'This Jam3ete no longer allows join-request changes.',
      canRetry = false;

  const AssociationJoinRequestActionFailure.unavailable()
    : type = AssociationJoinRequestActionFailureType.unavailable,
      message = 'The request could not be processed right now.',
      canRetry = true;

  const AssociationJoinRequestActionFailure.unknown()
    : type = AssociationJoinRequestActionFailureType.unknown,
      message = 'Something went wrong while processing the request.',
      canRetry = true;

  final AssociationJoinRequestActionFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class AssociationJoinRequestActionResult {
  const AssociationJoinRequestActionResult({
    required this.associationId,
    required this.requestId,
    required this.actionType,
    required this.applicantName,
    required this.requestedShares,
    this.approvedMemberId,
    this.receivingTurnsNeeded = 0,
  });

  final String associationId;
  final String requestId;

  final AssociationJoinRequestActionType actionType;

  final String applicantName;
  final int requestedShares;

  final String? approvedMemberId;
  final int receivingTurnsNeeded;

  bool get isApproval {
    return actionType == AssociationJoinRequestActionType.approve;
  }

  bool get canAssignReceivingTurn {
    return isApproval &&
        approvedMemberId != null &&
        approvedMemberId!.trim().isNotEmpty &&
        receivingTurnsNeeded > 0;
  }
}

class AssociationJoinRequestActionState {
  const AssociationJoinRequestActionState({
    this.status = AssociationJoinRequestActionStatus.idle,
    this.requestId,
    this.actionType,
    this.result,
    this.failure,
  });

  final AssociationJoinRequestActionStatus status;

  final String? requestId;
  final AssociationJoinRequestActionType? actionType;

  final AssociationJoinRequestActionResult? result;
  final AssociationJoinRequestActionFailure? failure;

  bool get isWorking {
    return status == AssociationJoinRequestActionStatus.working;
  }

  bool isWorkingFor(String targetRequestId) {
    return isWorking && requestId == targetRequestId;
  }

  bool get isSuccess {
    return status == AssociationJoinRequestActionStatus.success;
  }

  bool get isFailure {
    return status == AssociationJoinRequestActionStatus.failure;
  }

  AssociationJoinRequestActionState copyWith({
    AssociationJoinRequestActionStatus? status,
    String? requestId,
    bool clearRequestId = false,
    AssociationJoinRequestActionType? actionType,
    bool clearActionType = false,
    AssociationJoinRequestActionResult? result,
    bool clearResult = false,
    AssociationJoinRequestActionFailure? failure,
    bool clearFailure = false,
  }) {
    return AssociationJoinRequestActionState(
      status: status ?? this.status,
      requestId: clearRequestId ? null : requestId ?? this.requestId,
      actionType: clearActionType ? null : actionType ?? this.actionType,
      result: clearResult ? null : result ?? this.result,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
