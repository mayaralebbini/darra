import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:flutter/material.dart';

class ReceivedInvitationsSummaryCard extends StatelessWidget {
  const ReceivedInvitationsSummaryCard({
    required this.pendingCount,
    required this.historyCount,
    super.key,
  });

  final int pendingCount;
  final int historyCount;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryItem(
              icon: Icons.mark_email_unread_outlined,
              label: 'Pending',
              value: '$pendingCount',
            ),
          ),
          Container(width: 1, height: 48, color: colors.outlineVariant),
          Expanded(
            child: _SummaryItem(
              icon: Icons.history_rounded,
              label: 'History',
              value: '$historyCount',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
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

    return Column(
      children: <Widget>[
        Icon(icon, size: 24, color: colors.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class ReceivedInvitationCard extends StatelessWidget {
  const ReceivedInvitationCard({
    required this.invitation,
    required this.isSubmitting,
    required this.onViewDetails,
    required this.onAccept,
    required this.onDecline,
    super.key,
  });

  final ReceivedAssociationInvitation invitation;
  final bool isSubmitting;

  final VoidCallback onViewDetails;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 1,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _AssociationAvatar(name: invitation.associationName),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        invitation.associationName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        invitation.displayId,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ReceivedInvitationStatusChip(invitation: invitation),
              ],
            ),
            const SizedBox(height: 18),
            _InfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Invited by',
              value: invitation.inviterName,
            ),
            const SizedBox(height: 11),
            _InfoRow(
              icon: Icons.pie_chart_outline_rounded,
              label: 'Requested shares',
              value: invitation.requestedSharesLabel,
            ),
            const SizedBox(height: 11),
            _InfoRow(
              icon: Icons.payments_outlined,
              label: 'Monthly contribution',
              value:
                  '${_formatAmount(invitation.monthlyContribution)} JOD / share',
            ),
            const SizedBox(height: 11),
            _InfoRow(
              icon: Icons.event_outlined,
              label: 'Planned start',
              value: _formatDate(invitation.plannedStartDate),
            ),
            const SizedBox(height: 11),
            _InfoRow(
              icon: Icons.schedule_rounded,
              label: 'Invitation sent',
              value: _formatDate(invitation.sentAt),
            ),
            if (invitation.expiresAt != null &&
                invitation.status ==
                    ReceivedAssociationInvitationStatus.pending) ...<Widget>[
              const SizedBox(height: 11),
              _InfoRow(
                icon: Icons.timer_outlined,
                label: 'Expires',
                value: _formatDate(invitation.expiresAt!),
              ),
            ],
            if (invitation.alreadyMember) ...<Widget>[
              const SizedBox(height: 16),
              _NoticeBox(
                icon: Icons.verified_user_outlined,
                message: 'You are already a member of this Jam3ete.',
              ),
            ],
            const SizedBox(height: 18),
            OutlinedButton.icon(
              key: Key('received_invitation_view_${invitation.invitationId}'),
              onPressed: invitation.canViewDetails && !isSubmitting
                  ? onViewDetails
                  : null,
              icon: const Icon(Icons.visibility_outlined),
              label: const Text('View Details'),
            ),
            if (invitation.isPending && !invitation.alreadyMember) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      key: Key(
                        'received_invitation_decline_${invitation.invitationId}',
                      ),
                      onPressed: isSubmitting ? null : onDecline,
                      child: const Text('Decline'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      key: Key(
                        'received_invitation_accept_${invitation.invitationId}',
                      ),
                      onPressed: isSubmitting ? null : onAccept,
                      child: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                              ),
                            )
                          : const Text('Accept'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ReceivedInvitationStatusChip extends StatelessWidget {
  const ReceivedInvitationStatusChip({required this.invitation, super.key});

  final ReceivedAssociationInvitation invitation;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final (
      Color background,
      Color foreground,
      IconData icon,
    ) = switch (invitation.effectiveStatusLabel) {
      'PENDING' => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        Icons.schedule_rounded,
      ),
      'ACCEPTED' => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        Icons.check_circle_outline_rounded,
      ),
      'DECLINED' => (
        colors.errorContainer,
        colors.onErrorContainer,
        Icons.cancel_outlined,
      ),
      'CANCELLED' => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        Icons.block_outlined,
      ),
      'EXPIRED' => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        Icons.timer_off_outlined,
      ),
      _ => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 5),
          Text(
            invitation.effectiveStatusLabel,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class ReceivedInvitationsEmptyState extends StatelessWidget {
  const ReceivedInvitationsEmptyState({required this.tab, super.key});

  final ReceivedAssociationInvitationsTab tab;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String title;
    final String message;
    final IconData icon;

    switch (tab) {
      case ReceivedAssociationInvitationsTab.pending:
        title = 'No Pending Invitations';
        message =
            'You do not have any Jam3ete invitations waiting for your response.';
        icon = Icons.mark_email_read_outlined;
      case ReceivedAssociationInvitationsTab.history:
        title = 'No Invitation History';
        message =
            'Accepted, declined, cancelled, and expired invitations will appear here.';
        icon = Icons.history_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 48, color: colors.primary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class ReceivedInvitationsLoadingView extends StatelessWidget {
  const ReceivedInvitationsLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color placeholderColor = Theme.of(
      context,
    ).colorScheme.surfaceContainerHigh;

    return ListView(
      key: const Key('received_invitations_loading'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
      children: <Widget>[
        Container(
          height: 88,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 18),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        const SizedBox(height: 18),
        ...List<Widget>.generate(
          2,
          (int index) => Container(
            height: 340,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ],
    );
  }
}

class ReceivedInvitationsErrorView extends StatelessWidget {
  const ReceivedInvitationsErrorView({
    required this.message,
    required this.canRetry,
    required this.onRetry,
    super.key,
  });

  final String message;
  final bool canRetry;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return ListView(
      key: const Key('received_invitations_error'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(28, 90, 28, 36),
      children: <Widget>[
        Icon(Icons.cloud_off_outlined, size: 58, color: colors.error),
        const SizedBox(height: 18),
        Text(
          'Unable to Load Invitations',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        if (canRetry) ...<Widget>[
          const SizedBox(height: 20),
          Center(
            child: FilledButton.icon(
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

class ReceivedInvitationsTrainingNotice extends StatelessWidget {
  const ReceivedInvitationsTrainingNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Training mode — invitations, memberships, shares, '
              'and contributions shown here are simulated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssociationAvatar extends StatelessWidget {
  const _AssociationAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final String initials = _associationInitials(name);

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        initials,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

String _associationInitials(String name) {
  final List<String> words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String value) => value.isNotEmpty)
      .toList(growable: false);

  if (words.isEmpty) {
    return 'J';
  }

  if (words.length == 1) {
    final String word = words.first;

    if (word.length == 1) {
      return word.toUpperCase();
    }

    return word.substring(0, 2).toUpperCase();
  }

  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}

String _formatAmount(double amount) {
  if (amount == amount.roundToDouble()) {
    return amount.toStringAsFixed(0);
  }

  return amount.toStringAsFixed(2);
}

String _formatDate(DateTime value) {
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

  return '${months[value.month - 1]} ${value.day}, ${value.year}';
}
