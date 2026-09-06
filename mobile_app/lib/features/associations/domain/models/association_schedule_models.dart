import 'association_details_models.dart';
import 'association_members_models.dart';

enum AssociationScheduleAssignmentState { ownerReserved, assigned, unassigned }

extension AssociationScheduleAssignmentStateDetails
    on AssociationScheduleAssignmentState {
  String get label {
    return switch (this) {
      AssociationScheduleAssignmentState.ownerReserved => 'Owner Reserved',
      AssociationScheduleAssignmentState.assigned => 'Assigned',
      AssociationScheduleAssignmentState.unassigned => 'Unassigned',
    };
  }
}

enum AssociationScheduleTimelineState { upcoming, current, completed }

extension AssociationScheduleTimelineStateDetails
    on AssociationScheduleTimelineState {
  String get label {
    return switch (this) {
      AssociationScheduleTimelineState.upcoming => 'Upcoming',
      AssociationScheduleTimelineState.current => 'Current',
      AssociationScheduleTimelineState.completed => 'Completed',
    };
  }
}

class AssociationSchedulePermissions {
  const AssociationSchedulePermissions({
    required this.canManage,
    required this.canManageSchedule,
    this.canEditSchedule = true,
  });

  final bool canManage;
  final bool canManageSchedule;
  final bool canEditSchedule;

  bool get canOpenSchedule {
    return canManage && canManageSchedule;
  }

  AssociationSchedulePermissions copyWith({
    bool? canManage,
    bool? canManageSchedule,
    bool? canEditSchedule,
  }) {
    return AssociationSchedulePermissions(
      canManage: canManage ?? this.canManage,
      canManageSchedule: canManageSchedule ?? this.canManageSchedule,
      canEditSchedule: canEditSchedule ?? this.canEditSchedule,
    );
  }
}

class AssociationScheduleMemberOption {
  const AssociationScheduleMemberOption({
    required this.memberId,
    required this.fullName,
    required this.initials,
    required this.role,
    required this.sharesCount,
    required this.assignedTurnsCount,
    this.avatarUrl,
  });

  final String memberId;
  final String fullName;
  final String initials;
  final String? avatarUrl;
  final AssociationMemberRole role;
  final int sharesCount;
  final int assignedTurnsCount;

  bool get isOwner {
    return role == AssociationMemberRole.owner;
  }

  bool get hasAvatar {
    return avatarUrl != null && avatarUrl!.trim().isNotEmpty;
  }

  int get remainingTurnsCount {
    final remaining = sharesCount - assignedTurnsCount;

    return remaining > 0 ? remaining : 0;
  }

  bool get needsReceivingTurn {
    return remainingTurnsCount > 0;
  }

  bool get isFullyAssigned {
    return assignedTurnsCount == sharesCount;
  }

  bool get isPartiallyAssigned {
    return assignedTurnsCount > 0 && assignedTurnsCount < sharesCount;
  }

  String get assignmentSummary {
    return '$assignedTurnsCount of $sharesCount assigned';
  }

  AssociationScheduleMemberOption copyWith({
    String? memberId,
    String? fullName,
    String? initials,
    String? avatarUrl,
    AssociationMemberRole? role,
    int? sharesCount,
    int? assignedTurnsCount,
  }) {
    return AssociationScheduleMemberOption(
      memberId: memberId ?? this.memberId,
      fullName: fullName ?? this.fullName,
      initials: initials ?? this.initials,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      sharesCount: sharesCount ?? this.sharesCount,
      assignedTurnsCount: assignedTurnsCount ?? this.assignedTurnsCount,
    );
  }
}

class AssociationScheduleTurn {
  const AssociationScheduleTurn({
    required this.turnNumber,
    required this.scheduledDate,
    required this.assignmentState,
    required this.timelineState,
    this.memberId,
    this.memberName,
    this.memberInitials,
    this.memberAvatarUrl,
    this.memberRole,
  });

  final int turnNumber;
  final DateTime scheduledDate;

  final AssociationScheduleAssignmentState assignmentState;
  final AssociationScheduleTimelineState timelineState;

  final String? memberId;
  final String? memberName;
  final String? memberInitials;
  final String? memberAvatarUrl;
  final AssociationMemberRole? memberRole;

  bool get isAssigned {
    return assignmentState != AssociationScheduleAssignmentState.unassigned;
  }

  bool get isUnassigned {
    return assignmentState == AssociationScheduleAssignmentState.unassigned;
  }

  bool get isOwnerReserved {
    return assignmentState == AssociationScheduleAssignmentState.ownerReserved;
  }

  bool get isCurrent {
    return timelineState == AssociationScheduleTimelineState.current;
  }

  bool get isCompleted {
    return timelineState == AssociationScheduleTimelineState.completed;
  }

  bool get hasMember {
    return memberId != null &&
        memberId!.trim().isNotEmpty &&
        memberName != null &&
        memberName!.trim().isNotEmpty;
  }

  bool get hasMemberAvatar {
    return memberAvatarUrl != null && memberAvatarUrl!.trim().isNotEmpty;
  }

  bool get isStructurallyValid {
    if (isUnassigned) {
      return memberId == null && memberName == null && memberRole == null;
    }

    if (!hasMember || memberRole == null) {
      return false;
    }

    if (isOwnerReserved && memberRole != AssociationMemberRole.owner) {
      return false;
    }

    return true;
  }

  AssociationScheduleTurn assignTo(AssociationScheduleMemberOption member) {
    return AssociationScheduleTurn(
      turnNumber: turnNumber,
      scheduledDate: scheduledDate,
      assignmentState: isOwnerReserved
          ? AssociationScheduleAssignmentState.ownerReserved
          : AssociationScheduleAssignmentState.assigned,
      timelineState: timelineState,
      memberId: member.memberId,
      memberName: member.fullName,
      memberInitials: member.initials,
      memberAvatarUrl: member.avatarUrl,
      memberRole: member.role,
    );
  }

  AssociationScheduleTurn clearAssignment() {
    if (isOwnerReserved) {
      return this;
    }

    return AssociationScheduleTurn(
      turnNumber: turnNumber,
      scheduledDate: scheduledDate,
      assignmentState: AssociationScheduleAssignmentState.unassigned,
      timelineState: timelineState,
    );
  }

  AssociationScheduleTurn copyWithTimelineState(
    AssociationScheduleTimelineState timelineState,
  ) {
    return AssociationScheduleTurn(
      turnNumber: turnNumber,
      scheduledDate: scheduledDate,
      assignmentState: assignmentState,
      timelineState: timelineState,
      memberId: memberId,
      memberName: memberName,
      memberInitials: memberInitials,
      memberAvatarUrl: memberAvatarUrl,
      memberRole: memberRole,
    );
  }
}

enum AssociationScheduleDataIssue {
  invalidTotalShares,
  turnCountMismatch,
  duplicateTurnNumber,
  turnNumberOutOfRange,
  invalidTurnAssignment,
  unknownAssignedMember,
  memberAssignedBeyondShares,
  memberSharesExceedCapacity,
  ownerMissing,
  multipleOwners,
  ownerReservedTurnMissing,
  multipleOwnerReservedTurns,
  ownerReservedTurnAssignedToNonOwner,
}

extension AssociationScheduleDataIssueDetails on AssociationScheduleDataIssue {
  String get message {
    return switch (this) {
      AssociationScheduleDataIssue.invalidTotalShares =>
        'The schedule has an invalid total share count.',
      AssociationScheduleDataIssue.turnCountMismatch =>
        'The number of receiving turns does not match the total shares.',
      AssociationScheduleDataIssue.duplicateTurnNumber =>
        'The schedule contains a duplicated receiving turn.',
      AssociationScheduleDataIssue.turnNumberOutOfRange =>
        'The schedule contains an invalid receiving turn number.',
      AssociationScheduleDataIssue.invalidTurnAssignment =>
        'One or more receiving-turn assignments are invalid.',
      AssociationScheduleDataIssue.unknownAssignedMember =>
        'A receiving turn is assigned to an unknown member.',
      AssociationScheduleDataIssue.memberAssignedBeyondShares =>
        'A member has more receiving turns than owned shares.',
      AssociationScheduleDataIssue.memberSharesExceedCapacity =>
        'Member shares exceed the Jam3ete share capacity.',
      AssociationScheduleDataIssue.ownerMissing =>
        'The Jam3ete owner is missing from the schedule members.',
      AssociationScheduleDataIssue.multipleOwners =>
        'The schedule contains more than one Jam3ete owner.',
      AssociationScheduleDataIssue.ownerReservedTurnMissing =>
        'The owner reserved receiving turn is missing.',
      AssociationScheduleDataIssue.multipleOwnerReservedTurns =>
        'The schedule contains more than one owner reserved turn.',
      AssociationScheduleDataIssue.ownerReservedTurnAssignedToNonOwner =>
        'The owner reserved turn is assigned to a non-owner member.',
    };
  }
}

class AssociationScheduleData {
  const AssociationScheduleData({
    required this.associationId,
    required this.displayId,
    required this.status,
    required this.totalShares,
    required this.startDate,
    required this.receivingDay,
    required this.version,
    required this.permissions,
    required this.turns,
    required this.members,
  });

  final String associationId;
  final String displayId;

  final AssociationLifecycleStatus status;

  final int totalShares;
  final DateTime startDate;
  final int receivingDay;
  final int version;

  final AssociationSchedulePermissions permissions;

  final List<AssociationScheduleTurn> turns;
  final List<AssociationScheduleMemberOption> members;

  bool get isReadOnlyLifecycle {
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

  bool get canOpenSchedule {
    return permissions.canOpenSchedule;
  }

  bool get canEditSchedule {
    return canOpenSchedule &&
        permissions.canEditSchedule &&
        !isReadOnlyLifecycle;
  }

  int get assignedTurnsCount {
    return turns.where((turn) => turn.isAssigned).length;
  }

  int get remainingTurnsCount {
    final remaining = totalShares - assignedTurnsCount;

    return remaining > 0 ? remaining : 0;
  }

  double get assignmentProgress {
    if (totalShares <= 0) {
      return 0;
    }

    return (assignedTurnsCount / totalShares).clamp(0, 1);
  }

  List<AssociationScheduleTurn> get unassignedTurns {
    return turns.where((turn) => turn.isUnassigned).toList(growable: false);
  }

  List<AssociationScheduleMemberOption> get membersNeedingTurns {
    return members
        .where((member) => member.needsReceivingTurn)
        .toList(growable: false);
  }

  AssociationScheduleMemberOption? memberById(String memberId) {
    for (final member in members) {
      if (member.memberId == memberId) {
        return member;
      }
    }

    return null;
  }

  List<AssociationScheduleTurn> turnsForMember(String memberId) {
    final memberTurns = turns
        .where((turn) => turn.memberId == memberId)
        .toList(growable: false);

    memberTurns.sort(
      (left, right) => left.turnNumber.compareTo(right.turnNumber),
    );

    return memberTurns;
  }

  int assignedTurnsForMember(String memberId) {
    return turns.where((turn) => turn.memberId == memberId).length;
  }

  AssociationScheduleMemberOption? get owner {
    AssociationScheduleMemberOption? foundOwner;

    for (final member in members) {
      if (!member.isOwner) {
        continue;
      }

      if (foundOwner != null) {
        return null;
      }

      foundOwner = member;
    }

    return foundOwner;
  }

  List<AssociationScheduleDataIssue> get dataIssues {
    final issues = <AssociationScheduleDataIssue>[];

    if (totalShares <= 0) {
      issues.add(AssociationScheduleDataIssue.invalidTotalShares);
    }

    if (turns.length != totalShares) {
      issues.add(AssociationScheduleDataIssue.turnCountMismatch);
    }

    final turnNumbers = <int>{};

    for (final turn in turns) {
      if (turn.turnNumber < 1 || turn.turnNumber > totalShares) {
        if (!issues.contains(
          AssociationScheduleDataIssue.turnNumberOutOfRange,
        )) {
          issues.add(AssociationScheduleDataIssue.turnNumberOutOfRange);
        }
      }

      if (!turnNumbers.add(turn.turnNumber)) {
        if (!issues.contains(
          AssociationScheduleDataIssue.duplicateTurnNumber,
        )) {
          issues.add(AssociationScheduleDataIssue.duplicateTurnNumber);
        }
      }

      if (!turn.isStructurallyValid) {
        if (!issues.contains(
          AssociationScheduleDataIssue.invalidTurnAssignment,
        )) {
          issues.add(AssociationScheduleDataIssue.invalidTurnAssignment);
        }
      }

      if (turn.isAssigned &&
          turn.memberId != null &&
          memberById(turn.memberId!) == null) {
        if (!issues.contains(
          AssociationScheduleDataIssue.unknownAssignedMember,
        )) {
          issues.add(AssociationScheduleDataIssue.unknownAssignedMember);
        }
      }
    }

    final owners = members.where((member) => member.isOwner).toList();

    if (owners.isEmpty) {
      issues.add(AssociationScheduleDataIssue.ownerMissing);
    } else if (owners.length > 1) {
      issues.add(AssociationScheduleDataIssue.multipleOwners);
    }

    final ownerReservedTurns = turns
        .where((turn) => turn.isOwnerReserved)
        .toList(growable: false);

    if (ownerReservedTurns.isEmpty) {
      issues.add(AssociationScheduleDataIssue.ownerReservedTurnMissing);
    } else if (ownerReservedTurns.length > 1) {
      issues.add(AssociationScheduleDataIssue.multipleOwnerReservedTurns);
    }

    for (final turn in ownerReservedTurns) {
      if (turn.memberRole != AssociationMemberRole.owner) {
        issues.add(
          AssociationScheduleDataIssue.ownerReservedTurnAssignedToNonOwner,
        );
        break;
      }
    }

    var memberSharesTotal = 0;

    for (final member in members) {
      memberSharesTotal += member.sharesCount;

      if (assignedTurnsForMember(member.memberId) > member.sharesCount) {
        if (!issues.contains(
          AssociationScheduleDataIssue.memberAssignedBeyondShares,
        )) {
          issues.add(AssociationScheduleDataIssue.memberAssignedBeyondShares);
        }
      }
    }

    if (memberSharesTotal > totalShares) {
      issues.add(AssociationScheduleDataIssue.memberSharesExceedCapacity);
    }

    return List.unmodifiable(issues);
  }

  bool get isStructurallyConsistent {
    return dataIssues.isEmpty;
  }

  bool get isScheduleComplete {
    if (!isStructurallyConsistent) {
      return false;
    }

    if (assignedTurnsCount != totalShares) {
      return false;
    }

    for (final member in members) {
      if (assignedTurnsForMember(member.memberId) != member.sharesCount) {
        return false;
      }
    }

    return true;
  }

  bool get hasUnassignedTurns {
    return remainingTurnsCount > 0;
  }

  AssociationScheduleData copyWith({
    String? associationId,
    String? displayId,
    AssociationLifecycleStatus? status,
    int? totalShares,
    DateTime? startDate,
    int? receivingDay,
    int? version,
    AssociationSchedulePermissions? permissions,
    List<AssociationScheduleTurn>? turns,
    List<AssociationScheduleMemberOption>? members,
  }) {
    return AssociationScheduleData(
      associationId: associationId ?? this.associationId,
      displayId: displayId ?? this.displayId,
      status: status ?? this.status,
      totalShares: totalShares ?? this.totalShares,
      startDate: startDate ?? this.startDate,
      receivingDay: receivingDay ?? this.receivingDay,
      version: version ?? this.version,
      permissions: permissions ?? this.permissions,
      turns: turns ?? this.turns,
      members: members ?? this.members,
    );
  }
}

class AssociationScheduleTurnAssignmentInput {
  const AssociationScheduleTurnAssignmentInput({
    required this.turnNumber,
    required this.memberId,
  });

  final int turnNumber;
  final String? memberId;

  bool get isAssigned {
    return memberId != null && memberId!.trim().isNotEmpty;
  }
}

class AssociationScheduleSaveRequest {
  const AssociationScheduleSaveRequest({
    required this.associationId,
    required this.version,
    required this.assignments,
  });

  final String associationId;
  final int version;
  final List<AssociationScheduleTurnAssignmentInput> assignments;

  factory AssociationScheduleSaveRequest.fromSchedule(
    AssociationScheduleData schedule,
  ) {
    final assignments = schedule.turns
        .map(
          (turn) => AssociationScheduleTurnAssignmentInput(
            turnNumber: turn.turnNumber,
            memberId: turn.memberId,
          ),
        )
        .toList(growable: false);

    return AssociationScheduleSaveRequest(
      associationId: schedule.associationId,
      version: schedule.version,
      assignments: assignments,
    );
  }
}

enum AssociationScheduleFailureType {
  notFound,
  permissionDenied,
  managementDisabled,
  unavailable,
  inconsistentData,
  unknown,
}

class AssociationScheduleFailure implements Exception {
  const AssociationScheduleFailure({required this.type, required this.message});

  final AssociationScheduleFailureType type;
  final String message;

  bool get canRetry {
    return switch (type) {
      AssociationScheduleFailureType.unavailable ||
      AssociationScheduleFailureType.unknown => true,
      AssociationScheduleFailureType.notFound ||
      AssociationScheduleFailureType.permissionDenied ||
      AssociationScheduleFailureType.managementDisabled ||
      AssociationScheduleFailureType.inconsistentData => false,
    };
  }

  @override
  String toString() {
    return 'AssociationScheduleFailure(type: $type, message: $message)';
  }
}

enum AssociationScheduleActionType { saveSchedule }

enum AssociationScheduleActionStatus { idle, working, success, failure }

enum AssociationScheduleActionFailureType {
  invalidSchedule,
  permissionDenied,
  lifecycleReadOnly,
  conflict,
  unavailable,
  inconsistentData,
  unknown,
}

class AssociationScheduleActionFailure {
  const AssociationScheduleActionFailure({
    required this.type,
    required this.message,
  });

  final AssociationScheduleActionFailureType type;
  final String message;

  bool get canRetry {
    return switch (type) {
      AssociationScheduleActionFailureType.unavailable ||
      AssociationScheduleActionFailureType.unknown => true,
      AssociationScheduleActionFailureType.invalidSchedule ||
      AssociationScheduleActionFailureType.permissionDenied ||
      AssociationScheduleActionFailureType.lifecycleReadOnly ||
      AssociationScheduleActionFailureType.conflict ||
      AssociationScheduleActionFailureType.inconsistentData => false,
    };
  }
}

class AssociationScheduleActionState {
  const AssociationScheduleActionState({
    required this.status,
    this.type,
    this.failure,
  });

  const AssociationScheduleActionState.idle()
    : status = AssociationScheduleActionStatus.idle,
      type = null,
      failure = null;

  const AssociationScheduleActionState.working({
    required AssociationScheduleActionType actionType,
  }) : status = AssociationScheduleActionStatus.working,
       type = actionType,
       failure = null;

  const AssociationScheduleActionState.success({
    required AssociationScheduleActionType actionType,
  }) : status = AssociationScheduleActionStatus.success,
       type = actionType,
       failure = null;

  const AssociationScheduleActionState.failure({
    required AssociationScheduleActionType actionType,
    required AssociationScheduleActionFailure actionFailure,
  }) : status = AssociationScheduleActionStatus.failure,
       type = actionType,
       failure = actionFailure;

  final AssociationScheduleActionStatus status;
  final AssociationScheduleActionType? type;
  final AssociationScheduleActionFailure? failure;

  bool get isWorking {
    return status == AssociationScheduleActionStatus.working;
  }

  bool get isSuccess {
    return status == AssociationScheduleActionStatus.success;
  }

  bool get hasFailure {
    return status == AssociationScheduleActionStatus.failure && failure != null;
  }
}
