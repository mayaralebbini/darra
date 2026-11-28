import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:flutter/material.dart';

class AssociationManagementSummaryCard extends StatelessWidget {
  const AssociationManagementSummaryCard({required this.data, super.key});

  final AssociationManagementData data;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.l10n.jam3eteIdLabel(data.displayId),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: L10n.tracking(0.6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StatusBadge(status: data.status),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: _ManagementStatCard(
                  label: context.l10n.filledSharesUpper,
                  value: '${data.filledShares} / ${data.totalShares}',
                  progress: data.filledSharesProgress,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ManagementStatCard(
                  label: context.l10n.activeMembersUpper,
                  value: data.activeMembersCount.toString(),
                  supportingText: context.l10n.sharesAvailableCount(
                    data.availableShares,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ManagementDateCard(
            startDate: data.startDate,
            receivingDay: data.receivingDay,
          ),
        ],
      ),
    );
  }
}

class AssociationManagementTile extends StatelessWidget {
  const AssociationManagementTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.badgeText,
    this.emphasized = false,
    this.enabled = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final String? badgeText;
  final bool emphasized;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool interactive = enabled && onTap != null;

    final Color backgroundColor = emphasized
        ? colors.primary
        : colors.surfaceContainerLowest;

    final Color foregroundColor = emphasized
        ? colors.onPrimary
        : colors.onSurface;

    final Color secondaryColor = emphasized
        ? colors.onPrimary.withValues(alpha: 0.72)
        : colors.onSurfaceVariant;

    return Material(
      color: backgroundColor,
      elevation: emphasized ? 3 : 1,
      shadowColor: colors.shadow.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('management-${title.toLowerCase().replaceAll(' ', '-')}-tile'),
        onTap: interactive ? onTap : null,
        child: Opacity(
          opacity: interactive ? 1 : 0.55,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: emphasized
                            ? colors.onPrimary.withValues(alpha: 0.12)
                            : colors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon,
                        color: emphasized ? colors.onPrimary : colors.primary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondaryColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (badgeText != null && badgeText!.trim().isNotEmpty)
                PositionedDirectional(
                  top: 11,
                  end: 11,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.error,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onError,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssociationManagementInsightCard extends StatelessWidget {
  const AssociationManagementInsightCard({required this.insight, super.key});

  final AssociationManagementInsight insight;

  @override
  Widget build(BuildContext context) {
    if (!insight.isVisible) {
      return const SizedBox.shrink();
    }

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('management-insight-card'),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            _iconForInsight(insight.type),
            color: colors.onSecondaryContainer,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  insight.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  insight.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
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

  IconData _iconForInsight(AssociationManagementInsightType type) {
    return switch (type) {
      AssociationManagementInsightType.pendingJoinRequests =>
        Icons.person_add_alt_1_rounded,
      AssociationManagementInsightType.availableShares =>
        Icons.group_add_outlined,
      AssociationManagementInsightType.readyToStart =>
        Icons.fact_check_outlined,
      AssociationManagementInsightType.readinessIncomplete =>
        Icons.warning_amber_rounded,
      AssociationManagementInsightType.activeCycle => Icons.autorenew_rounded,
      AssociationManagementInsightType.none => Icons.info_outline_rounded,
    };
  }
}

class AssociationManagementDetailsAction extends StatelessWidget {
  const AssociationManagementDetailsAction({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('view-jam3ete-details-button'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLowest,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(Icons.visibility_outlined, color: colors.primary),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  context.l10n.viewJam3eteDetails,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class AssociationManagementStateView extends StatelessWidget {
  const AssociationManagementStateView({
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
      key: const Key('management-state-view'),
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
              key: const Key('management-retry-button'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.l10n.retry),
            ),
          ),
        ],
      ],
    );
  }
}

class AssociationManagementLoadingView extends StatelessWidget {
  const AssociationManagementLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return ListView(
      key: const Key('management-loading-view'),
      padding: const EdgeInsets.all(20),
      children: <Widget>[
        Container(
          height: 245,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          height: 28,
          width: 160,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.05,
          children: List<Widget>.generate(4, (_) {
            return Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(18),
              ),
            );
          }),
        ),
        const SizedBox(height: 18),
        Container(
          height: 110,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final AssociationLifecycleStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color backgroundColor;
    final Color foregroundColor;

    switch (status) {
      case AssociationLifecycleStatus.openForJoining:
        backgroundColor = colors.primaryContainer;
        foregroundColor = colors.onPrimaryContainer;
      case AssociationLifecycleStatus.readyToStart:
      case AssociationLifecycleStatus.full:
        backgroundColor = colors.secondaryContainer;
        foregroundColor = colors.onSecondaryContainer;
      case AssociationLifecycleStatus.active:
        backgroundColor = colors.tertiaryContainer;
        foregroundColor = colors.onTertiaryContainer;
      case AssociationLifecycleStatus.completed:
        backgroundColor = colors.surfaceContainerHighest;
        foregroundColor = colors.onSurfaceVariant;
      case AssociationLifecycleStatus.draft:
      case AssociationLifecycleStatus.suspended:
      case AssociationLifecycleStatus.cancelled:
        backgroundColor = colors.errorContainer;
        foregroundColor = colors.onErrorContainer;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ManagementStatCard extends StatelessWidget {
  const _ManagementStatCard({
    required this.label,
    required this.value,
    this.progress,
    this.supportingText,
  });

  final String label;
  final String value;
  final double? progress;
  final String? supportingText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: L10n.tracking(0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (progress != null) ...<Widget>[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: colors.outlineVariant,
            ),
          ],
          if (supportingText != null) ...<Widget>[
            const SizedBox(height: 7),
            Text(
              supportingText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ManagementDateCard extends StatelessWidget {
  const _ManagementDateCard({
    required this.startDate,
    required this.receivingDay,
  });

  final DateTime startDate;
  final int receivingDay;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.event_outlined, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: _DateValue(
              label: context.l10n.plannedStartUpper,
              value: _formatDate(startDate),
            ),
          ),
          Container(width: 1, height: 39, color: colors.outlineVariant),
          const SizedBox(width: 12),
          Expanded(
            child: _DateValue(
              label: context.l10n.receivingDayUpper,
              value: context.l10n.dayMonthly(receivingDay),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final List<String> months = L10n.monthShortNames;

    return L10n.current.dateMonthDayYear(
      months[date.month - 1],
      date.day,
      date.year,
    );
  }
}

class _DateValue extends StatelessWidget {
  const _DateValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
