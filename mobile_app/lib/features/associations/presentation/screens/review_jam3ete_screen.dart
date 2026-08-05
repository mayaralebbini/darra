import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_creation_error_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_review_details.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_review_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ReviewJam3eteScreen extends ConsumerWidget {
  const ReviewJam3eteScreen({super.key});

  static const String createRoute = '/associations/create';
  static const String successRoute = '/associations/create/success';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Jam3eteCreationDraft draft = ref.watch(jam3eteCreationDraftProvider);

    final Jam3eteCreationSubmissionState submissionState = ref.watch(
      jam3eteCreationProvider,
    );

    final bool hasDraftContent = _hasDraftContent(draft);
    final bool isDraftValid = draft.isValid();
    final bool isCreating = submissionState.isCreating;
    final bool hasFailure = submissionState.hasFailure;

    return PopScope(
      canPop: !isCreating,
      child: Scaffold(
        key: const Key('review_jam3ete_screen'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          top: false,
          bottom: false,
          child: hasDraftContent && isDraftValid
              ? _ValidDraftContent(
                  draft: draft,
                  submissionState: submissionState,
                  onEditDraft: () {
                    _openCreationForm(context, ref);
                  },
                  onRetry: () {
                    _confirmAndCreate(context, ref, draft);
                  },
                )
              : _DraftUnavailableState(
                  hasDraftContent: hasDraftContent,
                  onOpenCreationForm: () {
                    _openCreationForm(context, ref);
                  },
                ),
        ),
        bottomNavigationBar: hasDraftContent && isDraftValid && !hasFailure
            ? _ReviewBottomActions(
                isCreating: isCreating,
                onEdit: () {
                  _openCreationForm(context, ref);
                },
                onConfirm: () {
                  _confirmAndCreate(context, ref, draft);
                },
              )
            : null,
      ),
    );
  }

  bool _hasDraftContent(Jam3eteCreationDraft draft) {
    return draft.name.trim().isNotEmpty ||
        draft.monthlyReceivingAmount != null ||
        draft.startDate != null ||
        draft.description.trim().isNotEmpty ||
        draft.conditions.trim().isNotEmpty;
  }

  void _openCreationForm(BuildContext context, WidgetRef ref) {
    ref.read(jam3eteCreationProvider.notifier).clearFailure();

    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go(createRoute);
  }

  Future<void> _confirmAndCreate(
    BuildContext context,
    WidgetRef ref,
    Jam3eteCreationDraft draft,
  ) async {
    final Jam3eteCreationResult? result = await ref
        .read(jam3eteCreationProvider.notifier)
        .createJam3ete(draft);

    if (!context.mounted || result == null) {
      return;
    }

    context.go(successRoute, extra: result);
  }
}

class _ValidDraftContent extends StatelessWidget {
  const _ValidDraftContent({
    required this.draft,
    required this.submissionState,
    required this.onEditDraft,
    required this.onRetry,
  });

  final Jam3eteCreationDraft draft;
  final Jam3eteCreationSubmissionState submissionState;
  final VoidCallback onEditDraft;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Jam3eteCreationFailure? failure = submissionState.error;

    return ListView(
      key: const Key('review_jam3ete_content'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
      children: <Widget>[
        Jam3eteReviewHeader(draft: draft),
        const SizedBox(height: 22),
        Jam3eteReviewDetails(draft: draft),
        if (failure != null) ...<Widget>[
          const SizedBox(height: 18),
          Jam3eteCreationErrorCard(
            failure: failure,
            onEditDraft: onEditDraft,
            onRetry: failure.canRetry ? onRetry : null,
          ),
        ],
      ],
    );
  }
}

class _ReviewBottomActions extends StatelessWidget {
  const _ReviewBottomActions({
    required this.isCreating,
    required this.onEdit,
    required this.onConfirm,
  });

  final bool isCreating;
  final VoidCallback onEdit;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Material(
      color: colors.surface.withValues(alpha: 0.97),
      elevation: 12,
      shadowColor: colors.shadow.withValues(alpha: 0.12),
      child: SafeArea(
        top: false,
        child: Container(
          key: const Key('review_jam3ete_bottom_actions'),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: colors.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('edit_jam3ete_draft_button'),
                  onPressed: isCreating ? null : onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  key: const Key('confirm_create_jam3ete_button'),
                  onPressed: isCreating ? null : onConfirm,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: isCreating
                        ? const Row(
                            key: Key('creating_jam3ete_indicator'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text('Creating Jam3ete...'),
                            ],
                          )
                        : const Row(
                            key: Key('confirm_create_jam3ete_label'),
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(Icons.check_circle_outline_rounded),
                              SizedBox(width: 8),
                              Text('Confirm & Create'),
                            ],
                          ),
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

class _DraftUnavailableState extends StatelessWidget {
  const _DraftUnavailableState({
    required this.hasDraftContent,
    required this.onOpenCreationForm,
  });

  final bool hasDraftContent;
  final VoidCallback onOpenCreationForm;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final String title = hasDraftContent
        ? 'Draft Needs Attention'
        : 'Creation Draft Not Found';

    final String message = hasDraftContent
        ? 'Some creation information is missing or no longer valid. '
              'Return to the form and review the required fields.'
        : 'Return to Create Jam3ete and complete the creation form '
              'before opening the review screen.';

    final String buttonLabel = hasDraftContent
        ? 'Edit Draft'
        : 'Start Creation';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Container(
          key: const Key('jam3ete_draft_unavailable_state'),
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasDraftContent
                      ? Icons.edit_note_rounded
                      : Icons.drafts_outlined,
                  size: 35,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                key: const Key('jam3ete_draft_unavailable_title'),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                key: const Key('jam3ete_draft_unavailable_message'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const Key('open_jam3ete_creation_form_button'),
                onPressed: onOpenCreationForm,
                icon: Icon(
                  hasDraftContent
                      ? Icons.edit_outlined
                      : Icons.add_circle_outline_rounded,
                ),
                label: Text(buttonLabel),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
