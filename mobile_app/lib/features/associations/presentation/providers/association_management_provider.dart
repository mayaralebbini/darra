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

class AssociationManagementStoreEntry {
  const AssociationManagementStoreEntry({
    required this.pendingJoinRequestsCount,
  });

  final int pendingJoinRequestsCount;
}

final associationManagementStoreProvider =
    NotifierProvider<
      AssociationManagementStoreNotifier,
      Map<String, AssociationManagementStoreEntry>
    >(AssociationManagementStoreNotifier.new);

class AssociationManagementStoreNotifier
    extends Notifier<Map<String, AssociationManagementStoreEntry>> {
  @override
  Map<String, AssociationManagementStoreEntry> build() {
    return const <String, AssociationManagementStoreEntry>{};
  }

  void savePendingJoinRequestsCount({
    required String associationId,
    required int pendingJoinRequestsCount,
  }) {
    final int normalizedCount = pendingJoinRequestsCount < 0
        ? 0
        : pendingJoinRequestsCount;

    state = <String, AssociationManagementStoreEntry>{
      ...state,
      associationId: AssociationManagementStoreEntry(
        pendingJoinRequestsCount: normalizedCount,
      ),
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationManagementStoreEntry> updated =
        <String, AssociationManagementStoreEntry>{...state};

    updated.remove(associationId);

    state = updated;
  }

  void clear() {
    state = const <String, AssociationManagementStoreEntry>{};
  }
}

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

      final AssociationManagementStoreEntry? storedManagement = ref.watch(
        associationManagementStoreProvider.select((
          Map<String, AssociationManagementStoreEntry> values,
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

      AssociationManagementData management = await loader(
        associationId: associationId,
        createdResult: creationState.result,
      );

      if (storedManagement != null) {
        management = _synchronizeManagementPendingRequests(
          management: management,
          pendingJoinRequestsCount: storedManagement.pendingJoinRequestsCount,
        );
      }

      if (storedMembers != null) {
        management = _synchronizeManagementWithMembers(
          management: management,
          members: storedMembers,
        );
      }

      return _synchronizeManagementInsight(management);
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

AssociationManagementData _synchronizeManagementPendingRequests({
  required AssociationManagementData management,
  required int pendingJoinRequestsCount,
}) {
  return AssociationManagementData(
    associationId: management.associationId,
    displayId: management.displayId,
    name: management.name,
    visibility: management.visibility,
    status: management.status,
    totalShares: management.totalShares,
    filledShares: management.filledShares,
    availableShares: management.availableShares,
    activeMembersCount: management.activeMembersCount,
    pendingJoinRequestsCount: pendingJoinRequestsCount,
    startDate: management.startDate,
    receivingDay: management.receivingDay,
    permissions: management.permissions,
    privateAccess: management.privateAccess,
    insight: management.insight,
  );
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
    insight: management.insight,
  );
}

AssociationManagementData _synchronizeManagementInsight(
  AssociationManagementData management,
) {
  return AssociationManagementData(
    associationId: management.associationId,
    displayId: management.displayId,
    name: management.name,
    visibility: management.visibility,
    status: management.status,
    totalShares: management.totalShares,
    filledShares: management.filledShares,
    availableShares: management.availableShares,
    activeMembersCount: management.activeMembersCount,
    pendingJoinRequestsCount: management.pendingJoinRequestsCount,
    startDate: management.startDate,
    receivingDay: management.receivingDay,
    permissions: management.permissions,
    privateAccess: management.privateAccess,
    insight: _synchronizedInsight(management),
  );
}

AssociationManagementInsight _synchronizedInsight(
  AssociationManagementData management,
) {
  if (management.pendingJoinRequestsCount > 0) {
    return AssociationManagementInsight(
      type: AssociationManagementInsightType.pendingJoinRequests,
      title: management.pendingJoinRequestsCount == 1
          ? '1 join request needs your review'
          : '${management.pendingJoinRequestsCount} join requests '
                'need your review',
      message:
          'Review them before the planned start date '
          'to keep your Jam3ete on schedule.',
    );
  }

  if (management.availableShares > 0) {
    return AssociationManagementInsight(
      type: AssociationManagementInsightType.availableShares,
      title: management.availableShares == 1
          ? '1 share is still available'
          : '${management.availableShares} shares are still available',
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
