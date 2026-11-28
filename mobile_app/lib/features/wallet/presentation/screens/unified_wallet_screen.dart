import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UnifiedWalletScreen extends ConsumerStatefulWidget {
  const UnifiedWalletScreen({super.key});

  @override
  ConsumerState<UnifiedWalletScreen> createState() =>
      _UnifiedWalletScreenState();
}

class _UnifiedWalletScreenState extends ConsumerState<UnifiedWalletScreen> {
  Future<void> _refresh() async {
    ref.invalidate(unifiedWalletProvider);

    try {
      await ref.read(unifiedWalletProvider.future);
    } catch (_) {
      // The provider exposes the authoritative failure state to the UI.
    }
  }

  void _retry() {
    ref.invalidate(unifiedWalletProvider);
  }

  void _openTransaction(WalletTransactionRecord transaction) {
    final String? paymentId = transaction.paymentId?.trim();

    if (paymentId != null && paymentId.isNotEmpty) {
      context.push(AppRoutes.walletPaymentDetails(paymentId));
      return;
    }

    final String transactionId = transaction.transactionId.trim();

    if (transactionId.isNotEmpty) {
      context.push(AppRoutes.walletTransactionDetails(transactionId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<UnifiedWalletData> walletState = ref.watch(
      unifiedWalletProvider,
    );

    return RefreshIndicator(
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        child: walletState.when(
          loading: () => const _WalletLoadingContent(),
          error: (Object error, StackTrace stackTrace) {
            return _WalletErrorContent(error: error, onRetry: _retry);
          },
          data: (UnifiedWalletData data) {
            return _WalletLoadedContent(
              data: data,
              onManageMockCard: data.permissions.canManageMockCard
                  ? () {
                      context.push(AppRoutes.walletCard);
                    }
                  : null,
              onSeeAll: () {
                context.push(AppRoutes.walletTransactions);
              },
              onTransactionTap: _openTransaction,
            );
          },
        ),
      ),
    );
  }
}

class _WalletLoadedContent extends StatelessWidget {
  const _WalletLoadedContent({
    required this.data,
    required this.onManageMockCard,
    required this.onSeeAll,
    required this.onTransactionTap,
  });

  final UnifiedWalletData data;
  final VoidCallback? onManageMockCard;
  final VoidCallback onSeeAll;
  final ValueChanged<WalletTransactionRecord> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _BalanceCard(data: data, onManageMockCard: onManageMockCard),
        const SizedBox(height: 18),
        _LifetimeSummarySection(
          lifetime: data.lifetime,
          currencyCode: data.currencyCode,
        ),
        const SizedBox(height: 30),
        _MonthlySummarySection(
          summary: data.currentMonth,
          currencyCode: data.currencyCode,
        ),
        const SizedBox(height: 30),
        _RecentActivitySection(
          transactions: data.recentTransactions,
          currencyCode: data.currencyCode,
          onSeeAll: onSeeAll,
          onTransactionTap: onTransactionTap,
        ),
        const SizedBox(height: 24),
        const _TrainingNotice(),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.data, required this.onManageMockCard});

  final UnifiedWalletData data;
  final VoidCallback? onManageMockCard;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      key: const Key('wallet-total-balance-card'),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -35,
            right: -25,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                color: colors.onPrimary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -45,
            left: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: colors.onPrimary.withValues(alpha: 0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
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
                          context.l10n.totalBalance,
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.onPrimary.withValues(alpha: 0.72),
                            fontWeight: FontWeight.w700,
                            letterSpacing: L10n.tracking(0.8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '${_formatAmount(data.lifetime.totalBalance)} '
                            '${data.currencyCode}',
                            key: const Key('wallet-total-balance'),
                            style: textTheme.headlineMedium?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onManageMockCard != null) ...<Widget>[
                    const SizedBox(width: 12),
                    IconButton.filledTonal(
                      key: const Key('wallet-manage-card-action'),
                      tooltip: context.l10n.manageMockCard,
                      onPressed: onManageMockCard,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.onPrimary.withValues(
                          alpha: 0.12,
                        ),
                        foregroundColor: colors.onPrimary,
                      ),
                      icon: const Icon(Icons.credit_card_outlined),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.onPrimary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.science_outlined,
                      size: 17,
                      color: colors.onPrimary.withValues(alpha: 0.82),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      context.l10n.simulatedWallet,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.82),
                        fontWeight: FontWeight.w600,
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

class _LifetimeSummarySection extends StatelessWidget {
  const _LifetimeSummarySection({
    required this.lifetime,
    required this.currencyCode,
  });

  final WalletLifetimeSummary lifetime;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _LifetimeSummaryCard(
            key: const Key('wallet-total-added-card'),
            label: context.l10n.totalAdded,
            amount: lifetime.totalCredited,
            currencyCode: currencyCode,
            icon: Icons.arrow_downward_rounded,
            isCredit: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _LifetimeSummaryCard(
            key: const Key('wallet-total-deducted-card'),
            label: context.l10n.totalDeducted,
            amount: lifetime.totalDeducted,
            currencyCode: currencyCode,
            icon: Icons.arrow_upward_rounded,
            isCredit: false,
          ),
        ),
      ],
    );
  }
}

class _LifetimeSummaryCard extends StatelessWidget {
  const _LifetimeSummaryCard({
    super.key,
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.icon,
    required this.isCredit,
  });

  final String label;
  final double amount;
  final String currencyCode;
  final IconData icon;
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color accentColor = isCredit
        ? colors.primary
        : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 19, color: accentColor),
          ),
          const SizedBox(height: 13),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${_formatAmount(amount)} $currencyCode',
              style: textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlySummarySection extends StatelessWidget {
  const _MonthlySummarySection({
    required this.summary,
    required this.currencyCode,
  });

  final WalletMonthlySummary summary;
  final String currencyCode;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                context.l10n.thisMonth,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              key: const Key('wallet-current-month-label'),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _monthLabel(summary.year, summary.month),
                style: textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: L10n.tracking(0.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _MonthlySummaryCard(
                label: context.l10n.walletTypeRentalReceived,
                amount: summary.rentalReceived,
                currencyCode: currencyCode,
                icon: Icons.home_work_outlined,
                isCredit: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MonthlySummaryCard(
                label: context.l10n.walletTypeRentalPaid,
                amount: summary.rentalPaid,
                currencyCode: currencyCode,
                icon: Icons.home_outlined,
                isCredit: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _MonthlySummaryCard(
                label: context.l10n.jam3etePayouts,
                amount: summary.jam3etePayouts,
                currencyCode: currencyCode,
                icon: Icons.groups_outlined,
                isCredit: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MonthlySummaryCard(
                label: context.l10n.jam3eteContributions,
                amount: summary.jam3eteContributions,
                currencyCode: currencyCode,
                icon: Icons.group_outlined,
                isCredit: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MonthlySummaryCard extends StatelessWidget {
  const _MonthlySummaryCard({
    required this.label,
    required this.amount,
    required this.currencyCode,
    required this.icon,
    required this.isCredit,
  });

  final String label;
  final double amount;
  final String currencyCode;
  final IconData icon;
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Color accentColor = isCredit
        ? colors.primary
        : colors.onSurfaceVariant;

    return Container(
      constraints: const BoxConstraints(minHeight: 124),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 21, color: accentColor),
          const SizedBox(height: 11),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${isCredit ? '+' : '-'}${_formatAmount(amount)} '
              '$currencyCode',
              style: textTheme.titleSmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentActivitySection extends StatelessWidget {
  const _RecentActivitySection({
    required this.transactions,
    required this.currencyCode,
    required this.onSeeAll,
    required this.onTransactionTap,
  });

  final List<WalletTransactionRecord> transactions;
  final String currencyCode;
  final VoidCallback onSeeAll;
  final ValueChanged<WalletTransactionRecord> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      key: const Key('wallet-recent-activity'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                context.l10n.recentActivity,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton(
              key: const Key('wallet-see-all-transactions'),
              onPressed: onSeeAll,
              child: Text(context.l10n.seeAll),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (transactions.isEmpty)
          const _EmptyActivityState()
        else
          _TransactionList(
            transactions: transactions,
            currencyCode: currencyCode,
            onTransactionTap: onTransactionTap,
          ),
      ],
    );
  }
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({
    required this.transactions,
    required this.currencyCode,
    required this.onTransactionTap,
  });

  final List<WalletTransactionRecord> transactions;
  final String currencyCode;
  final ValueChanged<WalletTransactionRecord> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: <Widget>[
          for (int index = 0; index < transactions.length; index++) ...<Widget>[
            _TransactionTile(
              transaction: transactions[index],
              currencyCode: currencyCode,
              onTap: () {
                onTransactionTap(transactions[index]);
              },
            ),
            if (index != transactions.length - 1)
              Divider(
                height: 1,
                indent: 68,
                endIndent: 16,
                color: colors.outlineVariant.withValues(alpha: 0.35),
              ),
          ],
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.currencyCode,
    required this.onTap,
  });

  final WalletTransactionRecord transaction;
  final String currencyCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isCredit =
        transaction.direction == WalletTransactionDirection.credit;

    final Color accentColor = isCredit
        ? colors.primary
        : colors.onSurfaceVariant;

    return InkWell(
      key: Key('wallet-transaction-${transaction.transactionId}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 15, 12, 15),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                _transactionIcon(transaction.type),
                size: 21,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${transaction.module.displayLabel} • '
                    '${transaction.sourceDisplayName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _formatDateTime(transaction.occurredAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  '${isCredit ? '+' : '-'}'
                  '${_formatAmount(transaction.amount)}',
                  style: textTheme.titleSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  currencyCode,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 3),
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _EmptyActivityState extends StatelessWidget {
  const _EmptyActivityState();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      key: const Key('wallet-empty-activity'),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.receipt_long_outlined,
            size: 34,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.noWalletActivity,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.noWalletActivityMessage,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      key: const Key('wallet-training-notice'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.10)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info_outline_rounded, size: 20, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.walletTrainingNotice,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletLoadingContent extends StatelessWidget {
  const _WalletLoadingContent();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    Widget block({
      required double height,
      double? width,
      BorderRadius? borderRadius,
    }) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: borderRadius ?? BorderRadius.circular(18),
        ),
      );
    }

    return Column(
      key: const Key('wallet-loading-state'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        block(height: 178, borderRadius: BorderRadius.circular(24)),
        const SizedBox(height: 18),
        Row(
          children: <Widget>[
            Expanded(child: block(height: 126)),
            const SizedBox(width: 12),
            Expanded(child: block(height: 126)),
          ],
        ),
        const SizedBox(height: 30),
        block(height: 28, width: 150),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(child: block(height: 124)),
            const SizedBox(width: 10),
            Expanded(child: block(height: 124)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(child: block(height: 124)),
            const SizedBox(width: 10),
            Expanded(child: block(height: 124)),
          ],
        ),
        const SizedBox(height: 30),
        block(height: 28, width: 170),
        const SizedBox(height: 12),
        block(height: 330),
      ],
    );
  }
}

class _WalletErrorContent extends StatelessWidget {
  const _WalletErrorContent({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final WalletFailure failure = error is WalletFailure
        ? error as WalletFailure
        : WalletFailure.unknown();

    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    final _WalletErrorPresentation presentation = _errorPresentation(failure);

    return Container(
      key: const Key('wallet-error-state'),
      constraints: const BoxConstraints(minHeight: 520),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(presentation.icon, size: 32, color: colors.primary),
            ),
            const SizedBox(height: 18),
            Text(
              presentation.title,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            if (failure.type == WalletFailureType.authenticationRequired)
              FilledButton.icon(
                key: const Key('wallet-sign-in-action'),
                onPressed: () {
                  context.go(AppRoutes.login);
                },
                icon: const Icon(Icons.login_rounded),
                label: Text(context.l10n.signInUpper),
              )
            else if (failure.canRetry)
              FilledButton.icon(
                key: const Key('wallet-retry-action'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.l10n.tryAgainUpper),
              )
            else
              OutlinedButton.icon(
                key: const Key('wallet-back-home-action'),
                onPressed: () {
                  context.go(AppRoutes.modules);
                },
                icon: const Icon(Icons.home_outlined),
                label: Text(context.l10n.backToHomeUpper),
              ),
          ],
        ),
      ),
    );
  }
}

class _WalletErrorPresentation {
  const _WalletErrorPresentation({required this.title, required this.icon});

  final String title;
  final IconData icon;
}

_WalletErrorPresentation _errorPresentation(WalletFailure failure) {
  return switch (failure.type) {
    WalletFailureType.authenticationRequired => _WalletErrorPresentation(
      title: L10n.current.sessionRequired,
      icon: Icons.lock_outline_rounded,
    ),
    WalletFailureType.forbidden => _WalletErrorPresentation(
      title: L10n.current.walletUnavailable,
      icon: Icons.block_outlined,
    ),
    WalletFailureType.network => _WalletErrorPresentation(
      title: L10n.current.connectionProblem,
      icon: Icons.wifi_off_rounded,
    ),
    WalletFailureType.unavailable => _WalletErrorPresentation(
      title: L10n.current.temporarilyUnavailable,
      icon: Icons.cloud_off_outlined,
    ),
    WalletFailureType.inconsistentResponse => _WalletErrorPresentation(
      title: L10n.current.walletCouldNotBeVerified,
      icon: Icons.warning_amber_rounded,
    ),
    WalletFailureType.server => _WalletErrorPresentation(
      title: L10n.current.walletUnavailable,
      icon: Icons.error_outline_rounded,
    ),
    WalletFailureType.unknown => _WalletErrorPresentation(
      title: L10n.current.somethingWentWrong,
      icon: Icons.error_outline_rounded,
    ),
  };
}

IconData _transactionIcon(WalletTransactionType type) {
  return switch (type) {
    WalletTransactionType.rentalReceived => Icons.home_work_outlined,
    WalletTransactionType.rentalPaid => Icons.home_outlined,
    WalletTransactionType.jam3etePayout => Icons.groups_rounded,
    WalletTransactionType.jam3eteContribution => Icons.group_outlined,
  };
}

String _monthLabel(int year, int month) {
  // Upper-casing has no effect on Arabic month names.
  final List<String> months = L10n.monthShortNames
      .map((String month) => month.toUpperCase())
      .toList();

  if (month < 1 || month > 12) {
    return year.toString();
  }

  return L10n.current.dateMonthYear(months[month - 1], year);
}

String _formatDateTime(DateTime value) {
  final List<String> months = L10n.monthShortNames;

  final int hour = value.hour;
  final int hour12 = hour == 0
      ? 12
      : hour > 12
      ? hour - 12
      : hour;

  final String minute = value.minute.toString().padLeft(2, '0');
  final String period = hour >= 12 ? L10n.current.timePm : L10n.current.timeAm;

  return L10n.current.dateWithTime(
    L10n.current.dateMonthDayYear(
      months[value.month - 1],
      value.day,
      value.year,
    ),
    '$hour12:$minute $period',
  );
}

String _formatAmount(double value) {
  final bool isNegative = value < 0;
  final String fixed = value.abs().toStringAsFixed(2);

  final List<String> parts = fixed.split('.');
  final String whole = parts.first;
  final String decimals = parts.length > 1 ? parts[1] : '00';

  final StringBuffer buffer = StringBuffer();

  for (int index = 0; index < whole.length; index++) {
    final int remaining = whole.length - index;

    buffer.write(whole[index]);

    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }

  return '${isNegative ? '-' : ''}${buffer.toString()}.$decimals';
}
