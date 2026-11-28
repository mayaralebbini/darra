import 'package:darra_app/core/localization/l10n.dart';

enum AssociationRole { owner, member, requester }

extension AssociationRoleLabel on AssociationRole {
  String get label {
    return switch (this) {
      AssociationRole.owner => L10n.current.roleOwner,
      AssociationRole.member => L10n.current.roleMember,
      AssociationRole.requester => L10n.current.roleRequester,
    };
  }
}

enum AssociationStatus { active, open, full, ready, pending, suspended }

extension AssociationStatusLabel on AssociationStatus {
  String get label {
    return switch (this) {
      AssociationStatus.active => L10n.current.statusActive,
      AssociationStatus.open => L10n.current.statusOpen,
      AssociationStatus.full => L10n.current.statusFull,
      AssociationStatus.ready => L10n.current.statusReady,
      AssociationStatus.pending => L10n.current.statusPending,
      AssociationStatus.suspended => L10n.current.statusSuspended,
    };
  }
}

enum AssociationHomeTab { created, joined, pending }

extension AssociationHomeTabLabel on AssociationHomeTab {
  String get label {
    return switch (this) {
      AssociationHomeTab.created => L10n.current.tabCreated,
      AssociationHomeTab.joined => L10n.current.tabJoined,
      AssociationHomeTab.pending => L10n.current.statusPending,
    };
  }
}

enum AssociationPendingActionType { invitation, joinRequest }

extension AssociationPendingActionTypeLabel on AssociationPendingActionType {
  String get label {
    return switch (this) {
      AssociationPendingActionType.invitation =>
        L10n.current.pendingActionInvitation,
      AssociationPendingActionType.joinRequest =>
        L10n.current.pendingActionJoinRequest,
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
