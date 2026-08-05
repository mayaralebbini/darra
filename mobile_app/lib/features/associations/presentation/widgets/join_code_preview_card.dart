import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:flutter/material.dart';

class JoinCodePreviewCard extends StatelessWidget {
  const JoinCodePreviewCard({
    required this.preview,
    required this.onViewDetails,
    super.key,
  });

  final JoinCodePreview preview;
  final VoidCallback onViewDetails;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      key: const Key('join_code_preview_card'),
      color: colors.surfaceContainerLowest,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.groups_2_outlined, color: colors.primary),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'PRIVATE JAM3ETE',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preview.name,
                        key: const Key('join_code_preview_name'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2F5E5),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'CODE VERIFIED',
                    style: TextStyle(
                      color: Color(0xFF17652A),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Owner: ${preview.ownerName}',
              key: const Key('join_code_preview_owner'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: _PreviewValue(
                    icon: Icons.payments_outlined,
                    label: 'MONTHLY',
                    value: '${_formatAmount(preview.monthlyContribution)} JOD',
                    supportingText: 'Per share',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PreviewValue(
                    icon: Icons.pie_chart_outline_rounded,
                    label: 'CAPACITY',
                    value: '${preview.filledShares} / ${preview.totalShares}',
                    supportingText: '${preview.availableShares} available',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _PreviewValue(
              icon: Icons.calendar_month_outlined,
              label: 'STARTS',
              value: _formatMonthYear(preview.startDate),
              supportingText: 'Review all conditions before requesting to join',
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Validating this code does not create '
                      'membership or consume the code.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('view_join_code_jam3ete_details_button'),
                onPressed: onViewDetails,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('View Jam3ete Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatAmount(double amount) {
    final String raw = amount.toStringAsFixed(0);

    return raw.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }

  static String _formatMonthYear(DateTime date) {
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.year}';
  }
}

class _PreviewValue extends StatelessWidget {
  const _PreviewValue({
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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: colors.primary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                supportingText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
