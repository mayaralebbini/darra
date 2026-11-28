import 'package:darra_app/core/localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_transactions_models.dart';
import '../providers/wallet_transactions_provider.dart';

class WalletTransactionsScreen extends ConsumerWidget {
  const WalletTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WalletTransactionsViewState> asyncState = ref.watch(
      walletTransactionsProvider,
    );

    return asyncState.when(
      loading: () => const _InitialLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final WalletFailure failure = error is WalletFailure
            ? error
            : WalletFailure.unknown();

        return _InitialErrorView(
          failure: failure,
          onRetry: failure.canRetry
              ? () => ref.invalidate(walletTransactionsProvider)
              : null,
        );
      },
      data: (WalletTransactionsViewState state) {
        return _WalletTransactionsContent(state: state);
      },
    );
  }
}

class _WalletTransactionsContent extends ConsumerWidget {
  const _WalletTransactionsContent({required this.state});

  final WalletTransactionsViewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WalletTransactionsController controller = ref.read(
      walletTransactionsProvider.notifier,
    );

    final WalletFailure? blockingFailure = state.contentFailure;

    if (blockingFailure != null &&
        state.transactions.isEmpty &&
        blockingFailure.shouldHideProtectedData) {
      return _ProtectedErrorView(failure: blockingFailure);
    }

    if (blockingFailure != null &&
        state.transactions.isEmpty &&
        !state.isRefreshing) {
      return _InitialErrorView(
        failure: blockingFailure,
        onRetry: blockingFailure.canRetry ? controller.retryContent : null,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: CustomScrollView(
        key: const PageStorageKey<String>('wallet-transactions-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: _FilterSection(
              state: state,
              onFiltersChanged: controller.applyFilters,
              onClearAll: controller.clearFilters,
            ),
          ),
          if (state.isRefreshing && state.transactions.isEmpty)
            const SliverToBoxAdapter(child: _RefreshingRows())
          else if (state.transactions.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyTransactionsView(
                hasActiveFilters: state.filters.hasActiveFilters,
                onClearFilters: state.filters.hasActiveFilters
                    ? controller.clearFilters
                    : null,
              ),
            )
          else ...<Widget>[
            if (state.contentFailure != null)
              SliverToBoxAdapter(
                child: _InlineFailureBanner(
                  failure: state.contentFailure!,
                  onRetry: state.contentFailure!.canRetry
                      ? controller.retryContent
                      : null,
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  _buildGroupedTransactionWidgets(context, state.transactions),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _PaginationSection(
                state: state,
                onLoadMore: controller.loadMore,
                onRetry: controller.retryLoadMore,
              ),
            ),
            const SliverToBoxAdapter(child: _TrainingNotice()),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildGroupedTransactionWidgets(
    BuildContext context,
    List<WalletTransactionRecord> transactions,
  ) {
    final List<Widget> widgets = <Widget>[];
    DateTime? previousDay;

    for (final WalletTransactionRecord transaction in transactions) {
      final DateTime currentDay = _dateOnly(transaction.occurredAt);

      if (previousDay == null || currentDay != previousDay) {
        if (widgets.isNotEmpty) {
          widgets.add(const SizedBox(height: 10));
        }

        widgets.add(
          _DateHeader(label: _groupDateLabel(context, transaction.occurredAt)),
        );
        previousDay = currentDay;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _TransactionCard(transaction: transaction),
        ),
      );
    }

    return widgets;
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.state,
    required this.onFiltersChanged,
    required this.onClearAll,
  });

  final WalletTransactionsViewState state;
  final ValueChanged<WalletTransactionFilters> onFiltersChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final WalletTransactionFilters filters = state.filters;

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    context.l10n.filterTransactions,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (filters.hasActiveFilters)
                  TextButton(
                    key: const Key('wallet-transactions-clear-all'),
                    onPressed: state.isRefreshing ? null : onClearAll,
                    child: Text(
                      filters.activeFilterCount > 0
                          ? context.l10n.clearAllWithCount(
                              filters.activeFilterCount,
                            )
                          : context.l10n.clearAllUpper,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  _FilterChipButton(
                    key: const Key('wallet-transactions-module-filter'),
                    label: filters.module.displayLabel,
                    active:
                        filters.module != WalletTransactionsModuleFilter.all,
                    icon: Icons.expand_more,
                    onPressed: state.isRefreshing
                        ? null
                        : () => _showModuleFilter(
                            context,
                            filters,
                            onFiltersChanged,
                          ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    key: const Key('wallet-transactions-direction-filter'),
                    label: filters.direction.displayLabel,
                    active:
                        filters.direction !=
                        WalletTransactionsDirectionFilter.all,
                    icon: Icons.expand_more,
                    onPressed: state.isRefreshing
                        ? null
                        : () => _showDirectionFilter(
                            context,
                            filters,
                            onFiltersChanged,
                          ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    key: const Key('wallet-transactions-status-filter'),
                    label: filters.status.displayLabel,
                    active:
                        filters.status != WalletTransactionsStatusFilter.all,
                    icon: Icons.expand_more,
                    onPressed: state.isRefreshing
                        ? null
                        : () => _showStatusFilter(
                            context,
                            filters,
                            onFiltersChanged,
                          ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    key: const Key('wallet-transactions-date-filter'),
                    label: _dateFilterLabel(filters.dateRange),
                    active: !filters.dateRange.isEmpty,
                    icon: Icons.calendar_today_outlined,
                    onPressed: state.isRefreshing
                        ? null
                        : () => _showDateRangeFilter(
                            context,
                            filters,
                            onFiltersChanged,
                          ),
                  ),
                ],
              ),
            ),
            if (filters.module !=
                WalletTransactionsModuleFilter.all) ...<Widget>[
              const SizedBox(height: 10),
              _SourceFilterButton(
                module: filters.module,
                selectedSource: filters.source,
                availableSources: state.filterOptions.sourcesFor(
                  filters.module,
                ),
                enabled: !state.isRefreshing,
                onChanged: (WalletTransactionSourceOption? source) {
                  onFiltersChanged(
                    filters.copyWith(
                      source: source,
                      clearSource: source == null,
                    ),
                  );
                },
              ),
            ],
            if (state.isRefreshing &&
                state.transactions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              const LinearProgressIndicator(minHeight: 2),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    super.key,
    required this.label,
    required this.active,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final bool active;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: active ? colors.primary : colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: active ? colors.onPrimary : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                icon,
                size: 17,
                color: active ? colors.onPrimary : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceFilterButton extends StatelessWidget {
  const _SourceFilterButton({
    required this.module,
    required this.selectedSource,
    required this.availableSources,
    required this.enabled,
    required this.onChanged,
  });

  final WalletTransactionsModuleFilter module;
  final WalletTransactionSourceOption? selectedSource;
  final List<WalletTransactionSourceOption> availableSources;
  final bool enabled;
  final ValueChanged<WalletTransactionSourceOption?> onChanged;

  @override
  Widget build(BuildContext context) {
    final String allLabel = switch (module) {
      WalletTransactionsModuleFilter.jam3ete => context.l10n.allJam3ete,
      WalletTransactionsModuleFilter.rentals => context.l10n.allContracts,
      WalletTransactionsModuleFilter.all => context.l10n.allSources,
    };

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: const Key('wallet-transactions-source-filter'),
        onPressed: enabled
            ? () async {
                final _SourceSelectionResult? result =
                    await showModalBottomSheet<_SourceSelectionResult>(
                      context: context,
                      showDragHandle: true,
                      builder: (BuildContext context) {
                        return SafeArea(
                          child: ListView(
                            shrinkWrap: true,
                            children: <Widget>[
                              _BottomSheetTitle(
                                title:
                                    module ==
                                        WalletTransactionsModuleFilter.jam3ete
                                    ? context.l10n.filterByJam3ete
                                    : context.l10n.filterByRentalContract,
                              ),
                              ListTile(
                                title: Text(allLabel),
                                trailing: selectedSource == null
                                    ? const Icon(Icons.check)
                                    : null,
                                onTap: () => Navigator.of(
                                  context,
                                ).pop(const _SourceSelectionResult.clear()),
                              ),
                              ...availableSources.map((
                                WalletTransactionSourceOption source,
                              ) {
                                final bool selected =
                                    selectedSource?.sourceObjectId ==
                                    source.sourceObjectId;

                                return ListTile(
                                  title: Text(source.displayName),
                                  trailing: selected
                                      ? const Icon(Icons.check)
                                      : null,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pop(_SourceSelectionResult.select(source)),
                                );
                              }),
                              const SizedBox(height: 12),
                            ],
                          ),
                        );
                      },
                    );

                if (!context.mounted || result == null) {
                  return;
                }

                onChanged(result.clearSelection ? null : result.source);
              }
            : null,
        icon: Icon(
          module == WalletTransactionsModuleFilter.jam3ete
              ? Icons.groups_outlined
              : Icons.home_work_outlined,
        ),
        label: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(selectedSource?.displayName ?? allLabel),
        ),
      ),
    );
  }
}

class _BottomSheetTitle extends StatelessWidget {
  const _BottomSheetTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 8, 2, 10),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.outline,
          fontWeight: FontWeight.w700,
          letterSpacing: L10n.tracking(0.7),
        ),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final WalletTransactionRecord transaction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool credit =
        transaction.direction == WalletTransactionDirection.credit;

    return Material(
      key: Key('wallet-transaction-${transaction.transactionId}'),
      color: colors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: colors.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openPrimaryDetails(context, transaction),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _TransactionIcon(transaction: transaction),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            '${transaction.module.displayLabel} • ${transaction.sourceDisplayName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        if (transaction.canOpenSourceDetails) ...<Widget>[
                          const SizedBox(width: 4),
                          InkWell(
                            key: Key(
                              'wallet-source-${transaction.transactionId}',
                            ),
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _openSource(context, transaction),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: Icon(
                                Icons.open_in_new,
                                size: 14,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _timeLabel(context, transaction.occurredAt),
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(color: colors.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    context.l10n.amountJod(
                      '${credit ? '+' : '-'}${_formatAmount(transaction.amount)}',
                    ),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: credit
                          ? const Color(0xFF2E7D32)
                          : colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _StatusBadge(status: transaction.status),
                  const SizedBox(height: 6),
                  Icon(Icons.chevron_right, size: 18, color: colors.outline),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPrimaryDetails(
    BuildContext context,
    WalletTransactionRecord transaction,
  ) {
    if (transaction.canOpenPaymentDetails) {
      context.push(
        AppRoutes.walletPaymentDetails(transaction.paymentId!.trim()),
      );
      return;
    }

    context.push(
      AppRoutes.walletTransactionDetails(transaction.transactionId.trim()),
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

class _TransactionIcon extends StatelessWidget {
  const _TransactionIcon({required this.transaction});

  final WalletTransactionRecord transaction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final IconData icon = switch (transaction.type) {
      WalletTransactionType.rentalReceived => Icons.home_work_outlined,
      WalletTransactionType.rentalPaid => Icons.payments_outlined,
      WalletTransactionType.jam3etePayout => Icons.groups_outlined,
      WalletTransactionType.jam3eteContribution =>
        Icons.account_balance_wallet_outlined,
    };

    final Color foreground = switch (transaction.module) {
      WalletTransactionModule.rentals => colors.secondary,
      WalletTransactionModule.jam3ete => colors.primary,
    };

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: foreground),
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
      key: Key('wallet-status-${status.apiValue.toLowerCase()}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

class _PaginationSection extends StatelessWidget {
  const _PaginationSection({
    required this.state,
    required this.onLoadMore,
    required this.onRetry,
  });

  final WalletTransactionsViewState state;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final WalletFailure? failure = state.paginationFailure;

    if (failure != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
        child: Column(
          children: <Widget>[
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('wallet-transactions-retry-load-more'),
              onPressed: failure.canRetry ? onRetry : null,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.tryAgainUpper),
            ),
          ],
        ),
      );
    }

    if (!state.hasMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
        child: Text(
          context.l10n.endOfTransactions,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          key: const Key('wallet-transactions-load-more'),
          onPressed: state.isLoadingMore ? null : onLoadMore,
          child: state.isLoadingMore
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.loadMoreUpper),
        ),
      ),
    );
  }
}

class _EmptyTransactionsView extends StatelessWidget {
  const _EmptyTransactionsView({
    required this.hasActiveFilters,
    required this.onClearFilters,
  });

  final bool hasActiveFilters;
  final VoidCallback? onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      key: const Key('wallet-transactions-empty-state'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 46),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.receipt_long_outlined,
              size: 54,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              hasActiveFilters
                  ? context.l10n.noTransactionsMatchFilters
                  : context.l10n.noTransactionsFound,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              hasActiveFilters
                  ? context.l10n.adjustFiltersMessage
                  : context.l10n.transactionsEmptyMessage,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (onClearFilters != null) ...<Widget>[
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('wallet-transactions-empty-clear-filters'),
                onPressed: onClearFilters,
                child: Text(context.l10n.clearFiltersUpper),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InitialLoadingView extends StatelessWidget {
  const _InitialLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('wallet-transactions-loading-state'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: <Widget>[
        Row(
          children: List<Widget>.generate(
            3,
            (int index) => Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: index == 2 ? 0 : 8),
                child: const _SkeletonBlock(height: 38),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _SkeletonBlock(height: 14, width: 120),
        const SizedBox(height: 12),
        ...List<Widget>.generate(
          5,
          (int index) => const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: _SkeletonBlock(height: 82),
          ),
        ),
      ],
    );
  }
}

class _RefreshingRows extends StatelessWidget {
  const _RefreshingRows();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        children: <Widget>[
          LinearProgressIndicator(minHeight: 2),
          SizedBox(height: 16),
          _SkeletonBlock(height: 82),
          SizedBox(height: 10),
          _SkeletonBlock(height: 82),
          SizedBox(height: 10),
          _SkeletonBlock(height: 82),
        ],
      ),
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

class _InitialErrorView extends StatelessWidget {
  const _InitialErrorView({required this.failure, required this.onRetry});

  final WalletFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (failure.shouldHideProtectedData) {
      return _ProtectedErrorView(failure: failure);
    }

    return ListView(
      key: const Key('wallet-transactions-error-state'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      children: <Widget>[
        Icon(
          Icons.cloud_off_outlined,
          size: 54,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 16),
        Text(
          context.l10n.transactionsUnavailable,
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
        if (onRetry != null) ...<Widget>[
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('wallet-transactions-retry'),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.tryAgainUpper),
          ),
        ],
      ],
    );
  }
}

class _ProtectedErrorView extends StatelessWidget {
  const _ProtectedErrorView({required this.failure});

  final WalletFailure failure;

  @override
  Widget build(BuildContext context) {
    final bool authenticationRequired =
        failure.type == WalletFailureType.authenticationRequired;

    return ListView(
      key: const Key('wallet-transactions-protected-state'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      children: <Widget>[
        Icon(
          authenticationRequired ? Icons.lock_outline : Icons.shield_outlined,
          size: 54,
          color: Theme.of(context).colorScheme.outline,
        ),
        const SizedBox(height: 16),
        Text(
          authenticationRequired
              ? context.l10n.sessionRequired
              : context.l10n.accessRestricted,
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
        FilledButton(
          key: const Key('wallet-transactions-protected-action'),
          onPressed: () {
            if (authenticationRequired) {
              context.go(AppRoutes.login);
            } else {
              context.go(AppRoutes.wallet);
            }
          },
          child: Text(
            authenticationRequired
                ? context.l10n.signInUpper
                : context.l10n.backToWalletUpper,
          ),
        ),
      ],
    );
  }
}

class _InlineFailureBanner extends StatelessWidget {
  const _InlineFailureBanner({required this.failure, required this.onRetry});

  final WalletFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Material(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  failure.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: Text(context.l10n.retryUpper),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const Key('wallet-transactions-training-notice'),
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.school_outlined,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.transactionsTrainingNotice,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceSelectionResult {
  const _SourceSelectionResult.select(this.source) : clearSelection = false;

  const _SourceSelectionResult.clear() : source = null, clearSelection = true;

  final WalletTransactionSourceOption? source;
  final bool clearSelection;
}

Future<void> _showModuleFilter(
  BuildContext context,
  WalletTransactionFilters filters,
  ValueChanged<WalletTransactionFilters> onChanged,
) async {
  final WalletTransactionsModuleFilter? selected =
      await showModalBottomSheet<WalletTransactionsModuleFilter>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext context) {
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[
                _BottomSheetTitle(title: context.l10n.filterModule),
                ...WalletTransactionsModuleFilter.values.map((
                  WalletTransactionsModuleFilter value,
                ) {
                  return ListTile(
                    title: Text(value.displayLabel),
                    trailing: value == filters.module
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.of(context).pop(value),
                  );
                }),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      );

  if (selected == null || selected == filters.module) {
    return;
  }

  onChanged(filters.copyWith(module: selected));
}

Future<void> _showDirectionFilter(
  BuildContext context,
  WalletTransactionFilters filters,
  ValueChanged<WalletTransactionFilters> onChanged,
) async {
  final WalletTransactionsDirectionFilter? selected =
      await showModalBottomSheet<WalletTransactionsDirectionFilter>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext context) {
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[
                _BottomSheetTitle(title: context.l10n.filterDirection),
                ...WalletTransactionsDirectionFilter.values.map((
                  WalletTransactionsDirectionFilter value,
                ) {
                  return ListTile(
                    title: Text(value.displayLabel),
                    trailing: value == filters.direction
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.of(context).pop(value),
                  );
                }),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      );

  if (selected == null || selected == filters.direction) {
    return;
  }

  onChanged(filters.copyWith(direction: selected));
}

Future<void> _showStatusFilter(
  BuildContext context,
  WalletTransactionFilters filters,
  ValueChanged<WalletTransactionFilters> onChanged,
) async {
  final WalletTransactionsStatusFilter? selected =
      await showModalBottomSheet<WalletTransactionsStatusFilter>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext context) {
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[
                _BottomSheetTitle(title: context.l10n.filterStatus),
                ...WalletTransactionsStatusFilter.values.map((
                  WalletTransactionsStatusFilter value,
                ) {
                  return ListTile(
                    title: Text(value.displayLabel),
                    trailing: value == filters.status
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.of(context).pop(value),
                  );
                }),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      );

  if (selected == null || selected == filters.status) {
    return;
  }

  onChanged(filters.copyWith(status: selected));
}

Future<void> _showDateRangeFilter(
  BuildContext context,
  WalletTransactionFilters filters,
  ValueChanged<WalletTransactionFilters> onChanged,
) async {
  final DateTime now = DateTime.now();
  final DateTime firstAllowed = DateTime(now.year - 10, 1, 1);
  final DateTime lastAllowed = DateTime(now.year + 1, 12, 31);

  final DateTimeRange? initialRange =
      filters.dateRange.from != null && filters.dateRange.to != null
      ? DateTimeRange(
          start: filters.dateRange.from!,
          end: filters.dateRange.to!,
        )
      : null;

  final DateTimeRange? selected = await showDateRangePicker(
    context: context,
    firstDate: firstAllowed,
    lastDate: lastAllowed,
    initialDateRange: initialRange,
    helpText: context.l10n.filterByDateUpper,
    saveText: context.l10n.applyUpper,
  );

  if (selected == null) {
    return;
  }

  final WalletTransactionDateRange range = WalletTransactionDateRange(
    from: selected.start,
    to: selected.end,
  );

  if (!range.isValid) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.fromDateAfterToDate)));
    }
    return;
  }

  onChanged(filters.copyWith(dateRange: range));
}

String _dateFilterLabel(WalletTransactionDateRange range) {
  if (range.isEmpty) {
    return L10n.current.dateRange;
  }

  if (range.from != null && range.to != null) {
    return '${_shortDate(range.from!)} – ${_shortDate(range.to!)}';
  }

  if (range.from != null) {
    return L10n.current.fromDate(_shortDate(range.from!));
  }

  return L10n.current.untilDate(_shortDate(range.to!));
}

String _groupDateLabel(BuildContext context, DateTime value) {
  final DateTime now = DateTime.now();
  final DateTime today = _dateOnly(now);
  final DateTime day = _dateOnly(value);
  final DateTime yesterday = today.subtract(const Duration(days: 1));

  if (day == today) {
    return context.l10n.todayWithDate(_monthDay(value));
  }

  if (day == yesterday) {
    return context.l10n.yesterdayWithDate(_monthDay(value));
  }

  return L10n.current.weekdayWithDate(_weekday(value), _monthDay(value));
}

String _timeLabel(BuildContext context, DateTime value) {
  final TimeOfDay time = TimeOfDay.fromDateTime(value);
  return time.format(context);
}

String _shortDate(DateTime value) {
  return '${value.month.toString().padLeft(2, '0')}/${value.day.toString().padLeft(2, '0')}/${value.year}';
}

String _monthDay(DateTime value) {
  return L10n.current.dateMonthDay(_months[value.month - 1], value.day);
}

String _weekday(DateTime value) {
  return _weekdays[value.weekday - 1];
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

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

List<String> get _months => L10n.monthShortNames;

List<String> get _weekdays => <String>[
  L10n.current.weekdayMonday,
  L10n.current.weekdayTuesday,
  L10n.current.weekdayWednesday,
  L10n.current.weekdayThursday,
  L10n.current.weekdayFriday,
  L10n.current.weekdaySaturday,
  L10n.current.weekdaySunday,
];
