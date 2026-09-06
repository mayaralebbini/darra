import 'association_details_models.dart';

enum AssociationInvitationStatus { pending, accepted, declined, cancelled }

extension AssociationInvitationStatusDetails on AssociationInvitationStatus {
  String get label {
    return switch (this) {
      AssociationInvitationStatus.pending => 'PENDING',
      AssociationInvitationStatus.accepted => 'ACCEPTED',
      AssociationInvitationStatus.declined => 'DECLINED',
      AssociationInvitationStatus.cancelled => 'CANCELLED',
    };
  }
}

enum AssociationInvitationsFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  inconsistentData,
  unavailable,
  unknown,
}

enum AssociationInvitationActionType { send, cancel }

enum AssociationInvitationActionStatus { idle, submitting, success, failure }

enum AssociationInvitationActionFailureType {
  invalidUsername,
  invalidShareCount,
  userNotFound,
  memberAlreadyExists,
  duplicatePendingInvitation,
  insufficientCapacity,
  forbidden,
  notFound,
  conflict,
  lifecycleReadOnly,
  unavailable,
  unknown,
}

class AssociationInvitationsPermissions {
  const AssociationInvitationsPermissions({
    required this.canManage,
    required this.canInviteMembers,
  });

  final bool canManage;
  final bool canInviteMembers;

  bool get canOpenInvitations {
    return canManage && canInviteMembers;
  }
}

class AssociationInvitationSummary {
  const AssociationInvitationSummary({
    required this.invitationId,
    required this.userId,
    required this.username,
    required this.fullName,
    required this.initials,
    required this.requestedShares,
    required this.sentAt,
    required this.status,
    this.avatarUrl,
  });

  final String invitationId;
  final String userId;

  final String username;
  final String fullName;
  final String initials;
  final String? avatarUrl;

  final int requestedShares;
  final DateTime sentAt;

  final AssociationInvitationStatus status;

  bool get isPending {
    return status == AssociationInvitationStatus.pending;
  }

  String get sharesLabel {
    return requestedShares == 1 ? '1 Share' : '$requestedShares Shares';
  }

  AssociationInvitationSummary copyWith({
    String? invitationId,
    String? userId,
    String? username,
    String? fullName,
    String? initials,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    int? requestedShares,
    DateTime? sentAt,
    AssociationInvitationStatus? status,
  }) {
    return AssociationInvitationSummary(
      invitationId: invitationId ?? this.invitationId,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      avatarUrl: clearAvatarUrl ? null : avatarUrl ?? this.avatarUrl,
      requestedShares: requestedShares ?? this.requestedShares,
      sentAt: sentAt ?? this.sentAt,
      status: status ?? this.status,
    );
  }
}

class AssociationPrivateInvitationAccess {
  const AssociationPrivateInvitationAccess({
    required this.joinCode,
    required this.canCopyCode,
    required this.canShareCode,
  });

  final String joinCode;
  final bool canCopyCode;
  final bool canShareCode;

  bool get hasJoinCode {
    return joinCode.trim().isNotEmpty;
  }
}

class AssociationInvitationsData {
  const AssociationInvitationsData({
    required this.associationId,
    required this.displayId,
    required this.name,
    required this.visibility,
    required this.status,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.permissions,
    required this.invitations,
    this.privateAccess,
  });

  final String associationId;
  final String displayId;
  final String name;

  final AssociationVisibility visibility;
  final AssociationLifecycleStatus status;

  final int totalShares;
  final int filledShares;
  final int availableShares;

  final AssociationInvitationsPermissions permissions;

  final AssociationPrivateInvitationAccess? privateAccess;

  final List<AssociationInvitationSummary> invitations;

  bool get isPrivate {
    return visibility == AssociationVisibility.private;
  }

  bool get lifecycleAllowsNewInvitations {
    return status == AssociationLifecycleStatus.openForJoining;
  }

  bool get canSendInvitation {
    return permissions.canOpenInvitations &&
        lifecycleAllowsNewInvitations &&
        availableShares > 0;
  }

  bool get isReadOnly {
    return !lifecycleAllowsNewInvitations;
  }

  List<AssociationInvitationSummary> get pendingInvitations {
    return invitations
        .where((AssociationInvitationSummary invitation) {
          return invitation.isPending;
        })
        .toList(growable: false);
  }

  int get pendingInvitationsCount {
    return pendingInvitations.length;
  }

  bool get hasInvitations {
    return invitations.isNotEmpty;
  }

  bool get hasPendingInvitations {
    return pendingInvitations.isNotEmpty;
  }

  bool hasPendingInvitationForUsername(String username) {
    final String normalizedUsername = username.trim().toLowerCase();

    return invitations.any((AssociationInvitationSummary invitation) {
      return invitation.isPending &&
          invitation.username.trim().toLowerCase() == normalizedUsername;
    });
  }

  AssociationInvitationSummary? invitationById(String invitationId) {
    for (final AssociationInvitationSummary invitation in invitations) {
      if (invitation.invitationId == invitationId) {
        return invitation;
      }
    }

    return null;
  }

  bool get hasInvalidCapacity {
    return totalShares <= 0 ||
        filledShares < 0 ||
        availableShares < 0 ||
        filledShares > totalShares ||
        availableShares > totalShares ||
        filledShares + availableShares != totalShares;
  }

  bool get hasDuplicateInvitationIds {
    final Set<String> ids = <String>{};

    for (final AssociationInvitationSummary invitation in invitations) {
      if (!ids.add(invitation.invitationId)) {
        return true;
      }
    }

    return false;
  }

  bool get hasInvalidInvitation {
    return invitations.any((AssociationInvitationSummary invitation) {
      return invitation.invitationId.trim().isEmpty ||
          invitation.userId.trim().isEmpty ||
          invitation.username.trim().isEmpty ||
          invitation.fullName.trim().isEmpty ||
          invitation.initials.trim().isEmpty ||
          invitation.requestedShares <= 0;
    });
  }

  bool get hasInvalidPrivateAccess {
    if (!isPrivate) {
      return false;
    }

    if (privateAccess == null) {
      return true;
    }

    return !privateAccess!.hasJoinCode;
  }

  bool get hasInvalidPermissions {
    return !permissions.canManage && permissions.canInviteMembers;
  }

  bool get hasInconsistentData {
    return hasInvalidCapacity ||
        hasDuplicateInvitationIds ||
        hasInvalidInvitation ||
        hasInvalidPrivateAccess ||
        hasInvalidPermissions;
  }

  AssociationInvitationsData copyWith({
    String? associationId,
    String? displayId,
    String? name,
    AssociationVisibility? visibility,
    AssociationLifecycleStatus? status,
    int? totalShares,
    int? filledShares,
    int? availableShares,
    AssociationInvitationsPermissions? permissions,
    AssociationPrivateInvitationAccess? privateAccess,
    bool clearPrivateAccess = false,
    List<AssociationInvitationSummary>? invitations,
  }) {
    return AssociationInvitationsData(
      associationId: associationId ?? this.associationId,
      displayId: displayId ?? this.displayId,
      name: name ?? this.name,
      visibility: visibility ?? this.visibility,
      status: status ?? this.status,
      totalShares: totalShares ?? this.totalShares,
      filledShares: filledShares ?? this.filledShares,
      availableShares: availableShares ?? this.availableShares,
      permissions: permissions ?? this.permissions,
      privateAccess: clearPrivateAccess
          ? null
          : privateAccess ?? this.privateAccess,
      invitations: invitations ?? this.invitations,
    );
  }
}

class AssociationInvitationsFailure implements Exception {
  const AssociationInvitationsFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const AssociationInvitationsFailure.notFound()
    : type = AssociationInvitationsFailureType.notFound,
      message = 'This Jam3ete could not be found.',
      canRetry = false;

  const AssociationInvitationsFailure.permissionDenied()
    : type = AssociationInvitationsFailureType.permissionDenied,
      message = 'Only the Jam3ete owner can access member invitations.',
      canRetry = false;

  const AssociationInvitationsFailure.managementDisabled()
    : type = AssociationInvitationsFailureType.managementDisabled,
      message = 'Member invitations are currently unavailable.',
      canRetry = false;

  const AssociationInvitationsFailure.inconsistentData()
    : type = AssociationInvitationsFailureType.inconsistentData,
      message =
          'The returned invitation information is incomplete or inconsistent.',
      canRetry = true;

  const AssociationInvitationsFailure.unavailable()
    : type = AssociationInvitationsFailureType.unavailable,
      message = 'Invitation information is temporarily unavailable.',
      canRetry = true;

  const AssociationInvitationsFailure.unknown()
    : type = AssociationInvitationsFailureType.unknown,
      message = 'Something went wrong while loading invitations.',
      canRetry = true;

  final AssociationInvitationsFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class AssociationInvitationActionFailure implements Exception {
  const AssociationInvitationActionFailure({
    required this.type,
    required this.title,
    required this.message,
    required this.canRetry,
  });

  const AssociationInvitationActionFailure.invalidUsername()
    : type = AssociationInvitationActionFailureType.invalidUsername,
      title = 'Invalid Username',
      message = 'Enter a valid username.',
      canRetry = false;

  const AssociationInvitationActionFailure.invalidShareCount()
    : type = AssociationInvitationActionFailureType.invalidShareCount,
      title = 'Invalid Share Count',
      message = 'Enter a valid number of shares for this invitation.',
      canRetry = false;

  const AssociationInvitationActionFailure.userNotFound()
    : type = AssociationInvitationActionFailureType.userNotFound,
      title = 'User Not Found',
      message = 'No DARRA user was found with this username.',
      canRetry = false;

  const AssociationInvitationActionFailure.memberAlreadyExists()
    : type = AssociationInvitationActionFailureType.memberAlreadyExists,
      title = 'Already a Member',
      message = 'This user is already a member of this Jam3ete.',
      canRetry = false;

  const AssociationInvitationActionFailure.duplicatePendingInvitation()
    : type = AssociationInvitationActionFailureType.duplicatePendingInvitation,
      title = 'Invitation Already Pending',
      message = 'This user already has a pending invitation.',
      canRetry = false;

  const AssociationInvitationActionFailure.insufficientCapacity()
    : type = AssociationInvitationActionFailureType.insufficientCapacity,
      title = 'Not Enough Available Shares',
      message =
          'The requested share count exceeds the currently available shares.',
      canRetry = false;

  const AssociationInvitationActionFailure.forbidden()
    : type = AssociationInvitationActionFailureType.forbidden,
      title = 'Action Not Allowed',
      message = 'You do not have permission to perform this action.',
      canRetry = false;

  const AssociationInvitationActionFailure.notFound()
    : type = AssociationInvitationActionFailureType.notFound,
      title = 'Invitation Not Found',
      message = 'This invitation no longer exists.',
      canRetry = false;

  const AssociationInvitationActionFailure.conflict()
    : type = AssociationInvitationActionFailureType.conflict,
      title = 'Invitation Data Changed',
      message = 'The invitation information changed. Refresh and try again.',
      canRetry = true;

  const AssociationInvitationActionFailure.lifecycleReadOnly()
    : type = AssociationInvitationActionFailureType.lifecycleReadOnly,
      title = 'Invitations Are Read-only',
      message =
          'New invitations are not allowed in the current Jam3ete status.',
      canRetry = false;

  const AssociationInvitationActionFailure.unavailable()
    : type = AssociationInvitationActionFailureType.unavailable,
      title = 'Action Temporarily Unavailable',
      message = 'The invitation action could not be completed right now.',
      canRetry = true;

  const AssociationInvitationActionFailure.unknown()
    : type = AssociationInvitationActionFailureType.unknown,
      title = 'Unable to Process Invitation',
      message =
          'An unexpected error occurred while processing this invitation.',
      canRetry = true;

  final AssociationInvitationActionFailureType type;
  final String title;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class AssociationInvitationActionResult {
  const AssociationInvitationActionResult({
    required this.associationId,
    required this.invitationId,
    required this.actionType,
    required this.username,
    required this.fullName,
    required this.requestedShares,
  });

  final String associationId;
  final String invitationId;

  final AssociationInvitationActionType actionType;

  final String username;
  final String fullName;
  final int requestedShares;

  bool get isSend {
    return actionType == AssociationInvitationActionType.send;
  }

  bool get isCancel {
    return actionType == AssociationInvitationActionType.cancel;
  }
}

class AssociationInvitationActionState {
  const AssociationInvitationActionState({
    this.status = AssociationInvitationActionStatus.idle,
    this.actionType,
    this.invitationId,
    this.result,
    this.failure,
  });

  final AssociationInvitationActionStatus status;
  final AssociationInvitationActionType? actionType;
  final String? invitationId;

  final AssociationInvitationActionResult? result;
  final AssociationInvitationActionFailure? failure;

  bool get isSubmitting {
    return status == AssociationInvitationActionStatus.submitting;
  }

  bool get isSuccess {
    return status == AssociationInvitationActionStatus.success;
  }

  bool get hasFailure {
    return status == AssociationInvitationActionStatus.failure &&
        failure != null;
  }

  bool isSubmittingFor(String targetInvitationId) {
    return isSubmitting && invitationId == targetInvitationId;
  }
}
