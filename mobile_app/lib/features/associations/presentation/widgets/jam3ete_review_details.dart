import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:flutter/material.dart';

class Jam3eteReviewDetails extends StatelessWidget {
  const Jam3eteReviewDetails({required this.draft, super.key});

  final Jam3eteCreationDraft draft;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final double? receivingAmount = draft.monthlyReceivingAmount;

    final double? contribution = draft.monthlyContributionPerShare;

    final DateTime? startDate = draft.startDate;

    return Column(
      key: const Key('jam3ete_review_details'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _ContributionCard(
          monthlyReceivingAmount: receivingAmount,
          monthlyContribution: contribution,
          totalShares: draft.totalShares,
        ),
        const SizedBox(height: 22),
        Text(
          context.l10n.jam3eteDetailsUpper,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: L10n.tracking(0.8),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            children: <Widget>[
              _ReviewDetailRow(
                icon: Icons.payments_outlined,
                label: context.l10n.receivingAmount,
                value: receivingAmount == null
                    ? context.l10n.notEntered
                    : L10n.current.amountJod(_formatAmount(receivingAmount)),
                valueKey: const Key('review_receiving_amount'),
              ),
              const _ReviewDivider(),
              _ReviewDetailRow(
                icon: Icons.pie_chart_outline_rounded,
                label: context.l10n.totalShares,
                value: '${draft.totalShares} shares',
                valueKey: const Key('review_total_shares'),
              ),
              const _ReviewDivider(),
              _ReviewDetailRow(
                icon: Icons.autorenew_rounded,
                label: context.l10n.monthlyCycles,
                value: '${draft.monthlyCycles} months',
                valueKey: const Key('review_monthly_cycles'),
              ),
              const _ReviewDivider(),
              _ReviewDetailRow(
                icon: Icons.calendar_month_outlined,
                label: context.l10n.startDate,
                value: startDate == null
                    ? context.l10n.notSelected
                    : _formatDate(startDate),
                valueKey: const Key('review_start_date'),
              ),
              const _ReviewDivider(),
              _ReviewDetailRow(
                icon: Icons.stars_rounded,
                label: context.l10n.ownerReceivingTurn,
                value: context.l10n.turnNumber(draft.ownerReceivingTurn),
                valueKey: const Key('review_owner_receiving_turn'),
                highlight: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        _ReviewTextCard(
          key: const Key('review_description_card'),
          icon: Icons.description_outlined,
          title: context.l10n.descriptionUpper,
          text: draft.description.trim(),
        ),
        const SizedBox(height: 14),
        _ReviewTextCard(
          key: const Key('review_conditions_card'),
          icon: Icons.rule_outlined,
          title: context.l10n.conditionsUpper,
          text: draft.conditions.trim(),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.science_outlined, size: 20, color: colors.primary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  context.l10n.reviewTrainingNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _formatAmount(double amount) {
    final bool hasDecimals = amount != amount.roundToDouble();

    final String raw = amount.toStringAsFixed(hasDecimals ? 2 : 0);

    final List<String> parts = raw.split('.');

    final String whole = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );

    if (parts.length == 1) {
      return whole;
    }

    return '$whole.${parts.last}';
  }

  static String _formatDate(DateTime date) {
    final List<String> months = L10n.monthNames;

    return L10n.current.dateMonthDayYear(
      months[date.month - 1],
      date.day,
      date.year,
    );
  }
}

class _ContributionCard extends StatelessWidget {
  const _ContributionCard({
    required this.monthlyReceivingAmount,
    required this.monthlyContribution,
    required this.totalShares,
  });

  final double? monthlyReceivingAmount;
  final double? monthlyContribution;
  final int totalShares;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool hasCalculation =
        monthlyReceivingAmount != null && monthlyContribution != null;

    return Container(
      key: const Key('review_contribution_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: <Widget>[
          Icon(Icons.calculate_outlined, color: colors.primary, size: 28),
          const SizedBox(height: 10),
          Text(
            context.l10n.monthlyContributionPerShareUpper,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
              letterSpacing: L10n.tracking(0.65),
            ),
          ),
          const SizedBox(height: 8),
          if (hasCalculation)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  Jam3eteReviewDetails._formatAmount(monthlyContribution!),
                  key: const Key('review_monthly_contribution'),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    context.l10n.currencyJod,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            )
          else
            Text(
              context.l10n.calculationUnavailable,
              key: const Key('review_contribution_unavailable'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            hasCalculation
                ? context.l10n.amountDividedByShares(
                    Jam3eteReviewDetails._formatAmount(monthlyReceivingAmount!),
                    totalShares,
                  )
                : context.l10n.returnToFormReviewFinancial,
            key: const Key('review_contribution_breakdown'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              context.l10n.backendValidationRequired,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewDetailRow extends StatelessWidget {
  const _ReviewDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueKey,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key valueKey;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: highlight
                  ? colors.secondaryContainer.withValues(alpha: 0.24)
                  : colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 20,
              color: highlight ? colors.secondary : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              key: valueKey,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: highlight ? colors.secondary : colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewDivider extends StatelessWidget {
  const _ReviewDivider();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Divider(
      height: 1,
      indent: 66,
      color: colors.outlineVariant.withValues(alpha: 0.40),
    );
  }
}

class _ReviewTextCard extends StatelessWidget {
  const _ReviewTextCard({
    required this.icon,
    required this.title,
    required this.text,
    super.key,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.36),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 22, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: L10n.tracking(0.65),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  text.isEmpty ? context.l10n.notProvided : text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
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
}
