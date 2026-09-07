enum AssociationRole { owner, member, requester }

extension AssociationRoleLabel on AssociationRole {
  String get label {
    return switch (this) {
      AssociationRole.owner => 'Owner',
      AssociationRole.member => 'Member',
      AssociationRole.requester => 'Requester',
    };
  }
}

enum AssociationStatus { active, open, full, ready, pending, suspended }

extension AssociationStatusLabel on AssociationStatus {
  String get label {
    return switch (this) {
      AssociationStatus.active => 'Active',
      AssociationStatus.open => 'Open',
      AssociationStatus.full => 'Full',
      AssociationStatus.ready => 'Ready',
      AssociationStatus.pending => 'Pending',
      AssociationStatus.suspended => 'Suspended',
    };
  }
}

enum AssociationHomeTab { created, joined, pending }

extension AssociationHomeTabLabel on AssociationHomeTab {
  String get label {
    return switch (this) {
      AssociationHomeTab.created => 'Created',
      AssociationHomeTab.joined => 'Joined',
      AssociationHomeTab.pending => 'Pending',
    };
  }
}

enum AssociationPendingActionType { invitation, joinRequest }

extension AssociationPendingActionTypeLabel on AssociationPendingActionType {
  String get label {
    return switch (this) {
      AssociationPendingActionType.invitation => 'Invitation',
      AssociationPendingActionType.joinRequest => 'Join Request',
    };
  }
}

class AssociationGroupSummary {
  const AssociationGroupSummary({
    required this.id,
    required this.name,
    required this.role,
    required this.status,
    required this.monthlyContribution,
    required this.startDateLabel,
    required this.filledShares,
    required this.totalShares,
    required this.nextActionLabel,
  });

  final String id;
  final String name;
  final AssociationRole role;
  final AssociationStatus status;
  final double monthlyContribution;
  final String startDateLabel;
  final int filledShares;
  final int totalShares;
  final String nextActionLabel;

  double get progress {
    if (totalShares <= 0) {
      return 0;
    }

    final double value = filledShares / totalShares;

    if (value < 0) {
      return 0;
    }

    if (value > 1) {
      return 1;
    }

    return value;
  }
}

class AssociationPendingAction {
  const AssociationPendingAction({
    required this.id,
    required this.associationId,
    required this.type,
    required this.title,
    required this.description,
  });

  final String id;
  final String associationId;
  final AssociationPendingActionType type;
  final String title;
  final String description;
}

class AssociationHomeData {
  const AssociationHomeData({
    required this.createdGroups,
    required this.joinedGroups,
    required this.pendingGroups,
    required this.pendingActions,
  });

  const AssociationHomeData.empty()
    : createdGroups = const <AssociationGroupSummary>[],
      joinedGroups = const <AssociationGroupSummary>[],
      pendingGroups = const <AssociationGroupSummary>[],
      pendingActions = const <AssociationPendingAction>[];

  final List<AssociationGroupSummary> createdGroups;
  final List<AssociationGroupSummary> joinedGroups;
  final List<AssociationGroupSummary> pendingGroups;
  final List<AssociationPendingAction> pendingActions;

  int get createdCount => createdGroups.length;

  int get joinedCount => joinedGroups.length;

  int get pendingCount => pendingGroups.length;

  int get invitationCount => pendingActions
      .where(
        (AssociationPendingAction action) =>
            action.type == AssociationPendingActionType.invitation,
      )
      .length;

  List<AssociationGroupSummary> groupsFor(AssociationHomeTab tab) {
    return switch (tab) {
      AssociationHomeTab.created => createdGroups,
      AssociationHomeTab.joined => joinedGroups,
      AssociationHomeTab.pending => pendingGroups,
    };
  }
}
