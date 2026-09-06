import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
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
  Ref ref,
) {
  final AssociationsRepository repository = ref.watch(
    associationsRepositoryProvider,
  );

  return ({
    required String associationId,
    required Jam3eteCreationResult? createdResult,
  }) {
    return repository.getManagementMembers(associationId);
  };
});

final associationMemberSharesUpdaterProvider =
    Provider<AssociationMemberSharesUpdater>((Ref ref) {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return ({
        required AssociationMembersData currentData,
        required String memberId,
        required int sharesCount,
      }) async {
        await repository.updateMemberShares(
          associationId: currentData.associationId,
          memberId: memberId,
          sharesCount: sharesCount,
        );

        return repository.getManagementMembers(currentData.associationId);
      };
    });

final associationMemberRemoverProvider = Provider<AssociationMemberRemover>((
  Ref ref,
) {
  final AssociationsRepository repository = ref.watch(
    associationsRepositoryProvider,
  );

  return ({
    required AssociationMembersData currentData,
    required String memberId,
  }) async {
    await repository.removeMember(
      associationId: currentData.associationId,
      memberId: memberId,
    );

    return repository.getManagementMembers(currentData.associationId);
  };
});

final associationMembersStoreProvider =
    NotifierProvider<
      AssociationMembersStoreNotifier,
      Map<String, AssociationMembersData>
    >(AssociationMembersStoreNotifier.new);

final associationMembersProvider = FutureProvider.autoDispose
    .family<AssociationMembersData, String>((
      Ref ref,
      String associationId,
    ) async {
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

      try {
        final AssociationMembersData data = await loader(
          associationId: associationId,
          createdResult: creationState.result,
        );

        if (data.associationId != associationId || data.hasInconsistentData) {
          throw const AssociationMembersFailure.inconsistentData();
        }

        if (!data.permissions.canOpenMembers) {
          throw const AssociationMembersFailure.permissionDenied();
        }

        return data;
      } on AssociationMembersFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapMembersLoadFailure(error);
      } on FormatException {
        throw const AssociationMembersFailure.inconsistentData();
      } catch (_) {
        throw const AssociationMembersFailure.unknown();
      }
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

      if (updatedData.associationId != associationId ||
          updatedData.hasInconsistentData) {
        throw const AssociationMemberActionFailure.conflict();
      }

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
    } on ApiFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: _mapMemberActionApiFailure(error),
      );

      return false;
    } on FormatException {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: const AssociationMemberActionFailure.conflict(),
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

      if (updatedData.associationId != associationId ||
          updatedData.hasInconsistentData) {
        throw const AssociationMemberActionFailure.conflict();
      }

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
    } on ApiFailure catch (error) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: _mapMemberActionApiFailure(error),
      );

      return false;
    } on FormatException {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: const AssociationMemberActionFailure.conflict(),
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

AssociationMembersFailure _mapMembersLoadFailure(ApiFailure failure) {
  if (failure.code == 'ASSOCIATION_NOT_FOUND') {
    return const AssociationMembersFailure.notFound();
  }

  if (failure.code == 'ASSOCIATION_MEMBERS_FORBIDDEN') {
    return const AssociationMembersFailure.permissionDenied();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired || ApiFailureType.forbidden =>
      const AssociationMembersFailure.permissionDenied(),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable => const AssociationMembersFailure.unavailable(),

    ApiFailureType.notFound => const AssociationMembersFailure.notFound(),

    ApiFailureType.conflict ||
    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      const AssociationMembersFailure.inconsistentData(),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => const AssociationMembersFailure.unknown(),
  };
}

AssociationMemberActionFailure _mapMemberActionApiFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'INVALID_MEMBER_SHARE_COUNT':
      return const AssociationMemberActionFailure.invalidShareCount();

    case 'OWNER_MINIMUM_SHARE_REQUIRED':
      return const AssociationMemberActionFailure.ownerMinimumShare();

    case 'INSUFFICIENT_SHARE_CAPACITY':
      return const AssociationMemberActionFailure.insufficientCapacity();

    case 'MEMBER_SHARE_UPDATE_FORBIDDEN':
    case 'MEMBER_REMOVAL_FORBIDDEN':
    case 'OWNER_REMOVAL_FORBIDDEN':
    case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
      return const AssociationMemberActionFailure.forbidden();

    case 'ASSOCIATION_MEMBER_NOT_FOUND':
    case 'MEMBER_SHARE_UPDATE_CONFLICT':
    case 'MEMBER_REMOVAL_CONFLICT':
      return const AssociationMemberActionFailure.conflict();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired || ApiFailureType.forbidden =>
      const AssociationMemberActionFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable =>
      const AssociationMemberActionFailure.unavailable(),

    ApiFailureType.notFound ||
    ApiFailureType.conflict ||
    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      const AssociationMemberActionFailure.conflict(),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => const AssociationMemberActionFailure.unknown(),
  };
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
