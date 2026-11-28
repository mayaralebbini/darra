import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:flutter/material.dart';

class PublicJam3eteCard extends StatelessWidget {
  const PublicJam3eteCard({
    required this.association,
    required this.onTap,
    super.key,
  });

  final PublicAssociationSummary association;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Semantics(
      button: true,
      label: context.l10n.openNameDetails(association.name),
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
                            association.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              Icon(
                                Icons.person_outline_rounded,
                                size: 17,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  context.l10n.ownerWithName(
                                    association.ownerName,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.chevron_right_rounded, color: colors.outline),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    const _PublicBadge(),
                    _StatusBadge(status: association.status),
                  ],
                ),
                const SizedBox(height: 18),
                Divider(color: colors.outlineVariant, height: 1),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _InformationItem(
                        label: context.l10n.monthlyContributionUpper,
                        value: L10n.current.amountJod(
                          association.monthlyContribution.toStringAsFixed(0),
                        ),
                        icon: Icons.payments_outlined,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _InformationItem(
                        label: context.l10n.startingUpper,
                        value: _formatMonthYear(association.startDate),
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        context.l10n.sharesFilledOf(
                          association.filledShares,
                          association.totalShares,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _availabilityLabel(association),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: association.hasFewSharesLeft
                            ? colors.error
                            : colors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: association.fillProgress,
                    backgroundColor: colors.surfaceContainerHigh,
                    color: association.hasFewSharesLeft
                        ? const Color(0xFFFEB300)
                        : colors.primary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Icon(
                      association.status.acceptsJoinRequests &&
                              association.availableShares > 0
                          ? Icons.visibility_outlined
                          : Icons.info_outline_rounded,
                      size: 19,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.l10n.viewDetailsTitle,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      association.status.acceptsJoinRequests &&
                              association.availableShares > 0
                          ? context.l10n.ownerApprovalRequired
                          : association.status.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _availabilityLabel(PublicAssociationSummary association) {
    final int available = association.availableShares;

    return L10n.current.availabilityText(available);
  }

  static String _formatMonthYear(DateTime date) {
    final List<String> months = L10n.monthNames;

    return L10n.current.dateMonthYear(months[date.month - 1], date.year);
  }
}

class _InformationItem extends StatelessWidget {
  const _InformationItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 17, color: colors.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: L10n.tracking(0.45),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PublicBadge extends StatelessWidget {
  const _PublicBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        context.l10n.publicUpper,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: L10n.tracking(0.5),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final PublicAssociationStatus status;

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      IconData icon,
    ) = switch (status) {
      PublicAssociationStatus.openForJoining => (
        const Color(0xFFE2F5E5),
        const Color(0xFF17652A),
        Icons.lock_open_rounded,
      ),
      PublicAssociationStatus.full => (
        const Color(0xFFFFDAD6),
        const Color(0xFF93000A),
        Icons.group_off_outlined,
      ),
      PublicAssociationStatus.ready => (
        const Color(0xFFFFF1D6),
        const Color(0xFF6A4800),
        Icons.schedule_rounded,
      ),
      PublicAssociationStatus.active => (
        const Color(0xFFE5E7FF),
        const Color(0xFF000666),
        Icons.play_circle_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 5),
          Text(
            status.label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: L10n.tracking(0.35),
            ),
          ),
        ],
      ),
    );
  }
}
