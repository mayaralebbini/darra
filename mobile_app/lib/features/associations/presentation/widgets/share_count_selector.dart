import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:flutter/material.dart';

class ShareCountSelector extends StatelessWidget {
  const ShareCountSelector({
    required this.totalShares,
    required this.onIncrement,
    required this.onDecrement,
    super.key,
  });

  final int totalShares;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  bool get _canDecrement {
    return totalShares >
        Jam3eteCreationDraft.minimumShares;
  }

  bool get _canIncrement {
    return totalShares <
        Jam3eteCreationDraft.maximumShares;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _ValueSection(
                title: 'TOTAL SHARES',
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(
                        alpha: 0.65,
                      ),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      _CounterButton(
                        key: const Key(
                          'decrement_total_shares_button',
                        ),
                        icon: Icons.remove_rounded,
                        tooltip: 'Remove one share',
                        onPressed:
                            _canDecrement ? onDecrement : null,
                      ),
                      Expanded(
                        child: Semantics(
                          label:
                              '$totalShares total shares',
                          child: Text(
                            '$totalShares',
                            key: const Key(
                              'total_shares_value',
                            ),
                            textAlign: TextAlign.center,
                            style:
                                theme.textTheme.titleMedium
                                    ?.copyWith(
                                      color: colors.onSurface,
                                      fontWeight:
                                          FontWeight.w800,
                                    ),
                          ),
                        ),
                      ),
                      _CounterButton(
                        key: const Key(
                          'increment_total_shares_button',
                        ),
                        icon: Icons.add_rounded,
                        tooltip: 'Add one share',
                        onPressed:
                            _canIncrement ? onIncrement : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ValueSection(
                title: 'MONTHLY CYCLES',
                child: Container(
                  key: const Key(
                    'monthly_cycles_read_only',
                  ),
                  height: 54,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.autorenew_rounded,
                        size: 20,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '$totalShares',
                        key: const Key(
                          'monthly_cycles_value',
                        ),
                        style:
                            theme.textTheme.titleMedium?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'months',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              theme.textTheme.bodySmall?.copyWith(
                                color:
                                    colors.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.info_outline_rounded,
              size: 17,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'Each share represents one receiving turn, '
                'so the number of monthly cycles always '
                'matches the total shares.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ValueSection extends StatelessWidget {
  const _ValueSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.65,
          ),
        ),
        const SizedBox(height: 9),
        child,
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  const _CounterButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors =
        Theme.of(context).colorScheme;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints.tightFor(
        width: 40,
        height: 40,
      ),
      style: IconButton.styleFrom(
        backgroundColor: onPressed == null
            ? colors.surfaceContainer
            : colors.primaryContainer.withValues(
                alpha: 0.14,
              ),
        foregroundColor: onPressed == null
            ? colors.outline
            : colors.primary,
        disabledForegroundColor: colors.outline,
      ),
      icon: Icon(
        icon,
        size: 21,
      ),
    );
  }
}