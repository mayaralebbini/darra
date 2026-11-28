import 'package:darra_app/core/localization/l10n.dart';

enum AssociationVisibility { public, private }

extension AssociationVisibilityLabel on AssociationVisibility {
  String get label {
    return switch (this) {
      AssociationVisibility.public => L10n.current.visibilityPublic,
      AssociationVisibility.private => L10n.current.visibilityPrivate,
    };
  }
}

enum AssociationLifecycleStatus {
  draft,
  openForJoining,
  full,
  readyToStart,
  active,
  suspended,
  cancelled,
  completed,
}

extension AssociationLifecycleStatusLabel on AssociationLifecycleStatus {
  String get label {
    return switch (this) {
      AssociationLifecycleStatus.draft => L10n.current.statusDraft,
      AssociationLifecycleStatus.openForJoining =>
        L10n.current.statusOpenForJoining,
      AssociationLifecycleStatus.full => L10n.current.statusFull,
      AssociationLifecycleStatus.readyToStart =>
        L10n.current.statusReadyToStart,
      AssociationLifecycleStatus.active => L10n.current.statusActive,
      AssociationLifecycleStatus.suspended => L10n.current.statusSuspended,
      AssociationLifecycleStatus.cancelled => L10n.current.statusCancelled,
      AssociationLifecycleStatus.completed => L10n.current.statusCompleted,
    };
  }

  bool get isHistoricalOrRestricted {
    return switch (this) {
      AssociationLifecycleStatus.suspended ||
      AssociationLifecycleStatus.cancelled ||
      AssociationLifecycleStatus.completed => true,
      _ => false,
    };
  }
}

enum AssociationUserRelationship {
  guest,
  pendingRequester,
  owner,
  member,
  invited,
}

extension AssociationUserRelationshipLabel on AssociationUserRelationship {
  String get label {
    return switch (this) {
      AssociationUserRelationship.guest => L10n.current.relationshipNotJoined,
      AssociationUserRelationship.pendingRequester =>
        L10n.current.relationshipRequestPending,
      AssociationUserRelationship.owner => L10n.current.roleOwner,
      AssociationUserRelationship.member => L10n.current.roleMember,
      AssociationUserRelationship.invited => L10n.current.relationshipInvited,
    };
  }
}

class AssociationDetails {
  const AssociationDetails({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.visibility,
    required this.status,
    required this.relationship,
    required this.monthlyContribution,
    required this.monthlyReceivingAmount,
    required this.totalShares,
    required this.filledShares,
    required this.approvedMembers,
    required this.durationMonths,
    required this.startDate,
    required this.description,
    required this.conditions,
    this.pendingRequestId,
    this.pendingRequestedShares,
    this.invitationId,
    this.requestCancellationAllowed = true,
  });

  final String id;
  final String name;
  final String ownerName;
  final AssociationVisibility visibility;
  final AssociationLifecycleStatus status;
  final AssociationUserRelationship relationship;

  final double monthlyContribution;
  final double monthlyReceivingAmount;

  final int totalShares;
  final int filledShares;
  final int approvedMembers;
  final int durationMonths;

  final DateTime startDate;
  final String description;
  final List<String> conditions;

  final String? pendingRequestId;
  final int? pendingRequestedShares;
  final String? invitationId;
  final bool requestCancellationAllowed;

  int get availableShares {
    final int available = totalShares - filledShares;

    if (available < 0) {
      return 0;
    }

    return available;
  }

  double get fillProgress {
    if (totalShares <= 0) {
      return 0;
    }

    final double progress = filledShares / totalShares;

    return progress.clamp(0, 1);
  }

  bool get acceptsJoinRequests {
    return status == AssociationLifecycleStatus.openForJoining &&
        availableShares > 0;
  }

  bool get canSubmitJoinRequest {
    return relationship == AssociationUserRelationship.guest &&
        acceptsJoinRequests;
  }

  bool get canOpenManagement {
    return relationship == AssociationUserRelationship.owner ||
        relationship == AssociationUserRelationship.member;
  }

  bool get hasPendingRequest {
    return relationship == AssociationUserRelationship.pendingRequester;
  }

  bool get hasInvitation {
    return relationship == AssociationUserRelationship.invited &&
        invitationId != null;
  }

  bool get isReadOnly {
    return status.isHistoricalOrRestricted;
  }
}

class AssociationDetailsNotFoundException implements Exception {
  const AssociationDetailsNotFoundException();

  @override
  String toString() {
    return L10n.current.associationDetailsNotFound;
  }
}
