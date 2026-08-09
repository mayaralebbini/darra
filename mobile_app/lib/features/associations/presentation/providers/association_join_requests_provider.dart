import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationJoinRequestsLoader =
    Future<AssociationJoinRequestsData> Function({
      required AssociationManagementData management,
    });

final associationJoinRequestsLoaderProvider =
    Provider<AssociationJoinRequestsLoader>((ref) {
      return _mockLoadAssociationJoinRequests;
    });

final associationJoinRequestsStoreProvider =
    NotifierProvider<
      AssociationJoinRequestsStoreNotifier,
      Map<String, AssociationJoinRequestsData>
    >(AssociationJoinRequestsStoreNotifier.new);

class AssociationJoinRequestsStoreNotifier
    extends Notifier<Map<String, AssociationJoinRequestsData>> {
  @override
  Map<String, AssociationJoinRequestsData> build() {
    return <String, AssociationJoinRequestsData>{};
  }

  void save(AssociationJoinRequestsData data) {
    state = <String, AssociationJoinRequestsData>{
      ...state,
      data.associationId: data,
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationJoinRequestsData> updatedState =
        Map<String, AssociationJoinRequestsData>.of(state)
          ..remove(associationId);

    state = updatedState;
  }

  void clear() {
    state = <String, AssociationJoinRequestsData>{};
  }
}

final associationJoinRequestsProvider = FutureProvider.autoDispose
    .family<AssociationJoinRequestsData, String>((
      ref,
      String associationId,
    ) async {
      final AssociationManagementData management;

      try {
        management = await ref.watch(
          associationManagementProvider(associationId).future,
        );
      } on AssociationManagementLoadFailure catch (error) {
        throw _mapManagementFailure(error);
      } catch (_) {
        throw const AssociationJoinRequestsFailure.unknown();
      }

      if (!management.permissions.canOpenJoinRequests) {
        throw const AssociationJoinRequestsFailure.permissionDenied();
      }

      final AssociationJoinRequestsData? storedData = ref.watch(
        associationJoinRequestsStoreProvider.select((
          Map<String, AssociationJoinRequestsData> values,
        ) {
          return values[associationId];
        }),
      );

      AssociationJoinRequestsData data;

      if (storedData != null) {
        data = _synchronizeWithManagement(
          currentData: storedData,
          management: management,
        );
      } else {
        final AssociationJoinRequestsLoader loader = ref.watch(
          associationJoinRequestsLoaderProvider,
        );

        data = await loader(management: management);
      }

      if (data.hasInconsistentData) {
        throw const AssociationJoinRequestsFailure.inconsistentData();
      }

      return data;
    }, retry: (int retryCount, Object error) => null);

final associationJoinRequestActionProvider =
    NotifierProvider<
      AssociationJoinRequestActionNotifier,
      AssociationJoinRequestActionState
    >(AssociationJoinRequestActionNotifier.new);

class AssociationJoinRequestActionNotifier
    extends Notifier<AssociationJoinRequestActionState> {
  @override
  AssociationJoinRequestActionState build() {
    return const AssociationJoinRequestActionState();
  }

  Future<AssociationJoinRequestActionResult?> approve({
    required String associationId,
    required String requestId,
  }) async {
    if (state.isWorking) {
      return null;
    }

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.working,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.approve,
    );

    try {
      final AssociationJoinRequestsData currentRequests =
          await _loadCurrentRequests(associationId);

      final AssociationJoinRequestSummary request = _requestForAction(
        currentData: currentRequests,
        requestId: requestId,
      );

      _validateActionAccess(currentRequests);

      final AssociationMembersData currentMembers = await _loadCurrentMembers(
        associationId,
      );

      if (request.requestedShares > currentRequests.availableShares ||
          request.requestedShares > currentMembers.availableShares) {
        throw const AssociationJoinRequestActionFailure.insufficientCapacity();
      }

      final String approvedMemberId = 'member-${request.userId}';

      final bool memberAlreadyExists = currentMembers.members.any((
        AssociationMemberSummary member,
      ) {
        return member.memberId == approvedMemberId;
      });

      if (memberAlreadyExists) {
        throw const AssociationJoinRequestActionFailure.conflict();
      }

      final AssociationMemberSummary newMember = AssociationMemberSummary(
        memberId: approvedMemberId,
        fullName: request.fullName,
        initials: request.initials,
        avatarUrl: request.avatarUrl,
        role: AssociationMemberRole.member,
        sharesCount: request.requestedShares,
        receivingTurns: const <int>[],
        contributionStatus: AssociationMemberContributionStatus.notStarted,
        permissions: const AssociationMemberActionPermissions(
          canAdjustShares: true,
          canAssignTurns: true,
          canRemoveMember: true,
        ),
      );

      final int updatedFilledShares =
          currentMembers.filledShares + request.requestedShares;

      final AssociationMembersData updatedMembers = AssociationMembersData(
        associationId: currentMembers.associationId,
        displayId: currentMembers.displayId,
        status: currentMembers.status,
        totalMembers: currentMembers.totalMembers + 1,
        totalShares: currentMembers.totalShares,
        filledShares: updatedFilledShares,
        availableShares: currentMembers.totalShares - updatedFilledShares,
        permissions: currentMembers.permissions,
        members: List<AssociationMemberSummary>.unmodifiable(
          <AssociationMemberSummary>[...currentMembers.members, newMember],
        ),
      );

      if (updatedMembers.hasInconsistentData) {
        throw const AssociationJoinRequestActionFailure.conflict();
      }

      final List<AssociationJoinRequestSummary> updatedRequestItems =
          currentRequests.requests
              .map((AssociationJoinRequestSummary item) {
                if (item.requestId != requestId) {
                  return item;
                }

                return item.copyWith(
                  status: AssociationJoinRequestStatus.approved,
                );
              })
              .toList(growable: false);

      final AssociationJoinRequestsData updatedRequests = currentRequests
          .copyWith(
            filledShares: updatedMembers.filledShares,
            availableShares: updatedMembers.availableShares,
            requests: List<AssociationJoinRequestSummary>.unmodifiable(
              updatedRequestItems,
            ),
          );

      if (updatedRequests.hasInconsistentData) {
        throw const AssociationJoinRequestActionFailure.conflict();
      }

      await Future<void>.delayed(const Duration(milliseconds: 550));

      ref.read(associationMembersStoreProvider.notifier).save(updatedMembers);

      ref
          .read(associationJoinRequestsStoreProvider.notifier)
          .save(updatedRequests);

      ref
          .read(associationManagementStoreProvider.notifier)
          .savePendingJoinRequestsCount(
            associationId: associationId,
            pendingJoinRequestsCount: updatedRequests.pendingRequestsCount,
          );

      final AssociationJoinRequestActionResult result =
          AssociationJoinRequestActionResult(
            associationId: associationId,
            requestId: requestId,
            actionType: AssociationJoinRequestActionType.approve,
            applicantName: request.fullName,
            requestedShares: request.requestedShares,
            approvedMemberId: approvedMemberId,
            receivingTurnsNeeded: request.requestedShares,
          );

      state = AssociationJoinRequestActionState(
        status: AssociationJoinRequestActionStatus.success,
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        result: result,
      );

      return result;
    } on AssociationJoinRequestActionFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: error,
      );

      return null;
    } on AssociationJoinRequestsFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } on AssociationMembersFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: _mapMembersFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: const AssociationJoinRequestActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<AssociationJoinRequestActionResult?> reject({
    required String associationId,
    required String requestId,
  }) async {
    if (state.isWorking) {
      return null;
    }

    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.working,
      requestId: requestId,
      actionType: AssociationJoinRequestActionType.reject,
    );

    try {
      final AssociationJoinRequestsData currentRequests =
          await _loadCurrentRequests(associationId);

      final AssociationJoinRequestSummary request = _requestForAction(
        currentData: currentRequests,
        requestId: requestId,
      );

      _validateActionAccess(currentRequests);

      final List<AssociationJoinRequestSummary> updatedRequestItems =
          currentRequests.requests
              .map((AssociationJoinRequestSummary item) {
                if (item.requestId != requestId) {
                  return item;
                }

                return item.copyWith(
                  status: AssociationJoinRequestStatus.rejected,
                );
              })
              .toList(growable: false);

      final AssociationJoinRequestsData updatedRequests = currentRequests
          .copyWith(
            requests: List<AssociationJoinRequestSummary>.unmodifiable(
              updatedRequestItems,
            ),
          );

      if (updatedRequests.hasInconsistentData) {
        throw const AssociationJoinRequestActionFailure.conflict();
      }

      await Future<void>.delayed(const Duration(milliseconds: 450));

      ref
          .read(associationJoinRequestsStoreProvider.notifier)
          .save(updatedRequests);

      ref
          .read(associationManagementStoreProvider.notifier)
          .savePendingJoinRequestsCount(
            associationId: associationId,
            pendingJoinRequestsCount: updatedRequests.pendingRequestsCount,
          );

      final AssociationJoinRequestActionResult result =
          AssociationJoinRequestActionResult(
            associationId: associationId,
            requestId: requestId,
            actionType: AssociationJoinRequestActionType.reject,
            applicantName: request.fullName,
            requestedShares: request.requestedShares,
          );

      state = AssociationJoinRequestActionState(
        status: AssociationJoinRequestActionStatus.success,
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        result: result,
      );

      return result;
    } on AssociationJoinRequestActionFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        failure: error,
      );

      return null;
    } on AssociationJoinRequestsFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        failure: _mapLoadFailureToActionFailure(error),
      );

      return null;
    } catch (_) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        failure: const AssociationJoinRequestActionFailure.unknown(),
      );

      return null;
    }
  }

  Future<AssociationJoinRequestsData> _loadCurrentRequests(
    String associationId,
  ) async {
    final AssociationJoinRequestsData? storedData = ref.read(
      associationJoinRequestsStoreProvider,
    )[associationId];

    if (storedData != null) {
      return storedData;
    }

    return ref.read(associationJoinRequestsProvider(associationId).future);
  }

  Future<AssociationMembersData> _loadCurrentMembers(
    String associationId,
  ) async {
    final AssociationMembersData? storedData = ref.read(
      associationMembersStoreProvider,
    )[associationId];

    if (storedData != null) {
      return storedData;
    }

    return ref.read(associationMembersProvider(associationId).future);
  }

  AssociationJoinRequestSummary _requestForAction({
    required AssociationJoinRequestsData currentData,
    required String requestId,
  }) {
    final AssociationJoinRequestSummary? request = currentData.requestById(
      requestId,
    );

    if (request == null) {
      throw const AssociationJoinRequestActionFailure.notFound();
    }

    if (!request.isPending) {
      throw const AssociationJoinRequestActionFailure.conflict();
    }

    return request;
  }

  void _validateActionAccess(AssociationJoinRequestsData currentData) {
    if (currentData.hasInconsistentData) {
      throw const AssociationJoinRequestActionFailure.conflict();
    }

    if (!currentData.permissions.canReview) {
      throw const AssociationJoinRequestActionFailure.forbidden();
    }

    if (currentData.isReadOnly) {
      throw const AssociationJoinRequestActionFailure.lifecycleReadOnly();
    }
  }

  void _setFailure({
    required String requestId,
    required AssociationJoinRequestActionType actionType,
    required AssociationJoinRequestActionFailure failure,
  }) {
    state = AssociationJoinRequestActionState(
      status: AssociationJoinRequestActionStatus.failure,
      requestId: requestId,
      actionType: actionType,
      failure: failure,
    );
  }

  void clearFeedback() {
    if (state.isWorking) {
      return;
    }

    state = const AssociationJoinRequestActionState();
  }

  void reset() {
    state = const AssociationJoinRequestActionState();
  }
}

Future<AssociationJoinRequestsData> _mockLoadAssociationJoinRequests({
  required AssociationManagementData management,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 450));

  if (management.associationId == 'join-requests-unavailable') {
    throw const AssociationJoinRequestsFailure.unavailable();
  }

  if (management.associationId == 'join-requests-inconsistent') {
    throw const AssociationJoinRequestsFailure.inconsistentData();
  }

  final AssociationJoinRequestPermissions permissions =
      AssociationJoinRequestPermissions(
        canManage: management.permissions.canManage,
        canReviewJoinRequests: management.permissions.canReviewJoinRequests,
      );

  if (management.associationId != 'owner-association-001') {
    if (management.pendingJoinRequestsCount > 0) {
      throw const AssociationJoinRequestsFailure.inconsistentData();
    }

    return AssociationJoinRequestsData(
      associationId: management.associationId,
      displayId: management.displayId,
      status: management.status,
      totalShares: management.totalShares,
      filledShares: management.filledShares,
      availableShares: management.availableShares,
      permissions: permissions,
      requests: const <AssociationJoinRequestSummary>[],
    );
  }

  final DateTime now = DateTime.now();

  final List<AssociationJoinRequestSummary> requests =
      <AssociationJoinRequestSummary>[
        AssociationJoinRequestSummary(
          requestId: 'join-request-farah-001',
          userId: 'farah-001',
          fullName: 'Farah Nasser',
          initials: 'FN',
          requestedShares: 1,
          requestedAt: now.subtract(const Duration(days: 2)),
          source: AssociationJoinRequestSource.publicListing,
          status: AssociationJoinRequestStatus.pending,
        ),
        AssociationJoinRequestSummary(
          requestId: 'join-request-yousef-001',
          userId: 'yousef-001',
          fullName: 'Yousef Odeh',
          initials: 'YO',
          requestedShares: 2,
          requestedAt: now.subtract(const Duration(days: 1)),
          source: AssociationJoinRequestSource.privateCode,
          status: AssociationJoinRequestStatus.pending,
        ),
        AssociationJoinRequestSummary(
          requestId: 'join-request-ahmad-001',
          userId: 'ahmad-001',
          fullName: 'Ahmad Al-Saadi',
          initials: 'AA',
          requestedShares: 1,
          requestedAt: now.subtract(const Duration(hours: 8)),
          source: AssociationJoinRequestSource.publicListing,
          status: AssociationJoinRequestStatus.pending,
        ),
      ];

  final AssociationJoinRequestsData data = AssociationJoinRequestsData(
    associationId: management.associationId,
    displayId: management.displayId,
    status: management.status,
    totalShares: management.totalShares,
    filledShares: management.filledShares,
    availableShares: management.availableShares,
    permissions: permissions,
    requests: List<AssociationJoinRequestSummary>.unmodifiable(requests),
  );

  if (data.pendingRequestsCount != management.pendingJoinRequestsCount) {
    throw const AssociationJoinRequestsFailure.inconsistentData();
  }

  if (data.hasInconsistentData) {
    throw const AssociationJoinRequestsFailure.inconsistentData();
  }

  return data;
}

AssociationJoinRequestsData _synchronizeWithManagement({
  required AssociationJoinRequestsData currentData,
  required AssociationManagementData management,
}) {
  return currentData.copyWith(
    displayId: management.displayId,
    status: management.status,
    totalShares: management.totalShares,
    filledShares: management.filledShares,
    availableShares: management.availableShares,
    permissions: AssociationJoinRequestPermissions(
      canManage: management.permissions.canManage,
      canReviewJoinRequests: management.permissions.canReviewJoinRequests,
    ),
  );
}

AssociationJoinRequestsFailure _mapManagementFailure(
  AssociationManagementLoadFailure failure,
) {
  return switch (failure.type) {
    AssociationManagementFailureType.notFound =>
      const AssociationJoinRequestsFailure.notFound(),

    AssociationManagementFailureType.permissionDenied =>
      const AssociationJoinRequestsFailure.permissionDenied(),

    AssociationManagementFailureType.managementDisabled =>
      const AssociationJoinRequestsFailure.managementDisabled(),

    AssociationManagementFailureType.unavailable =>
      const AssociationJoinRequestsFailure.unavailable(),

    AssociationManagementFailureType.unknown =>
      const AssociationJoinRequestsFailure.unknown(),
  };
}

AssociationJoinRequestActionFailure _mapLoadFailureToActionFailure(
  AssociationJoinRequestsFailure failure,
) {
  return switch (failure.type) {
    AssociationJoinRequestsFailureType.permissionDenied ||
    AssociationJoinRequestsFailureType.managementDisabled =>
      const AssociationJoinRequestActionFailure.forbidden(),

    AssociationJoinRequestsFailureType.notFound =>
      const AssociationJoinRequestActionFailure.notFound(),

    AssociationJoinRequestsFailureType.unavailable =>
      const AssociationJoinRequestActionFailure.unavailable(),

    AssociationJoinRequestsFailureType.inconsistentData =>
      const AssociationJoinRequestActionFailure.conflict(),

    AssociationJoinRequestsFailureType.unknown =>
      const AssociationJoinRequestActionFailure.unknown(),
  };
}

AssociationJoinRequestActionFailure _mapMembersFailureToActionFailure(
  AssociationMembersFailure failure,
) {
  return switch (failure.type) {
    AssociationMembersFailureType.permissionDenied ||
    AssociationMembersFailureType.managementDisabled =>
      const AssociationJoinRequestActionFailure.forbidden(),

    AssociationMembersFailureType.notFound =>
      const AssociationJoinRequestActionFailure.notFound(),

    AssociationMembersFailureType.unavailable =>
      const AssociationJoinRequestActionFailure.unavailable(),

    AssociationMembersFailureType.inconsistentData =>
      const AssociationJoinRequestActionFailure.conflict(),

    AssociationMembersFailureType.unknown =>
      const AssociationJoinRequestActionFailure.unknown(),
  };
}
