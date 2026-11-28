import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:flutter/material.dart';

class Jam3eteGroupCard extends StatelessWidget {
  const Jam3eteGroupCard({required this.group, required this.onTap, super.key});

  final AssociationGroupSummary group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Semantics(
      button: true,
      label: context.l10n.openItem(group.name),
      child: Material(
        color: colors.surfaceContainerLowest,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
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
                            group.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${group.role.label} • '
                            '${group.startDateLabel}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _StatusChip(status: group.status),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            context.l10n.monthlyContributionUpper,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: L10n.tracking(0.5),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            L10n.current.amountJod(
                              group.monthlyContribution.toStringAsFixed(0),
                            ),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      context.l10n.sharesFraction(
                        group.filledShares,
                        group.totalShares,
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    minHeight: 7,
                    value: group.progress,
                    backgroundColor: colors.surfaceContainerHigh,
                    color: _progressColor(group.status, colors),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Icon(
                      group.role == AssociationRole.owner
                          ? Icons.admin_panel_settings_outlined
                          : Icons.calendar_month_outlined,
                      size: 19,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        group.nextActionLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.outline),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _progressColor(AssociationStatus status, ColorScheme colors) {
    return switch (status) {
      AssociationStatus.active => colors.primary,
      AssociationStatus.open => const Color(0xFFFEB300),
      AssociationStatus.full => const Color(0xFF2E7D32),
      AssociationStatus.ready => const Color(0xFF2E7D32),
      AssociationStatus.pending => const Color(0xFF7E5700),
      AssociationStatus.suspended => colors.error,
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AssociationStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (status) {
      AssociationStatus.active => (
        const Color(0xFFE2F5E5),
        const Color(0xFF17652A),
      ),
      AssociationStatus.open => (
        const Color(0xFFE5E7FF),
        const Color(0xFF000666),
      ),
      AssociationStatus.full => (
        const Color(0xFFE2F5E5),
        const Color(0xFF17652A),
      ),
      AssociationStatus.ready => (
        const Color(0xFFFFE7B8),
        const Color(0xFF604100),
      ),
      AssociationStatus.pending => (
        const Color(0xFFFFF1D6),
        const Color(0xFF6A4800),
      ),
      AssociationStatus.suspended => (
        const Color(0xFFFFDAD6),
        const Color(0xFF93000A),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
          letterSpacing: L10n.tracking(0.4),
        ),
      ),
    );
  }
}
