import 'package:darra_app/core/localization/l10n.dart';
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
    return L10n.current.sharesCount(requestedShares);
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

  AssociationInvitationsFailure.notFound()
    : type = AssociationInvitationsFailureType.notFound,
      message = L10n.current.jam3eteNotFound,
      canRetry = false;

  AssociationInvitationsFailure.permissionDenied()
    : type = AssociationInvitationsFailureType.permissionDenied,
      message = L10n.current.invitationsOwnerOnly,
      canRetry = false;

  AssociationInvitationsFailure.managementDisabled()
    : type = AssociationInvitationsFailureType.managementDisabled,
      message = L10n.current.invitationsUnavailable,
      canRetry = false;

  AssociationInvitationsFailure.inconsistentData()
    : type = AssociationInvitationsFailureType.inconsistentData,
      message = L10n.current.invitationDataIncomplete,
      canRetry = true;

  AssociationInvitationsFailure.unavailable()
    : type = AssociationInvitationsFailureType.unavailable,
      message = L10n.current.invitationTemporarilyUnavailable,
      canRetry = true;

  AssociationInvitationsFailure.unknown()
    : type = AssociationInvitationsFailureType.unknown,
      message = L10n.current.invitationsLoadUnknown,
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

  AssociationInvitationActionFailure.invalidUsername()
    : type = AssociationInvitationActionFailureType.invalidUsername,
      title = L10n.current.invalidUsernameTitle,
      message = L10n.current.invalidUsernameMessage,
      canRetry = false;

  AssociationInvitationActionFailure.invalidShareCount()
    : type = AssociationInvitationActionFailureType.invalidShareCount,
      title = L10n.current.invalidShareCountTitle,
      message = L10n.current.invalidInvitationShareCount,
      canRetry = false;

  AssociationInvitationActionFailure.userNotFound()
    : type = AssociationInvitationActionFailureType.userNotFound,
      title = L10n.current.userNotFoundTitle,
      message = L10n.current.userNotFoundMessage,
      canRetry = false;

  AssociationInvitationActionFailure.memberAlreadyExists()
    : type = AssociationInvitationActionFailureType.memberAlreadyExists,
      title = L10n.current.alreadyMemberTitle,
      message = L10n.current.userAlreadyMember,
      canRetry = false;

  AssociationInvitationActionFailure.duplicatePendingInvitation()
    : type = AssociationInvitationActionFailureType.duplicatePendingInvitation,
      title = L10n.current.invitationAlreadyPendingTitle,
      message = L10n.current.invitationAlreadyPendingMessage,
      canRetry = false;

  AssociationInvitationActionFailure.insufficientCapacity()
    : type = AssociationInvitationActionFailureType.insufficientCapacity,
      title = L10n.current.notEnoughSharesTitle,
      message = L10n.current.invitationSharesExceed,
      canRetry = false;

  AssociationInvitationActionFailure.forbidden()
    : type = AssociationInvitationActionFailureType.forbidden,
      title = L10n.current.actionNotAllowedTitle,
      message = L10n.current.noPermissionAction,
      canRetry = false;

  AssociationInvitationActionFailure.notFound()
    : type = AssociationInvitationActionFailureType.notFound,
      title = L10n.current.invitationNotFoundTitle,
      message = L10n.current.invitationNoLongerExists,
      canRetry = false;

  AssociationInvitationActionFailure.conflict()
    : type = AssociationInvitationActionFailureType.conflict,
      title = L10n.current.invitationDataChangedTitle,
      message = L10n.current.invitationInfoChanged,
      canRetry = true;

  AssociationInvitationActionFailure.lifecycleReadOnly()
    : type = AssociationInvitationActionFailureType.lifecycleReadOnly,
      title = L10n.current.invitationsReadOnlyTitle,
      message = L10n.current.invitationsNotAllowedStatus,
      canRetry = false;

  AssociationInvitationActionFailure.unavailable()
    : type = AssociationInvitationActionFailureType.unavailable,
      title = L10n.current.actionTemporarilyUnavailableTitle,
      message = L10n.current.invitationActionUnavailable,
      canRetry = true;

  AssociationInvitationActionFailure.unknown()
    : type = AssociationInvitationActionFailureType.unknown,
      title = L10n.current.unableToProcessInvitationTitle,
      message = L10n.current.invitationUnexpectedError,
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
