import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:flutter/material.dart';

class Jam3eteDetailsHeader extends StatelessWidget {
  const Jam3eteDetailsHeader({required this.details, super.key});

  final AssociationDetails details;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SizedBox(
      height: 292,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[colors.primary, colors.primaryContainer],
              ),
            ),
            child: Stack(
              children: <Widget>[
                Positioned(
                  right: -30,
                  top: -26,
                  child: _DecorativeCircle(
                    size: 150,
                    color: colors.onPrimary.withValues(alpha: 0.08),
                  ),
                ),
                Positioned(
                  left: -34,
                  bottom: -45,
                  child: _DecorativeCircle(
                    size: 135,
                    color: colors.onPrimary.withValues(alpha: 0.06),
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.groups_2_rounded,
                    size: 78,
                    color: colors.onPrimary.withValues(alpha: 0.82),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  bottom: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          details.visibility == AssociationVisibility.public
                              ? Icons.public_rounded
                              : Icons.lock_outline_rounded,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          details.visibility.label,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 158,
            left: 20,
            right: 20,
            child: Material(
              color: colors.surfaceContainerLowest,
              elevation: 3,
              shadowColor: Colors.black.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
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
                                details.name,
                                key: const Key('jam3ete_details_name'),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                context.l10n.ownerWithName(details.ownerName),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        _StatusBadge(status: details.status),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            context.l10n.fillingProgressUpper,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: L10n.tracking(0.45),
                            ),
                          ),
                        ),
                        Text(
                          context.l10n.sharesFilledOf(
                            details.filledShares,
                            details.totalShares,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: LinearProgressIndicator(
                        minHeight: 8,
                        value: details.fillProgress,
                        backgroundColor: colors.surfaceContainerHigh,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        _availabilityText(details.availableShares),
                        key: const Key('jam3ete_details_availability'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: details.availableShares <= 1
                              ? colors.error
                              : colors.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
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
    );
  }

  String _availabilityText(int availableShares) {
    return L10n.current.availabilityText(availableShares);
  }
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final AssociationLifecycleStatus status;

  @override
  Widget build(BuildContext context) {
    final (
      Color background,
      Color foreground,
      IconData icon,
    ) = switch (status) {
      AssociationLifecycleStatus.draft => (
        const Color(0xFFE9E9EE),
        const Color(0xFF454652),
        Icons.edit_note_rounded,
      ),
      AssociationLifecycleStatus.openForJoining => (
        const Color(0xFFE2F5E5),
        const Color(0xFF17652A),
        Icons.lock_open_rounded,
      ),
      AssociationLifecycleStatus.full => (
        const Color(0xFFFFDAD6),
        const Color(0xFF93000A),
        Icons.group_off_outlined,
      ),
      AssociationLifecycleStatus.readyToStart => (
        const Color(0xFFFFF1D6),
        const Color(0xFF6A4800),
        Icons.schedule_rounded,
      ),
      AssociationLifecycleStatus.active => (
        const Color(0xFFE5E7FF),
        const Color(0xFF000666),
        Icons.play_circle_outline_rounded,
      ),
      AssociationLifecycleStatus.suspended => (
        const Color(0xFFFFE8D8),
        const Color(0xFF7A3E00),
        Icons.pause_circle_outline_rounded,
      ),
      AssociationLifecycleStatus.cancelled => (
        const Color(0xFFFFDAD6),
        const Color(0xFF93000A),
        Icons.cancel_outlined,
      ),
      AssociationLifecycleStatus.completed => (
        const Color(0xFFE0F2F1),
        const Color(0xFF00504C),
        Icons.task_alt_rounded,
      ),
    };

    return Container(
      constraints: const BoxConstraints(maxWidth: 145),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              status.label.toUpperCase(),
              maxLines: 2,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
                letterSpacing: L10n.tracking(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
