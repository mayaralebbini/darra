import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_schedule_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/association_schedule_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ReceivingScheduleScreen extends ConsumerStatefulWidget {
  const ReceivingScheduleScreen({
    required this.associationId,
    this.memberId,
    super.key,
  });

  final String associationId;
  final String? memberId;

  @override
  ConsumerState<ReceivingScheduleScreen> createState() {
    return _ReceivingScheduleScreenState();
  }
}

class _ReceivingScheduleScreenState
    extends ConsumerState<ReceivingScheduleScreen> {
  int? _pendingDraftInitializationVersion;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<AssociationScheduleData> scheduleState = ref.watch(
      associationScheduleProvider(widget.associationId),
    );

    final AssociationScheduleDraftState? draftState = ref.watch(
      associationScheduleDraftStoreProvider.select((
        Map<String, AssociationScheduleDraftState> values,
      ) {
        return values[widget.associationId];
      }),
    );

    final AssociationScheduleActionState actionState = ref.watch(
      associationScheduleActionProvider,
    );

    _listenToActionFeedback();

    return Column(
      key: const Key('receiving-schedule-screen'),
      children: <Widget>[
        _SchedulePageHeader(onBack: _handleBack),
        Expanded(
          child: scheduleState.when(
            loading: () {
              return const AssociationScheduleLoadingView();
            },
            error: (Object error, StackTrace stackTrace) {
              return _buildFailureView(error);
            },
            data: (AssociationScheduleData sourceData) {
              _ensureDraftInitialized(
                sourceData: sourceData,
                draftState: draftState,
              );

              final AssociationScheduleData displayData =
                  draftState?.data ?? sourceData;

              return _buildScheduleContent(
                data: displayData,
                draftState: draftState,
                actionState: actionState,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleContent({
    required AssociationScheduleData data,
    required AssociationScheduleDraftState? draftState,
    required AssociationScheduleActionState actionState,
  }) {
    final String? focusedMemberId = widget.memberId;

    final AssociationScheduleMemberOption? focusedMember =
        focusedMemberId == null ? null : data.memberById(focusedMemberId);

    final bool isDirty = draftState?.isDirty ?? false;

    final bool canSave = draftState?.canSave ?? false;

    return Column(
      children: <Widget>[
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              key: const Key('receiving-schedule-scroll-view'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: <Widget>[
                AssociationScheduleStatsSection(data: data),
                if (focusedMember != null) ...<Widget>[
                  const SizedBox(height: 16),
                  AssociationScheduleFocusBanner(member: focusedMember),
                ],
                if (data.isReadOnlyLifecycle) ...<Widget>[
                  const SizedBox(height: 16),
                  AssociationScheduleReadOnlyBanner(status: data.status),
                ],
                const SizedBox(height: 26),
                AssociationScheduleSectionHeader(
                  assignedTurns: data.assignedTurnsCount,
                  totalTurns: data.totalShares,
                ),
                const SizedBox(height: 14),
                ...data.turns.map((AssociationScheduleTurn turn) {
                  final bool isFocused =
                      focusedMemberId != null &&
                      turn.memberId == focusedMemberId;

                  final bool canEditTurn =
                      data.canEditSchedule && !turn.isOwnerReserved;

                  return AssociationScheduleTurnCard(
                    turn: turn,
                    isFocused: isFocused,
                    onAssign: canEditTurn && turn.isUnassigned
                        ? () {
                            _showAssignmentSheet(data: data, turn: turn);
                          }
                        : null,
                    onChange: canEditTurn && turn.isAssigned
                        ? () {
                            _showAssignmentSheet(data: data, turn: turn);
                          }
                        : null,
                    onClear: canEditTurn && turn.isAssigned
                        ? () {
                            _clearTurn(turn);
                          }
                        : null,
                  );
                }),
                const SizedBox(height: 8),
                const AssociationScheduleTrainingNotice(),
              ],
            ),
          ),
        ),
        if (data.canEditSchedule)
          AssociationScheduleSaveBar(
            isDirty: isDirty,
            canSave: canSave,
            isSaving: actionState.isWorking,
            onSave: canSave
                ? () {
                    _saveSchedule();
                  }
                : null,
          ),
      ],
    );
  }

  Widget _buildFailureView(Object error) {
    final AssociationScheduleFailure failure =
        error is AssociationScheduleFailure
        ? error
        : const AssociationScheduleFailure(
            type: AssociationScheduleFailureType.unknown,
            message: 'The receiving schedule could not be loaded.',
          );

    final IconData icon;
    final String title;

    switch (failure.type) {
      case AssociationScheduleFailureType.notFound:
        icon = Icons.search_off_rounded;
        title = 'Jam3ete Not Found';

      case AssociationScheduleFailureType.permissionDenied:
        icon = Icons.lock_person_outlined;
        title = 'Schedule Management Access Required';

      case AssociationScheduleFailureType.managementDisabled:
        icon = Icons.block_outlined;
        title = 'Schedule Management Unavailable';

      case AssociationScheduleFailureType.unavailable:
        icon = Icons.cloud_off_outlined;
        title = 'Could Not Load Schedule';

      case AssociationScheduleFailureType.inconsistentData:
        icon = Icons.rule_folder_outlined;
        title = 'Schedule Data Unavailable';

      case AssociationScheduleFailureType.unknown:
        icon = Icons.error_outline_rounded;
        title = 'Something Went Wrong';
    }

    return AssociationScheduleStateView(
      icon: icon,
      title: title,
      message: failure.message,
      onRetry: failure.canRetry
          ? () {
              ref.invalidate(associationScheduleProvider(widget.associationId));
            }
          : null,
    );
  }

  void _ensureDraftInitialized({
    required AssociationScheduleData sourceData,
    required AssociationScheduleDraftState? draftState,
  }) {
    if (draftState != null) {
      if (draftState.isDirty ||
          draftState.sourceVersion == sourceData.version) {
        return;
      }
    }

    if (_pendingDraftInitializationVersion == sourceData.version) {
      return;
    }

    _pendingDraftInitializationVersion = sourceData.version;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      ref
          .read(associationScheduleDraftStoreProvider.notifier)
          .initialize(sourceData);

      _pendingDraftInitializationVersion = null;
    });
  }

  void _listenToActionFeedback() {
    ref.listen<AssociationScheduleActionState>(
      associationScheduleActionProvider,
      (
        AssociationScheduleActionState? previous,
        AssociationScheduleActionState next,
      ) {
        if (next.isSuccess &&
            previous?.status != AssociationScheduleActionStatus.success) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Receiving schedule saved successfully.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );

            ref
                .read(associationScheduleActionProvider.notifier)
                .clearFeedback();
          });

          return;
        }

        if (next.hasFailure &&
            previous?.status != AssociationScheduleActionStatus.failure) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }

            final AssociationScheduleActionFailure failure =
                next.failure ??
                const AssociationScheduleActionFailure(
                  type: AssociationScheduleActionFailureType.unknown,
                  message: 'The receiving schedule could not be saved.',
                );

            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(failure.message),
                  behavior: SnackBarBehavior.floating,
                  action: failure.canRetry
                      ? SnackBarAction(label: 'Dismiss', onPressed: () {})
                      : null,
                ),
              );

            ref
                .read(associationScheduleActionProvider.notifier)
                .clearFeedback();
          });
        }
      },
    );
  }

  Future<void> _showAssignmentSheet({
    required AssociationScheduleData data,
    required AssociationScheduleTurn turn,
  }) async {
    final List<AssociationScheduleMemberOption> eligibleMembers = data
        .membersNeedingTurns
        .where((AssociationScheduleMemberOption member) {
          return member.memberId != turn.memberId;
        })
        .toList(growable: false);

    final String? selectedMemberId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: false,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return AssociationScheduleAssignmentSheet(
          turn: turn,
          members: eligibleMembers,
        );
      },
    );

    if (!mounted || selectedMemberId == null) {
      return;
    }

    final bool updated = ref
        .read(associationScheduleDraftStoreProvider.notifier)
        .assignMemberToTurn(
          associationId: widget.associationId,
          turnNumber: turn.turnNumber,
          memberId: selectedMemberId,
        );

    if (!updated) {
      _showLocalError('This member cannot be assigned to the selected turn.');
    }
  }

  void _clearTurn(AssociationScheduleTurn turn) {
    final bool updated = ref
        .read(associationScheduleDraftStoreProvider.notifier)
        .clearTurn(
          associationId: widget.associationId,
          turnNumber: turn.turnNumber,
        );

    if (!updated) {
      _showLocalError('This receiving turn cannot be cleared.');
    }
  }

  Future<void> _saveSchedule() async {
    await ref
        .read(associationScheduleActionProvider.notifier)
        .saveSchedule(associationId: widget.associationId);
  }

  Future<void> _refresh() async {
    final AssociationScheduleDraftState? draft = ref.read(
      associationScheduleDraftStoreProvider,
    )[widget.associationId];

    if (draft?.isDirty == true) {
      final bool discard = await _confirmDiscardChanges();

      if (!mounted || !discard) {
        return;
      }
    }

    ref
        .read(associationScheduleDraftStoreProvider.notifier)
        .discard(widget.associationId);

    ref.read(associationScheduleActionProvider.notifier).reset();

    ref.invalidate(associationScheduleProvider(widget.associationId));

    try {
      await ref.read(associationScheduleProvider(widget.associationId).future);
    } catch (_) {
      // AsyncValue exposes the refreshed failure in the UI.
    }
  }

  Future<void> _handleBack() async {
    final AssociationScheduleDraftState? draft = ref.read(
      associationScheduleDraftStoreProvider,
    )[widget.associationId];

    if (draft?.isDirty == true) {
      final bool discard = await _confirmDiscardChanges();

      if (!mounted || !discard) {
        return;
      }

      ref
          .read(associationScheduleDraftStoreProvider.notifier)
          .discard(widget.associationId);
    }

    if (!mounted) {
      return;
    }

    if (Navigator.of(context).canPop()) {
      context.pop();
      return;
    }

    context.go(AppRoutes.associationManage(widget.associationId));
  }

  Future<bool> _confirmDiscardChanges() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          key: const Key('schedule-discard-changes-dialog'),
          icon: const Icon(Icons.warning_amber_rounded),
          title: const Text('Discard schedule changes?'),
          content: const Text(
            'You have unsaved receiving-turn assignments. '
            'Leaving now will discard those changes.',
          ),
          actions: <Widget>[
            TextButton(
              key: const Key('schedule-keep-editing-button'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              key: const Key('schedule-discard-button'),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }

  void _showLocalError(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _SchedulePageHeader extends StatelessWidget {
  const _SchedulePageHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      child: Row(
        children: <Widget>[
          IconButton.filledTonal(
            key: const Key('schedule-back-button'),
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Receiving Schedule',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Assign one receiving turn for every share',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            key: const Key('schedule-info-button'),
            tooltip: 'Schedule information',
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    icon: const Icon(Icons.calendar_month_outlined),
                    title: const Text('Receiving Schedule'),
                    content: const Text(
                      'Each share requires exactly one receiving turn. '
                      'The owner turn selected during Jam3ete creation '
                      'is reserved and cannot be changed.',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text('Got It'),
                      ),
                    ],
                  );
                },
              );
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
    );
  }
}
