import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:flutter/material.dart';

class Jam3eteCreationErrorCard extends StatelessWidget {
  const Jam3eteCreationErrorCard({
    required this.failure,
    required this.onEditDraft,
    this.onRetry,
    super.key,
  });

  final Jam3eteCreationFailure failure;
  final VoidCallback onEditDraft;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('jam3ete_creation_error_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.error.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForFailure(failure.type),
                  color: colors.error,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      failure.title,
                      key: const Key('jam3ete_creation_error_title'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      failure.message,
                      key: const Key('jam3ete_creation_error_message'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('edit_creation_draft_after_error_button'),
                  onPressed: onEditDraft,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(context.l10n.editDraft),
                ),
              ),
              if (failure.canRetry && onRetry != null) ...<Widget>[
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('retry_jam3ete_creation_button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(context.l10n.tryAgain),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconForFailure(Jam3eteCreationFailureType type) {
    return switch (type) {
      Jam3eteCreationFailureType.invalidDraft => Icons.edit_note_rounded,
      Jam3eteCreationFailureType.conflict => Icons.warning_amber_rounded,
      Jam3eteCreationFailureType.network => Icons.cloud_off_outlined,
      Jam3eteCreationFailureType.server => Icons.dns_outlined,
      Jam3eteCreationFailureType.unexpected => Icons.error_outline_rounded,
    };
  }
}
