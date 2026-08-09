import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_members_models.dart';
import 'package:flutter/material.dart';

class AssociationMembersStatsSection extends StatelessWidget {
  const AssociationMembersStatsSection({required this.data, super.key});

  final AssociationMembersData data;

  @override
  Widget build(BuildContext context) {
  return Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: <Widget>[
        Expanded(
          child: _MembersStatCard(
            key: const Key('members-total-members-card'),
            label: 'TOTAL MEMBERS',
            value: data.totalMembers.toString(),
            icon: Icons.groups_outlined,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _MembersStatCard(
            key: const Key('members-filled-shares-card'),
            label: 'SHARES FILLED',
            value: '${data.filledShares} / ${data.totalShares}',
            supportingText: data.availableShares == 1
                ? '1 share available'
                : '${data.availableShares} shares available',
            progress: data.filledSharesProgress,
            emphasized: true,
            icon: Icons.pie_chart_outline_rounded,
          ),
        ),
      ],
    );
  }
}

class AssociationMembersDirectoryHeader extends StatelessWidget {
  const AssociationMembersDirectoryHeader({
    required this.sort,
    required this.onSortChanged,
    super.key,
  });

  final AssociationMembersSort sort;
  final ValueChanged<AssociationMembersSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      key: const Key('members-directory-header'),
      children: <Widget>[
        Expanded(
          child: Text(
            'DIRECTORY',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
            ),
          ),
        ),
        PopupMenuButton<AssociationMembersSort>(
          key: const Key('members-sort-button'),
          initialValue: sort,
          tooltip: 'Sort members',
          onSelected: onSortChanged,
          itemBuilder: (BuildContext context) {
            return AssociationMembersSort.values
                .map((AssociationMembersSort value) {
                  return PopupMenuItem<AssociationMembersSort>(
                    value: value,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          _iconForSort(value),
                          size: 20,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 11),
                        Expanded(child: Text(_menuLabelForSort(value))),
                        if (sort == value)
                          Icon(
                            Icons.check_rounded,
                            size: 19,
                            color: colors.primary,
                          ),
                      ],
                    ),
                  );
                })
                .toList(growable: false);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.sort_rounded, size: 18, color: colors.primary),
                const SizedBox(width: 6),
                Text(
                  'Sort: ${sort.label}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(Icons.arrow_drop_down_rounded, color: colors.primary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static IconData _iconForSort(AssociationMembersSort sort) {
    return switch (sort) {
      AssociationMembersSort.receivingTurn => Icons.event_repeat_rounded,
      AssociationMembersSort.memberName => Icons.sort_by_alpha_rounded,
      AssociationMembersSort.shareCount => Icons.pie_chart_outline_rounded,
    };
  }

  static String _menuLabelForSort(AssociationMembersSort sort) {
    return switch (sort) {
      AssociationMembersSort.receivingTurn => 'Receiving Turn',
      AssociationMembersSort.memberName => 'Member Name',
      AssociationMembersSort.shareCount => 'Share Count',
    };
  }
}

class AssociationMemberCard extends StatelessWidget {
  const AssociationMemberCard({
    required this.member,
    required this.onTap,
    required this.isSubmitting,
    this.onOpenActions,
    super.key,
  });

  final AssociationMemberSummary member;
  final VoidCallback onTap;
  final VoidCallback? onOpenActions;
  final bool isSubmitting;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      key: Key('member-card-${member.memberId}'),
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isSubmitting ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _MemberAvatar(member: member),
              const SizedBox(width: 13),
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (member.isOwner) ...<Widget>[
                          const SizedBox(width: 7),
                          const _OwnerBadge(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      children: <Widget>[
                        _MemberInfoChip(
                          label: member.sharesLabel.toUpperCase(),
                          icon: Icons.pie_chart_outline_rounded,
                          backgroundColor: colors.primary.withValues(
                            alpha: 0.07,
                          ),
                          foregroundColor: colors.primary,
                        ),
                        _MemberInfoChip(
                          label: member.receivingTurnsLabel.toUpperCase(),
                          icon: member.receivingTurns.isEmpty
                              ? Icons.event_busy_outlined
                              : Icons.event_available_outlined,
                          backgroundColor: _turnChipBackground(context, member),
                          foregroundColor: _turnChipForeground(context, member),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  AssociationMemberContributionBadge(
                    status: member.contributionStatus,
                  ),
                  const SizedBox(height: 6),
                  if (isSubmitting)
                    const SizedBox(
                      width: 30,
                      height: 30,
                      child: Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  else if (onOpenActions != null)
                    IconButton(
                      key: Key('member-actions-button-${member.memberId}'),
                      tooltip: 'Member actions',
                      visualDensity: VisualDensity.compact,
                      onPressed: onOpenActions,
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.onSurfaceVariant,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _turnChipBackground(
    BuildContext context,
    AssociationMemberSummary member,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (member.receivingTurns.isEmpty) {
      return colors.surfaceContainerHigh;
    }

    if (member.hasPartialTurnAssignment) {
      return colors.errorContainer;
    }

    return colors.secondaryContainer.withValues(alpha: 0.42);
  }

  static Color _turnChipForeground(
    BuildContext context,
    AssociationMemberSummary member,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (member.receivingTurns.isEmpty) {
      return colors.onSurfaceVariant;
    }

    if (member.hasPartialTurnAssignment) {
      return colors.onErrorContainer;
    }

    return colors.onSecondaryContainer;
  }
}

class AssociationMemberContributionBadge extends StatelessWidget {
  const AssociationMemberContributionBadge({required this.status, super.key});

  final AssociationMemberContributionStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    final _StatusColors statusColors = _colorsForStatus(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: statusColors.background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: statusColors.foreground,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  _StatusColors _colorsForStatus(
    BuildContext context,
    AssociationMemberContributionStatus status,
  ) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return switch (status) {
      AssociationMemberContributionStatus.notStarted => _StatusColors(
        background: colors.surfaceContainerHighest,
        foreground: colors.onSurfaceVariant,
      ),
      AssociationMemberContributionStatus.due => _StatusColors(
        background: colors.secondaryContainer,
        foreground: colors.onSecondaryContainer,
      ),
      AssociationMemberContributionStatus.paid => _StatusColors(
        background: colors.tertiaryContainer,
        foreground: colors.onTertiaryContainer,
      ),
      AssociationMemberContributionStatus.overdue => _StatusColors(
        background: colors.errorContainer,
        foreground: colors.onErrorContainer,
      ),
      AssociationMemberContributionStatus.completed => _StatusColors(
        background: colors.primaryContainer,
        foreground: colors.onPrimaryContainer,
      ),
    };
  }
}

class AssociationMembersReadOnlyBanner extends StatelessWidget {
  const AssociationMembersReadOnlyBanner({required this.status, super.key});

  final AssociationLifecycleStatus status;

  @override
  Widget build(BuildContext context) {
    final _ReadOnlyMessage? content = _contentForStatus(status);

    if (content == null) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('members-read-only-banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(content.icon, color: colors.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  content.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content.message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  _ReadOnlyMessage? _contentForStatus(AssociationLifecycleStatus status) {
    return switch (status) {
      AssociationLifecycleStatus.active => const _ReadOnlyMessage(
        icon: Icons.lock_clock_outlined,
        title: 'Active Jam3ete',
        message:
            'Member shares and receiving turns are locked '
            'after the Jam3ete starts.',
      ),
      AssociationLifecycleStatus.suspended => const _ReadOnlyMessage(
        icon: Icons.pause_circle_outline_rounded,
        title: 'Jam3ete Suspended',
        message:
            'Member management is unavailable while this '
            'Jam3ete is suspended.',
      ),
      AssociationLifecycleStatus.cancelled => const _ReadOnlyMessage(
        icon: Icons.cancel_outlined,
        title: 'Jam3ete Cancelled',
        message: 'This member directory is available for reference only.',
      ),
      AssociationLifecycleStatus.completed => const _ReadOnlyMessage(
        icon: Icons.task_alt_rounded,
        title: 'Jam3ete Completed',
        message: 'The completed member and share records cannot be changed.',
      ),
      AssociationLifecycleStatus.draft ||
      AssociationLifecycleStatus.openForJoining ||
      AssociationLifecycleStatus.full ||
      AssociationLifecycleStatus.readyToStart => null,
    };
  }
}

class AssociationMemberDetailsSheet extends StatelessWidget {
  const AssociationMemberDetailsSheet({required this.member, super.key});

  final AssociationMemberSummary member;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                _MemberAvatar(member: member, large: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              member.fullName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          if (member.isOwner) ...<Widget>[
                            const SizedBox(width: 8),
                            const _OwnerBadge(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        member.role.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('member-details-close-button'),
                  tooltip: 'Close',
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 22),
            _MemberDetailRow(
              icon: Icons.pie_chart_outline_rounded,
              label: 'Allocated Shares',
              value: member.sharesLabel,
            ),
            const Divider(height: 25),
            _MemberDetailRow(
              icon: Icons.event_repeat_rounded,
              label: 'Receiving Schedule',
              value: member.receivingTurnsLabel,
            ),
            const Divider(height: 25),
            _MemberDetailRow(
              icon: Icons.payments_outlined,
              label: 'Current Contribution',
              value: member.contributionStatus.label,
            ),
            if (member.hasPartialTurnAssignment ||
                member.receivingTurns.isEmpty) ...<Widget>[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: member.hasPartialTurnAssignment
                      ? colors.errorContainer
                      : colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  member.hasPartialTurnAssignment
                      ? 'This member still needs receiving turns '
                            'for all allocated shares.'
                      : 'No receiving turn has been assigned '
                            'to this member yet.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: member.hasPartialTurnAssignment
                        ? colors.onErrorContainer
                        : colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AssociationMemberActionsSheet extends StatelessWidget {
  const AssociationMemberActionsSheet({
    required this.member,
    required this.canAdjustShares,
    required this.canAssignTurns,
    required this.canRemoveMember,
    this.onAdjustShares,
    this.onAssignTurns,
    this.onRemoveMember,
    super.key,
  });

  final AssociationMemberSummary member;
  final bool canAdjustShares;
  final bool canAssignTurns;
  final bool canRemoveMember;

  final VoidCallback? onAdjustShares;
  final VoidCallback? onAssignTurns;
  final VoidCallback? onRemoveMember;

  bool get hasAnyAction {
    return canAdjustShares || canAssignTurns || canRemoveMember;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 17),
            Row(
              children: <Widget>[
                _MemberAvatar(member: member),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    member.fullName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!hasAnyAction)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'No management actions are currently available '
                  'for this member.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            if (canAdjustShares)
              _MemberActionTile(
                key: const Key('adjust-member-shares-action'),
                icon: Icons.pie_chart_outline_rounded,
                title: 'Adjust Shares',
                subtitle: 'Change this member’s allocated shares.',
                onTap: () {
                  Navigator.of(context).pop();
                  onAdjustShares?.call();
                },
              ),
            if (canAssignTurns)
              _MemberActionTile(
                key: const Key('assign-member-turns-action'),
                icon: Icons.event_repeat_rounded,
                title: member.receivingTurns.isEmpty
                    ? 'Assign Receiving Turns'
                    : 'Edit Receiving Turns',
                subtitle: 'Open the receiving schedule for this member.',
                onTap: () {
                  Navigator.of(context).pop();
                  onAssignTurns?.call();
                },
              ),
            if (canRemoveMember)
              _MemberActionTile(
                key: const Key('remove-member-action'),
                icon: Icons.person_remove_outlined,
                title: 'Remove Member',
                subtitle: 'Release this member’s shares and receiving turns.',
                destructive: true,
                onTap: () {
                  Navigator.of(context).pop();
                  onRemoveMember?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class AdjustMemberSharesDialog extends StatefulWidget {
  const AdjustMemberSharesDialog({
    required this.member,
    required this.maximumShares,
    super.key,
  });

  final AssociationMemberSummary member;
  final int maximumShares;

  @override
  State<AdjustMemberSharesDialog> createState() {
    return _AdjustMemberSharesDialogState();
  }
}

class _AdjustMemberSharesDialogState extends State<AdjustMemberSharesDialog> {
  late final TextEditingController _controller;

  String? _errorText;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.member.sharesCount.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  void _submit() {
    final int? sharesCount = int.tryParse(_controller.text.trim());

    if (sharesCount == null || sharesCount < 1) {
      setState(() {
        _errorText = 'Enter at least 1 share.';
      });

      return;
    }

    if (sharesCount > widget.maximumShares) {
      setState(() {
        _errorText =
            'A maximum of ${widget.maximumShares} shares is available.';
      });

      return;
    }

    Navigator.of(context).pop(sharesCount);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AlertDialog(
      key: const Key('adjust-member-shares-dialog'),
      title: const Text('Adjust Shares'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Update the number of shares allocated to '
            '${widget.member.fullName}.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('member-shares-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              _submit();
            },
            decoration: InputDecoration(
              labelText: 'Number of shares',
              errorText: _errorText,
              helperText: 'Available range: 1–${widget.maximumShares}',
              prefixIcon: const Icon(Icons.pie_chart_outline_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Reducing shares may remove receiving turns '
            'that are no longer needed.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('cancel-adjust-shares-button'),
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-adjust-shares-button'),
          onPressed: _submit,
          child: const Text('Save Changes'),
        ),
      ],
    );
  }
}

class RemoveAssociationMemberDialog extends StatelessWidget {
  const RemoveAssociationMemberDialog({required this.member, super.key});

  final AssociationMemberSummary member;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AlertDialog(
      key: const Key('remove-member-confirmation-dialog'),
      icon: Icon(Icons.person_remove_outlined, color: colors.error),
      title: const Text('Remove Member?'),
      content: Text(
        '${member.fullName} and their ${member.sharesLabel.toLowerCase()} '
        'will be removed. Available capacity and receiving turns '
        'will be updated.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
          height: 1.5,
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: const Key('cancel-remove-member-button'),
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('confirm-remove-member-button'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          child: const Text('Remove Member'),
        ),
      ],
    );
  }
}

class AssociationMembersTrainingNotice extends StatelessWidget {
  const AssociationMembersTrainingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('members-training-notice'),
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
              'Training mode: members, shares, receiving turns, '
              'contributions, and payments are simulated.',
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

class AssociationMembersStateView extends StatelessWidget {
  const AssociationMembersStateView({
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
      key: const Key('members-state-view'),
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
              key: const Key('members-retry-button'),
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

class AssociationMembersLoadingView extends StatelessWidget {
  const AssociationMembersLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return ListView(
      key: const Key('members-loading-view'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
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
        const SizedBox(height: 26),
        Container(
          width: 150,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 14),
        ...List<Widget>.generate(5, (int index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              height: 92,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(17),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _MembersStatCard extends StatelessWidget {
  const _MembersStatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.supportingText,
    this.progress,
    this.emphasized = false,
    super.key,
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
                  backgroundColor: colors.onPrimary.withValues(alpha: 0.18),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    colors.secondaryContainer,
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

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member, this.large = false});

  final AssociationMemberSummary member;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final double size = large ? 58 : 49;

    if (member.hasAvatar) {
      return ClipOval(
        child: Image.network(
          member.avatarUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                return _InitialsAvatar(
                  initials: member.initials,
                  size: size,
                  isOwner: member.isOwner,
                );
              },
        ),
      );
    }

    return _InitialsAvatar(
      initials: member.initials,
      size: size,
      isOwner: member.isOwner,
      backgroundColor: member.isOwner ? colors.primaryContainer : null,
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.initials,
    required this.size,
    required this.isOwner,
    this.backgroundColor,
  });

  final String initials;
  final double size;
  final bool isOwner;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color background =
        backgroundColor ??
        (isOwner ? colors.primaryContainer : colors.secondaryContainer);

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

class _OwnerBadge extends StatelessWidget {
  const _OwnerBadge();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'OWNER',
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w900,
          fontSize: 9,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _MemberInfoChip extends StatelessWidget {
  const _MemberInfoChip({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData icon;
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 12, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w800,
              fontSize: 9,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberDetailRow extends StatelessWidget {
  const _MemberDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Container(
          width: 41,
          height: 41,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 21, color: colors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MemberActionTile extends StatelessWidget {
  const _MemberActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color foreground = destructive ? colors.error : colors.primary;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: foreground),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: destructive ? colors.error : colors.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: destructive ? colors.error : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusColors {
  const _StatusColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

class _ReadOnlyMessage {
  const _ReadOnlyMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;
}
