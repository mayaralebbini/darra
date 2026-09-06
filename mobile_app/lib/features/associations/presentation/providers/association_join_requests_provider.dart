import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_join_requests_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_details_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationJoinRequestsLoader =
    Future<AssociationJoinRequestsData> Function({
      required String associationId,
    });

final associationJoinRequestsLoaderProvider =
    Provider<AssociationJoinRequestsLoader>((Ref ref) {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return ({required String associationId}) {
        return repository.getManagementJoinRequests(associationId);
      };
    });

// Kept as a compatibility surface for older widget/provider tests. Production
// reads are always loaded from the authenticated repository.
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

    state = Map<String, AssociationJoinRequestsData>.of(state)
      ..remove(associationId);
  }

  void clear() {
    state = <String, AssociationJoinRequestsData>{};
  }
}

final associationJoinRequestsProvider = FutureProvider.autoDispose
    .family<AssociationJoinRequestsData, String>((
      Ref ref,
      String associationId,
    ) async {
      final AssociationJoinRequestsLoader loader = ref.watch(
        associationJoinRequestsLoaderProvider,
      );

      try {
        final AssociationJoinRequestsData data = await loader(
          associationId: associationId,
        );

        if (data.hasInconsistentData) {
          throw const AssociationJoinRequestsFailure.inconsistentData();
        }

        return data;
      } on AssociationJoinRequestsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapLoadFailure(error);
      } on FormatException {
        throw const AssociationJoinRequestsFailure.inconsistentData();
      } catch (_) {
        throw const AssociationJoinRequestsFailure.unknown();
      }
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
      final AssociationJoinRequestSummary request = await _loadRequest(
        associationId: associationId,
        requestId: requestId,
      );

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      final AssociationJoinRequestApprovalData approval = await repository
          .approveJoinRequest(requestId);

      if (approval.associationId != associationId ||
          approval.requestId != requestId) {
        throw const AssociationJoinRequestActionFailure.conflict();
      }

      _invalidateReads(associationId, includeMembers: true);

      final AssociationJoinRequestActionResult result =
          AssociationJoinRequestActionResult(
            associationId: associationId,
            requestId: requestId,
            actionType: AssociationJoinRequestActionType.approve,
            applicantName: request.fullName,
            requestedShares: request.requestedShares,
            approvedMemberId: approval.memberId,
            receivingTurnsNeeded: approval.sharesCount,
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
    } on ApiFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.approve,
        failure: _mapActionFailure(error),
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
      final AssociationJoinRequestSummary request = await _loadRequest(
        associationId: associationId,
        requestId: requestId,
      );

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      await repository.rejectJoinRequest(requestId);

      _invalidateReads(associationId, includeMembers: false);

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
    } on ApiFailure catch (error) {
      _setFailure(
        requestId: requestId,
        actionType: AssociationJoinRequestActionType.reject,
        failure: _mapActionFailure(error),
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

  void clearFeedback() {
    if (state.isWorking) {
      return;
    }

    state = const AssociationJoinRequestActionState();
  }

  Future<AssociationJoinRequestSummary> _loadRequest({
    required String associationId,
    required String requestId,
  }) async {
    final AssociationJoinRequestsData data = await ref.read(
      associationJoinRequestsProvider(associationId).future,
    );

    final AssociationJoinRequestSummary? request = data.requestById(requestId);

    if (request == null) {
      throw const AssociationJoinRequestActionFailure.notFound();
    }

    if (!request.isPending) {
      throw const AssociationJoinRequestActionFailure.conflict();
    }

    return request;
  }

  void _invalidateReads(String associationId, {required bool includeMembers}) {
    ref.invalidate(associationJoinRequestsProvider(associationId));
    ref.invalidate(associationDetailsProvider(associationId));
    ref.invalidate(associationManagementProvider(associationId));
    ref.invalidate(associationHomeProvider);

    if (includeMembers) {
      ref.invalidate(associationMembersProvider(associationId));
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
}

AssociationJoinRequestsFailure _mapLoadFailure(ApiFailure error) {
  return switch (error.code) {
    'ASSOCIATION_NOT_FOUND' => const AssociationJoinRequestsFailure.notFound(),
    'JOIN_REQUESTS_MANAGEMENT_FORBIDDEN' =>
      const AssociationJoinRequestsFailure.permissionDenied(),
    'JOIN_REQUESTS_MANAGEMENT_DISABLED' =>
      const AssociationJoinRequestsFailure.managementDisabled(),
    _ when error.isRetryable =>
      const AssociationJoinRequestsFailure.unavailable(),
    _ => const AssociationJoinRequestsFailure.unknown(),
  };
}

AssociationJoinRequestActionFailure _mapActionFailure(ApiFailure error) {
  return switch (error.code) {
    'JOIN_REQUEST_NOT_FOUND' =>
      const AssociationJoinRequestActionFailure.notFound(),
    'JOIN_REQUEST_APPROVAL_FORBIDDEN' || 'JOIN_REQUEST_REJECTION_FORBIDDEN' =>
      const AssociationJoinRequestActionFailure.forbidden(),
    'INSUFFICIENT_SHARE_CAPACITY' =>
      const AssociationJoinRequestActionFailure.insufficientCapacity(),
    'ASSOCIATION_LIFECYCLE_CONFLICT' =>
      const AssociationJoinRequestActionFailure.lifecycleReadOnly(),
    'JOIN_REQUEST_ALREADY_PROCESSED' =>
      const AssociationJoinRequestActionFailure.conflict(),
    _ when error.isRetryable =>
      const AssociationJoinRequestActionFailure.unavailable(),
    _ => const AssociationJoinRequestActionFailure.unknown(),
  };
}

AssociationJoinRequestActionFailure _mapLoadFailureToActionFailure(
  AssociationJoinRequestsFailure error,
) {
  return switch (error.type) {
    AssociationJoinRequestsFailureType.notFound =>
      const AssociationJoinRequestActionFailure.notFound(),
    AssociationJoinRequestsFailureType.permissionDenied =>
      const AssociationJoinRequestActionFailure.forbidden(),
    AssociationJoinRequestsFailureType.managementDisabled =>
      const AssociationJoinRequestActionFailure.lifecycleReadOnly(),
    AssociationJoinRequestsFailureType.unavailable =>
      const AssociationJoinRequestActionFailure.unavailable(),
    AssociationJoinRequestsFailureType.inconsistentData ||
    AssociationJoinRequestsFailureType.unknown =>
      const AssociationJoinRequestActionFailure.unknown(),
  };
}
