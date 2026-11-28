import 'package:darra_app/core/localization/l10n.dart';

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
      ReceivedAssociationInvitationsTab.pending => L10n.current.statusPending,
      ReceivedAssociationInvitationsTab.history => L10n.current.tabHistory,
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
    return L10n.current.sharesCount(requestedShares);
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

  ReceivedAssociationInvitationsFailure.authenticationRequired()
    : type = ReceivedAssociationInvitationsFailureType.authenticationRequired,
      message = L10n.current.signInToViewInvitations,
      canRetry = false;

  ReceivedAssociationInvitationsFailure.inconsistentData()
    : type = ReceivedAssociationInvitationsFailureType.inconsistentData,
      message = L10n.current.invitationDataIncomplete,
      canRetry = true;

  ReceivedAssociationInvitationsFailure.unavailable()
    : type = ReceivedAssociationInvitationsFailureType.unavailable,
      message = L10n.current.receivedInvitationsUnavailable,
      canRetry = true;

  ReceivedAssociationInvitationsFailure.unknown()
    : type = ReceivedAssociationInvitationsFailureType.unknown,
      message = L10n.current.receivedInvitationsLoadUnknown,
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

  ReceivedAssociationInvitationActionFailure.invitationNotFound()
    : type = ReceivedAssociationInvitationActionFailureType.invitationNotFound,
      title = L10n.current.invitationNotFoundTitle,
      message = L10n.current.invitationNoLongerExists,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.invitationAlreadyProcessed()
    : type = ReceivedAssociationInvitationActionFailureType
          .invitationAlreadyProcessed,
      title = L10n.current.invitationAlreadyProcessedTitle,
      message = L10n.current.invitationAlreadyProcessedMessage,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.invitationExpired()
    : type = ReceivedAssociationInvitationActionFailureType.invitationExpired,
      title = L10n.current.invitationExpiredTitle,
      message = L10n.current.invitationNoLongerActive,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.alreadyMember()
    : type = ReceivedAssociationInvitationActionFailureType.alreadyMember,
      title = L10n.current.alreadyMemberTitle,
      message = L10n.current.youAreAlreadyMember,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.insufficientCapacity()
    : type =
          ReceivedAssociationInvitationActionFailureType.insufficientCapacity,
      title = L10n.current.sharesNoLongerAvailableTitle,
      message = L10n.current.notEnoughSharesToAccept,
      canRetry = true;

  ReceivedAssociationInvitationActionFailure.forbidden()
    : type = ReceivedAssociationInvitationActionFailureType.forbidden,
      title = L10n.current.actionNotAllowedTitle,
      message = L10n.current.notAllowedRespondInvitation,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.lifecycleReadOnly()
    : type = ReceivedAssociationInvitationActionFailureType.lifecycleReadOnly,
      title = L10n.current.invitationUnavailableTitle,
      message = L10n.current.invitationAcceptanceNotAllowed,
      canRetry = false;

  ReceivedAssociationInvitationActionFailure.conflict()
    : type = ReceivedAssociationInvitationActionFailureType.conflict,
      title = L10n.current.invitationChangedTitle,
      message = L10n.current.invitationInfoChanged,
      canRetry = true;

  ReceivedAssociationInvitationActionFailure.unavailable()
    : type = ReceivedAssociationInvitationActionFailureType.unavailable,
      title = L10n.current.actionTemporarilyUnavailableTitle,
      message = L10n.current.invitationActionUnavailable,
      canRetry = true;

  ReceivedAssociationInvitationActionFailure.unknown()
    : type = ReceivedAssociationInvitationActionFailureType.unknown,
      title = L10n.current.unableToProcessInvitationTitle,
      message = L10n.current.invitationUnexpectedError,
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
