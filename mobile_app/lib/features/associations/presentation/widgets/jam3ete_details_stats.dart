import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:flutter/material.dart';

class Jam3eteDetailsStats extends StatelessWidget {
  const Jam3eteDetailsStats({required this.details, super.key});

  final AssociationDetails details;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.25,
      children: <Widget>[
        _StatCard(
          icon: Icons.payments_outlined,
          label: context.l10n.monthlyContributionUpper,
          value: L10n.current.amountJod(
            _formatAmount(details.monthlyContribution),
          ),
          supportingText: context.l10n.perShare,
        ),
        _StatCard(
          icon: Icons.account_balance_wallet_outlined,
          label: context.l10n.receivingAmountUpper,
          value: L10n.current.amountJod(
            _formatAmount(details.monthlyReceivingAmount),
          ),
          supportingText: context.l10n.eachCycle,
        ),
        _StatCard(
          icon: Icons.calendar_month_outlined,
          label: context.l10n.durationUpper,
          value: context.l10n.monthsCount(details.durationMonths),
          supportingText: '${details.totalShares} cycles',
        ),
        _StatCard(
          icon: Icons.event_repeat_rounded,
          label: context.l10n.startsUpper,
          value: _formatMonthYear(details.startDate),
          supportingText: context.l10n.approvedMembersCount(
            details.approvedMembers,
          ),
        ),
      ],
    );
  }

  String _formatAmount(double amount) {
    final String raw = amount.toStringAsFixed(0);

    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }

  String _formatMonthYear(DateTime date) {
    final List<String> months = L10n.monthNames;

    return L10n.current.dateMonthYear(months[date.month - 1], date.year);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.supportingText,
  });

  final IconData icon;
  final String label;
  final String value;
  final String supportingText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 21, color: colors.primary),
            const Spacer(),
            Text(
              label,
              maxLines: 2,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: L10n.tracking(0.4),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              supportingText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
