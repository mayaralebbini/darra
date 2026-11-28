import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_transaction_details_models.dart';
import '../providers/wallet_transaction_details_provider.dart';

class WalletTransactionDetailsScreen extends ConsumerWidget {
  const WalletTransactionDetailsScreen({
    super.key,
    required this.transactionId,
  });

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WalletTransactionDetails> asyncDetails = ref.watch(
      walletTransactionDetailsProvider(transactionId),
    );

    return asyncDetails.when(
      loading: () => const _TransactionDetailsLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final WalletTransactionDetailsFailure failure =
            error is WalletTransactionDetailsFailure
            ? error
            : WalletTransactionDetailsFailure.unknown();

        return _TransactionDetailsErrorView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.invalidate(
                    walletTransactionDetailsProvider(transactionId),
                  );
                }
              : null,
        );
      },
      data: (WalletTransactionDetails details) {
        return _TransactionDetailsContent(details: details);
      },
    );
  }
}

class _TransactionDetailsContent extends StatelessWidget {
  const _TransactionDetailsContent({required this.details});

  final WalletTransactionDetails details;

  @override
  Widget build(BuildContext context) {
    final WalletTransactionRecord transaction = details.transaction;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('wallet-transaction-details-content'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
      children: <Widget>[
        _TransactionHero(
          transaction: transaction,
          currencyCode: details.normalizedCurrencyCode,
        ),
        const SizedBox(height: 22),
        _TransactionInfoCard(
          transaction: transaction,
          currencyCode: details.normalizedCurrencyCode,
        ),
        if (transaction.canOpenSourceDetails) ...<Widget>[
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('wallet-transaction-open-source'),
              onPressed: () => _openSource(context, transaction),
              icon: Icon(
                transaction.module == WalletTransactionModule.jam3ete
                    ? Icons.groups_outlined
                    : Icons.home_work_outlined,
              ),
              label: Text(
                transaction.module == WalletTransactionModule.jam3ete
                    ? context.l10n.viewJam3eteDetailsUpper
                    : context.l10n.viewRentalContractUpper,
              ),
            ),
          ),
        ],
        if (transaction.canOpenPaymentDetails) ...<Widget>[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('wallet-transaction-open-payment'),
              onPressed: () {
                context.push(
                  AppRoutes.walletPaymentDetails(transaction.paymentId!.trim()),
                );
              },
              icon: const Icon(Icons.payments_outlined),
              label: Text(context.l10n.viewPaymentDetailsUpper),
            ),
          ),
        ],
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton.icon(
            key: const Key('wallet-transaction-back-wallet'),
            onPressed: () => context.go(AppRoutes.wallet),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: Text(context.l10n.backToWalletUpper),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          key: const Key('wallet-transaction-training-notice'),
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
                  context.l10n.transactionTrainingNotice,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openSource(BuildContext context, WalletTransactionRecord transaction) {
    if (!transaction.canOpenSourceDetails) {
      return;
    }

    final String sourceId = transaction.sourceObjectId.trim();

    switch (transaction.module) {
      case WalletTransactionModule.jam3ete:
        context.push('/associations/$sourceId');
        return;
      case WalletTransactionModule.rentals:
        context.push('/rentals/$sourceId');
        return;
    }
  }
}

class _TransactionHero extends StatelessWidget {
  const _TransactionHero({
    required this.transaction,
    required this.currencyCode,
  });

  final WalletTransactionRecord transaction;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isCredit =
        transaction.direction == WalletTransactionDirection.credit;

    final IconData statusIcon = switch (transaction.status) {
      WalletTransactionStatus.completed => Icons.check_circle,
      WalletTransactionStatus.pending => Icons.schedule,
      WalletTransactionStatus.failed => Icons.error,
    };

    final Color statusColor = switch (transaction.status) {
      WalletTransactionStatus.completed => const Color(0xFF2E7D32),
      WalletTransactionStatus.pending => const Color(0xFF7A5200),
      WalletTransactionStatus.failed => colors.error,
    };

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
              statusIcon,
              key: Key(
                'wallet-transaction-hero-status-${transaction.status.apiValue.toLowerCase()}',
              ),
              size: 42,
              color: statusColor,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              isCredit ? Icons.south_west : Icons.north_east,
              size: 19,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              transaction.direction.displayLabel.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w800,
                letterSpacing: L10n.tracking(0.7),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          '${isCredit ? '+' : '-'}${_formatAmount(transaction.amount)} $currencyCode',
          key: const Key('wallet-transaction-details-amount'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: isCredit ? const Color(0xFF2E7D32) : colors.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          transaction.title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _TransactionInfoCard extends StatelessWidget {
  const _TransactionInfoCard({
    required this.transaction,
    required this.currencyCode,
  });

  final WalletTransactionRecord transaction;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      key: const Key('wallet-transaction-details-card'),
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            _InfoRow(
              label: context.l10n.transactionType,
              value: transaction.type.displayLabel,
              trailing: _StatusBadge(status: transaction.status),
            ),
            const SizedBox(height: 18),
            _InfoRow(
              label: context.l10n.dateAndTime,
              value: _formatDateTime(context, transaction.occurredAt),
              icon: Icons.calendar_today_outlined,
            ),
            const SizedBox(height: 18),
            _InfoRow(
              label: context.l10n.sourceModule,
              value: transaction.module.displayLabel,
              icon: transaction.module == WalletTransactionModule.jam3ete
                  ? Icons.groups_outlined
                  : Icons.home_work_outlined,
            ),
            const SizedBox(height: 18),
            _RelatedSourceRow(transaction: transaction),
            if (transaction.canOpenPaymentDetails) ...<Widget>[
              const SizedBox(height: 18),
              _InfoRow(
                label: context.l10n.relatedPayment,
                value: transaction.paymentId!.trim(),
                icon: Icons.payments_outlined,
              ),
            ],
            const SizedBox(height: 18),
            Divider(color: colors.surfaceContainer),
            const SizedBox(height: 12),
            _ReferenceRow(transactionId: transaction.transactionId),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.icon,
    this.trailing,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Widget? trailing;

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
        if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
      ],
    );
  }
}

class _RelatedSourceRow extends StatelessWidget {
  const _RelatedSourceRow({required this.transaction});

  final WalletTransactionRecord transaction;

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
              transaction.canOpenSourceDetails
                  ? Icons.link
                  : Icons.link_off_outlined,
              size: 19,
              color: transaction.canOpenSourceDetails
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                transaction.sourceDisplayName,
                key: const Key('wallet-transaction-source-name'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: transaction.canOpenSourceDetails
                      ? colors.primary
                      : colors.onSurface,
                  fontWeight: FontWeight.w600,
                  decoration: transaction.canOpenSourceDetails
                      ? TextDecoration.underline
                      : null,
                ),
              ),
            ),
          ],
        ),
        if (!transaction.canOpenSourceDetails) ...<Widget>[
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

class _ReferenceRow extends StatelessWidget {
  const _ReferenceRow({required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.transactionId,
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
                transactionId,
                key: const Key('wallet-transaction-id'),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 10),
            TextButton.icon(
              key: const Key('wallet-transaction-copy-id'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: transactionId));

                if (!context.mounted) {
                  return;
                }

                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text(context.l10n.transactionIdCopied)),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final WalletTransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final (Color foreground, Color background) = switch (status) {
      WalletTransactionStatus.completed => (
        const Color(0xFF2E7D32),
        const Color(0xFFE8F5E9),
      ),
      WalletTransactionStatus.pending => (
        const Color(0xFF7A5200),
        const Color(0xFFFFF3D5),
      ),
      WalletTransactionStatus.failed => (colors.error, colors.errorContainer),
    };

    return Container(
      key: Key(
        'wallet-transaction-details-status-${status.apiValue.toLowerCase()}',
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        ),
      ),
    );
  }
}

class _TransactionDetailsLoadingView extends StatelessWidget {
  const _TransactionDetailsLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('wallet-transaction-details-loading'),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
      children: const <Widget>[
        Center(child: _SkeletonBlock(width: 92, height: 92, circular: true)),
        SizedBox(height: 14),
        Center(child: _SkeletonBlock(width: 110, height: 14)),
        SizedBox(height: 10),
        Center(child: _SkeletonBlock(width: 180, height: 28)),
        SizedBox(height: 22),
        _SkeletonBlock(height: 330),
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

class _TransactionDetailsErrorView extends StatelessWidget {
  const _TransactionDetailsErrorView({
    required this.failure,
    required this.onRetry,
  });

  final WalletTransactionDetailsFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final bool authenticationRequired =
        failure.type ==
        WalletTransactionDetailsFailureType.authenticationRequired;

    final bool forbidden =
        failure.type == WalletTransactionDetailsFailureType.forbidden;

    final bool notFound =
        failure.type == WalletTransactionDetailsFailureType.notFound;

    final IconData icon = switch (failure.type) {
      WalletTransactionDetailsFailureType.authenticationRequired =>
        Icons.lock_outline,
      WalletTransactionDetailsFailureType.forbidden => Icons.shield_outlined,
      WalletTransactionDetailsFailureType.notFound =>
        Icons.receipt_long_outlined,
      WalletTransactionDetailsFailureType.network => Icons.cloud_off_outlined,
      WalletTransactionDetailsFailureType.unavailable ||
      WalletTransactionDetailsFailureType.inconsistentResponse ||
      WalletTransactionDetailsFailureType.server ||
      WalletTransactionDetailsFailureType.unknown =>
        Icons.error_outline_rounded,
    };

    final String title = switch (failure.type) {
      WalletTransactionDetailsFailureType.authenticationRequired =>
        context.l10n.sessionRequired,
      WalletTransactionDetailsFailureType.forbidden =>
        context.l10n.accessRestricted,
      WalletTransactionDetailsFailureType.notFound =>
        context.l10n.transactionNotFoundTitle,
      WalletTransactionDetailsFailureType.network =>
        context.l10n.connectionProblem,
      WalletTransactionDetailsFailureType.unavailable =>
        context.l10n.transactionUnavailable,
      WalletTransactionDetailsFailureType.inconsistentResponse =>
        context.l10n.unableToVerifyTransaction,
      WalletTransactionDetailsFailureType.server =>
        context.l10n.unableToLoadTransaction,
      WalletTransactionDetailsFailureType.unknown =>
        context.l10n.unableToLoadTransaction,
    };

    return ListView(
      key: Key('wallet-transaction-details-error-${failure.type.name}'),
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
            key: const Key('wallet-transaction-details-sign-in'),
            onPressed: () => context.go(AppRoutes.login),
            child: Text(context.l10n.signInUpper),
          )
        else if (forbidden || notFound)
          FilledButton(
            key: const Key('wallet-transaction-details-back-wallet'),
            onPressed: () => context.go(AppRoutes.wallet),
            child: Text(context.l10n.backToWalletUpper),
          )
        else if (onRetry != null)
          FilledButton.icon(
            key: const Key('wallet-transaction-details-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.retryUpper),
          ),
      ],
    );
  }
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
