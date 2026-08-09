import 'package:darra_app/features/associations/data/mock/association_management_mock_catalog.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationMembersLoader =
    Future<AssociationMembersData> Function({
      required String associationId,
      required Jam3eteCreationResult? createdResult,
    });

typedef AssociationMemberSharesUpdater =
    Future<AssociationMembersData> Function({
      required AssociationMembersData currentData,
      required String memberId,
      required int sharesCount,
    });

typedef AssociationMemberRemover =
    Future<AssociationMembersData> Function({
      required AssociationMembersData currentData,
      required String memberId,
    });

final associationMembersLoaderProvider = Provider<AssociationMembersLoader>((
  ref,
) {
  return _mockLoadAssociationMembers;
});

final associationMemberSharesUpdaterProvider =
    Provider<AssociationMemberSharesUpdater>((ref) {
      return _mockUpdateMemberShares;
    });

final associationMemberRemoverProvider = Provider<AssociationMemberRemover>((
  ref,
) {
  return _mockRemoveMember;
});

final associationMembersStoreProvider =
    NotifierProvider<
      AssociationMembersStoreNotifier,
      Map<String, AssociationMembersData>
    >(AssociationMembersStoreNotifier.new);

final associationMembersProvider = FutureProvider.autoDispose
    .family<AssociationMembersData, String>((ref, String associationId) async {
      final AssociationMembersData? storedData = ref.watch(
        associationMembersStoreProvider.select((
          Map<String, AssociationMembersData> values,
        ) {
          return values[associationId];
        }),
      );

      if (storedData != null) {
        return storedData;
      }

      final AssociationMembersLoader loader = ref.watch(
        associationMembersLoaderProvider,
      );

      final Jam3eteCreationSubmissionState creationState = ref.watch(
        jam3eteCreationProvider,
      );

      return loader(
        associationId: associationId,
        createdResult: creationState.result,
      );
    }, retry: (int retryCount, Object error) => null);

final associationMemberActionProvider =
    NotifierProvider<
      AssociationMemberActionNotifier,
      AssociationMemberActionState
    >(AssociationMemberActionNotifier.new);

class AssociationMembersStoreNotifier
    extends Notifier<Map<String, AssociationMembersData>> {
  @override
  Map<String, AssociationMembersData> build() {
    return <String, AssociationMembersData>{};
  }

  void save(AssociationMembersData data) {
    state = <String, AssociationMembersData>{
      ...state,
      data.associationId: data,
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationMembersData> updatedState =
        Map<String, AssociationMembersData>.of(state)..remove(associationId);

    state = updatedState;
  }

  void clear() {
    state = <String, AssociationMembersData>{};
  }
}

class AssociationMemberActionNotifier
    extends Notifier<AssociationMemberActionState> {
  @override
  AssociationMemberActionState build() {
    return const AssociationMemberActionState.idle();
  }

  Future<bool> adjustShares({
    required String associationId,
    required String memberId,
    required int sharesCount,
  }) async {
    if (state.isSubmitting) {
      return false;
    }

    state = AssociationMemberActionState.submitting(
      actionType: AssociationMemberActionType.adjustShares,
      memberId: memberId,
    );

    try {
      final AssociationMembersData currentData = await _loadCurrentData(
        associationId,
      );

      final AssociationMemberSharesUpdater updater = ref.read(
        associationMemberSharesUpdaterProvider,
      );

      final AssociationMembersData updatedData = await updater(
        currentData: currentData,
        memberId: memberId,
        sharesCount: sharesCount,
      );

      ref.read(associationMembersStoreProvider.notifier).save(updatedData);

      state = AssociationMemberActionState.succeeded(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        successMessage: sharesCount == 1
            ? 'Member shares updated to 1 share.'
            : 'Member shares updated to $sharesCount shares.',
      );

      return true;
    } on AssociationMemberActionFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: error,
      );

      return false;
    } on AssociationMembersFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return false;
    } catch (_) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: const AssociationMemberActionFailure.unknown(),
      );

      return false;
    }
  }

  Future<bool> removeMember({
    required String associationId,
    required String memberId,
  }) async {
    if (state.isSubmitting) {
      return false;
    }

    state = AssociationMemberActionState.submitting(
      actionType: AssociationMemberActionType.removeMember,
      memberId: memberId,
    );

    try {
      final AssociationMembersData currentData = await _loadCurrentData(
        associationId,
      );

      final AssociationMemberRemover remover = ref.read(
        associationMemberRemoverProvider,
      );

      final AssociationMembersData updatedData = await remover(
        currentData: currentData,
        memberId: memberId,
      );

      ref.read(associationMembersStoreProvider.notifier).save(updatedData);

      state = AssociationMemberActionState.succeeded(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        successMessage: 'Member removed and their shares are available again.',
      );

      return true;
    } on AssociationMemberActionFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: error,
      );

      return false;
    } on AssociationMembersFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return false;
    } catch (_) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: const AssociationMemberActionFailure.unknown(),
      );

      return false;
    }
  }

  Future<AssociationMembersData> _loadCurrentData(String associationId) async {
    final AssociationMembersData? storedData = ref.read(
      associationMembersStoreProvider,
    )[associationId];

    if (storedData != null) {
      return storedData;
    }

    return ref.read(associationMembersProvider(associationId).future);
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const AssociationMemberActionState.idle();
  }

  void reset() {
    state = const AssociationMemberActionState.idle();
  }
}

Future<AssociationMembersData> _mockLoadAssociationMembers({
  required String associationId,
  required Jam3eteCreationResult? createdResult,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  switch (associationId) {
    case 'management-permission-denied':
    case 'members-permission-denied':
      throw const AssociationMembersFailure.permissionDenied();

    case 'management-disabled':
    case 'members-management-disabled':
      throw const AssociationMembersFailure.managementDisabled();

    case 'management-unavailable':
    case 'members-unavailable':
      throw const AssociationMembersFailure.unavailable();

    case 'members-inconsistent':
      throw const AssociationMembersFailure.inconsistentData();

    case 'members-unknown':
      throw const AssociationMembersFailure.unknown();
  }

  final AssociationMembersData? members =
      AssociationManagementMockCatalog.membersById(
        associationId: associationId,
        now: DateTime.now(),
        createdResult: createdResult,
      );

  if (members == null) {
    throw const AssociationMembersFailure.notFound();
  }

  if (!members.permissions.canOpenMembers) {
    throw const AssociationMembersFailure.permissionDenied();
  }

  if (members.hasInconsistentData) {
    throw const AssociationMembersFailure.inconsistentData();
  }

  return members;
}

Future<AssociationMembersData> _mockUpdateMemberShares({
  required AssociationMembersData currentData,
  required String memberId,
  required int sharesCount,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 550));

  final int memberIndex = currentData.members.indexWhere((
    AssociationMemberSummary member,
  ) {
    return member.memberId == memberId;
  });

  if (memberIndex < 0) {
    throw const AssociationMemberActionFailure.conflict();
  }

  final AssociationMemberSummary member = currentData.members[memberIndex];

  if (!currentData.canAdjustSharesFor(member)) {
    throw const AssociationMemberActionFailure.forbidden();
  }

  if (member.isOwner && sharesCount < 1) {
    throw const AssociationMemberActionFailure.ownerMinimumShare();
  }

  if (sharesCount < 1) {
    throw const AssociationMemberActionFailure.invalidShareCount();
  }

  final int shareDifference = sharesCount - member.sharesCount;

  if (shareDifference > currentData.availableShares) {
    throw const AssociationMemberActionFailure.insufficientCapacity();
  }

  final List<int> retainedTurns = member.sortedReceivingTurns
      .take(sharesCount)
      .toList(growable: false);

  final AssociationMemberSummary updatedMember = AssociationMemberSummary(
    memberId: member.memberId,
    fullName: member.fullName,
    initials: member.initials,
    avatarUrl: member.avatarUrl,
    role: member.role,
    sharesCount: sharesCount,
    receivingTurns: retainedTurns,
    contributionStatus: member.contributionStatus,
    permissions: member.permissions,
  );

  final List<AssociationMemberSummary> updatedMembers =
      List<AssociationMemberSummary>.of(currentData.members);

  updatedMembers[memberIndex] = updatedMember;

  final int updatedFilledShares = currentData.filledShares + shareDifference;

  final AssociationMembersData updatedData = AssociationMembersData(
    associationId: currentData.associationId,
    displayId: currentData.displayId,
    status: currentData.status,
    totalMembers: currentData.totalMembers,
    totalShares: currentData.totalShares,
    filledShares: updatedFilledShares,
    availableShares: currentData.totalShares - updatedFilledShares,
    permissions: currentData.permissions,
    members: List<AssociationMemberSummary>.unmodifiable(updatedMembers),
  );

  if (updatedData.hasInconsistentData) {
    throw const AssociationMemberActionFailure.unknown();
  }

  return updatedData;
}

Future<AssociationMembersData> _mockRemoveMember({
  required AssociationMembersData currentData,
  required String memberId,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 550));

  final int memberIndex = currentData.members.indexWhere((
    AssociationMemberSummary member,
  ) {
    return member.memberId == memberId;
  });

  if (memberIndex < 0) {
    throw const AssociationMemberActionFailure.conflict();
  }

  final AssociationMemberSummary member = currentData.members[memberIndex];

  if (!currentData.canRemoveMember(member)) {
    throw const AssociationMemberActionFailure.forbidden();
  }

  final List<AssociationMemberSummary> updatedMembers =
      List<AssociationMemberSummary>.of(currentData.members)
        ..removeAt(memberIndex);

  final int updatedFilledShares = currentData.filledShares - member.sharesCount;

  final AssociationMembersData updatedData = AssociationMembersData(
    associationId: currentData.associationId,
    displayId: currentData.displayId,
    status: currentData.status,
    totalMembers: currentData.totalMembers - 1,
    totalShares: currentData.totalShares,
    filledShares: updatedFilledShares,
    availableShares: currentData.totalShares - updatedFilledShares,
    permissions: currentData.permissions,
    members: List<AssociationMemberSummary>.unmodifiable(updatedMembers),
  );

  if (updatedData.hasInconsistentData) {
    throw const AssociationMemberActionFailure.unknown();
  }

  return updatedData;
}

AssociationMemberActionFailure _mapLoadFailureToActionFailure(
  AssociationMembersFailure failure,
) {
  return switch (failure.type) {
    AssociationMembersFailureType.permissionDenied ||
    AssociationMembersFailureType.managementDisabled =>
      const AssociationMemberActionFailure.forbidden(),

    AssociationMembersFailureType.unavailable =>
      const AssociationMemberActionFailure.unavailable(),

    AssociationMembersFailureType.notFound ||
    AssociationMembersFailureType.inconsistentData =>
      const AssociationMemberActionFailure.conflict(),

    AssociationMembersFailureType.unknown =>
      const AssociationMemberActionFailure.unknown(),
  };
}
