import 'association_details_models.dart';

enum AssociationManagementInsightType {
  none,
  pendingJoinRequests,
  availableShares,
  readyToStart,
  activeCycle,
}

enum AssociationManagementFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  unavailable,
  unknown,
}

class AssociationManagementPermissions {
  const AssociationManagementPermissions({
    required this.canManage,
    required this.canManageMembers,
    required this.canManageSchedule,
    required this.canReviewJoinRequests,
    required this.canInviteMembers,
  });

  final bool canManage;
  final bool canManageMembers;
  final bool canManageSchedule;
  final bool canReviewJoinRequests;
  final bool canInviteMembers;

  bool get canOpenMembers {
    return canManage && canManageMembers;
  }

  bool get canOpenSchedule {
    return canManage && canManageSchedule;
  }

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
        canOpenInvitations;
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
  final int activeMembersCount;
  final int pendingJoinRequestsCount;

  final DateTime startDate;
  final int receivingDay;

  final AssociationManagementPermissions permissions;
  final AssociationManagementInsight insight;
  final AssociationManagementPrivateAccess? privateAccess;

  double get filledSharesProgress {
    if (totalShares <= 0) {
      return 0;
    }

    return (filledShares / totalShares).clamp(0, 1);
  }

  bool get isPrivate {
    return visibility == AssociationVisibility.private;
  }

  bool get hasAvailableShares {
    return availableShares > 0;
  }

  bool get hasPendingJoinRequests {
    return pendingJoinRequestsCount > 0;
  }

  bool get canShareInvitation {
    if (!permissions.canOpenInvitations) {
      return false;
    }

    if (visibility == AssociationVisibility.public) {
      return true;
    }

    return privateAccess?.canSharePrivateInvitation ?? false;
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
      message = 'Only the Jam3ete owner can access this management area.',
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
  String toString() {
    return message;
  }
}