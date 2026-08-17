import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/mock_payment_card_models.dart';
import '../providers/mock_payment_card_provider.dart';

class MockPaymentCardScreen extends ConsumerWidget {
  const MockPaymentCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DarraProfileSummary> profileAsync = ref.watch(
      profileProvider,
    );

    return profileAsync.when(
      loading: () => const _MockCardLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final DarraProfileFailure failure = error is DarraProfileFailure
            ? error
            : DarraProfileFailure.unknown();

        return _ProfileGateFailureView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.read(profileProvider.notifier).refresh();
                }
              : null,
        );
      },
      data: (DarraProfileSummary profile) {
        if (!profile.permissions.canManageMockCard) {
          return const _MockCardForbiddenView();
        }

        final AsyncValue<MockPaymentCardViewState> cardAsync = ref.watch(
          mockPaymentCardProvider,
        );

        return cardAsync.when(
          loading: () => const _MockCardLoadingView(),
          error: (Object error, StackTrace stackTrace) {
            final MockPaymentCardFailure failure =
                error is MockPaymentCardFailure
                ? error
                : MockPaymentCardFailure.unknown();

            return _MockCardFailureView(
              failure: failure,
              onRetry: failure.canRetry
                  ? () {
                      ref.read(mockPaymentCardProvider.notifier).refresh();
                    }
                  : null,
            );
          },
          data: (MockPaymentCardViewState viewState) {
            return RefreshIndicator(
              onRefresh: () {
                return ref.read(mockPaymentCardProvider.notifier).refresh();
              },
              child: ListView(
                key: const Key('mock-payment-card-content'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                children: <Widget>[
                  if (viewState.actionFailure != null) ...<Widget>[
                    _ActionFailureBanner(
                      failure: viewState.actionFailure!,
                      onDismiss: () {
                        ref
                            .read(mockPaymentCardProvider.notifier)
                            .clearActionFailure();
                      },
                    ),
                    const SizedBox(height: 18),
                  ],
                  if (viewState.card == null)
                    _EmptyMockCardState(
                      isCreating: viewState.isCreating,
                      onCreate: () {
                        _createCard(context, ref);
                      },
                    )
                  else
                    _ActiveMockCardState(
                      card: viewState.card!,
                      holderName: profile.normalizedFullName,
                      isRemoving: viewState.isRemoving,
                      onRemove: () {
                        _confirmRemove(context, ref);
                      },
                    ),
                  const SizedBox(height: 22),
                  const _TrainingSafetyNotice(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _createCard(BuildContext context, WidgetRef ref) async {
    final bool created = await ref
        .read(mockPaymentCardProvider.notifier)
        .create();

    if (!context.mounted || !created) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Mock card created.')));
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove Mock Card?'),
          content: const Text(
            'This removes the demo payment method from your account. '
            'Past simulated payments and transactions will not be affected.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Remove'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final bool removed = await ref
        .read(mockPaymentCardProvider.notifier)
        .remove();

    if (!context.mounted || !removed) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Mock card removed.')));
  }
}

class _ActiveMockCardState extends StatelessWidget {
  const _ActiveMockCardState({
    required this.card,
    required this.holderName,
    required this.isRemoving,
    required this.onRemove,
  });

  final MockPaymentCard card;
  final String holderName;
  final bool isRemoving;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _MockCardVisual(card: card, holderName: holderName),
        const SizedBox(height: 24),
        Text(
          'Training Payment Method',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'This card is used only for simulated DARRA payment flows.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        _CardDetailsPanel(card: card, holderName: holderName),
        const SizedBox(height: 24),
        FilledButton.tonalIcon(
          key: const Key('mock-card-remove-button'),
          style: FilledButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
            backgroundColor: theme.colorScheme.errorContainer.withValues(
              alpha: 0.35,
            ),
            minimumSize: const Size.fromHeight(54),
          ),
          onPressed: isRemoving ? null : onRemove,
          icon: isRemoving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.delete_outline_rounded),
          label: Text(isRemoving ? 'Removing...' : 'Remove Mock Card'),
        ),
      ],
    );
  }
}

class _MockCardVisual extends StatelessWidget {
  const _MockCardVisual({required this.card, required this.holderName});

  final MockPaymentCard card;
  final String holderName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Semantics(
      label: 'DARRA training mock payment card ending in ${card.last4}',
      child: AspectRatio(
        aspectRatio: 1.58,
        child: DecoratedBox(
          key: const Key('mock-card-visual'),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                colors.primaryContainer,
                colors.primary,
                const Color(0xFF00043D),
              ],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: DefaultTextStyle(
              style: theme.textTheme.bodyLarge!.copyWith(color: Colors.white),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'DARRA',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Text(
                                  'TRAINING / DEMO CARD',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.verified_user_outlined,
                        color: Colors.white70,
                        size: 30,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    card.maskedNumber,
                    key: const Key('mock-card-masked-number'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: _CardLabelValue(
                          label: 'CARD HOLDER',
                          value: holderName,
                        ),
                      ),
                      const SizedBox(width: 16),
                      _CardLabelValue(
                        label: 'EXPIRES',
                        value: card.formattedExpiry,
                        alignEnd: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardLabelValue extends StatelessWidget {
  const _CardLabelValue({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CardDetailsPanel extends StatelessWidget {
  const _CardDetailsPanel({required this.card, required this.holderName});

  final MockPaymentCard card;
  final String holderName;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: <Widget>[
          const _DetailRow(label: 'Card Status', value: 'Active'),
          const Divider(height: 1),
          const _DetailRow(label: 'Card Type', value: 'DARRA Demo'),
          const Divider(height: 1),
          _DetailRow(label: 'Card Holder', value: holderName),
          const Divider(height: 1),
          _DetailRow(label: 'Ending In', value: card.last4),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyMockCardState extends StatelessWidget {
  const _EmptyMockCardState({required this.isCreating, required this.onCreate});

  final bool isCreating;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34),
      child: Column(
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.primaryContainer.withValues(alpha: 0.12),
            ),
            child: SizedBox(
              width: 88,
              height: 88,
              child: Icon(
                Icons.credit_card_off_outlined,
                size: 40,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'No Mock Card',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a demo payment card to use in simulated DARRA payment experiences.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton.icon(
              key: const Key('mock-card-create-button'),
              onPressed: isCreating ? null : onCreate,
              icon: isCreating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_card_rounded),
              label: Text(isCreating ? 'Creating...' : 'Create Mock Card'),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'No real banking or card information is required.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingSafetyNotice extends StatelessWidget {
  const _TrainingSafetyNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'This is a DARRA training card. It contains no real card number, CVV, bank account, or payment credentials.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionFailureBanner extends StatelessWidget {
  const _ActionFailureBanner({required this.failure, required this.onDismiss});

  final MockPaymentCardFailure failure;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.errorContainer.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: <Widget>[
            Icon(Icons.error_outline_rounded, color: colors.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                failure.message,
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _MockCardLoadingView extends StatelessWidget {
  const _MockCardLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('mock-card-loading'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
      children: <Widget>[
        AspectRatio(
          aspectRatio: 1.58,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        const SizedBox(height: 26),
        for (int index = 0; index < 3; index++) ...<Widget>[
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _MockCardFailureView extends StatelessWidget {
  const _MockCardFailureView({required this.failure, required this.onRetry});

  final MockPaymentCardFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool authenticationRequired =
        failure.type == MockPaymentCardFailureType.authenticationRequired;

    return Center(
      child: SingleChildScrollView(
        key: const Key('mock-card-error'),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              authenticationRequired
                  ? Icons.lock_clock_outlined
                  : Icons.credit_card_off_outlined,
              size: 54,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              authenticationRequired
                  ? 'Session Required'
                  : 'Mock Card Unavailable',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            if (authenticationRequired)
              FilledButton(
                onPressed: () {
                  context.go(AppRoutes.login);
                },
                child: const Text('Sign In'),
              )
            else if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  _leaveMockCardScreen(context);
                },
                child: const Text('Back'),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileGateFailureView extends StatelessWidget {
  const _ProfileGateFailureView({required this.failure, required this.onRetry});

  final DarraProfileFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool authenticationRequired =
        failure.type == DarraProfileFailureType.authenticationRequired;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              authenticationRequired
                  ? Icons.lock_clock_outlined
                  : Icons.person_off_outlined,
              size: 52,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              authenticationRequired
                  ? 'Session Required'
                  : 'Profile Unavailable',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            if (authenticationRequired)
              FilledButton(
                onPressed: () {
                  context.go(AppRoutes.login);
                },
                child: const Text('Sign In'),
              )
            else if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  _leaveMockCardScreen(context);
                },
                child: const Text('Back'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MockCardForbiddenView extends StatelessWidget {
  const _MockCardForbiddenView();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.lock_outline_rounded,
              size: 52,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Mock Card Unavailable',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'You are not allowed to manage a mock payment card.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton(
              onPressed: () {
                _leaveMockCardScreen(context);
              },
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }
}

void _leaveMockCardScreen(BuildContext context) {
  if (context.canPop()) {
    context.pop();
    return;
  }

  context.go(AppRoutes.wallet);
}
