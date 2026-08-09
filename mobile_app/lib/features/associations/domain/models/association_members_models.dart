import 'association_details_models.dart';

enum AssociationMemberRole { owner, member }

extension AssociationMemberRoleDetails on AssociationMemberRole {
  String get label {
    return switch (this) {
      AssociationMemberRole.owner => 'Owner',
      AssociationMemberRole.member => 'Member',
    };
  }
}

enum AssociationMemberContributionStatus {
  notStarted,
  due,
  paid,
  overdue,
  completed,
}

extension AssociationMemberContributionStatusDetails
    on AssociationMemberContributionStatus {
  String get label {
    return switch (this) {
      AssociationMemberContributionStatus.notStarted => 'Not Started',
      AssociationMemberContributionStatus.due => 'Due',
      AssociationMemberContributionStatus.paid => 'Paid',
      AssociationMemberContributionStatus.overdue => 'Overdue',
      AssociationMemberContributionStatus.completed => 'Completed',
    };
  }
}

enum AssociationMembersSort { receivingTurn, memberName, shareCount }

extension AssociationMembersSortDetails on AssociationMembersSort {
  String get label {
    return switch (this) {
      AssociationMembersSort.receivingTurn => 'Turn',
      AssociationMembersSort.memberName => 'Name',
      AssociationMembersSort.shareCount => 'Shares',
    };
  }
}

enum AssociationMembersFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  inconsistentData,
  unavailable,
  unknown,
}

enum AssociationMemberActionType { adjustShares, removeMember }

enum AssociationMemberActionStatus { idle, submitting, success, failure }

enum AssociationMemberActionFailureType {
  invalidShareCount,
  ownerMinimumShare,
  insufficientCapacity,
  forbidden,
  conflict,
  unavailable,
  unknown,
}

class AssociationMembersPermissions {
  const AssociationMembersPermissions({
    required this.canManage,
    required this.canManageMembers,
    required this.canInviteMembers,
  });

  final bool canManage;
  final bool canManageMembers;
  final bool canInviteMembers;

  bool get canOpenMembers {
    return canManage && canManageMembers;
  }

  bool get canOpenInvitations {
    return canOpenMembers && canInviteMembers;
  }
}

class AssociationMemberActionPermissions {
  const AssociationMemberActionPermissions({
    required this.canAdjustShares,
    required this.canAssignTurns,
    required this.canRemoveMember,
  });

  const AssociationMemberActionPermissions.readOnly()
    : canAdjustShares = false,
      canAssignTurns = false,
      canRemoveMember = false;

  final bool canAdjustShares;
  final bool canAssignTurns;
  final bool canRemoveMember;

  bool get hasAnyAction {
    return canAdjustShares || canAssignTurns || canRemoveMember;
  }
}

class AssociationMemberSummary {
  const AssociationMemberSummary({
    required this.memberId,
    required this.fullName,
    required this.initials,
    required this.role,
    required this.sharesCount,
    required this.receivingTurns,
    required this.contributionStatus,
    required this.permissions,
    this.avatarUrl,
  });

  final String memberId;
  final String fullName;
  final String initials;
  final String? avatarUrl;

  final AssociationMemberRole role;
  final int sharesCount;
  final List<int> receivingTurns;
  final AssociationMemberContributionStatus contributionStatus;
  final AssociationMemberActionPermissions permissions;

  bool get isOwner {
    return role == AssociationMemberRole.owner;
  }

  bool get hasAvatar {
    return avatarUrl != null && avatarUrl!.trim().isNotEmpty;
  }

  List<int> get sortedReceivingTurns {
    final List<int> turns = List<int>.of(receivingTurns)..sort();

    return List<int>.unmodifiable(turns);
  }

  int? get firstReceivingTurn {
    if (receivingTurns.isEmpty) {
      return null;
    }

    return sortedReceivingTurns.first;
  }

  int get assignedTurnsCount {
    return receivingTurns.length;
  }

  bool get hasCompleteTurnAssignment {
    if (sharesCount <= 0) {
      return false;
    }

    return assignedTurnsCount == sharesCount &&
        receivingTurns.toSet().length == receivingTurns.length;
  }

  bool get hasPartialTurnAssignment {
    return assignedTurnsCount > 0 && assignedTurnsCount < sharesCount;
  }

  String get sharesLabel {
    return sharesCount == 1 ? '1 Share' : '$sharesCount Shares';
  }

  String get receivingTurnsLabel {
    if (receivingTurns.isEmpty) {
      return 'Unassigned';
    }

    if (hasPartialTurnAssignment) {
      return '$assignedTurnsCount of $sharesCount turns assigned';
    }

    final List<int> turns = sortedReceivingTurns;

    if (turns.length == 1) {
      return 'Turn ${turns.first}';
    }

    return 'Turns ${turns.join(', ')}';
  }
}

class AssociationMembersData {
  const AssociationMembersData({
    required this.associationId,
    required this.displayId,
    required this.status,
    required this.totalMembers,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.permissions,
    required this.members,
  });

  final String associationId;
  final String displayId;
  final AssociationLifecycleStatus status;

  final int totalMembers;
  final int totalShares;
  final int filledShares;
  final int availableShares;

  final AssociationMembersPermissions permissions;
  final List<AssociationMemberSummary> members;

  double get filledSharesProgress {
    if (totalShares <= 0) {
      return 0;
    }

    return (filledShares / totalShares).clamp(0, 1);
  }

  bool get lifecycleAllowsMemberChanges {
    return switch (status) {
      AssociationLifecycleStatus.draft ||
      AssociationLifecycleStatus.openForJoining ||
      AssociationLifecycleStatus.full ||
      AssociationLifecycleStatus.readyToStart => true,
      AssociationLifecycleStatus.active ||
      AssociationLifecycleStatus.suspended ||
      AssociationLifecycleStatus.cancelled ||
      AssociationLifecycleStatus.completed => false,
    };
  }

  bool get isReadOnly {
    return !lifecycleAllowsMemberChanges;
  }

  bool get canInviteMembers {
    return permissions.canOpenInvitations &&
        status == AssociationLifecycleStatus.openForJoining &&
        availableShares > 0;
  }

  int get calculatedFilledShares {
    return members.fold<int>(0, (int total, AssociationMemberSummary member) {
      return total + member.sharesCount;
    });
  }

  int get ownerCount {
    return members
        .where((AssociationMemberSummary member) => member.isOwner)
        .length;
  }

  bool get hasOwnerMembership {
    return ownerCount == 1;
  }

  bool get hasMemberCountMismatch {
    return totalMembers != members.length;
  }

  bool get hasShareCountMismatch {
    return filledShares != calculatedFilledShares;
  }

  bool get hasInvalidCapacity {
    return totalMembers < 0 ||
        totalShares <= 0 ||
        filledShares < 0 ||
        availableShares < 0 ||
        filledShares > totalShares ||
        filledShares + availableShares != totalShares;
  }

  bool get hasInconsistentData {
    return members.isEmpty ||
        !hasOwnerMembership ||
        hasMemberCountMismatch ||
        hasShareCountMismatch ||
        hasInvalidCapacity;
  }

  bool canAdjustSharesFor(AssociationMemberSummary member) {
    return permissions.canOpenMembers &&
        lifecycleAllowsMemberChanges &&
        member.permissions.canAdjustShares;
  }

  bool canAssignTurnsFor(AssociationMemberSummary member) {
    return permissions.canOpenMembers &&
        lifecycleAllowsMemberChanges &&
        member.permissions.canAssignTurns;
  }

  bool canRemoveMember(AssociationMemberSummary member) {
    return permissions.canOpenMembers &&
        lifecycleAllowsMemberChanges &&
        !member.isOwner &&
        member.permissions.canRemoveMember;
  }

  List<AssociationMemberSummary> sortedMembers(AssociationMembersSort sort) {
    final List<AssociationMemberSummary> result =
        List<AssociationMemberSummary>.of(members);

    result.sort((
      AssociationMemberSummary first,
      AssociationMemberSummary second,
    ) {
      return switch (sort) {
        AssociationMembersSort.receivingTurn => _compareByReceivingTurn(
          first,
          second,
        ),
        AssociationMembersSort.memberName =>
          first.fullName.toLowerCase().compareTo(second.fullName.toLowerCase()),
        AssociationMembersSort.shareCount => _compareByShareCount(
          first,
          second,
        ),
      };
    });

    return List<AssociationMemberSummary>.unmodifiable(result);
  }

  static int _compareByReceivingTurn(
    AssociationMemberSummary first,
    AssociationMemberSummary second,
  ) {
    final int? firstTurn = first.firstReceivingTurn;
    final int? secondTurn = second.firstReceivingTurn;

    if (firstTurn == null && secondTurn == null) {
      return first.fullName.toLowerCase().compareTo(
        second.fullName.toLowerCase(),
      );
    }

    if (firstTurn == null) {
      return 1;
    }

    if (secondTurn == null) {
      return -1;
    }

    final int turnComparison = firstTurn.compareTo(secondTurn);

    if (turnComparison != 0) {
      return turnComparison;
    }

    return first.fullName.toLowerCase().compareTo(
      second.fullName.toLowerCase(),
    );
  }

  static int _compareByShareCount(
    AssociationMemberSummary first,
    AssociationMemberSummary second,
  ) {
    final int shareComparison = second.sharesCount.compareTo(first.sharesCount);

    if (shareComparison != 0) {
      return shareComparison;
    }

    return first.fullName.toLowerCase().compareTo(
      second.fullName.toLowerCase(),
    );
  }
}

class AssociationMembersFailure implements Exception {
  const AssociationMembersFailure({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  const AssociationMembersFailure.notFound()
    : type = AssociationMembersFailureType.notFound,
      message = 'This Jam3ete could not be found.',
      canRetry = false;

  const AssociationMembersFailure.permissionDenied()
    : type = AssociationMembersFailureType.permissionDenied,
      message = 'Only the Jam3ete owner can manage members and shares.',
      canRetry = false;

  const AssociationMembersFailure.managementDisabled()
    : type = AssociationMembersFailureType.managementDisabled,
      message = 'Members and shares management is currently unavailable.',
      canRetry = false;

  const AssociationMembersFailure.inconsistentData()
    : type = AssociationMembersFailureType.inconsistentData,
      message =
          'The returned member information is incomplete or inconsistent.',
      canRetry = true;

  const AssociationMembersFailure.unavailable()
    : type = AssociationMembersFailureType.unavailable,
      message = 'Member information is temporarily unavailable.',
      canRetry = true;

  const AssociationMembersFailure.unknown()
    : type = AssociationMembersFailureType.unknown,
      message = 'Something went wrong while loading members and shares.',
      canRetry = true;

  final AssociationMembersFailureType type;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class AssociationMemberActionFailure implements Exception {
  const AssociationMemberActionFailure({
    required this.type,
    required this.title,
    required this.message,
    required this.canRetry,
  });

  const AssociationMemberActionFailure.invalidShareCount()
    : type = AssociationMemberActionFailureType.invalidShareCount,
      title = 'Invalid Share Count',
      message = 'Enter a valid number of shares for this member.',
      canRetry = false;

  const AssociationMemberActionFailure.ownerMinimumShare()
    : type = AssociationMemberActionFailureType.ownerMinimumShare,
      title = 'Owner Share Required',
      message = 'The Jam3ete owner must keep at least one share.',
      canRetry = false;

  const AssociationMemberActionFailure.insufficientCapacity()
    : type = AssociationMemberActionFailureType.insufficientCapacity,
      title = 'Not Enough Available Shares',
      message = 'The requested share count exceeds the available capacity.',
      canRetry = false;

  const AssociationMemberActionFailure.forbidden()
    : type = AssociationMemberActionFailureType.forbidden,
      title = 'Action Not Allowed',
      message = 'You do not have permission to perform this action.',
      canRetry = false;

  const AssociationMemberActionFailure.conflict()
    : type = AssociationMemberActionFailureType.conflict,
      title = 'Member Data Changed',
      message =
          'The member information changed. Refresh the screen and try again.',
      canRetry = false;

  const AssociationMemberActionFailure.unavailable()
    : type = AssociationMemberActionFailureType.unavailable,
      title = 'Action Temporarily Unavailable',
      message = 'The action could not be completed. Please try again.',
      canRetry = true;

  const AssociationMemberActionFailure.unknown()
    : type = AssociationMemberActionFailureType.unknown,
      title = 'Unable to Update Member',
      message = 'An unexpected error occurred while updating this member.',
      canRetry = true;

  final AssociationMemberActionFailureType type;
  final String title;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

class AssociationMemberActionState {
  const AssociationMemberActionState._({
    required this.status,
    this.actionType,
    this.memberId,
    this.successMessage,
    this.failure,
  });

  const AssociationMemberActionState.idle()
    : this._(status: AssociationMemberActionStatus.idle);

  const AssociationMemberActionState.submitting({
    required AssociationMemberActionType actionType,
    required String memberId,
  }) : this._(
         status: AssociationMemberActionStatus.submitting,
         actionType: actionType,
         memberId: memberId,
       );

  const AssociationMemberActionState.succeeded({
    required AssociationMemberActionType actionType,
    required String memberId,
    required String successMessage,
  }) : this._(
         status: AssociationMemberActionStatus.success,
         actionType: actionType,
         memberId: memberId,
         successMessage: successMessage,
       );

  const AssociationMemberActionState.failed({
    required AssociationMemberActionType actionType,
    required String memberId,
    required AssociationMemberActionFailure failure,
  }) : this._(
         status: AssociationMemberActionStatus.failure,
         actionType: actionType,
         memberId: memberId,
         failure: failure,
       );

  final AssociationMemberActionStatus status;
  final AssociationMemberActionType? actionType;
  final String? memberId;
  final String? successMessage;
  final AssociationMemberActionFailure? failure;

  bool get isSubmitting {
    return status == AssociationMemberActionStatus.submitting;
  }

  bool get isSuccess {
    return status == AssociationMemberActionStatus.success;
  }

  bool get hasFailure {
    return status == AssociationMemberActionStatus.failure && failure != null;
  }

  bool isSubmittingFor(String targetMemberId) {
    return isSubmitting && memberId == targetMemberId;
  }
}
