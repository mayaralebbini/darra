import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationManagementLoader =
    Future<AssociationManagementData> Function({
      required String associationId,
      required Jam3eteCreationResult? createdResult,
    });

final associationManagementLoaderProvider =
    Provider<AssociationManagementLoader>((ref) {
      return _mockLoadAssociationManagement;
    });
final associationManagementProvider = FutureProvider.autoDispose
    .family<AssociationManagementData, String>((
      ref,
      String associationId,
    ) async {
      final AssociationManagementLoader loader = ref.watch(
        associationManagementLoaderProvider,
      );

      final Jam3eteCreationSubmissionState creationState = ref.watch(
        jam3eteCreationProvider,
      );

      return loader(
        associationId: associationId,
        createdResult: creationState.result,
      );
    }, retry: (int retryCount, Object error) => null);

Future<AssociationManagementData> _mockLoadAssociationManagement({
  required String associationId,
  required Jam3eteCreationResult? createdResult,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  if (createdResult != null && createdResult.associationId == associationId) {
    return _managementFromCreatedResult(createdResult);
  }

  switch (associationId) {
    case 'owner-association-001':
      return _existingOwnerManagement();

    case 'management-permission-denied':
      throw const AssociationManagementLoadFailure.permissionDenied();

    case 'management-disabled':
      throw const AssociationManagementLoadFailure.managementDisabled();

    case 'management-unavailable':
      throw const AssociationManagementLoadFailure.unavailable();

    default:
      throw const AssociationManagementLoadFailure.notFound();
  }
}

AssociationManagementData _managementFromCreatedResult(
  Jam3eteCreationResult result,
) {
  final AssociationVisibility visibility = result.isPrivate
      ? AssociationVisibility.private
      : AssociationVisibility.public;

  final AssociationManagementInsight insight;

  if (result.availableShares > 0) {
    insight = AssociationManagementInsight(
      type: AssociationManagementInsightType.availableShares,
      title: '${result.availableShares} shares are still available',
      message:
          'Invite members to complete your Jam3ete before '
          'the planned start date.',
    );
  } else {
    insight = const AssociationManagementInsight(
      type: AssociationManagementInsightType.readyToStart,
      title: 'All shares are filled',
      message:
          'Review the receiving schedule before activating '
          'your Jam3ete.',
    );
  }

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
            joinCodeAvailable: result.privateAccess?.joinCodeAvailable ?? false,
            invitationsAvailable:
                result.privateAccess?.invitationsAvailable ?? false,
          )
        : null,
    insight: insight,
  );
}

AssociationManagementData _existingOwnerManagement() {
  final DateTime now = DateTime.now();

  return AssociationManagementData(
    associationId: 'owner-association-001',
    displayId: 'DR-9921',
    name: 'Family Circle',
    visibility: AssociationVisibility.private,
    status: AssociationLifecycleStatus.openForJoining,
    totalShares: 10,
    filledShares: 7,
    availableShares: 3,
    activeMembersCount: 5,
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
  );
}
