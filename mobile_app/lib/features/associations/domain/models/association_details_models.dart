enum AssociationVisibility { public, private }

extension AssociationVisibilityLabel on AssociationVisibility {
  String get label {
    return switch (this) {
      AssociationVisibility.public => 'Public',
      AssociationVisibility.private => 'Private',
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
      AssociationLifecycleStatus.draft => 'Draft',
      AssociationLifecycleStatus.openForJoining => 'Open for Joining',
      AssociationLifecycleStatus.full => 'Full',
      AssociationLifecycleStatus.readyToStart => 'Ready to Start',
      AssociationLifecycleStatus.active => 'Active',
      AssociationLifecycleStatus.suspended => 'Suspended',
      AssociationLifecycleStatus.cancelled => 'Cancelled',
      AssociationLifecycleStatus.completed => 'Completed',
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
      AssociationUserRelationship.guest => 'Not Joined',
      AssociationUserRelationship.pendingRequester => 'Request Pending',
      AssociationUserRelationship.owner => 'Owner',
      AssociationUserRelationship.member => 'Member',
      AssociationUserRelationship.invited => 'Invited',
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
    return 'Association details could not be found.';
  }
}
