import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:flutter/material.dart';

class RentalAttentionCard extends StatelessWidget {
  const RentalAttentionCard({
    required this.item,
    required this.contract,
    required this.onReview,
    super.key,
  });

  final RentalNeedsAttentionItem item;
  final RentalContractSummary contract;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final _AttentionPresentation presentation = _presentationFor(item.type);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onReview,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: presentation.backgroundColor(colors),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        presentation.icon,
                        color: presentation.foregroundColor(colors),
                        size: 23,
                      ),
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
                                  presentation.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: presentation.foregroundColor(colors),
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: L10n.tracking(0.35),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _RoleBadge(role: contract.role),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.home_work_outlined,
                        size: 20,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              contract.propertyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              contract.displayId,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule_outlined,
                      size: 17,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _relativeTimeLabel(item.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    if (onReview != null) ...<Widget>[
                      const SizedBox(width: 12),
                      Text(
                        presentation.actionLabel,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _AttentionPresentation _presentationFor(RentalNeedsAttentionType type) {
    return switch (type) {
      RentalNeedsAttentionType.tenantVerification => _AttentionPresentation(
        label: L10n.current.tenantVerificationUpper,
        actionLabel: L10n.current.review,
        icon: Icons.person_search_outlined,
        tone: _AttentionTone.warning,
      ),

      RentalNeedsAttentionType.tenantContractReview => _AttentionPresentation(
        label: L10n.current.contractReviewUpper,
        actionLabel: L10n.current.review,
        icon: Icons.fact_check_outlined,
        tone: _AttentionTone.primary,
      ),

      RentalNeedsAttentionType.returnedWithNotes => _AttentionPresentation(
        label: L10n.current.changesRequestedUpper,
        actionLabel: L10n.current.edit,
        icon: Icons.edit_note_outlined,
        tone: _AttentionTone.warning,
      ),

      RentalNeedsAttentionType.paymentIssue => _AttentionPresentation(
        label: L10n.current.paymentAttentionUpper,
        actionLabel: L10n.current.view,
        icon: Icons.account_balance_wallet_outlined,
        tone: _AttentionTone.error,
      ),

      RentalNeedsAttentionType.terminationRequest => _AttentionPresentation(
        label: L10n.current.terminationRequestUpper,
        actionLabel: L10n.current.review,
        icon: Icons.cancel_outlined,
        tone: _AttentionTone.error,
      ),
    };
  }

  String _relativeTimeLabel(DateTime createdAt) {
    final Duration difference = DateTime.now().difference(createdAt);

    if (difference.isNegative) {
      return L10n.current.justNow;
    }

    if (difference.inMinutes < 1) {
      return L10n.current.justNow;
    }

    if (difference.inMinutes < 60) {
      final int minutes = difference.inMinutes;

      return L10n.current.minutesAgoLong(minutes);
    }

    if (difference.inHours < 24) {
      final int hours = difference.inHours;

      return L10n.current.hoursAgoLong(hours);
    }

    if (difference.inDays < 7) {
      final int days = difference.inDays;

      return L10n.current.daysAgoLong(days);
    }

    final String day = createdAt.day.toString().padLeft(2, '0');
    final String month = createdAt.month.toString().padLeft(2, '0');

    return '$day/$month/${createdAt.year}';
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final RentalContractRole role;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        role.label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: L10n.tracking(0.35),
        ),
      ),
    );
  }
}

enum _AttentionTone { primary, warning, error }

class _AttentionPresentation {
  const _AttentionPresentation({
    required this.label,
    required this.actionLabel,
    required this.icon,
    required this.tone,
  });

  final String label;
  final String actionLabel;
  final IconData icon;
  final _AttentionTone tone;

  Color backgroundColor(ColorScheme colors) {
    return switch (tone) {
      _AttentionTone.primary => colors.primaryContainer.withValues(alpha: 0.14),
      _AttentionTone.warning => colors.secondaryContainer.withValues(
        alpha: 0.22,
      ),
      _AttentionTone.error => colors.errorContainer,
    };
  }

  Color foregroundColor(ColorScheme colors) {
    return switch (tone) {
      _AttentionTone.primary => colors.primary,
      _AttentionTone.warning => colors.onSecondaryContainer,
      _AttentionTone.error => colors.onErrorContainer,
    };
  }
}
