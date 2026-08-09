import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';

class AssociationManagementMockCatalog {
  const AssociationManagementMockCatalog._();

  static AssociationManagementData? managementById({
    required String associationId,
    required DateTime now,
    Jam3eteCreationResult? createdResult,
  }) {
    if (createdResult != null &&
        createdResult.associationId == associationId) {
      return _managementFromCreatedResult(createdResult);
    }

    return _seedById(associationId, now)?.toManagementData();
  }

  static AssociationMembersData? membersById({
    required String associationId,
    required DateTime now,
    Jam3eteCreationResult? createdResult,
  }) {
    if (createdResult != null &&
        createdResult.associationId == associationId) {
      return _membersFromCreatedResult(createdResult);
    }

    return _seedById(associationId, now)?.toMembersData();
  }

  static _AssociationManagementMockSeed? _seedById(
    String associationId,
    DateTime now,
  ) {
    for (final _AssociationManagementMockSeed seed in _buildSeeds(now)) {
      if (seed.associationId == associationId) {
        return seed;
      }
    }

    return null;
  }

  static List<_AssociationManagementMockSeed> _buildSeeds(DateTime now) {
    return <_AssociationManagementMockSeed>[
      _AssociationManagementMockSeed(
        associationId: 'owner-association-001',
        displayId: 'DR-9921',
        name: 'Family Circle',
        visibility: AssociationVisibility.private,
        status: AssociationLifecycleStatus.openForJoining,
        totalShares: 10,
        filledShares: 7,
        availableShares: 3,
        pendingJoinRequestsCount: 3,
        startDate: DateTime(now.year, now.month + 2, 5),
        receivingDay: 5,
        permissions: const AssociationManagementPermissions(
          canManage: true,
          canManageMembers: true,
          canManageSchedule: true,
          canReviewJoinRequests: true,
          canInviteMembers: true,
        ),
        privateAccess: const AssociationManagementPrivateAccess(
          joinCodeAvailable: true,
          invitationsAvailable: true,
        ),
        insight: const AssociationManagementInsight(
          type: AssociationManagementInsightType.pendingJoinRequests,
          title: '3 join requests need your review',
          message:
              'Review them before the planned start date '
              'to keep your Jam3ete on schedule.',
        ),
        members: const <AssociationMemberSummary>[
          AssociationMemberSummary(
            memberId: 'member-owner-001',
            fullName: 'Current User',
            initials: 'CU',
            role: AssociationMemberRole.owner,
            sharesCount: 1,
            receivingTurns: <int>[1],
            contributionStatus:
                AssociationMemberContributionStatus.notStarted,
            permissions: AssociationMemberActionPermissions(
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: false,
            ),
          ),
          AssociationMemberSummary(
            memberId: 'member-omar-001',
            fullName: 'Omar Al-Zoubi',
            initials: 'OA',
            role: AssociationMemberRole.member,
            sharesCount: 2,
            receivingTurns: <int>[2, 6],
            contributionStatus:
                AssociationMemberContributionStatus.notStarted,
            permissions: AssociationMemberActionPermissions(
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: true,
            ),
          ),
          AssociationMemberSummary(
            memberId: 'member-rana-001',
            fullName: 'Rana Khalil',
            initials: 'RK',
            role: AssociationMemberRole.member,
            sharesCount: 1,
            receivingTurns: <int>[3],
            contributionStatus:
                AssociationMemberContributionStatus.notStarted,
            permissions: AssociationMemberActionPermissions(
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: true,
            ),
          ),
          AssociationMemberSummary(
            memberId: 'member-sami-001',
            fullName: 'Sami Jaber',
            initials: 'SJ',
            role: AssociationMemberRole.member,
            sharesCount: 2,
            receivingTurns: <int>[4],
            contributionStatus:
                AssociationMemberContributionStatus.notStarted,
            permissions: AssociationMemberActionPermissions(
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: true,
            ),
          ),
          AssociationMemberSummary(
            memberId: 'member-lina-001',
            fullName: 'Lina Haddad',
            initials: 'LH',
            role: AssociationMemberRole.member,
            sharesCount: 1,
            receivingTurns: <int>[],
            contributionStatus:
                AssociationMemberContributionStatus.notStarted,
            permissions: AssociationMemberActionPermissions(
              canAdjustShares: true,
              canAssignTurns: true,
              canRemoveMember: true,
            ),
          ),
        ],
      ),
    ];
  }

  static AssociationManagementData _managementFromCreatedResult(
    Jam3eteCreationResult result,
  ) {
    final AssociationVisibility visibility = result.isPrivate
        ? AssociationVisibility.private
        : AssociationVisibility.public;

    return AssociationManagementData(
      associationId: result.associationId,
      displayId: result.displayId,
      name: result.name,
      visibility: visibility,
      status: AssociationLifecycleStatus.openForJoining,
      totalShares: result.totalShares,
      filledShares: result.filledShares,
      availableShares: result.availableShares,
      activeMembersCount: 1,
      pendingJoinRequestsCount: 0,
      startDate: result.startDate,
      receivingDay: result.startDate.day,
      permissions: const AssociationManagementPermissions(
        canManage: true,
        canManageMembers: true,
        canManageSchedule: true,
        canReviewJoinRequests: true,
        canInviteMembers: true,
      ),
      privateAccess: result.isPrivate
          ? AssociationManagementPrivateAccess(
              joinCodeAvailable:
                  result.privateAccess?.joinCodeAvailable ?? false,
              invitationsAvailable:
                  result.privateAccess?.invitationsAvailable ?? false,
            )
          : null,
      insight: _insightForCreatedResult(result),
    );
  }

  static AssociationMembersData _membersFromCreatedResult(
    Jam3eteCreationResult result,
  ) {
    final int ownerShares = result.filledShares > 0
        ? result.filledShares
        : 1;

    return AssociationMembersData(
      associationId: result.associationId,
      displayId: result.displayId,
      status: AssociationLifecycleStatus.openForJoining,
      totalMembers: 1,
      totalShares: result.totalShares,
      filledShares: ownerShares,
      availableShares: result.availableShares,
      permissions: const AssociationMembersPermissions(
        canManage: true,
        canManageMembers: true,
        canInviteMembers: true,
      ),
      members: <AssociationMemberSummary>[
        AssociationMemberSummary(
          memberId: 'member-owner-${result.associationId}',
          fullName: 'Current User',
          initials: 'CU',
          role: AssociationMemberRole.owner,
          sharesCount: ownerShares,
          receivingTurns: <int>[result.ownerReceivingTurn],
          contributionStatus:
              AssociationMemberContributionStatus.notStarted,
          permissions: const AssociationMemberActionPermissions(
            canAdjustShares: true,
            canAssignTurns: true,
            canRemoveMember: false,
          ),
        ),
      ],
    );
  }

  static AssociationManagementInsight _insightForCreatedResult(
    Jam3eteCreationResult result,
  ) {
    if (result.availableShares > 0) {
      return AssociationManagementInsight(
        type: AssociationManagementInsightType.availableShares,
        title: '${result.availableShares} shares are still available',
        message:
            'Invite members to complete your Jam3ete before '
            'the planned start date.',
      );
    }

    return const AssociationManagementInsight(
      type: AssociationManagementInsightType.readyToStart,
      title: 'All shares are filled',
      message:
          'Review the receiving schedule before activating '
          'your Jam3ete.',
    );
  }
}

class _AssociationManagementMockSeed {
  const _AssociationManagementMockSeed({
    required this.associationId,
    required this.displayId,
    required this.name,
    required this.visibility,
    required this.status,
    required this.totalShares,
    required this.filledShares,
    required this.availableShares,
    required this.pendingJoinRequestsCount,
    required this.startDate,
    required this.receivingDay,
    required this.permissions,
    required this.privateAccess,
    required this.insight,
    required this.members,
  });

  final String associationId;
  final String displayId;
  final String name;

  final AssociationVisibility visibility;
  final AssociationLifecycleStatus status;

  final int totalShares;
  final int filledShares;
  final int availableShares;
  final int pendingJoinRequestsCount;

  final DateTime startDate;
  final int receivingDay;

  final AssociationManagementPermissions permissions;
  final AssociationManagementPrivateAccess? privateAccess;
  final AssociationManagementInsight insight;
  final List<AssociationMemberSummary> members;

  AssociationManagementData toManagementData() {
    return AssociationManagementData(
      associationId: associationId,
      displayId: displayId,
      name: name,
      visibility: visibility,
      status: status,
      totalShares: totalShares,
      filledShares: filledShares,
      availableShares: availableShares,
      activeMembersCount: members.length,
      pendingJoinRequestsCount: pendingJoinRequestsCount,
      startDate: startDate,
      receivingDay: receivingDay,
      permissions: permissions,
      privateAccess: privateAccess,
      insight: insight,
    );
  }

  AssociationMembersData toMembersData() {
    return AssociationMembersData(
      associationId: associationId,
      displayId: displayId,
      status: status,
      totalMembers: members.length,
      totalShares: totalShares,
      filledShares: filledShares,
      availableShares: availableShares,
      permissions: AssociationMembersPermissions(
        canManage: permissions.canManage,
        canManageMembers: permissions.canManageMembers,
        canInviteMembers: permissions.canInviteMembers,
      ),
      members: List<AssociationMemberSummary>.unmodifiable(members),
    );
  }
}