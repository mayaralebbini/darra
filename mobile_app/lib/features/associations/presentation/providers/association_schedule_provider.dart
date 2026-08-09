import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationScheduleLoader =
    Future<AssociationScheduleData> Function({required String associationId});

typedef AssociationScheduleSaver =
    Future<AssociationScheduleData> Function({
      required AssociationScheduleData currentData,
      required AssociationScheduleSaveRequest request,
    });

final associationScheduleVersionStoreProvider =
    NotifierProvider<AssociationScheduleVersionStoreNotifier, Map<String, int>>(
      AssociationScheduleVersionStoreNotifier.new,
    );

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
  ref,
) {
  return ({required String associationId}) async {
    switch (associationId) {
      case 'schedule-permission-denied':
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.permissionDenied,
          message: 'You are not allowed to manage the receiving schedule.',
        );

      case 'schedule-management-disabled':
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.managementDisabled,
          message:
              'Receiving schedule management is not available for this Jam3ete.',
        );

      case 'schedule-unavailable':
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.unavailable,
          message: 'The receiving schedule is temporarily unavailable.',
        );

      case 'schedule-inconsistent':
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.inconsistentData,
          message: 'The receiving schedule contains inconsistent data.',
        );
    }

    try {
      final AssociationManagementData management = await ref.read(
        associationManagementProvider(associationId).future,
      );

      final AssociationMembersData members = await ref.read(
        associationMembersProvider(associationId).future,
      );

      final Jam3eteCreationSubmissionState creationState = ref.read(
        jam3eteCreationProvider,
      );

      final int version =
          ref.read(associationScheduleVersionStoreProvider)[associationId] ?? 1;

      final AssociationScheduleData schedule = _buildMockSchedule(
        management: management,
        members: members,
        creationResult: creationState.result,
        version: version,
        now: DateTime.now(),
      );

      if (!schedule.canOpenSchedule) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.permissionDenied,
          message: 'You are not allowed to manage the receiving schedule.',
        );
      }

      if (!schedule.isStructurallyConsistent) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.inconsistentData,
          message: 'The receiving schedule contains inconsistent data.',
        );
      }

      return schedule;
    } on AssociationScheduleFailure {
      rethrow;
    } on AssociationManagementLoadFailure catch (error) {
      throw _mapManagementFailure(error);
    } on AssociationMembersFailure catch (error) {
      throw _mapMembersFailure(error);
    } catch (_) {
      throw const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.unknown,
        message: 'The receiving schedule could not be loaded.',
      );
    }
  };
});

final associationScheduleSaverProvider = Provider<AssociationScheduleSaver>((
  ref,
) {
  return ({
    required AssociationScheduleData currentData,
    required AssociationScheduleSaveRequest request,
  }) {
    return _mockSaveSchedule(currentData: currentData, request: request);
  };
});

final associationScheduleProvider = FutureProvider.autoDispose
    .family<AssociationScheduleData, String>((ref, String associationId) async {
      ref.watch(
        associationMembersStoreProvider.select((
          Map<String, AssociationMembersData> values,
        ) {
          return values[associationId];
        }),
      );

      ref.watch(
        associationScheduleVersionStoreProvider.select((
          Map<String, int> values,
        ) {
          return values[associationId];
        }),
      );

      final AssociationScheduleLoader loader = ref.watch(
        associationScheduleLoaderProvider,
      );

      return loader(associationId: associationId);
    }, retry: (int retryCount, Object error) => null);

class AssociationScheduleVersionStoreNotifier
    extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    return <String, int>{};
  }

  void save({required String associationId, required int version}) {
    state = <String, int>{...state, associationId: version};
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, int> updated = Map<String, int>.of(state)
      ..remove(associationId);

    state = updated;
  }

  void clear() {
    state = <String, int>{};
  }
}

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

      if (!savedData.isStructurallyConsistent) {
        throw const AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.inconsistentData,
          message: 'The saved receiving schedule contains inconsistent data.',
        );
      }

      await _syncMembersFromSchedule(savedData);

      ref
          .read(associationScheduleVersionStoreProvider.notifier)
          .save(associationId: associationId, version: savedData.version);

      ref
          .read(associationScheduleDraftStoreProvider.notifier)
          .markSaved(savedData);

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

  Future<void> _syncMembersFromSchedule(
    AssociationScheduleData schedule,
  ) async {
    final AssociationMembersData currentMembers =
        ref.read(associationMembersStoreProvider)[schedule.associationId] ??
        await ref.read(
          associationMembersProvider(schedule.associationId).future,
        );

    final List<AssociationMemberSummary> updatedMembers = currentMembers.members
        .map((AssociationMemberSummary member) {
          final List<int> receivingTurns = schedule
              .turnsForMember(member.memberId)
              .map((AssociationScheduleTurn turn) {
                return turn.turnNumber;
              })
              .toList(growable: false);

          return AssociationMemberSummary(
            memberId: member.memberId,
            fullName: member.fullName,
            initials: member.initials,
            avatarUrl: member.avatarUrl,
            role: member.role,
            sharesCount: member.sharesCount,
            receivingTurns: List<int>.unmodifiable(receivingTurns),
            contributionStatus: member.contributionStatus,
            permissions: member.permissions,
          );
        })
        .toList(growable: false);

    final AssociationMembersData updatedData = AssociationMembersData(
      associationId: currentMembers.associationId,
      displayId: currentMembers.displayId,
      status: currentMembers.status,
      totalMembers: currentMembers.totalMembers,
      totalShares: currentMembers.totalShares,
      filledShares: currentMembers.filledShares,
      availableShares: currentMembers.availableShares,
      permissions: currentMembers.permissions,
      members: List<AssociationMemberSummary>.unmodifiable(updatedMembers),
    );

    ref.read(associationMembersStoreProvider.notifier).save(updatedData);
  }
}

AssociationScheduleData _buildMockSchedule({
  required AssociationManagementData management,
  required AssociationMembersData members,
  required Jam3eteCreationResult? creationResult,
  required int version,
  required DateTime now,
}) {
  if (management.associationId != members.associationId) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'Management and member data do not belong to the same Jam3ete.',
    );
  }

  if (management.totalShares != members.totalShares) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'The schedule share capacity does not match the member data.',
    );
  }

  if (members.hasInconsistentData) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message:
          'The member data is inconsistent and cannot be scheduled safely.',
    );
  }

  final List<AssociationMemberSummary> owners = members.members
      .where((AssociationMemberSummary member) {
        return member.isOwner;
      })
      .toList(growable: false);

  if (owners.length != 1) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'The receiving schedule requires exactly one Jam3ete owner.',
    );
  }

  final AssociationMemberSummary owner = owners.single;

  final int? ownerReservedTurn = _resolveOwnerReservedTurn(
    associationId: management.associationId,
    owner: owner,
    creationResult: creationResult,
  );

  if (ownerReservedTurn == null ||
      ownerReservedTurn < 1 ||
      ownerReservedTurn > members.totalShares) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'The owner reserved receiving turn is missing or invalid.',
    );
  }

  final Map<int, AssociationMemberSummary> assignments =
      <int, AssociationMemberSummary>{};

  for (final AssociationMemberSummary member in members.members) {
    if (member.sharesCount < 1 ||
        member.receivingTurns.length > member.sharesCount) {
      throw const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.inconsistentData,
        message: 'A member has an invalid share or receiving-turn assignment.',
      );
    }

    for (final int turnNumber in member.receivingTurns) {
      if (turnNumber < 1 || turnNumber > members.totalShares) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.inconsistentData,
          message: 'A receiving turn is outside the valid schedule range.',
        );
      }

      if (assignments.containsKey(turnNumber)) {
        throw const AssociationScheduleFailure(
          type: AssociationScheduleFailureType.inconsistentData,
          message: 'The same receiving turn is assigned more than once.',
        );
      }

      assignments[turnNumber] = member;
    }
  }

  if (assignments[ownerReservedTurn]?.memberId != owner.memberId) {
    throw const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.inconsistentData,
      message: 'The reserved owner turn is not assigned to the Jam3ete owner.',
    );
  }

  final List<AssociationScheduleMemberOption> scheduleMembers = members.members
      .map((AssociationMemberSummary member) {
        return AssociationScheduleMemberOption(
          memberId: member.memberId,
          fullName: member.fullName,
          initials: member.initials,
          avatarUrl: member.avatarUrl,
          role: member.role,
          sharesCount: member.sharesCount,
          assignedTurnsCount: member.receivingTurns.length,
        );
      })
      .toList(growable: false);

  final List<AssociationScheduleTurn> turns = <AssociationScheduleTurn>[];

  for (int turnNumber = 1; turnNumber <= members.totalShares; turnNumber++) {
    final AssociationMemberSummary? member = assignments[turnNumber];

    final DateTime scheduledDate = _dateForTurn(
      management.startDate,
      turnNumber,
    );

    final AssociationScheduleTimelineState timelineState = _timelineStateFor(
      status: management.status,
      scheduledDate: scheduledDate,
      now: now,
    );

    if (member == null) {
      turns.add(
        AssociationScheduleTurn(
          turnNumber: turnNumber,
          scheduledDate: scheduledDate,
          assignmentState: AssociationScheduleAssignmentState.unassigned,
          timelineState: timelineState,
        ),
      );

      continue;
    }

    turns.add(
      AssociationScheduleTurn(
        turnNumber: turnNumber,
        scheduledDate: scheduledDate,
        assignmentState: turnNumber == ownerReservedTurn
            ? AssociationScheduleAssignmentState.ownerReserved
            : AssociationScheduleAssignmentState.assigned,
        timelineState: timelineState,
        memberId: member.memberId,
        memberName: member.fullName,
        memberInitials: member.initials,
        memberAvatarUrl: member.avatarUrl,
        memberRole: member.role,
      ),
    );
  }

  return AssociationScheduleData(
    associationId: management.associationId,
    displayId: management.displayId,
    status: management.status,
    totalShares: members.totalShares,
    startDate: management.startDate,
    receivingDay: management.receivingDay,
    version: version,
    permissions: AssociationSchedulePermissions(
      canManage: management.permissions.canManage,
      canManageSchedule: management.permissions.canManageSchedule,
    ),
    turns: List<AssociationScheduleTurn>.unmodifiable(turns),
    members: List<AssociationScheduleMemberOption>.unmodifiable(
      scheduleMembers,
    ),
  );
}

int? _resolveOwnerReservedTurn({
  required String associationId,
  required AssociationMemberSummary owner,
  required Jam3eteCreationResult? creationResult,
}) {
  if (creationResult != null && creationResult.associationId == associationId) {
    return creationResult.ownerReceivingTurn;
  }

  if (owner.receivingTurns.isEmpty) {
    return null;
  }

  final List<int> ownerTurns = List<int>.of(owner.receivingTurns)..sort();

  return ownerTurns.first;
}

DateTime _dateForTurn(DateTime startDate, int turnNumber) {
  final int monthOffset = turnNumber - 1;
  final int rawMonth = startDate.month + monthOffset;

  final int targetYear = startDate.year + ((rawMonth - 1) ~/ 12);

  final int targetMonth = ((rawMonth - 1) % 12) + 1;

  final int lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

  final int targetDay = startDate.day > lastDayOfTargetMonth
      ? lastDayOfTargetMonth
      : startDate.day;

  return DateTime(targetYear, targetMonth, targetDay);
}

AssociationScheduleTimelineState _timelineStateFor({
  required AssociationLifecycleStatus status,
  required DateTime scheduledDate,
  required DateTime now,
}) {
  if (status == AssociationLifecycleStatus.completed) {
    return AssociationScheduleTimelineState.completed;
  }

  if (status != AssociationLifecycleStatus.active &&
      status != AssociationLifecycleStatus.suspended) {
    return AssociationScheduleTimelineState.upcoming;
  }

  final DateTime scheduledMonth = DateTime(
    scheduledDate.year,
    scheduledDate.month,
  );

  final DateTime currentMonth = DateTime(now.year, now.month);

  if (scheduledMonth.isBefore(currentMonth)) {
    return AssociationScheduleTimelineState.completed;
  }

  if (scheduledMonth.year == currentMonth.year &&
      scheduledMonth.month == currentMonth.month) {
    return AssociationScheduleTimelineState.current;
  }

  return AssociationScheduleTimelineState.upcoming;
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

Future<AssociationScheduleData> _mockSaveSchedule({
  required AssociationScheduleData currentData,
  required AssociationScheduleSaveRequest request,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 600));

  switch (currentData.associationId) {
    case 'schedule-save-conflict':
      throw const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.conflict,
        message: 'The receiving schedule changed before your update was saved.',
      );

    case 'schedule-save-unavailable':
      throw const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.unavailable,
        message: 'The receiving schedule could not be saved right now.',
      );
  }

  if (!currentData.canEditSchedule) {
    throw const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.lifecycleReadOnly,
      message:
          'The receiving schedule is read-only for the current Jam3ete status.',
    );
  }

  if (request.associationId != currentData.associationId ||
      request.version != currentData.version) {
    throw const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.conflict,
      message: 'The receiving schedule changed. Reload it before saving again.',
    );
  }

  if (request.assignments.length != currentData.totalShares) {
    throw const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.invalidSchedule,
      message: 'Every receiving turn must be included in the schedule update.',
    );
  }

  final Map<int, AssociationScheduleTurnAssignmentInput> submittedAssignments =
      <int, AssociationScheduleTurnAssignmentInput>{};

  for (final AssociationScheduleTurnAssignmentInput assignment
      in request.assignments) {
    if (assignment.turnNumber < 1 ||
        assignment.turnNumber > currentData.totalShares ||
        submittedAssignments.containsKey(assignment.turnNumber)) {
      throw const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.invalidSchedule,
        message: 'The submitted receiving schedule contains invalid turns.',
      );
    }

    submittedAssignments[assignment.turnNumber] = assignment;
  }

  final List<AssociationScheduleTurn> updatedTurns =
      <AssociationScheduleTurn>[];

  for (final AssociationScheduleTurn currentTurn in currentData.turns) {
    final AssociationScheduleTurnAssignmentInput? assignment =
        submittedAssignments[currentTurn.turnNumber];

    if (assignment == null) {
      throw const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.invalidSchedule,
        message: 'The submitted receiving schedule is incomplete.',
      );
    }

    if (currentTurn.isOwnerReserved) {
      if (assignment.memberId != currentTurn.memberId) {
        throw const AssociationScheduleActionFailure(
          type: AssociationScheduleActionFailureType.invalidSchedule,
          message: 'The owner reserved receiving turn cannot be changed.',
        );
      }

      updatedTurns.add(currentTurn);
      continue;
    }

    if (!assignment.isAssigned) {
      updatedTurns.add(currentTurn.clearAssignment());
      continue;
    }

    final AssociationScheduleMemberOption? member = currentData.memberById(
      assignment.memberId!,
    );

    if (member == null) {
      throw const AssociationScheduleActionFailure(
        type: AssociationScheduleActionFailureType.invalidSchedule,
        message: 'A receiving turn is assigned to an unknown member.',
      );
    }

    updatedTurns.add(currentTurn.assignTo(member));
  }

  AssociationScheduleData updatedData = currentData.copyWith(
    version: currentData.version + 1,
    turns: List<AssociationScheduleTurn>.unmodifiable(updatedTurns),
  );

  updatedData = _recountMemberAssignments(updatedData);

  if (!updatedData.isStructurallyConsistent) {
    throw const AssociationScheduleActionFailure(
      type: AssociationScheduleActionFailureType.inconsistentData,
      message: 'The submitted receiving schedule is inconsistent.',
    );
  }

  return updatedData;
}

AssociationScheduleFailure _mapManagementFailure(
  AssociationManagementLoadFailure failure,
) {
  return switch (failure.type) {
    AssociationManagementFailureType.notFound =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.notFound,
        message: 'The Jam3ete could not be found.',
      ),

    AssociationManagementFailureType.permissionDenied =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.permissionDenied,
        message: 'You are not allowed to manage the receiving schedule.',
      ),

    AssociationManagementFailureType.managementDisabled =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.managementDisabled,
        message:
            'Receiving schedule management is not available for this Jam3ete.',
      ),

    AssociationManagementFailureType.unavailable =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.unavailable,
        message: 'The receiving schedule is temporarily unavailable.',
      ),

    AssociationManagementFailureType.unknown =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.unknown,
        message: 'The receiving schedule could not be loaded.',
      ),
  };
}

AssociationScheduleFailure _mapMembersFailure(
  AssociationMembersFailure failure,
) {
  return switch (failure.type) {
    AssociationMembersFailureType.notFound => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.notFound,
      message: 'The Jam3ete member information could not be found.',
    ),

    AssociationMembersFailureType.permissionDenied =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.permissionDenied,
        message: 'You are not allowed to manage this receiving schedule.',
      ),

    AssociationMembersFailureType.managementDisabled =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.managementDisabled,
        message:
            'Receiving schedule management is not available for this Jam3ete.',
      ),

    AssociationMembersFailureType.unavailable =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.unavailable,
        message: 'Member information is temporarily unavailable.',
      ),

    AssociationMembersFailureType.inconsistentData =>
      const AssociationScheduleFailure(
        type: AssociationScheduleFailureType.inconsistentData,
        message:
            'Member information is inconsistent and cannot be scheduled safely.',
      ),

    AssociationMembersFailureType.unknown => const AssociationScheduleFailure(
      type: AssociationScheduleFailureType.unknown,
      message: 'The receiving schedule could not be loaded.',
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
