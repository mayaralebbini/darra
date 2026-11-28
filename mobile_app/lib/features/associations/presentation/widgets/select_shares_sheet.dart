import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/material.dart';

class SelectSharesSheet extends StatefulWidget {
  const SelectSharesSheet({
    required this.availableShares,
    required this.monthlyContributionPerShare,
    super.key,
  });

  final int availableShares;
  final double monthlyContributionPerShare;

  @override
  State<SelectSharesSheet> createState() => _SelectSharesSheetState();
}

class _SelectSharesSheetState extends State<SelectSharesSheet> {
  int _selectedShares = 1;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final double totalMonthlyContribution =
        widget.monthlyContributionPerShare * _selectedShares;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.outlineVariant,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    context.l10n.selectShares,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.close,
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.chooseSharesOwnerApprove,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.pie_chart_outline_rounded, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.availableSharesLower,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '${widget.availableShares}',
                    key: const Key('select_shares_available_count'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              context.l10n.requestedShares,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  IconButton.filledTonal(
                    key: const Key('select_shares_decrement'),
                    tooltip: context.l10n.decreaseShares,
                    onPressed: _selectedShares > 1
                        ? () {
                            setState(() {
                              _selectedShares--;
                            });
                          }
                        : null,
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  SizedBox(
                    width: 88,
                    child: Text(
                      '$_selectedShares',
                      key: const Key('select_shares_selected_count'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    key: const Key('select_shares_increment'),
                    tooltip: context.l10n.increaseShares,
                    onPressed: _selectedShares < widget.availableShares
                        ? () {
                            setState(() {
                              _selectedShares++;
                            });
                          }
                        : null,
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _CalculationRow(
              label: context.l10n.contributionPerShare,
              value: L10n.current.amountJod(
                _formatAmount(widget.monthlyContributionPerShare),
              ),
            ),
            const SizedBox(height: 10),
            _CalculationRow(
              label: context.l10n.requestedSharesLower,
              value: '$_selectedShares',
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(),
            ),
            _CalculationRow(
              label: context.l10n.totalMonthlyContribution,
              value: L10n.current.amountJod(
                _formatAmount(totalMonthlyContribution),
              ),
              highlighted: true,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    color: colors.primary,
                    size: 21,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.receivingTurnsAssignedByOwner,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: Text(context.l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    key: const Key('submit_join_request_button'),
                    onPressed: widget.availableShares > 0
                        ? () {
                            Navigator.of(context).pop(_selectedShares);
                          }
                        : null,
                    icon: const Icon(Icons.send_outlined),
                    label: Text(context.l10n.submitJoinRequest),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double amount) {
    final String raw = amount.toStringAsFixed(0);

    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }
}

class _CalculationRow extends StatelessWidget {
  const _CalculationRow({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: highlighted ? colors.onSurface : colors.onSurfaceVariant,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: highlighted ? colors.primary : colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
