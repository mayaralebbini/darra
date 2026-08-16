import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/wallet_models.dart';
import '../../domain/models/wallet_transactions_models.dart';

typedef WalletTransactionsPageLoader =
    Future<WalletTransactionsPage> Function(WalletTransactionsQuery query);

typedef WalletTransactionFilterOptionsLoader =
    Future<WalletTransactionFilterOptions> Function();

final walletTransactionsPageLoaderProvider =
    Provider<WalletTransactionsPageLoader>((ref) {
      return _mockLoadWalletTransactionsPage;
    });

final walletTransactionFilterOptionsLoaderProvider =
    Provider<WalletTransactionFilterOptionsLoader>((ref) {
      return _mockLoadWalletTransactionFilterOptions;
    });

final walletTransactionsProvider =
    AsyncNotifierProvider<
      WalletTransactionsController,
      WalletTransactionsViewState
    >(
      WalletTransactionsController.new,
      retry: (int retryCount, Object error) => null,
    );

class WalletTransactionsViewState {
  const WalletTransactionsViewState({
    required this.filters,
    required this.filterOptions,
    required this.transactions,
    required this.hasMore,
    this.nextCursor,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.contentFailure,
    this.paginationFailure,
  });

  final WalletTransactionFilters filters;
  final WalletTransactionFilterOptions filterOptions;
  final List<WalletTransactionRecord> transactions;
  final bool hasMore;
  final String? nextCursor;
  final bool isRefreshing;
  final bool isLoadingMore;
  final WalletFailure? contentFailure;
  final WalletFailure? paginationFailure;

  bool get isEmpty => transactions.isEmpty;

  bool get canLoadMore {
    return hasMore &&
        !isRefreshing &&
        !isLoadingMore &&
        nextCursor?.trim().isNotEmpty == true;
  }

  bool get hasBlockingContentFailure {
    return contentFailure != null && transactions.isEmpty;
  }

  WalletTransactionsViewState copyWith({
    WalletTransactionFilters? filters,
    WalletTransactionFilterOptions? filterOptions,
    List<WalletTransactionRecord>? transactions,
    bool? hasMore,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? isRefreshing,
    bool? isLoadingMore,
    WalletFailure? contentFailure,
    bool clearContentFailure = false,
    WalletFailure? paginationFailure,
    bool clearPaginationFailure = false,
  }) {
    return WalletTransactionsViewState(
      filters: filters ?? this.filters,
      filterOptions: filterOptions ?? this.filterOptions,
      transactions: transactions ?? this.transactions,
      hasMore: hasMore ?? this.hasMore,
      nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      contentFailure: clearContentFailure
          ? null
          : contentFailure ?? this.contentFailure,
      paginationFailure: clearPaginationFailure
          ? null
          : paginationFailure ?? this.paginationFailure,
    );
  }
}

class WalletTransactionsController
    extends AsyncNotifier<WalletTransactionsViewState> {
  @override
  Future<WalletTransactionsViewState> build() async {
    final WalletTransactionsPageLoader pageLoader = ref.watch(
      walletTransactionsPageLoaderProvider,
    );
    final WalletTransactionFilterOptionsLoader optionsLoader = ref.watch(
      walletTransactionFilterOptionsLoaderProvider,
    );

    try {
      final (
        WalletTransactionFilterOptions filterOptions,
        WalletTransactionsPage firstPage,
      ) = await (
        optionsLoader(),
        pageLoader(
          const WalletTransactionsQuery(
            filters: WalletTransactionFilters.initial,
          ),
        ),
      ).wait;

      _validateFilterOptions(filterOptions);
      _validatePage(firstPage);

      return WalletTransactionsViewState(
        filters: WalletTransactionFilters.initial,
        filterOptions: filterOptions,
        transactions: List<WalletTransactionRecord>.unmodifiable(
          firstPage.transactions,
        ),
        hasMore: firstPage.hasMore,
        nextCursor: firstPage.nextCursor,
      );
    } on WalletFailure {
      rethrow;
    } catch (_) {
      throw WalletFailure.unknown();
    }
  }

  Future<void> applyFilters(WalletTransactionFilters filters) async {
    final WalletTransactionsViewState? current = _currentValue;

    if (current == null || !filters.isValid) {
      return;
    }

    state = AsyncData<WalletTransactionsViewState>(
      current.copyWith(
        filters: filters,
        transactions: const <WalletTransactionRecord>[],
        hasMore: false,
        clearNextCursor: true,
        isRefreshing: true,
        isLoadingMore: false,
        clearContentFailure: true,
        clearPaginationFailure: true,
      ),
    );

    await _reloadFirstPage(filters);
  }

  Future<void> clearFilters() async {
    await applyFilters(WalletTransactionFilters.initial);
  }

  Future<void> refresh() async {
    final WalletTransactionsViewState? current = _currentValue;

    if (current == null) {
      ref.invalidateSelf();
      return;
    }

    state = AsyncData<WalletTransactionsViewState>(
      current.copyWith(
        isRefreshing: true,
        isLoadingMore: false,
        clearContentFailure: true,
        clearPaginationFailure: true,
      ),
    );

    await _reloadFirstPage(
      current.filters,
      preserveCurrentItemsOnFailure: true,
    );
  }

  Future<void> retryContent() async {
    final WalletTransactionsViewState? current = _currentValue;

    if (current == null) {
      ref.invalidateSelf();
      return;
    }

    state = AsyncData<WalletTransactionsViewState>(
      current.copyWith(
        isRefreshing: true,
        clearContentFailure: true,
        clearPaginationFailure: true,
      ),
    );

    await _reloadFirstPage(current.filters);
  }

  Future<void> loadMore() async {
    final WalletTransactionsViewState? current = _currentValue;

    if (current == null || !current.canLoadMore) {
      return;
    }

    final String cursor = current.nextCursor!.trim();

    state = AsyncData<WalletTransactionsViewState>(
      current.copyWith(isLoadingMore: true, clearPaginationFailure: true),
    );

    try {
      final WalletTransactionsPageLoader loader = ref.read(
        walletTransactionsPageLoaderProvider,
      );

      final WalletTransactionsPage page = await loader(
        WalletTransactionsQuery(filters: current.filters, cursor: cursor),
      );

      _validatePage(page);

      final List<WalletTransactionRecord> combined = <WalletTransactionRecord>[
        ...current.transactions,
        ...page.transactions,
      ];

      _validateCombinedTransactions(combined);

      final WalletTransactionsViewState latest = _currentValue ?? current;

      state = AsyncData<WalletTransactionsViewState>(
        latest.copyWith(
          transactions: List<WalletTransactionRecord>.unmodifiable(combined),
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearNextCursor: !page.hasMore,
          isLoadingMore: false,
          clearPaginationFailure: true,
        ),
      );
    } on WalletFailure catch (failure) {
      final WalletTransactionsViewState latest = _currentValue ?? current;

      state = AsyncData<WalletTransactionsViewState>(
        latest.copyWith(isLoadingMore: false, paginationFailure: failure),
      );
    } catch (_) {
      final WalletTransactionsViewState latest = _currentValue ?? current;

      state = AsyncData<WalletTransactionsViewState>(
        latest.copyWith(
          isLoadingMore: false,
          paginationFailure: WalletFailure.unknown(),
        ),
      );
    }
  }

  Future<void> retryLoadMore() async {
    await loadMore();
  }

  Future<void> _reloadFirstPage(
    WalletTransactionFilters filters, {
    bool preserveCurrentItemsOnFailure = false,
  }) async {
    final WalletTransactionsViewState? beforeLoad = _currentValue;

    if (beforeLoad == null) {
      return;
    }

    try {
      final WalletTransactionsPageLoader loader = ref.read(
        walletTransactionsPageLoaderProvider,
      );

      final WalletTransactionsPage page = await loader(
        WalletTransactionsQuery(filters: filters),
      );

      _validatePage(page);

      final WalletTransactionsViewState latest = _currentValue ?? beforeLoad;

      state = AsyncData<WalletTransactionsViewState>(
        latest.copyWith(
          filters: filters,
          transactions: List<WalletTransactionRecord>.unmodifiable(
            page.transactions,
          ),
          hasMore: page.hasMore,
          nextCursor: page.nextCursor,
          clearNextCursor: !page.hasMore,
          isRefreshing: false,
          isLoadingMore: false,
          clearContentFailure: true,
          clearPaginationFailure: true,
        ),
      );
    } on WalletFailure catch (failure) {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filters: filters,
        failure: failure,
        preserveCurrentItemsOnFailure: preserveCurrentItemsOnFailure,
      );
    } catch (_) {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filters: filters,
        failure: WalletFailure.unknown(),
        preserveCurrentItemsOnFailure: preserveCurrentItemsOnFailure,
      );
    }
  }

  void _setFirstPageFailure({
    required WalletTransactionsViewState beforeLoad,
    required WalletTransactionFilters filters,
    required WalletFailure failure,
    required bool preserveCurrentItemsOnFailure,
  }) {
    final WalletTransactionsViewState latest = _currentValue ?? beforeLoad;

    state = AsyncData<WalletTransactionsViewState>(
      latest.copyWith(
        filters: filters,
        transactions: preserveCurrentItemsOnFailure
            ? beforeLoad.transactions
            : const <WalletTransactionRecord>[],
        hasMore: preserveCurrentItemsOnFailure ? beforeLoad.hasMore : false,
        nextCursor: preserveCurrentItemsOnFailure
            ? beforeLoad.nextCursor
            : null,
        clearNextCursor: !preserveCurrentItemsOnFailure,
        isRefreshing: false,
        isLoadingMore: false,
        contentFailure: failure,
        clearPaginationFailure: true,
      ),
    );
  }

  WalletTransactionsViewState? get _currentValue {
    return switch (state) {
      AsyncData<WalletTransactionsViewState>(:final value) => value,
      _ => null,
    };
  }
}

void _validateFilterOptions(WalletTransactionFilterOptions options) {
  if (!options.isConsistent) {
    throw WalletFailure.inconsistentResponse();
  }
}

void _validatePage(WalletTransactionsPage page) {
  if (!page.isConsistent) {
    throw WalletFailure.inconsistentResponse();
  }
}

void _validateCombinedTransactions(List<WalletTransactionRecord> transactions) {
  final Set<String> ids = <String>{};

  for (int index = 0; index < transactions.length; index++) {
    final WalletTransactionRecord transaction = transactions[index];

    if (!transaction.hasValidIdentity || !transaction.hasValidAmount) {
      throw WalletFailure.inconsistentResponse();
    }

    if (!ids.add(transaction.transactionId.trim())) {
      throw WalletFailure.inconsistentResponse();
    }

    if (index > 0 &&
        transaction.occurredAt.isAfter(transactions[index - 1].occurredAt)) {
      throw WalletFailure.inconsistentResponse();
    }
  }
}

Future<WalletTransactionFilterOptions>
_mockLoadWalletTransactionFilterOptions() async {
  await Future<void>.delayed(const Duration(milliseconds: 180));

  return const WalletTransactionFilterOptions(
    jam3eteSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'association-001',
        module: WalletTransactionModule.jam3ete,
        displayName: 'Family Circle',
      ),
      WalletTransactionSourceOption(
        sourceObjectId: 'association-002',
        module: WalletTransactionModule.jam3ete,
        displayName: 'Friends Circle',
      ),
      WalletTransactionSourceOption(
        sourceObjectId: 'association-003',
        module: WalletTransactionModule.jam3ete,
        displayName: 'Team Savings',
      ),
    ],
    rentalSources: <WalletTransactionSourceOption>[
      WalletTransactionSourceOption(
        sourceObjectId: 'rental-contract-001',
        module: WalletTransactionModule.rentals,
        displayName: 'Dabouq Apartment',
      ),
      WalletTransactionSourceOption(
        sourceObjectId: 'rental-contract-002',
        module: WalletTransactionModule.rentals,
        displayName: 'Um Uthaina House',
      ),
      WalletTransactionSourceOption(
        sourceObjectId: 'rental-contract-003',
        module: WalletTransactionModule.rentals,
        displayName: 'Khalda Apartment',
      ),
    ],
  );
}

Future<WalletTransactionsPage> _mockLoadWalletTransactionsPage(
  WalletTransactionsQuery query,
) async {
  await Future<void>.delayed(const Duration(milliseconds: 260));

  if (!query.isValid) {
    throw WalletFailure.inconsistentResponse();
  }

  final List<WalletTransactionRecord> filtered = _mockWalletTransactions()
      .where((WalletTransactionRecord transaction) {
        return _matchesFilters(transaction, query.filters);
      })
      .toList(growable: false);

  final int offset = _parseCursor(query.cursor);

  if (offset > filtered.length) {
    throw WalletFailure.inconsistentResponse();
  }

  final int requestedEnd = offset + query.limit;
  final int end = requestedEnd > filtered.length
      ? filtered.length
      : requestedEnd;
  final List<WalletTransactionRecord> pageItems = filtered.sublist(offset, end);

  final bool hasMore = end < filtered.length;

  return WalletTransactionsPage(
    transactions: List<WalletTransactionRecord>.unmodifiable(pageItems),
    hasMore: hasMore,
    nextCursor: hasMore ? 'offset:$end' : null,
  );
}

bool _matchesFilters(
  WalletTransactionRecord transaction,
  WalletTransactionFilters filters,
) {
  final WalletTransactionModule? module = filters.module.moduleValue;

  if (module != null && transaction.module != module) {
    return false;
  }

  final WalletTransactionDirection? direction =
      filters.direction.directionValue;

  if (direction != null && transaction.direction != direction) {
    return false;
  }

  final WalletTransactionStatus? status = filters.status.statusValue;

  if (status != null && transaction.status != status) {
    return false;
  }

  final WalletTransactionSourceOption? source = filters.source;

  if (source != null &&
      transaction.sourceObjectId.trim() != source.sourceObjectId.trim()) {
    return false;
  }

  final DateTime occurredDate = _dateOnly(transaction.occurredAt);

  final DateTime? from = filters.dateRange.from;

  if (from != null && occurredDate.isBefore(_dateOnly(from))) {
    return false;
  }

  final DateTime? to = filters.dateRange.to;

  if (to != null && occurredDate.isAfter(_dateOnly(to))) {
    return false;
  }

  return true;
}

int _parseCursor(String? cursor) {
  if (cursor == null) {
    return 0;
  }

  final String normalized = cursor.trim();

  if (!normalized.startsWith('offset:')) {
    throw WalletFailure.inconsistentResponse();
  }

  final int? offset = int.tryParse(normalized.substring('offset:'.length));

  if (offset == null || offset < 0) {
    throw WalletFailure.inconsistentResponse();
  }

  return offset;
}

List<WalletTransactionRecord> _mockWalletTransactions() {
  final DateTime now = DateTime.now();

  final List<WalletTransactionSourceOption> rentalSources =
      const <WalletTransactionSourceOption>[
        WalletTransactionSourceOption(
          sourceObjectId: 'rental-contract-001',
          module: WalletTransactionModule.rentals,
          displayName: 'Dabouq Apartment',
        ),
        WalletTransactionSourceOption(
          sourceObjectId: 'rental-contract-002',
          module: WalletTransactionModule.rentals,
          displayName: 'Um Uthaina House',
        ),
        WalletTransactionSourceOption(
          sourceObjectId: 'rental-contract-003',
          module: WalletTransactionModule.rentals,
          displayName: 'Khalda Apartment',
        ),
      ];

  final List<WalletTransactionSourceOption> jam3eteSources =
      const <WalletTransactionSourceOption>[
        WalletTransactionSourceOption(
          sourceObjectId: 'association-001',
          module: WalletTransactionModule.jam3ete,
          displayName: 'Family Circle',
        ),
        WalletTransactionSourceOption(
          sourceObjectId: 'association-002',
          module: WalletTransactionModule.jam3ete,
          displayName: 'Friends Circle',
        ),
        WalletTransactionSourceOption(
          sourceObjectId: 'association-003',
          module: WalletTransactionModule.jam3ete,
          displayName: 'Team Savings',
        ),
      ];

  final List<WalletTransactionRecord> records = <WalletTransactionRecord>[];

  for (int index = 0; index < 36; index++) {
    final WalletTransactionType type = WalletTransactionType
        .values[index % WalletTransactionType.values.length];

    final WalletTransactionStatus status = switch (index % 7) {
      2 => WalletTransactionStatus.pending,
      5 => WalletTransactionStatus.failed,
      _ => WalletTransactionStatus.completed,
    };

    final bool isRental = type.module == WalletTransactionModule.rentals;

    final WalletTransactionSourceOption source = isRental
        ? rentalSources[index % rentalSources.length]
        : jam3eteSources[index % jam3eteSources.length];

    final bool hasPaymentId = switch (type) {
      WalletTransactionType.rentalReceived ||
      WalletTransactionType.rentalPaid ||
      WalletTransactionType.jam3eteContribution => index % 3 != 1,
      WalletTransactionType.jam3etePayout => false,
    };

    final double amount = switch (type) {
      WalletTransactionType.rentalReceived => 850 + ((index % 4) * 175),
      WalletTransactionType.rentalPaid => 450 + ((index % 3) * 125),
      WalletTransactionType.jam3etePayout => 1000 + ((index % 5) * 250),
      WalletTransactionType.jam3eteContribution => 100 + ((index % 4) * 50),
    }.toDouble();

    records.add(
      WalletTransactionRecord(
        transactionId: 'wallet-transaction-${(1000 + index).toString()}',
        paymentId: hasPaymentId
            ? 'wallet-payment-${(2000 + index).toString()}'
            : null,
        type: type,
        status: status,
        title: type.displayLabel,
        sourceObjectId: source.sourceObjectId,
        sourceDisplayName: source.displayName,
        canOpenSource: index % 8 != 7,
        amount: amount,
        occurredAt: now.subtract(Duration(hours: (index * 7) + 2)),
      ),
    );
  }

  records.sort(
    (WalletTransactionRecord left, WalletTransactionRecord right) =>
        right.occurredAt.compareTo(left.occurredAt),
  );

  return List<WalletTransactionRecord>.unmodifiable(records);
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}
