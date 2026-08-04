import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final FutureProvider<AssociationHomeData> associationHomeProvider =
    FutureProvider<AssociationHomeData>((ref) async {
  // Temporary simulated data.
  // Replace with AssociationRepository.getHome()
  // after the backend endpoint is implemented.
  await Future<void>.delayed(
    const Duration(milliseconds: 350),
  );

  return const AssociationHomeData(
    createdGroups: <AssociationGroupSummary>[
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
    ],
    joinedGroups: <AssociationGroupSummary>[
      AssociationGroupSummary(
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
    ],
    pendingGroups: <AssociationGroupSummary>[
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
    ],
    pendingActions: <AssociationPendingAction>[
      AssociationPendingAction(
        id: 'invitation-001',
        type: AssociationPendingActionType.invitation,
        title: 'Al-Fursan Circle',
        description:
            'You received an invitation to review and join this group.',
      ),
      AssociationPendingAction(
        id: 'join-request-001',
        type: AssociationPendingActionType.joinRequest,
        title: 'Family Circle',
        description:
            'A new member requested approval to join your group.',
      ),
    ],
  );
});