import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_schedule_models.dart';
import 'package:flutter/material.dart';

class AssociationScheduleStatsSection extends StatelessWidget {
  const AssociationScheduleStatsSection({required this.data, super.key});

  final AssociationScheduleData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('schedule-stats-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _ScheduleStatCard(
                label: 'ASSIGNED',
                value: '${data.assignedTurnsCount} / ${data.totalShares}',
                supportingText: data.isScheduleComplete
                    ? 'Schedule complete'
                    : 'Receiving turns',
                icon: Icons.event_available_rounded,
                progress: data.assignmentProgress,
                emphasized: true,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _ScheduleStatCard(
                label: 'REMAINING',
                value: '${data.remainingTurnsCount}',
                supportingText: data.remainingTurnsCount == 1
                    ? 'Turn remaining'
                    : 'Turns remaining',
                icon: Icons.pending_actions_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _ScheduleInfoStrip(
          startDate: data.startDate,
          receivingDay: data.receivingDay,
          status: data.status,
        ),
      ],
    );
  }
}

class AssociationScheduleFocusBanner extends StatelessWidget {
  const AssociationScheduleFocusBanner({required this.member, super.key});

  final AssociationScheduleMemberOption member;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final int remaining = member.remainingTurnsCount;

    final String message;

    if (remaining <= 0) {
      message =
          '${member.fullName} already has all required receiving turns assigned.';
    } else if (remaining == 1) {
      message = '${member.fullName} needs 1 more receiving turn.';
    } else {
      message = '${member.fullName} needs $remaining more receiving turns.';
    }

    return Container(
      key: const Key('schedule-focus-banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: <Widget>[
          _ScheduleMemberAvatar(
            initials: member.initials,
            avatarUrl: member.avatarUrl,
            isOwner: member.isOwner,
            size: 46,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Focused member',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AssociationScheduleReadOnlyBanner extends StatelessWidget {
  const AssociationScheduleReadOnlyBanner({required this.status, super.key});

  final AssociationLifecycleStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _ScheduleReadOnlyMessage message = _readOnlyMessage(status);

    return Container(
      key: const Key('schedule-read-only-banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: Icon(message.icon, color: colors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  message.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AssociationScheduleSectionHeader extends StatelessWidget {
  const AssociationScheduleSectionHeader({
    required this.assignedTurns,
    required this.totalTurns,
    super.key,
  });

  final int assignedTurns;
  final int totalTurns;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      key: const Key('schedule-section-header'),
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Receiving Turns',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'One receiving turn is required for every share.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            '$assignedTurns / $totalTurns',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class AssociationScheduleTurnCard extends StatelessWidget {
  const AssociationScheduleTurnCard({
    required this.turn,
    this.isFocused = false,
    this.onAssign,
    this.onChange,
    this.onClear,
    super.key,
  });

  final AssociationScheduleTurn turn;
  final bool isFocused;

  final VoidCallback? onAssign;
  final VoidCallback? onChange;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _ScheduleStateColors assignmentColors = _assignmentColors(
      colors,
      turn.assignmentState,
    );

    final _ScheduleStateColors timelineColors = _timelineColors(
      colors,
      turn.timelineState,
    );

    return IntrinsicHeight(
      child: Row(
        key: Key('schedule-turn-card-${turn.turnNumber}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: 46,
            child: Column(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: timelineColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: timelineColors.foreground.withValues(alpha: 0.35),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${turn.turnNumber}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: timelineColors.foreground,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: colors.outlineVariant.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isFocused
                    ? colors.primaryContainer.withValues(alpha: 0.25)
                    : colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isFocused
                      ? colors.primary.withValues(alpha: 0.45)
                      : colors.outlineVariant.withValues(alpha: 0.45),
                  width: isFocused ? 1.4 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Turn ${turn.turnNumber}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      _ScheduleChip(
                        label: turn.assignmentState.label,
                        backgroundColor: assignmentColors.background,
                        foregroundColor: assignmentColors.foreground,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _formatDate(turn.scheduledDate),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          color: colors.onSurfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        turn.timelineState.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: timelineColors.foreground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (turn.hasMember)
                    _AssignedTurnMember(turn: turn)
                  else
                    const _UnassignedTurnMember(),
                  if (turn.isOwnerReserved) ...<Widget>[
                    const SizedBox(height: 12),
                    _OwnerReservedNotice(),
                  ],
                  if (onAssign != null) ...<Widget>[
                    const SizedBox(height: 13),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        key: Key('schedule-turn-assign-${turn.turnNumber}'),
                        onPressed: onAssign,
                        icon: const Icon(Icons.person_add_alt_1_rounded),
                        label: const Text('Assign Member'),
                      ),
                    ),
                  ],
                  if (onChange != null || onClear != null) ...<Widget>[
                    const SizedBox(height: 13),
                    Row(
                      children: <Widget>[
                        if (onChange != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              key: Key(
                                'schedule-turn-change-${turn.turnNumber}',
                              ),
                              onPressed: onChange,
                              icon: const Icon(
                                Icons.swap_horiz_rounded,
                                size: 19,
                              ),
                              label: const Text('Change'),
                            ),
                          ),
                        if (onChange != null && onClear != null)
                          const SizedBox(width: 9),
                        if (onClear != null)
                          Expanded(
                            child: TextButton.icon(
                              key: Key(
                                'schedule-turn-clear-${turn.turnNumber}',
                              ),
                              onPressed: onClear,
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                                size: 19,
                              ),
                              label: const Text('Clear'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AssociationScheduleAssignmentSheet extends StatelessWidget {
  const AssociationScheduleAssignmentSheet({
    required this.turn,
    required this.members,
    super.key,
  });

  final AssociationScheduleTurn turn;
  final List<AssociationScheduleMemberOption> members;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        key: const Key('schedule-assignment-sheet'),
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              turn.isAssigned ? 'Change Assignment' : 'Assign Member',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Turn ${turn.turnNumber} • ${_formatDate(turn.scheduledDate)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (members.isEmpty)
              Container(
                key: const Key('schedule-no-eligible-members'),
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.event_busy_outlined,
                      size: 38,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No Members Need a Turn',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Every approved member currently has the required '
                      'number of receiving turns for their shares.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: members.length,
                  separatorBuilder: (BuildContext context, int index) {
                    return const SizedBox(height: 8);
                  },
                  itemBuilder: (BuildContext context, int index) {
                    final AssociationScheduleMemberOption member =
                        members[index];

                    return _ScheduleMemberOptionTile(
                      member: member,
                      onTap: () {
                        Navigator.of(context).pop(member.memberId);
                      },
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Only members who still need receiving turns for their '
              'shares are available.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AssociationScheduleTrainingNotice extends StatelessWidget {
  const AssociationScheduleTrainingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('schedule-training-notice'),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, size: 22, color: colors.primary),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              'Training mode: receiving schedules and related activity '
              'are simulated. No real payment or money transfer occurs.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AssociationScheduleStateView extends StatelessWidget {
  const AssociationScheduleStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return ListView(
      key: const Key('schedule-state-view'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(28),
      children: <Widget>[
        const SizedBox(height: 90),
        Icon(icon, size: 62, color: colors.primary),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        if (onRetry != null) ...<Widget>[
          const SizedBox(height: 24),
          Center(
            child: FilledButton.icon(
              key: const Key('schedule-retry-button'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ),
        ],
      ],
    );
  }
}

class AssociationScheduleLoadingView extends StatelessWidget {
  const AssociationScheduleLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return ListView(
      key: const Key('schedule-loading-view'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                height: 126,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                height: 126,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          height: 62,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        const SizedBox(height: 28),
        Container(
          width: 170,
          height: 25,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 14),
        ...List<Widget>.generate(5, (int index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 150,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class AssociationScheduleSaveBar extends StatelessWidget {
  const AssociationScheduleSaveBar({
    required this.isDirty,
    required this.canSave,
    required this.isSaving,
    required this.onSave,
    super.key,
  });

  final bool isDirty;
  final bool canSave;
  final bool isSaving;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('schedule-save-bar'),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.55)),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              isDirty
                  ? 'You have unsaved schedule changes.'
                  : 'Schedule is up to date.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDirty ? colors.onSurface : colors.onSurfaceVariant,
                fontWeight: isDirty ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            key: const Key('schedule-save-button'),
            onPressed: canSave && !isSaving ? onSave : null,
            icon: isSaving
                ? SizedBox(
                    width: 17,
                    height: 17,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.onPrimary,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(isSaving ? 'Saving...' : 'Save Schedule'),
          ),
        ],
      ),
    );
  }
}

class _AssignedTurnMember extends StatelessWidget {
  const _AssignedTurnMember({required this.turn});

  final AssociationScheduleTurn turn;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        _ScheduleMemberAvatar(
          initials: turn.memberInitials ?? '--',
          avatarUrl: turn.memberAvatarUrl,
          isOwner: turn.isOwnerReserved,
          size: 47,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      turn.memberName ?? 'Assigned member',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (turn.isOwnerReserved) ...<Widget>[
                    const SizedBox(width: 7),
                    _ScheduleChip(
                      label: 'OWNER',
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 3),
              Text(
                turn.isOwnerReserved
                    ? 'Reserved owner receiving turn'
                    : 'Assigned receiving turn',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnassignedTurnMember extends StatelessWidget {
  const _UnassignedTurnMember();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          width: 47,
          height: 47,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.person_outline_rounded,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'No member assigned',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Assign an eligible member when ready.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OwnerReservedNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.lock_outline_rounded, size: 17, color: colors.primary),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'This turn was reserved during Jam3ete creation '
              'and cannot be changed.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleMemberOptionTile extends StatelessWidget {
  const _ScheduleMemberOptionTile({required this.member, required this.onTap});

  final AssociationScheduleMemberOption member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      key: Key('schedule-member-option-${member.memberId}'),
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: <Widget>[
              _ScheduleMemberAvatar(
                initials: member.initials,
                avatarUrl: member.avatarUrl,
                isOwner: member.isOwner,
                size: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            member.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        if (member.isOwner) ...<Widget>[
                          const SizedBox(width: 7),
                          _ScheduleChip(
                            label: 'OWNER',
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.onPrimaryContainer,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.assignmentSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      member.remainingTurnsCount == 1
                          ? '1 receiving turn still needed'
                          : '${member.remainingTurnsCount} receiving turns still needed',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScheduleInfoStrip extends StatelessWidget {
  const _ScheduleInfoStrip({
    required this.startDate,
    required this.receivingDay,
    required this.status,
  });

  final DateTime startDate;
  final int receivingDay;
  final AssociationLifecycleStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: <Widget>[
          _ScheduleInlineInfo(
            icon: Icons.play_circle_outline_rounded,
            label: 'Starts ${_formatDate(startDate)}',
          ),
          _ScheduleInlineInfo(
            icon: Icons.today_outlined,
            label: 'Receiving day $receivingDay',
          ),
          _ScheduleInlineInfo(
            icon: Icons.flag_outlined,
            label: _statusLabel(status),
          ),
        ],
      ),
    );
  }
}

class _ScheduleInlineInfo extends StatelessWidget {
  const _ScheduleInlineInfo({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ScheduleStatCard extends StatelessWidget {
  const _ScheduleStatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.supportingText,
    this.progress,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final String? supportingText;
  final double? progress;
  final bool emphasized;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color background = emphasized
        ? colors.primary
        : colors.surfaceContainerLow;

    final Color foreground = emphasized ? colors.onPrimary : colors.primary;

    final Color secondaryForeground = emphasized
        ? colors.onPrimary.withValues(alpha: 0.72)
        : colors.onSurfaceVariant;

    return Container(
      constraints: const BoxConstraints(minHeight: 126),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -3,
            right: -2,
            child: Icon(
              icon,
              size: 42,
              color: foreground.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: secondaryForeground,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (supportingText != null) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  supportingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: secondaryForeground,
                  ),
                ),
              ],
              if (progress != null) ...<Widget>[
                const SizedBox(height: 9),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(999),
                  backgroundColor: emphasized
                      ? colors.onPrimary.withValues(alpha: 0.18)
                      : colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    emphasized ? colors.secondaryContainer : colors.primary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleMemberAvatar extends StatelessWidget {
  const _ScheduleMemberAvatar({
    required this.initials,
    required this.avatarUrl,
    required this.isOwner,
    required this.size,
  });

  final String initials;
  final String? avatarUrl;
  final bool isOwner;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null && avatarUrl!.trim().isNotEmpty) {
      return ClipOval(
        child: Image.network(
          avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                return _InitialsAvatar(
                  initials: initials,
                  isOwner: isOwner,
                  size: size,
                );
              },
        ),
      );
    }

    return _InitialsAvatar(initials: initials, isOwner: isOwner, size: size);
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.initials,
    required this.isOwner,
    required this.size,
  });

  final String initials;
  final bool isOwner;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color background = isOwner
        ? colors.primaryContainer
        : colors.secondaryContainer;

    final Color foreground = isOwner
        ? colors.onPrimaryContainer
        : colors.onSecondaryContainer;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: theme.textTheme.titleMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ScheduleChip extends StatelessWidget {
  const _ScheduleChip({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w900,
          fontSize: 9,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

_ScheduleStateColors _assignmentColors(
  ColorScheme colors,
  AssociationScheduleAssignmentState state,
) {
  return switch (state) {
    AssociationScheduleAssignmentState.ownerReserved => _ScheduleStateColors(
      background: colors.primaryContainer,
      foreground: colors.onPrimaryContainer,
    ),
    AssociationScheduleAssignmentState.assigned => _ScheduleStateColors(
      background: colors.tertiaryContainer,
      foreground: colors.onTertiaryContainer,
    ),
    AssociationScheduleAssignmentState.unassigned => _ScheduleStateColors(
      background: colors.surfaceContainerHighest,
      foreground: colors.onSurfaceVariant,
    ),
  };
}

_ScheduleStateColors _timelineColors(
  ColorScheme colors,
  AssociationScheduleTimelineState state,
) {
  return switch (state) {
    AssociationScheduleTimelineState.upcoming => _ScheduleStateColors(
      background: colors.surfaceContainerHighest,
      foreground: colors.onSurfaceVariant,
    ),
    AssociationScheduleTimelineState.current => _ScheduleStateColors(
      background: colors.primaryContainer,
      foreground: colors.primary,
    ),
    AssociationScheduleTimelineState.completed => _ScheduleStateColors(
      background: colors.tertiaryContainer,
      foreground: colors.onTertiaryContainer,
    ),
  };
}

_ScheduleReadOnlyMessage _readOnlyMessage(AssociationLifecycleStatus status) {
  return switch (status) {
    AssociationLifecycleStatus.active => const _ScheduleReadOnlyMessage(
      icon: Icons.play_circle_outline_rounded,
      title: 'Schedule Locked',
      message:
          'This Jam3ete has started. Receiving-turn assignments are now read-only.',
    ),
    AssociationLifecycleStatus.suspended => const _ScheduleReadOnlyMessage(
      icon: Icons.pause_circle_outline_rounded,
      title: 'Schedule Locked',
      message:
          'This Jam3ete is suspended. Receiving-turn assignments cannot be changed.',
    ),
    AssociationLifecycleStatus.cancelled => const _ScheduleReadOnlyMessage(
      icon: Icons.cancel_outlined,
      title: 'Schedule Locked',
      message:
          'This Jam3ete was cancelled. The receiving schedule is preserved as read-only.',
    ),
    AssociationLifecycleStatus.completed => const _ScheduleReadOnlyMessage(
      icon: Icons.task_alt_rounded,
      title: 'Schedule Completed',
      message:
          'This Jam3ete is complete. The receiving schedule is preserved as history.',
    ),
    AssociationLifecycleStatus.draft ||
    AssociationLifecycleStatus.openForJoining ||
    AssociationLifecycleStatus.full ||
    AssociationLifecycleStatus.readyToStart => const _ScheduleReadOnlyMessage(
      icon: Icons.lock_open_rounded,
      title: 'Schedule Editable',
      message:
          'Receiving-turn assignments may still be updated before the Jam3ete starts.',
    ),
  };
}

String _statusLabel(AssociationLifecycleStatus status) {
  return switch (status) {
    AssociationLifecycleStatus.draft => 'Draft',
    AssociationLifecycleStatus.openForJoining => 'Open for Joining',
    AssociationLifecycleStatus.full => 'Full',
    AssociationLifecycleStatus.readyToStart => 'Ready to Start',
    AssociationLifecycleStatus.active => 'Active',
    AssociationLifecycleStatus.suspended => 'Suspended',
    AssociationLifecycleStatus.cancelled => 'Cancelled',
    AssociationLifecycleStatus.completed => 'Completed',
  };
}

String _formatDate(DateTime date) {
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

class _ScheduleStateColors {
  const _ScheduleStateColors({
    required this.background,
    required this.foreground,
  });

  final Color background;
  final Color foreground;
}

class _ScheduleReadOnlyMessage {
  const _ScheduleReadOnlyMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}
