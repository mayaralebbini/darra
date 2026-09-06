import 'association_details_models.dart';

enum AssociationManagementActorRole { owner, member }

enum AssociationManagementInsightType {
  none,
  pendingJoinRequests,
  availableShares,
  readyToStart,
  readinessIncomplete,
  activeCycle,
}

enum AssociationManagementFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  unavailable,
  unknown,
}

class AssociationManagementReadiness {
  const AssociationManagementReadiness({
    required this.isComplete,
    required this.sharesAssigned,
    required this.membersApproved,
    required this.invitationsResolved,
    required this.turnsAssigned,
    required this.paymentCardsReady,
    required this.missingItems,
  });

  const AssociationManagementReadiness.empty()
    : isComplete = false,
      sharesAssigned = false,
      membersApproved = false,
      invitationsResolved = false,
      turnsAssigned = false,
      paymentCardsReady = false,
      missingItems = const <String>[];

  final bool isComplete;
  final bool sharesAssigned;
  final bool membersApproved;
  final bool invitationsResolved;
  final bool turnsAssigned;
  final bool paymentCardsReady;
  final List<String> missingItems;
}

class AssociationOwnedShare {
  const AssociationOwnedShare({
    required this.shareId,
    required this.shareNumber,
    required this.receivingTurnNumber,
  });

  final String shareId;
  final int shareNumber;
  final int? receivingTurnNumber;
}

class AssociationWithdrawalResult {
  const AssociationWithdrawalResult({
    required this.remainingShares,
    required this.membershipStatus,
  });

  final int remainingShares;
  final String membershipStatus;

  bool get membershipEnded {
    return membershipStatus == 'WITHDRAWN';
  }
}

class AssociationManagementPermissions {
  const AssociationManagementPermissions({
    required this.canManage,
    required this.canManageMembers,
    required this.canManageSchedule,
    required this.canReviewJoinRequests,
    required this.canInviteMembers,
    this.canWithdrawShares = false,
    this.canCancelAssociation = false,
  });

  final bool canManage;
  final bool canManageMembers;
  final bool canManageSchedule;
  final bool canReviewJoinRequests;
  final bool canInviteMembers;
  final bool canWithdrawShares;
  final bool canCancelAssociation;

  bool get canOpenMembers => canManage && canManageMembers;

  bool get canOpenSchedule => canManage && canManageSchedule;

  bool get canOpenJoinRequests {
    return canManage && canReviewJoinRequests;
  }

  bool get canOpenInvitations {
    return canManage && canInviteMembers;
  }

  bool get hasAnyAvailableAction {
    return canOpenMembers ||
        canOpenSchedule ||
        canOpenJoinRequests ||
        canOpenInvitations ||
        canWithdrawShares ||
        canCancelAssociation;
  }
}

class AssociationManagementPrivateAccess {
  const AssociationManagementPrivateAccess({
    required this.joinCodeAvailable,
    required this.invitationsAvailable,
  });

  final bool joinCodeAvailable;
  final bool invitationsAvailable;

  bool get canSharePrivateInvitation {
    return joinCodeAvailable && invitationsAvailable;
  }
}

class AssociationManagementInsight {
  const AssociationManagementInsight({
    required this.type,
    required this.title,
    required this.message,
  });

  const AssociationManagementInsight.hidden()
    : type = AssociationManagementInsightType.none,
      title = '',
      message = '';

  final AssociationManagementInsightType type;
  final String title;
  final String message;

  bool get isVisible {
    return type != AssociationManagementInsightType.none &&
        title.trim().isNotEmpty &&
        message.trim().isNotEmpty;
  }
}

class AssociationManagementData {
  const AssociationManagementData({
    required this.associationId,
    required this.displayId,
    required this.name,
    required this.visibility,
    required this.status,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.activeMembersCount,
    required this.pendingJoinRequestsCount,
    required this.startDate,
    required this.receivingDay,
    required this.permissions,
    required this.insight,
    this.actorRole = AssociationManagementActorRole.owner,
    this.readiness = const AssociationManagementReadiness.empty(),
    this.ownedShares = const <AssociationOwnedShare>[],
    this.privateAccess,
  });

  final String associationId;
  final AssociationManagementActorRole actorRole;
  final String displayId;
  final String name;

  final AssociationVisibility visibility;
  final AssociationLifecycleStatus status;

  final int totalShares;
  final int filledShares;
  final int availableShares;
  final int activeMembersCount;
  final int pendingJoinRequestsCount;

  final DateTime startDate;
  final int receivingDay;

  final AssociationManagementReadiness readiness;
  final List<AssociationOwnedShare> ownedShares;

  final AssociationManagementPermissions permissions;
  final AssociationManagementInsight insight;
  final AssociationManagementPrivateAccess? privateAccess;

  bool get isOwner => actorRole == AssociationManagementActorRole.owner;

  bool get isMember => actorRole == AssociationManagementActorRole.member;

  double get filledSharesProgress {
    if (totalShares <= 0) {
      return 0;
    }

    return (filledShares / totalShares).clamp(0, 1);
  }

  bool get isPrivate {
    return visibility == AssociationVisibility.private;
  }

  bool get hasAvailableShares => availableShares > 0;

  bool get hasPendingJoinRequests => pendingJoinRequestsCount > 0;

  bool get showReadiness {
    return status == AssociationLifecycleStatus.draft ||
        status == AssociationLifecycleStatus.openForJoining ||
        status == AssociationLifecycleStatus.full ||
        status == AssociationLifecycleStatus.readyToStart;
  }

  bool get canShareInvitation {
    return isPrivate &&
        permissions.canOpenInvitations &&
        (privateAccess?.canSharePrivateInvitation ?? false);
  }
}

class AssociationManagementLoadFailure implements Exception {
  const AssociationManagementLoadFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const AssociationManagementLoadFailure.notFound()
    : type = AssociationManagementFailureType.notFound,
      message = 'This Jam3ete could not be found.',
      canRetry = false;

  const AssociationManagementLoadFailure.permissionDenied()
    : type = AssociationManagementFailureType.permissionDenied,
      message =
          'You are not authorized to access this Jam3ete management area.',
      canRetry = false;

  const AssociationManagementLoadFailure.managementDisabled()
    : type = AssociationManagementFailureType.managementDisabled,
      message = 'Management actions are currently unavailable.',
      canRetry = false;

  const AssociationManagementLoadFailure.unavailable()
    : type = AssociationManagementFailureType.unavailable,
      message = 'Management data is temporarily unavailable.',
      canRetry = true;

  const AssociationManagementLoadFailure.unknown()
    : type = AssociationManagementFailureType.unknown,
      message = 'Something went wrong while loading management data.',
      canRetry = true;

  final AssociationManagementFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() => message;
}

class AssociationManagementActionFailure implements Exception {
  const AssociationManagementActionFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
