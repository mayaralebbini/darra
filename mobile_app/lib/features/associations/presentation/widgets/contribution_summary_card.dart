import 'package:flutter/material.dart';

class ContributionSummaryCard extends StatelessWidget {
  const ContributionSummaryCard({
    required this.monthlyReceivingAmount,
    required this.totalShares,
    super.key,
  });

  final double? monthlyReceivingAmount;
  final int totalShares;

  double? get _monthlyContributionPerShare {
    final double? amount = monthlyReceivingAmount;

    if (amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        totalShares <= 0) {
      return null;
    }

    return amount / totalShares;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final double? contribution = _monthlyContributionPerShare;
    final bool hasCalculation = contribution != null;

    return Container(
      key: const Key('contribution_summary_card'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.primary.withValues(alpha: 0.10),
            colors.primaryContainer.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              18,
              20,
              18,
              18,
            ),
            child: Column(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: 0.06,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.calculate_outlined,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 13),
                Text(
                  'MONTHLY CONTRIBUTION PER SHARE',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.65,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: hasCalculation
                      ? Row(
                          key: const Key(
                            'calculated_contribution_value',
                          ),
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          crossAxisAlignment:
                              CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              _formatAmount(contribution),
                              style: theme
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w900,
                                  ),
                            ),
                            const SizedBox(width: 6),
                            Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 3),
                              child: Text(
                                'JOD',
                                style: theme.textTheme.labelLarge
                                    ?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'Enter an amount to calculate',
                          key: const Key(
                            'contribution_calculation_placeholder',
                          ),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasCalculation
                      ? '${_formatAmount(monthlyReceivingAmount!)} JOD '
                          '÷ $totalShares shares'
                      : 'The contribution is calculated automatically '
                          'from the receiving amount and total shares.',
                  key: const Key(
                    'contribution_calculation_breakdown',
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.payments_outlined,
                    label: 'RECEIVING AMOUNT',
                    value: monthlyReceivingAmount == null
                        ? 'Not entered'
                        : '${_formatAmount(
                            monthlyReceivingAmount!,
                          )} JOD',
                    valueKey: const Key(
                      'summary_receiving_amount',
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 42,
                  color: colors.outlineVariant.withValues(
                    alpha: 0.55,
                  ),
                ),
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.pie_chart_outline_rounded,
                    label: 'SHARES / CYCLES',
                    value: '$totalShares / $totalShares',
                    valueKey: const Key(
                      'summary_shares_cycles',
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              14,
              11,
              14,
              12,
            ),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.55),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This is a preview calculation. The backend '
                    'will validate all amounts before creation.',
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
      ),
    );
  }

  static String _formatAmount(double amount) {
    final bool hasDecimals = amount != amount.roundToDouble();
    final String raw = amount.toStringAsFixed(
      hasDecimals ? 2 : 0,
    );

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
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final IconData icon;
  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9),
      child: Column(
        children: <Widget>[
          Icon(
            icon,
            size: 20,
            color: colors.primary,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            key: valueKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}