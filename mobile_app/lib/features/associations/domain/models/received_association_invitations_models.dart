enum ReceivedAssociationInvitationStatus {
  pending,
  accepted,
  declined,
  cancelled,
  expired,
}

extension ReceivedAssociationInvitationStatusDetails
    on ReceivedAssociationInvitationStatus {
  String get label {
    return switch (this) {
      ReceivedAssociationInvitationStatus.pending => 'PENDING',
      ReceivedAssociationInvitationStatus.accepted => 'ACCEPTED',
      ReceivedAssociationInvitationStatus.declined => 'DECLINED',
      ReceivedAssociationInvitationStatus.cancelled => 'CANCELLED',
      ReceivedAssociationInvitationStatus.expired => 'EXPIRED',
    };
  }
}

enum ReceivedAssociationInvitationsTab { pending, history }

extension ReceivedAssociationInvitationsTabDetails
    on ReceivedAssociationInvitationsTab {
  String get label {
    return switch (this) {
      ReceivedAssociationInvitationsTab.pending => 'Pending',
      ReceivedAssociationInvitationsTab.history => 'History',
    };
  }
}

class ReceivedAssociationInvitation {
  const ReceivedAssociationInvitation({
    required this.invitationId,
    required this.associationId,
    required this.displayId,
    required this.associationName,
    required this.inviterName,
    required this.inviterInitials,
    required this.requestedShares,
    required this.monthlyContribution,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.plannedStartDate,
    required this.sentAt,
    required this.status,
    required this.alreadyMember,
    this.expiresAt,
    this.viewDetailsAllowed,
    this.acceptAllowed,
    this.declineAllowed,
  });

  final String invitationId;

  final String associationId;
  final String displayId;
  final String associationName;

  final String inviterName;
  final String inviterInitials;

  final int requestedShares;

  final double monthlyContribution;

  final int totalShares;
  final int filledShares;
  final int availableShares;

  final DateTime plannedStartDate;
  final DateTime sentAt;
  final DateTime? expiresAt;

  final ReceivedAssociationInvitationStatus status;

  final bool alreadyMember;

  final bool? viewDetailsAllowed;
  final bool? acceptAllowed;
  final bool? declineAllowed;

  bool get hasExpiredByDate {
    final DateTime? expiration = expiresAt;

    if (expiration == null) {
      return false;
    }

    return !expiration.isAfter(DateTime.now());
  }

  bool get isExpired {
    return status == ReceivedAssociationInvitationStatus.expired ||
        (status == ReceivedAssociationInvitationStatus.pending &&
            hasExpiredByDate);
  }

  bool get isPending {
    return status == ReceivedAssociationInvitationStatus.pending && !isExpired;
  }

  bool get isHistory {
    return !isPending;
  }

  bool get canViewDetails {
    return viewDetailsAllowed ?? (isPending && !alreadyMember);
  }

  bool get canAccept {
    return acceptAllowed ?? (isPending && !alreadyMember);
  }

  bool get canDecline {
    return declineAllowed ?? (isPending && !alreadyMember);
  }

  String get effectiveStatusLabel {
    if (isExpired) {
      return ReceivedAssociationInvitationStatus.expired.label;
    }

    return status.label;
  }

  String get requestedSharesLabel {
    return requestedShares == 1 ? '1 Share' : '$requestedShares Shares';
  }

  bool get hasInvalidCapacity {
    return totalShares <= 0 ||
        filledShares < 0 ||
        availableShares < 0 ||
        filledShares > totalShares ||
        availableShares > totalShares ||
        filledShares + availableShares != totalShares;
  }

  bool get hasInvalidData {
    return invitationId.trim().isEmpty ||
        associationId.trim().isEmpty ||
        displayId.trim().isEmpty ||
        associationName.trim().isEmpty ||
        inviterName.trim().isEmpty ||
        inviterInitials.trim().isEmpty ||
        requestedShares <= 0 ||
        monthlyContribution < 0 ||
        hasInvalidCapacity;
  }

  ReceivedAssociationInvitation copyWith({
    String? invitationId,
    String? associationId,
    String? displayId,
    String? associationName,
    String? inviterName,
    String? inviterInitials,
    int? requestedShares,
    double? monthlyContribution,
    int? totalShares,
    int? filledShares,
    int? availableShares,
    DateTime? plannedStartDate,
    DateTime? sentAt,
    DateTime? expiresAt,
    bool clearExpiresAt = false,
    ReceivedAssociationInvitationStatus? status,
    bool? alreadyMember,
    bool? viewDetailsAllowed,
    bool? acceptAllowed,
    bool? declineAllowed,
  }) {
    return ReceivedAssociationInvitation(
      invitationId: invitationId ?? this.invitationId,
      associationId: associationId ?? this.associationId,
      displayId: displayId ?? this.displayId,
      associationName: associationName ?? this.associationName,
      inviterName: inviterName ?? this.inviterName,
      inviterInitials: inviterInitials ?? this.inviterInitials,
      requestedShares: requestedShares ?? this.requestedShares,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      totalShares: totalShares ?? this.totalShares,
      filledShares: filledShares ?? this.filledShares,
      availableShares: availableShares ?? this.availableShares,
      plannedStartDate: plannedStartDate ?? this.plannedStartDate,
      sentAt: sentAt ?? this.sentAt,
      expiresAt: clearExpiresAt ? null : expiresAt ?? this.expiresAt,
      status: status ?? this.status,
      alreadyMember: alreadyMember ?? this.alreadyMember,
      viewDetailsAllowed: viewDetailsAllowed ?? this.viewDetailsAllowed,
      acceptAllowed: acceptAllowed ?? this.acceptAllowed,
      declineAllowed: declineAllowed ?? this.declineAllowed,
    );
  }
}

class ReceivedAssociationInvitationsData {
  const ReceivedAssociationInvitationsData({required this.invitations});

  final List<ReceivedAssociationInvitation> invitations;

  List<ReceivedAssociationInvitation> get pendingInvitations {
    return invitations
        .where(
          (ReceivedAssociationInvitation invitation) => invitation.isPending,
        )
        .toList(growable: false);
  }

  List<ReceivedAssociationInvitation> get historyInvitations {
    return invitations
        .where(
          (ReceivedAssociationInvitation invitation) => invitation.isHistory,
        )
        .toList(growable: false);
  }

  int get pendingCount {
    return pendingInvitations.length;
  }

  bool get hasPendingInvitations {
    return pendingInvitations.isNotEmpty;
  }

  bool get hasHistory {
    return historyInvitations.isNotEmpty;
  }

  ReceivedAssociationInvitation? invitationById(String invitationId) {
    for (final ReceivedAssociationInvitation invitation in invitations) {
      if (invitation.invitationId == invitationId) {
        return invitation;
      }
    }

    return null;
  }

  ReceivedAssociationInvitation? pendingInvitationForAssociation(
    String associationId,
  ) {
    for (final ReceivedAssociationInvitation invitation in invitations) {
      if (invitation.associationId == associationId && invitation.isPending) {
        return invitation;
      }
    }

    return null;
  }

  bool get hasDuplicateInvitationIds {
    final Set<String> ids = <String>{};

    for (final ReceivedAssociationInvitation invitation in invitations) {
      if (!ids.add(invitation.invitationId)) {
        return true;
      }
    }

    return false;
  }

  bool get hasInvalidInvitation {
    return invitations.any(
      (ReceivedAssociationInvitation invitation) => invitation.hasInvalidData,
    );
  }

  bool get hasInconsistentData {
    return hasDuplicateInvitationIds || hasInvalidInvitation;
  }

  ReceivedAssociationInvitationsData copyWith({
    List<ReceivedAssociationInvitation>? invitations,
  }) {
    return ReceivedAssociationInvitationsData(
      invitations: invitations ?? this.invitations,
    );
  }
}

enum ReceivedAssociationInvitationsFailureType {
  authenticationRequired,
  inconsistentData,
  unavailable,
  unknown,
}

class ReceivedAssociationInvitationsFailure implements Exception {
  const ReceivedAssociationInvitationsFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const ReceivedAssociationInvitationsFailure.authenticationRequired()
    : type = ReceivedAssociationInvitationsFailureType.authenticationRequired,
      message = 'Please sign in to view your Jam3ete invitations.',
      canRetry = false;

  const ReceivedAssociationInvitationsFailure.inconsistentData()
    : type = ReceivedAssociationInvitationsFailureType.inconsistentData,
      message =
          'The returned invitation information is incomplete or inconsistent.',
      canRetry = true;

  const ReceivedAssociationInvitationsFailure.unavailable()
    : type = ReceivedAssociationInvitationsFailureType.unavailable,
      message = 'Your Jam3ete invitations are temporarily unavailable.',
      canRetry = true;

  const ReceivedAssociationInvitationsFailure.unknown()
    : type = ReceivedAssociationInvitationsFailureType.unknown,
      message = 'Something went wrong while loading your invitations.',
      canRetry = true;

  final ReceivedAssociationInvitationsFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

enum ReceivedAssociationInvitationActionType { accept, decline }

enum ReceivedAssociationInvitationActionStatus {
  idle,
  submitting,
  success,
  failure,
}

enum ReceivedAssociationInvitationActionFailureType {
  invitationNotFound,
  invitationAlreadyProcessed,
  invitationExpired,
  alreadyMember,
  insufficientCapacity,
  forbidden,
  lifecycleReadOnly,
  conflict,
  unavailable,
  unknown,
}

class ReceivedAssociationInvitationActionFailure implements Exception {
  const ReceivedAssociationInvitationActionFailure({
    required this.type,
    required this.title,
    required this.message,
    required this.canRetry,
  });

  const ReceivedAssociationInvitationActionFailure.invitationNotFound()
    : type = ReceivedAssociationInvitationActionFailureType.invitationNotFound,
      title = 'Invitation Not Found',
      message = 'This invitation no longer exists.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.invitationAlreadyProcessed()
    : type = ReceivedAssociationInvitationActionFailureType
          .invitationAlreadyProcessed,
      title = 'Invitation Already Processed',
      message =
          'This invitation has already been accepted, declined, cancelled, or expired.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.invitationExpired()
    : type = ReceivedAssociationInvitationActionFailureType.invitationExpired,
      title = 'Invitation Expired',
      message = 'This invitation is no longer active.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.alreadyMember()
    : type = ReceivedAssociationInvitationActionFailureType.alreadyMember,
      title = 'Already a Member',
      message = 'You are already a member of this Jam3ete.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.insufficientCapacity()
    : type =
          ReceivedAssociationInvitationActionFailureType.insufficientCapacity,
      title = 'Shares No Longer Available',
      message =
          'There are not enough available shares to accept this invitation.',
      canRetry = true;

  const ReceivedAssociationInvitationActionFailure.forbidden()
    : type = ReceivedAssociationInvitationActionFailureType.forbidden,
      title = 'Action Not Allowed',
      message = 'You are not allowed to respond to this invitation.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.lifecycleReadOnly()
    : type = ReceivedAssociationInvitationActionFailureType.lifecycleReadOnly,
      title = 'Invitation Unavailable',
      message = 'This Jam3ete no longer allows invitation acceptance.',
      canRetry = false;

  const ReceivedAssociationInvitationActionFailure.conflict()
    : type = ReceivedAssociationInvitationActionFailureType.conflict,
      title = 'Invitation Changed',
      message = 'The invitation information changed. Refresh and try again.',
      canRetry = true;

  const ReceivedAssociationInvitationActionFailure.unavailable()
    : type = ReceivedAssociationInvitationActionFailureType.unavailable,
      title = 'Action Temporarily Unavailable',
      message = 'The invitation action could not be completed right now.',
      canRetry = true;

  const ReceivedAssociationInvitationActionFailure.unknown()
    : type = ReceivedAssociationInvitationActionFailureType.unknown,
      title = 'Unable to Process Invitation',
      message =
          'An unexpected error occurred while processing this invitation.',
      canRetry = true;

  final ReceivedAssociationInvitationActionFailureType type;
  final String title;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class ReceivedAssociationInvitationActionResult {
  const ReceivedAssociationInvitationActionResult({
    required this.invitationId,
    required this.associationId,
    required this.associationName,
    required this.requestedShares,
    required this.actionType,
    required this.status,
    this.membershipId,
  });

  final String invitationId;
  final String associationId;
  final String associationName;
  final int requestedShares;

  final ReceivedAssociationInvitationActionType actionType;
  final ReceivedAssociationInvitationStatus status;

  final String? membershipId;

  bool get isAccepted {
    return actionType == ReceivedAssociationInvitationActionType.accept;
  }

  bool get isDeclined {
    return actionType == ReceivedAssociationInvitationActionType.decline;
  }
}

class ReceivedAssociationInvitationActionState {
  const ReceivedAssociationInvitationActionState({
    this.status = ReceivedAssociationInvitationActionStatus.idle,
    this.actionType,
    this.invitationId,
    this.result,
    this.failure,
  });

  final ReceivedAssociationInvitationActionStatus status;
  final ReceivedAssociationInvitationActionType? actionType;
  final String? invitationId;

  final ReceivedAssociationInvitationActionResult? result;

  final ReceivedAssociationInvitationActionFailure? failure;

  bool get isSubmitting {
    return status == ReceivedAssociationInvitationActionStatus.submitting;
  }

  bool get isSuccess {
    return status == ReceivedAssociationInvitationActionStatus.success;
  }

  bool get hasFailure {
    return status == ReceivedAssociationInvitationActionStatus.failure &&
        failure != null;
  }

  bool isSubmittingFor(String targetInvitationId) {
    return isSubmitting && invitationId == targetInvitationId;
  }
}
