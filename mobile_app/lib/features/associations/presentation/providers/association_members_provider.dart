import 'package:darra_app/core/localization/l10n.dart';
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
          throw AssociationMembersFailure.inconsistentData();
        }

        if (!data.permissions.canOpenMembers) {
          throw AssociationMembersFailure.permissionDenied();
        }

        return data;
      } on AssociationMembersFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapMembersLoadFailure(error);
      } on FormatException {
        throw AssociationMembersFailure.inconsistentData();
      } catch (_) {
        throw AssociationMembersFailure.unknown();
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
        throw AssociationMemberActionFailure.conflict();
      }

      ref.read(associationMembersStoreProvider.notifier).save(updatedData);

      state = AssociationMemberActionState.succeeded(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        successMessage: L10n.current.memberSharesUpdated(sharesCount),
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
        failure: AssociationMemberActionFailure.conflict(),
      );

      return false;
    } catch (_) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.adjustShares,
        memberId: memberId,
        failure: AssociationMemberActionFailure.unknown(),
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
        throw AssociationMemberActionFailure.conflict();
      }

      ref.read(associationMembersStoreProvider.notifier).save(updatedData);

      state = AssociationMemberActionState.succeeded(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        successMessage: L10n.current.memberRemovedSharesAvailable,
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
        failure: AssociationMemberActionFailure.conflict(),
      );

      return false;
    } catch (_) {
      state = AssociationMemberActionState.failed(
        actionType: AssociationMemberActionType.removeMember,
        memberId: memberId,
        failure: AssociationMemberActionFailure.unknown(),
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
    return AssociationMembersFailure.notFound();
  }

  if (failure.code == 'ASSOCIATION_MEMBERS_FORBIDDEN') {
    return AssociationMembersFailure.permissionDenied();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired ||
    ApiFailureType.forbidden => AssociationMembersFailure.permissionDenied(),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable => AssociationMembersFailure.unavailable(),

    ApiFailureType.notFound => AssociationMembersFailure.notFound(),

    ApiFailureType.conflict ||
    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => AssociationMembersFailure.inconsistentData(),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => AssociationMembersFailure.unknown(),
  };
}

AssociationMemberActionFailure _mapMemberActionApiFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'INVALID_MEMBER_SHARE_COUNT':
      return AssociationMemberActionFailure.invalidShareCount();

    case 'OWNER_MINIMUM_SHARE_REQUIRED':
      return AssociationMemberActionFailure.ownerMinimumShare();

    case 'INSUFFICIENT_SHARE_CAPACITY':
      return AssociationMemberActionFailure.insufficientCapacity();

    case 'MEMBER_SHARE_UPDATE_FORBIDDEN':
    case 'MEMBER_REMOVAL_FORBIDDEN':
    case 'OWNER_REMOVAL_FORBIDDEN':
    case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
      return AssociationMemberActionFailure.forbidden();

    case 'ASSOCIATION_MEMBER_NOT_FOUND':
    case 'MEMBER_SHARE_UPDATE_CONFLICT':
    case 'MEMBER_REMOVAL_CONFLICT':
      return AssociationMemberActionFailure.conflict();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired ||
    ApiFailureType.forbidden => AssociationMemberActionFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable => AssociationMemberActionFailure.unavailable(),

    ApiFailureType.notFound ||
    ApiFailureType.conflict ||
    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => AssociationMemberActionFailure.conflict(),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => AssociationMemberActionFailure.unknown(),
  };
}

AssociationMemberActionFailure _mapLoadFailureToActionFailure(
  AssociationMembersFailure failure,
) {
  return switch (failure.type) {
    AssociationMembersFailureType.permissionDenied ||
    AssociationMembersFailureType.managementDisabled =>
      AssociationMemberActionFailure.forbidden(),

    AssociationMembersFailureType.unavailable =>
      AssociationMemberActionFailure.unavailable(),

    AssociationMembersFailureType.notFound ||
    AssociationMembersFailureType.inconsistentData =>
      AssociationMemberActionFailure.conflict(),

    AssociationMembersFailureType.unknown =>
      AssociationMemberActionFailure.unknown(),
  };
}
