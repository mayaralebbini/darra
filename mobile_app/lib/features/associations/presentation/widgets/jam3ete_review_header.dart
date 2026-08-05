import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:flutter/material.dart';

class Jam3eteReviewHeader extends StatelessWidget {
  const Jam3eteReviewHeader({
    required this.draft,
    super.key,
  });

  final Jam3eteCreationDraft draft;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final bool isPrivate =
        draft.type == Jam3eteCreationType.privateGroup;

    return Container(
      key: const Key('jam3ete_review_header'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.primary,
            colors.primaryContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -34,
            top: -42,
            child: Container(
              width: 145,
              height: 145,
              decoration: BoxDecoration(
                color: colors.onPrimary.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -30,
            bottom: -58,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: colors.onPrimary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: colors.onPrimary.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.fact_check_outlined,
                      color: colors.onPrimary,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'READY FOR REVIEW',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onPrimary.withValues(
                              alpha: 0.78,
                            ),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Review before creation',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onPrimary.withValues(
                              alpha: 0.86,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    key: const Key(
                      'jam3ete_review_visibility_badge',
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.onPrimary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: colors.onPrimary.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          isPrivate
                              ? Icons.lock_outline_rounded
                              : Icons.public_rounded,
                          size: 15,
                          color: colors.onPrimary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          draft.type.label.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              Text(
                draft.name.trim(),
                key: const Key('jam3ete_review_name'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                isPrivate
                    ? 'Accessible using a private code or invitation.'
                    : 'Visible in the Public Jam3ete directory.',
                key: const Key(
                  'jam3ete_review_visibility_description',
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onPrimary.withValues(alpha: 0.84),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 17),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.onPrimary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.info_outline_rounded,
                      size: 19,
                      color: colors.onPrimary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Review all information carefully. '
                        'Nothing has been created yet.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onPrimary.withValues(
                            alpha: 0.86,
                          ),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}