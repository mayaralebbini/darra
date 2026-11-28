import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_payment_details_models.dart';
import '../providers/wallet_payment_details_provider.dart';

class WalletPaymentDetailsScreen extends ConsumerWidget {
  const WalletPaymentDetailsScreen({super.key, required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WalletPaymentDetails> asyncDetails = ref.watch(
      walletPaymentDetailsProvider(paymentId),
    );

    return asyncDetails.when(
      loading: () => const _PaymentDetailsLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final WalletPaymentDetailsFailure failure =
            error is WalletPaymentDetailsFailure
            ? error
            : WalletPaymentDetailsFailure.unknown();

        return _PaymentDetailsErrorView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.invalidate(walletPaymentDetailsProvider(paymentId));
                }
              : null,
        );
      },
      data: (WalletPaymentDetails details) {
        return _PaymentDetailsContent(details: details);
      },
    );
  }
}

class _PaymentDetailsContent extends StatelessWidget {
  const _PaymentDetailsContent({required this.details});

  final WalletPaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('wallet-payment-details-content'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: <Widget>[
        _PaymentHero(details: details),
        const SizedBox(height: 22),
        _PaymentInfoCard(details: details),
        const SizedBox(height: 18),
        _PaymentTimelineCard(details: details),
        if (_statusMessage(details.status) != null) ...<Widget>[
          const SizedBox(height: 16),
          _PaymentStatusMessage(status: details.status),
        ],
        if (details.canOpenSourceDetails) ...<Widget>[
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('wallet-payment-open-source'),
              onPressed: () => _openSource(context, details),
              icon: Icon(
                details.source.module == WalletTransactionModule.jam3ete
                    ? Icons.groups_outlined
                    : Icons.home_work_outlined,
              ),
              label: Text(
                details.source.module == WalletTransactionModule.jam3ete
                    ? context.l10n.viewJam3eteDetailsUpper
                    : context.l10n.viewRentalContractUpper,
              ),
            ),
          ),
        ],
        if (details.canOpenTransactionDetails) ...<Widget>[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('wallet-payment-open-transaction'),
              onPressed: () {
                context.push(
                  AppRoutes.walletTransactionDetails(
                    details.normalizedTransactionId!,
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(context.l10n.viewTransactionDetailsUpper),
            ),
          ),
        ],
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            key: const Key('wallet-payment-back-wallet'),
            onPressed: () => context.go(AppRoutes.wallet),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: Text(context.l10n.backToWalletUpper),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          key: const Key('wallet-payment-training-notice'),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.school_outlined, size: 20, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.paymentTrainingNotice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openSource(BuildContext context, WalletPaymentDetails details) {
    if (!details.canOpenSourceDetails) {
      return;
    }

    final String sourceId = details.source.normalizedObjectId;

    switch (details.source.module) {
      case WalletTransactionModule.jam3ete:
        context.push('/associations/$sourceId');
        return;

      case WalletTransactionModule.rentals:
        context.push('/rentals/$sourceId');
        return;
    }
  }
}

class _PaymentHero extends StatelessWidget {
  const _PaymentHero({required this.details});

  final WalletPaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color statusColor = _statusColor(context, details.status);

    return Column(
      children: <Widget>[
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: statusColor.withValues(alpha: 0.25),
              width: 3,
            ),
          ),
          child: Center(
            child: Icon(
              _statusIcon(details.status),
              key: Key(
                'wallet-payment-hero-status-'
                '${details.status.apiValue.toLowerCase()}',
              ),
              size: 42,
              color: statusColor,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          context.l10n.paymentUpper,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w800,
            letterSpacing: L10n.tracking(0.8),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${_formatAmount(details.amount)} '
          '${details.normalizedCurrencyCode}',
          key: const Key('wallet-payment-details-amount'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 7),
        _PaymentStatusBadge(status: details.status),
        const SizedBox(height: 7),
        Text(
          details.normalizedPaymentNumber,
          key: const Key('wallet-payment-number-hero'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PaymentInfoCard extends StatelessWidget {
  const _PaymentInfoCard({required this.details});

  final WalletPaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      key: const Key('wallet-payment-details-card'),
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            _InfoRow(
              label: context.l10n.paymentNumber,
              value: details.normalizedPaymentNumber,
              icon: Icons.tag_outlined,
            ),
            const SizedBox(height: 18),
            _InfoRow(
              label: context.l10n.dueDate,
              value: _formatDate(context, details.dueDate),
              icon: Icons.event_outlined,
            ),
            const SizedBox(height: 18),
            _CoverageRow(coverage: details.coverage),
            const SizedBox(height: 18),
            _InfoRow(
              label: context.l10n.sourceModule,
              value: details.source.module.displayLabel,
              icon: details.source.module == WalletTransactionModule.jam3ete
                  ? Icons.groups_outlined
                  : Icons.home_work_outlined,
            ),
            const SizedBox(height: 18),
            _RelatedSourceRow(details: details),
            if (details.paidAt != null) ...<Widget>[
              const SizedBox(height: 18),
              _InfoRow(
                label: context.l10n.paidAt,
                value: _formatDateTime(context, details.paidAt!),
                icon: Icons.check_circle_outline,
              ),
            ],
            if (details.hasTransactionReference) ...<Widget>[
              const SizedBox(height: 18),
              _InfoRow(
                label: context.l10n.relatedTransaction,
                value: details.normalizedTransactionId!,
                icon: Icons.receipt_long_outlined,
              ),
            ],
            const SizedBox(height: 18),
            Divider(color: colors.surfaceContainer),
            const SizedBox(height: 12),
            _PaymentReferenceRow(paymentId: details.normalizedPaymentId),
          ],
        ),
      ),
    );
  }
}

class _CoverageRow extends StatelessWidget {
  const _CoverageRow({required this.coverage});

  final WalletPaymentCoverage coverage;

  @override
  Widget build(BuildContext context) {
    switch (coverage) {
      case WalletRentalPaymentCoverage rentalCoverage:
        return _InfoRow(
          label: context.l10n.coveredPeriod,
          value:
              '${_formatDate(context, rentalCoverage.periodStart)}'
              ' – '
              '${_formatDate(context, rentalCoverage.periodEnd)}',
          icon: Icons.date_range_outlined,
        );

      case WalletJam3etePaymentCoverage jam3eteCoverage:
        return _InfoRow(
          label: context.l10n.jam3eteCycle,
          value: context.l10n.cycleAndShare(
            jam3eteCoverage.cycleNumber,
            jam3eteCoverage.shareNumber,
          ),
          icon: Icons.autorenew_outlined,
        );
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Icon(icon, size: 19, color: colors.onSurfaceVariant),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RelatedSourceRow extends StatelessWidget {
  const _RelatedSourceRow({required this.details});

  final WalletPaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.relatedTo,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: <Widget>[
            Icon(
              details.canOpenSourceDetails
                  ? Icons.link
                  : Icons.link_off_outlined,
              size: 19,
              color: details.canOpenSourceDetails
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                details.source.normalizedDisplayName,
                key: const Key('wallet-payment-source-name'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: details.canOpenSourceDetails
                      ? colors.primary
                      : colors.onSurface,
                  fontWeight: FontWeight.w600,
                  decoration: details.canOpenSourceDetails
                      ? TextDecoration.underline
                      : null,
                ),
              ),
            ),
          ],
        ),
        if (!details.canOpenSourceDetails) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            context.l10n.sourceDetailsUnavailable,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _PaymentReferenceRow extends StatelessWidget {
  const _PaymentReferenceRow({required this.paymentId});

  final String paymentId;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.paymentId,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: <Widget>[
            Expanded(
              child: SelectableText(
                paymentId,
                key: const Key('wallet-payment-id'),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 10),
            TextButton.icon(
              key: const Key('wallet-payment-copy-id'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: paymentId));

                if (!context.mounted) {
                  return;
                }

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(context.l10n.paymentIdCopied)),
                  );
              },
              icon: const Icon(Icons.content_copy, size: 18),
              label: Text(context.l10n.copyUpper),
            ),
          ],
        ),
      ],
    );
  }
}

class _PaymentTimelineCard extends StatelessWidget {
  const _PaymentTimelineCard({required this.details});

  final WalletPaymentDetails details;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      key: const Key('wallet-payment-timeline-card'),
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.timeline_outlined, size: 20, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  context.l10n.paymentStatusTimeline,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 18),
            for (
              int index = 0;
              index < details.timeline.length;
              index++
            ) ...<Widget>[
              _TimelineItem(
                event: details.timeline[index],
                isLast: index == details.timeline.length - 1,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event, required this.isLast});

  final WalletPaymentTimelineEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color statusColor = _statusColor(context, event.status);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 30,
          child: Column(
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor.withValues(alpha: 0.12),
                ),
                child: Icon(
                  _statusIcon(event.status),
                  size: 16,
                  color: statusColor,
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 38,
                  color: colors.surfaceContainerHighest,
                ),
            ],
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 3, bottom: isLast ? 0 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.status.displayLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDateTime(context, event.occurredAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentStatusMessage extends StatelessWidget {
  const _PaymentStatusMessage({required this.status});

  final WalletPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String message = _statusMessage(status)!;

    return Container(
      key: Key(
        'wallet-payment-status-message-'
        '${status.apiValue.toLowerCase()}',
      ),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: status == WalletPaymentStatus.overdue
            ? colors.errorContainer
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            status == WalletPaymentStatus.overdue
                ? Icons.warning_amber_rounded
                : Icons.info_outline,
            size: 21,
            color: _statusColor(context, status),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  const _PaymentStatusBadge({required this.status});

  final WalletPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color foreground, Color background) = _statusBadgeColors(
      context,
      status,
    );

    return Container(
      key: Key(
        'wallet-payment-details-status-'
        '${status.apiValue.toLowerCase()}',
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.displayLabel.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: 10,
          letterSpacing: L10n.tracking(0.3),
        ),
      ),
    );
  }
}

class _PaymentDetailsLoadingView extends StatelessWidget {
  const _PaymentDetailsLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('wallet-payment-details-loading'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: const <Widget>[
        Center(child: _SkeletonBlock(width: 92, height: 92, circular: true)),
        SizedBox(height: 14),
        Center(child: _SkeletonBlock(width: 100, height: 14)),
        SizedBox(height: 10),
        Center(child: _SkeletonBlock(width: 180, height: 28)),
        SizedBox(height: 10),
        Center(child: _SkeletonBlock(width: 85, height: 24)),
        SizedBox(height: 22),
        _SkeletonBlock(height: 360),
        SizedBox(height: 18),
        _SkeletonBlock(height: 210),
        SizedBox(height: 18),
        _SkeletonBlock(height: 48),
        SizedBox(height: 10),
        _SkeletonBlock(height: 48),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.height,
    this.width,
    this.circular = false,
  });

  final double height;
  final double? width;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(12),
      ),
    );
  }
}

class _PaymentDetailsErrorView extends StatelessWidget {
  const _PaymentDetailsErrorView({
    required this.failure,
    required this.onRetry,
  });

  final WalletPaymentDetailsFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final bool authenticationRequired =
        failure.type == WalletPaymentDetailsFailureType.authenticationRequired;

    final bool forbidden =
        failure.type == WalletPaymentDetailsFailureType.forbidden;

    final bool notFound =
        failure.type == WalletPaymentDetailsFailureType.notFound;

    final IconData icon = switch (failure.type) {
      WalletPaymentDetailsFailureType.authenticationRequired =>
        Icons.lock_outline,

      WalletPaymentDetailsFailureType.forbidden => Icons.shield_outlined,

      WalletPaymentDetailsFailureType.notFound => Icons.payments_outlined,

      WalletPaymentDetailsFailureType.network => Icons.cloud_off_outlined,

      WalletPaymentDetailsFailureType.unavailable ||
      WalletPaymentDetailsFailureType.inconsistentResponse ||
      WalletPaymentDetailsFailureType.server ||
      WalletPaymentDetailsFailureType.unknown => Icons.error_outline_rounded,
    };

    final String title = switch (failure.type) {
      WalletPaymentDetailsFailureType.authenticationRequired =>
        context.l10n.sessionRequired,

      WalletPaymentDetailsFailureType.forbidden =>
        context.l10n.accessRestricted,

      WalletPaymentDetailsFailureType.notFound =>
        context.l10n.paymentNotFoundTitle,

      WalletPaymentDetailsFailureType.network => context.l10n.connectionProblem,

      WalletPaymentDetailsFailureType.unavailable =>
        context.l10n.paymentUnavailable,

      WalletPaymentDetailsFailureType.inconsistentResponse =>
        context.l10n.unableToVerifyPayment,

      WalletPaymentDetailsFailureType.server =>
        context.l10n.unableToLoadPayment,

      WalletPaymentDetailsFailureType.unknown =>
        context.l10n.unableToLoadPayment,
    };

    return ListView(
      key: Key('wallet-payment-details-error-${failure.type.name}'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      children: <Widget>[
        Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          failure.message,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        if (authenticationRequired)
          FilledButton(
            key: const Key('wallet-payment-details-sign-in'),
            onPressed: () => context.go(AppRoutes.login),
            child: Text(context.l10n.signInUpper),
          )
        else if (forbidden || notFound)
          FilledButton(
            key: const Key('wallet-payment-details-back-wallet'),
            onPressed: () => context.go(AppRoutes.wallet),
            child: Text(context.l10n.backToWalletUpper),
          )
        else if (onRetry != null)
          FilledButton.icon(
            key: const Key('wallet-payment-details-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retryUpper),
          ),
      ],
    );
  }
}

IconData _statusIcon(WalletPaymentStatus status) {
  return switch (status) {
    WalletPaymentStatus.scheduled => Icons.schedule_outlined,
    WalletPaymentStatus.due => Icons.event_available_outlined,
    WalletPaymentStatus.processing => Icons.sync,
    WalletPaymentStatus.paid => Icons.check_circle,
    WalletPaymentStatus.failed => Icons.error,
    WalletPaymentStatus.retrying => Icons.refresh,
    WalletPaymentStatus.overdue => Icons.warning_amber_rounded,
  };
}

Color _statusColor(BuildContext context, WalletPaymentStatus status) {
  final ColorScheme colors = Theme.of(context).colorScheme;

  return switch (status) {
    WalletPaymentStatus.scheduled => colors.primary,
    WalletPaymentStatus.due => const Color(0xFF7A5200),
    WalletPaymentStatus.processing => colors.primary,
    WalletPaymentStatus.paid => const Color(0xFF2E7D32),
    WalletPaymentStatus.failed => colors.error,
    WalletPaymentStatus.retrying => const Color(0xFF8A4B08),
    WalletPaymentStatus.overdue => colors.error,
  };
}

(Color, Color) _statusBadgeColors(
  BuildContext context,
  WalletPaymentStatus status,
) {
  final ColorScheme colors = Theme.of(context).colorScheme;

  return switch (status) {
    WalletPaymentStatus.scheduled => (colors.primary, colors.primaryContainer),

    WalletPaymentStatus.due => (
      const Color(0xFF7A5200),
      const Color(0xFFFFF3D5),
    ),

    WalletPaymentStatus.processing => (colors.primary, colors.primaryContainer),

    WalletPaymentStatus.paid => (
      const Color(0xFF2E7D32),
      const Color(0xFFE8F5E9),
    ),

    WalletPaymentStatus.failed => (colors.error, colors.errorContainer),

    WalletPaymentStatus.retrying => (
      const Color(0xFF8A4B08),
      const Color(0xFFFFEDD7),
    ),

    WalletPaymentStatus.overdue => (colors.error, colors.errorContainer),
  };
}

String? _statusMessage(WalletPaymentStatus status) {
  return switch (status) {
    WalletPaymentStatus.failed => L10n.current.paymentNotCompletedNotice,

    WalletPaymentStatus.overdue => L10n.current.paymentOverdueNotice,

    WalletPaymentStatus.scheduled ||
    WalletPaymentStatus.due ||
    WalletPaymentStatus.processing ||
    WalletPaymentStatus.paid ||
    WalletPaymentStatus.retrying => null,
  };
}

String _formatDate(BuildContext context, DateTime value) {
  return MaterialLocalizations.of(context).formatMediumDate(value);
}

String _formatDateTime(BuildContext context, DateTime value) {
  final MaterialLocalizations localizations = MaterialLocalizations.of(context);

  final String date = localizations.formatMediumDate(value);
  final String time = TimeOfDay.fromDateTime(value).format(context);

  return '$date, $time';
}

String _formatAmount(double value) {
  final String fixed = value.toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final String whole = parts.first;
  final StringBuffer buffer = StringBuffer();

  for (int index = 0; index < whole.length; index++) {
    if (index > 0 && (whole.length - index) % 3 == 0) {
      buffer.write(',');
    }

    buffer.write(whole[index]);
  }

  return '$buffer.${parts.last}';
}
