import 'package:darra_app/features/associations/data/mock/association_management_mock_catalog.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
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
      final AssociationMembersData? storedMembers = ref.watch(
        associationMembersStoreProvider.select((
          Map<String, AssociationMembersData> values,
        ) {
          return values[associationId];
        }),
      );

      final AssociationManagementLoader loader = ref.watch(
        associationManagementLoaderProvider,
      );

      final Jam3eteCreationSubmissionState creationState = ref.watch(
        jam3eteCreationProvider,
      );

      final AssociationManagementData management = await loader(
        associationId: associationId,
        createdResult: creationState.result,
      );

      if (storedMembers == null) {
        return management;
      }

      return _synchronizeManagementWithMembers(
        management: management,
        members: storedMembers,
      );
    }, retry: (int retryCount, Object error) => null);

Future<AssociationManagementData> _mockLoadAssociationManagement({
  required String associationId,
  required Jam3eteCreationResult? createdResult,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  switch (associationId) {
    case 'management-permission-denied':
      throw const AssociationManagementLoadFailure.permissionDenied();

    case 'management-disabled':
      throw const AssociationManagementLoadFailure.managementDisabled();

    case 'management-unavailable':
      throw const AssociationManagementLoadFailure.unavailable();
  }

  final AssociationManagementData? management =
      AssociationManagementMockCatalog.managementById(
        associationId: associationId,
        now: DateTime.now(),
        createdResult: createdResult,
      );

  if (management == null) {
    throw const AssociationManagementLoadFailure.notFound();
  }

  return management;
}

AssociationManagementData _synchronizeManagementWithMembers({
  required AssociationManagementData management,
  required AssociationMembersData members,
}) {
  return AssociationManagementData(
    associationId: management.associationId,
    displayId: management.displayId,
    name: management.name,
    visibility: management.visibility,
    status: management.status,
    totalShares: members.totalShares,
    filledShares: members.filledShares,
    availableShares: members.availableShares,
    activeMembersCount: members.totalMembers,
    pendingJoinRequestsCount: management.pendingJoinRequestsCount,
    startDate: management.startDate,
    receivingDay: management.receivingDay,
    permissions: management.permissions,
    privateAccess: management.privateAccess,
    insight: _synchronizedInsight(management: management, members: members),
  );
}

AssociationManagementInsight _synchronizedInsight({
  required AssociationManagementData management,
  required AssociationMembersData members,
}) {
  if (management.pendingJoinRequestsCount > 0) {
    return AssociationManagementInsight(
      type: AssociationManagementInsightType.pendingJoinRequests,
      title:
          '${management.pendingJoinRequestsCount} join requests '
          'need your review',
      message:
          'Review them before the planned start date '
          'to keep your Jam3ete on schedule.',
    );
  }

  if (members.availableShares > 0) {
    return AssociationManagementInsight(
      type: AssociationManagementInsightType.availableShares,
      title: members.availableShares == 1
          ? '1 share is still available'
          : '${members.availableShares} shares are still available',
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
