import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:flutter/material.dart';

class Jam3eteTypeSelector extends StatelessWidget {
  const Jam3eteTypeSelector({
    required this.selectedType,
    required this.onChanged,
    super.key,
  });

  final Jam3eteCreationType selectedType;
  final ValueChanged<Jam3eteCreationType> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'JAM3ETE TYPE',
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: Jam3eteCreationType.values.map(
              (Jam3eteCreationType type) {
                final bool isSelected = selectedType == type;

                return Expanded(
                  child: _TypeOption(
                    type: type,
                    isSelected: isSelected,
                    onPressed: () {
                      onChanged(type);
                    },
                  ),
                );
              },
            ).toList(),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Row(
            key: ValueKey<Jam3eteCreationType>(selectedType),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                selectedType ==
                        Jam3eteCreationType.publicGroup
                    ? Icons.public_rounded
                    : Icons.lock_outline_rounded,
                size: 18,
                color: colors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selectedType.description,
                  key: const Key(
                    'jam3ete_type_description',
                  ),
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
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.type,
    required this.isSelected,
    required this.onPressed,
  });

  final Jam3eteCreationType type;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String semanticLabel =
        '${type.label} Jam3ete type';

    return Semantics(
      button: true,
      selected: isSelected,
      label: semanticLabel,
      child: InkWell(
        key: Key(
          type == Jam3eteCreationType.publicGroup
              ? 'select_public_jam3ete_type'
              : 'select_private_jam3ete_type',
        ),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(11),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 45,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.surfaceContainerLowest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: 0.07,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                type ==
                        Jam3eteCreationType.publicGroup
                    ? Icons.public_rounded
                    : Icons.lock_outline_rounded,
                size: 19,
                color: isSelected
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  type.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? colors.primary
                        : colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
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