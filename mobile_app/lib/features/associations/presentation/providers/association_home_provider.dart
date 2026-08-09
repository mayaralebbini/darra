import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/received_association_invitations_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<AssociationHomeData> associationHomeProvider =
    FutureProvider<AssociationHomeData>((ref) async {
      final AsyncValue<ReceivedAssociationInvitationsData>
      receivedInvitationsState = ref.watch(
        receivedAssociationInvitationsProvider,
      );

      // Temporary simulated data.
      //
      // Replace with AssociationRepository.getHome()
      // after the backend endpoint is implemented.
      await Future<void>.delayed(const Duration(milliseconds: 350));

      return _buildHomeData(receivedInvitationsState.asData?.value);
    });

AssociationHomeData _buildHomeData(
  ReceivedAssociationInvitationsData? receivedInvitations,
) {
  const List<AssociationGroupSummary> createdGroups = <AssociationGroupSummary>[
    AssociationGroupSummary(
      id: 'association-001',
      name: 'Family Circle',
      role: AssociationRole.owner,
      status: AssociationStatus.active,
      monthlyContribution: 200,
      startDateLabel: 'January 2026',
      filledShares: 8,
      totalShares: 12,
      nextActionLabel: 'Manage group',
    ),
    AssociationGroupSummary(
      id: 'association-002',
      name: 'Neighborhood Circle',
      role: AssociationRole.owner,
      status: AssociationStatus.open,
      monthlyContribution: 150,
      startDateLabel: 'July 2026',
      filledShares: 4,
      totalShares: 10,
      nextActionLabel: 'Review requests',
    ),
  ];

  final List<AssociationGroupSummary> joinedGroups = <AssociationGroupSummary>[
    const AssociationGroupSummary(
      id: 'association-003',
      name: 'Colleagues Circle',
      role: AssociationRole.member,
      status: AssociationStatus.ready,
      monthlyContribution: 300,
      startDateLabel: 'March 2026',
      filledShares: 10,
      totalShares: 10,
      nextActionLabel: 'View schedule',
    ),
  ];

  const List<AssociationGroupSummary> pendingGroups = <AssociationGroupSummary>[
    AssociationGroupSummary(
      id: 'association-004',
      name: 'Travel Circle',
      role: AssociationRole.member,
      status: AssociationStatus.pending,
      monthlyContribution: 100,
      startDateLabel: 'Pending approval',
      filledShares: 3,
      totalShares: 8,
      nextActionLabel: 'View request',
    ),
  ];

  final List<AssociationPendingAction> pendingActions =
      <AssociationPendingAction>[
        const AssociationPendingAction(
          id: 'join-request-001',
          type: AssociationPendingActionType.joinRequest,
          title: 'Family Circle',
          description: 'A new member requested approval to join your group.',
        ),
      ];

  if (receivedInvitations != null) {
    _appendAcceptedMemberships(
      target: joinedGroups,
      invitations: receivedInvitations.invitations,
    );

    _appendPendingInvitationActions(
      target: pendingActions,
      invitations: receivedInvitations.invitations,
    );
  }

  return AssociationHomeData(
    createdGroups: List<AssociationGroupSummary>.unmodifiable(createdGroups),
    joinedGroups: List<AssociationGroupSummary>.unmodifiable(joinedGroups),
    pendingGroups: List<AssociationGroupSummary>.unmodifiable(pendingGroups),
    pendingActions: List<AssociationPendingAction>.unmodifiable(pendingActions),
  );
}

void _appendAcceptedMemberships({
  required List<AssociationGroupSummary> target,
  required List<ReceivedAssociationInvitation> invitations,
}) {
  for (final ReceivedAssociationInvitation invitation in invitations) {
    final bool isAcceptedMembership =
        invitation.status == ReceivedAssociationInvitationStatus.accepted &&
        invitation.alreadyMember;

    if (!isAcceptedMembership) {
      continue;
    }

    final bool alreadyExists = target.any(
      (AssociationGroupSummary group) => group.id == invitation.associationId,
    );

    if (alreadyExists) {
      continue;
    }

    target.add(
      AssociationGroupSummary(
        id: invitation.associationId,
        name: invitation.associationName,
        role: AssociationRole.member,
        status: _membershipStatus(invitation),
        monthlyContribution: invitation.monthlyContribution,
        startDateLabel: _formatMonthYear(invitation.plannedStartDate),
        filledShares: invitation.filledShares,
        totalShares: invitation.totalShares,
        nextActionLabel: 'View group',
      ),
    );
  }
}

void _appendPendingInvitationActions({
  required List<AssociationPendingAction> target,
  required List<ReceivedAssociationInvitation> invitations,
}) {
  for (final ReceivedAssociationInvitation invitation in invitations) {
    if (!invitation.isPending || invitation.alreadyMember) {
      continue;
    }

    target.add(
      AssociationPendingAction(
        id: invitation.invitationId,
        type: AssociationPendingActionType.invitation,
        title: invitation.associationName,
        description:
            '${invitation.inviterName} invited you to join '
            'with ${invitation.requestedSharesLabel}.',
      ),
    );
  }
}

AssociationStatus _membershipStatus(ReceivedAssociationInvitation invitation) {
  if (invitation.filledShares >= invitation.totalShares) {
    return AssociationStatus.ready;
  }

  return AssociationStatus.open;
}

String _formatMonthYear(DateTime value) {
  const List<String> months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  return '${months[value.month - 1]} ${value.year}';
}
