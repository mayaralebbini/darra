import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationScheduleLoader =
    Future<AssociationScheduleData> Function({required String associationId});

typedef AssociationScheduleSaver =
    Future<AssociationScheduleData> Function({
      required AssociationScheduleData currentData,
      required AssociationScheduleSaveRequest request,
    });

final associationScheduleDraftStoreProvider =
    NotifierProvider<
      AssociationScheduleDraftStoreNotifier,
      Map<String, AssociationScheduleDraftState>
    >(AssociationScheduleDraftStoreNotifier.new);

final associationScheduleActionProvider =
    NotifierProvider<
      AssociationScheduleActionNotifier,
      AssociationScheduleActionState
    >(AssociationScheduleActionNotifier.new);

final associationScheduleLoaderProvider = Provider<AssociationScheduleLoader>((
  Ref ref,
) {
  final AssociationsRepository repository = ref.watch(
    associationsRepositoryProvider,
  );

  return ({required String associationId}) {
    return repository.getManagementSchedule(associationId);
  };
});

final associationScheduleSaverProvider = Provider<AssociationScheduleSaver>((
  Ref ref,
) {
  final AssociationsRepository repository = ref.watch(
    associationsRepositoryProvider,
  );

  return ({
    required AssociationScheduleData currentData,
    required AssociationScheduleSaveRequest request,
  }) async {
    final int updatedVersion = await repository.updateManagementSchedule(
      request,
    );

    final AssociationScheduleData savedData = await repository
        .getManagementSchedule(request.associationId);

    if (savedData.associationId != currentData.associationId ||
        savedData.associationId != request.associationId ||
        savedData.version != updatedVersion) {
      throw const FormatException(
        'The authoritative receiving schedule response is inconsistent.',
      );
    }

    return savedData;
  };
});

final associationScheduleProvider = FutureProvider.autoDispose
    .family<AssociationScheduleData, String>((
      Ref ref,
      String associationId,
    ) async {
      final AssociationScheduleLoader loader = ref.watch(
        associationScheduleLoaderProvider,
      );

      try {
        final AssociationScheduleData data = await loader(
          associationId: associationId,
        );

        if (data.associationId != associationId ||
            !data.isStructurallyConsistent) {
          throw const AssociationScheduleFailure(
            type: AssociationScheduleFailureType.inconsistentData,
            message: 'The receiving schedule contains inconsistent data.',
          );
        }

        if (!data.canOpenSchedule) {
          throw const AssociationScheduleFailure(
            type: AssociationScheduleFailureType.permissionDenied,
            message: 'You are not allowed to manage the receiving schedule.',
          );
        }

        return data;
      } on AssociationScheduleFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapScheduleLoadApiFailure(error);
      } on FormatException {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.inconsistentData,
          message: 'The receiving schedule contains inconsistent data.',
        );
      } catch (_) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.unknown,
          message: 'The receiving schedule could not be loaded.',
        );
      }
    }, retry: (int retryCount, Object error) => null);

class AssociationScheduleDraftState {
  const AssociationScheduleDraftState({
    required this.data,
    required this.sourceVersion,
    required this.isDirty,
  });

  final AssociationScheduleData data;
  final int sourceVersion;
  final bool isDirty;

  bool get canSave {
    return isDirty && data.canEditSchedule && data.isStructurallyConsistent;
  }

  AssociationScheduleDraftState copyWith({
    AssociationScheduleData? data,
    int? sourceVersion,
    bool? isDirty,
  }) {
    return AssociationScheduleDraftState(
      data: data ?? this.data,
      sourceVersion: sourceVersion ?? this.sourceVersion,
      isDirty: isDirty ?? this.isDirty,
    );
  }
}

class AssociationScheduleDraftStoreNotifier
    extends Notifier<Map<String, AssociationScheduleDraftState>> {
  @override
  Map<String, AssociationScheduleDraftState> build() {
    return <String, AssociationScheduleDraftState>{};
  }

  void initialize(AssociationScheduleData data) {
    final AssociationScheduleDraftState? existing = state[data.associationId];

    if (existing != null && existing.isDirty) {
      return;
    }

    state = <String, AssociationScheduleDraftState>{
      ...state,
      data.associationId: AssociationScheduleDraftState(
        data: data,
        sourceVersion: data.version,
        isDirty: false,
      ),
    };
  }

  bool assignMemberToTurn({
    required String associationId,
    required int turnNumber,
    required String memberId,
  }) {
    final AssociationScheduleDraftState? current = state[associationId];

    if (current == null || !current.data.canEditSchedule) {
      return false;
    }

    final AssociationScheduleData schedule = current.data;

    final int turnIndex = schedule.turns.indexWhere((
      AssociationScheduleTurn turn,
    ) {
      return turn.turnNumber == turnNumber;
    });

    if (turnIndex < 0) {
      return false;
    }

    final AssociationScheduleTurn currentTurn = schedule.turns[turnIndex];

    if (currentTurn.isOwnerReserved) {
      return false;
    }

    final AssociationScheduleMemberOption? member = schedule.memberById(
      memberId,
    );

    if (member == null) {
      return false;
    }

    if (currentTurn.memberId == memberId) {
      return true;
    }

    final int currentlyAssignedToMember = schedule.assignedTurnsForMember(
      memberId,
    );

    if (currentlyAssignedToMember >= member.sharesCount) {
      return false;
    }

    final List<AssociationScheduleTurn> updatedTurns =
        List<AssociationScheduleTurn>.of(schedule.turns);

    updatedTurns[turnIndex] = currentTurn.assignTo(member);

    final AssociationScheduleData updatedSchedule = _recountMemberAssignments(
      schedule.copyWith(
        turns: List<AssociationScheduleTurn>.unmodifiable(updatedTurns),
      ),
    );

    if (!updatedSchedule.isStructurallyConsistent) {
      return false;
    }

    _saveDraft(
      associationId: associationId,
      stateValue: current.copyWith(data: updatedSchedule, isDirty: true),
    );

    return true;
  }

  bool clearTurn({required String associationId, required int turnNumber}) {
    final AssociationScheduleDraftState? current = state[associationId];

    if (current == null || !current.data.canEditSchedule) {
      return false;
    }

    final AssociationScheduleData schedule = current.data;

    final int turnIndex = schedule.turns.indexWhere((
      AssociationScheduleTurn turn,
    ) {
      return turn.turnNumber == turnNumber;
    });

    if (turnIndex < 0) {
      return false;
    }

    final AssociationScheduleTurn currentTurn = schedule.turns[turnIndex];

    if (currentTurn.isOwnerReserved) {
      return false;
    }

    if (currentTurn.isUnassigned) {
      return true;
    }

    final List<AssociationScheduleTurn> updatedTurns =
        List<AssociationScheduleTurn>.of(schedule.turns);

    updatedTurns[turnIndex] = currentTurn.clearAssignment();

    final AssociationScheduleData updatedSchedule = _recountMemberAssignments(
      schedule.copyWith(
        turns: List<AssociationScheduleTurn>.unmodifiable(updatedTurns),
      ),
    );

    if (!updatedSchedule.isStructurallyConsistent) {
      return false;
    }

    _saveDraft(
      associationId: associationId,
      stateValue: current.copyWith(data: updatedSchedule, isDirty: true),
    );

    return true;
  }

  void discard(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationScheduleDraftState> updated =
        Map<String, AssociationScheduleDraftState>.of(state)
          ..remove(associationId);

    state = updated;
  }

  void markSaved(AssociationScheduleData savedData) {
    state = <String, AssociationScheduleDraftState>{
      ...state,
      savedData.associationId: AssociationScheduleDraftState(
        data: savedData,
        sourceVersion: savedData.version,
        isDirty: false,
      ),
    };
  }

  void clear() {
    state = <String, AssociationScheduleDraftState>{};
  }

  void _saveDraft({
    required String associationId,
    required AssociationScheduleDraftState stateValue,
  }) {
    state = <String, AssociationScheduleDraftState>{
      ...state,
      associationId: stateValue,
    };
  }
}

class AssociationScheduleActionNotifier
    extends Notifier<AssociationScheduleActionState> {
  @override
  AssociationScheduleActionState build() {
    return const AssociationScheduleActionState.idle();
  }

  Future<bool> saveSchedule({required String associationId}) async {
    if (state.isWorking) {
      return false;
    }

    final AssociationScheduleDraftState? draftState = ref.read(
      associationScheduleDraftStoreProvider,
    )[associationId];

    if (draftState == null) {
      state = const AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.invalidSchedule,
          message: 'The receiving schedule is not ready to be saved.',
        ),
      );

      return false;
    }

    final AssociationScheduleData draft = draftState.data;

    if (!draft.canEditSchedule) {
      state = const AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.lifecycleReadOnly,
          message:
              'The receiving schedule is read-only for the current Jam3ete status.',
        ),
      );

      return false;
    }

    if (!draft.isStructurallyConsistent) {
      state = const AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.inconsistentData,
          message: 'The receiving schedule contains inconsistent data.',
        ),
      );

      return false;
    }

    if (!draftState.isDirty) {
      return true;
    }

    state = const AssociationScheduleActionState.working(
      actionType: AssociationScheduleActionType.saveSchedule,
    );

    try {
      final AssociationScheduleData currentData = await ref.read(
        associationScheduleProvider(associationId).future,
      );

      if (currentData.version != draftState.sourceVersion) {
        throw const AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.conflict,
          message:
              'The receiving schedule changed. Reload it before saving again.',
        );
      }

      final AssociationScheduleSaver saver = ref.read(
        associationScheduleSaverProvider,
      );

      final AssociationScheduleSaveRequest request =
          AssociationScheduleSaveRequest.fromSchedule(draft);

      final AssociationScheduleData savedData = await saver(
        currentData: currentData,
        request: request,
      );

      if (savedData.associationId != associationId ||
          !savedData.isStructurallyConsistent ||
          savedData.version <= draftState.sourceVersion) {
        throw const AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.inconsistentData,
          message: 'The saved receiving schedule contains inconsistent data.',
        );
      }

      ref
          .read(associationScheduleDraftStoreProvider.notifier)
          .markSaved(savedData);

      // Members and their receiving turns are backend-authoritative after a
      // schedule mutation. Drop the local member cache instead of rewriting it
      // from the draft.
      ref.read(associationMembersStoreProvider.notifier).remove(associationId);
      ref.invalidate(associationMembersProvider(associationId));
      ref.invalidate(associationScheduleProvider(associationId));

      state = const AssociationScheduleActionState.success(
        actionType: AssociationScheduleActionType.saveSchedule,
      );

      return true;
    } on AssociationScheduleActionFailure catch (error) {
      state = AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: error,
      );

      return false;
    } on AssociationScheduleFailure catch (error) {
      state = AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: _mapScheduleFailureToActionFailure(error),
      );

      return false;
    } on ApiFailure catch (error) {
      state = AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: _mapScheduleActionApiFailure(error),
      );

      return false;
    } on FormatException {
      state = const AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.inconsistentData,
          message: 'The saved receiving schedule contains inconsistent data.',
        ),
      );

      return false;
    } catch (_) {
      state = const AssociationScheduleActionState.failure(
        actionType: AssociationScheduleActionType.saveSchedule,
        actionFailure: AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.unknown,
          message: 'The receiving schedule could not be saved.',
        ),
      );

      return false;
    }
  }

  void clearFeedback() {
    if (state.isWorking) {
      return;
    }

    state = const AssociationScheduleActionState.idle();
  }

  void reset() {
    state = const AssociationScheduleActionState.idle();
  }
}

AssociationScheduleData _recountMemberAssignments(
  AssociationScheduleData schedule,
) {
  final List<AssociationScheduleMemberOption> updatedMembers = schedule.members
      .map((AssociationScheduleMemberOption member) {
        return member.copyWith(
          assignedTurnsCount: schedule.assignedTurnsForMember(member.memberId),
        );
      })
      .toList(growable: false);

  return schedule.copyWith(
    members: List<AssociationScheduleMemberOption>.unmodifiable(updatedMembers),
  );
}

AssociationScheduleFailure _mapScheduleLoadApiFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'ASSOCIATION_NOT_FOUND':
      return const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.notFound,
        message: 'The Jam3ete could not be found.',
      );

    case 'ASSOCIATION_SCHEDULE_FORBIDDEN':
      return const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.permissionDenied,
        message: 'You are not allowed to manage the receiving schedule.',
      );

    case 'ASSOCIATION_SCHEDULE_INCONSISTENT':
      return const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.inconsistentData,
        message: 'The receiving schedule contains inconsistent data.',
      );
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired ||
    ApiFailureType.forbidden => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.permissionDenied,
      message: 'You are not allowed to manage the receiving schedule.',
    ),

    ApiFailureType.notFound => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.notFound,
      message: 'The Jam3ete could not be found.',
    ),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.unavailable,
      message: 'The receiving schedule is temporarily unavailable.',
    ),

    ApiFailureType.conflict ||
    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'The receiving schedule contains inconsistent data.',
    ),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.unknown,
      message: 'The receiving schedule could not be loaded.',
    ),
  };
}

AssociationScheduleActionFailure _mapScheduleActionApiFailure(
  ApiFailure failure,
) {
  switch (failure.code) {
    case 'INVALID_ASSOCIATION_SCHEDULE':
    case 'OWNER_RESERVED_TURN_REQUIRED':
    case 'MEMBER_TURN_CAPACITY_EXCEEDED':
      return const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.invalidSchedule,
        message: 'The receiving schedule is invalid.',
      );

    case 'ASSOCIATION_SCHEDULE_UPDATE_FORBIDDEN':
      return const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.permissionDenied,
        message: 'You are not allowed to save the receiving schedule.',
      );

    case 'ASSOCIATION_LIFECYCLE_READ_ONLY':
      return const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.lifecycleReadOnly,
        message:
            'The receiving schedule is read-only for the current Jam3ete status.',
      );

    case 'ASSOCIATION_SCHEDULE_VERSION_CONFLICT':
    case 'ASSOCIATION_SCHEDULE_STATE_CONFLICT':
    case 'ASSOCIATION_NOT_FOUND':
      return const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.conflict,
        message:
            'The receiving schedule changed. Reload it before saving again.',
      );
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired ||
    ApiFailureType.forbidden => const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.permissionDenied,
      message: 'You are not allowed to save the receiving schedule.',
    ),

    ApiFailureType.network ||
    ApiFailureType.timeout ||
    ApiFailureType.rateLimited ||
    ApiFailureType.server ||
    ApiFailureType.unavailable => const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.unavailable,
      message: 'The receiving schedule could not be saved right now.',
    ),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.inconsistentData,
      message: 'The saved receiving schedule contains inconsistent data.',
    ),

    ApiFailureType.notFound ||
    ApiFailureType.conflict ||
    ApiFailureType.validation => const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.conflict,
      message: 'The receiving schedule changed. Reload it before saving again.',
    ),

    ApiFailureType.cancelled ||
    ApiFailureType.unknown => const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.unknown,
      message: 'The receiving schedule could not be saved.',
    ),
  };
}

AssociationScheduleActionFailure _mapScheduleFailureToActionFailure(
  AssociationScheduleFailure failure,
) {
  return switch (failure.type) {
    AssociationScheduleFailureType.permissionDenied =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.permissionDenied,
        message: 'You are not allowed to save the receiving schedule.',
      ),

    AssociationScheduleFailureType.managementDisabled =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.lifecycleReadOnly,
        message: 'Receiving schedule management is currently disabled.',
      ),

    AssociationScheduleFailureType.unavailable =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.unavailable,
        message: 'The receiving schedule is temporarily unavailable.',
      ),

    AssociationScheduleFailureType.inconsistentData =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.inconsistentData,
        message: 'The receiving schedule contains inconsistent data.',
      ),

    AssociationScheduleFailureType.notFound =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.conflict,
        message: 'The Jam3ete or receiving schedule no longer exists.',
      ),

    AssociationScheduleFailureType.unknown =>
      const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.unknown,
        message: 'The receiving schedule could not be saved.',
      ),
  };
}
