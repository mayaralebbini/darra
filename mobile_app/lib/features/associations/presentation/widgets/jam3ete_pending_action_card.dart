import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/material.dart';

class Jam3etePendingActionCard extends StatelessWidget {
  const Jam3etePendingActionCard({
    required this.action,
    required this.onReview,
    super.key,
  });

  final AssociationPendingAction action;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool isInvitation =
        action.type == AssociationPendingActionType.invitation;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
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
                  color: isInvitation
                      ? colors.primary.withValues(alpha: 0.1)
                      : const Color(0xFFFFF1D6),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isInvitation
                      ? Icons.mail_outline_rounded
                      : Icons.person_add_alt_1_outlined,
                  color: isInvitation
                      ? colors.primary
                      : const Color(0xFF7E5700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      action.type.label.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: L10n.tracking(0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      action.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      action.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.tonalIcon(
              onPressed: onReview,
              icon: const Icon(Icons.rate_review_outlined, size: 19),
              label: Text(context.l10n.review),
            ),
          ),
        ],
      ),
    );
  }
}
