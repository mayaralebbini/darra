import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/data/wallet_repository.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';
import 'package:darra_app/features/wallet/presentation/providers/wallet_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef WalletTransactionsPageLoader =
    Future<WalletTransactionsPage> Function(WalletTransactionsQuery query);

typedef WalletTransactionFilterOptionsLoader =
    Future<WalletTransactionFilterOptions> Function();

final walletTransactionsPageLoaderProvider =
    Provider<WalletTransactionsPageLoader>((Ref ref) {
      final WalletRepository repository = ref.watch(walletRepositoryProvider);
      return repository.getTransactions;
    });

final walletTransactionFilterOptionsLoaderProvider =
    Provider<WalletTransactionFilterOptionsLoader>((Ref ref) {
      final WalletRepository repository = ref.watch(walletRepositoryProvider);
      return repository.getTransactionFilterOptions;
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
    } on ApiFailure catch (error) {
      throw _mapWalletTransactionsApiFailure(error);
    } on FormatException {
      throw WalletFailure.inconsistentResponse();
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
      _setPaginationFailure(current, failure);
    } on ApiFailure catch (error) {
      _setPaginationFailure(current, _mapWalletTransactionsApiFailure(error));
    } on FormatException {
      _setPaginationFailure(current, WalletFailure.inconsistentResponse());
    } catch (_) {
      _setPaginationFailure(current, WalletFailure.unknown());
    }
  }

  Future<void> retryLoadMore() async {
    await loadMore();
  }

  void _setPaginationFailure(
    WalletTransactionsViewState current,
    WalletFailure failure,
  ) {
    final WalletTransactionsViewState latest = _currentValue ?? current;

    state = AsyncData<WalletTransactionsViewState>(
      latest.copyWith(isLoadingMore: false, paginationFailure: failure),
    );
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
    } on ApiFailure catch (error) {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filters: filters,
        failure: _mapWalletTransactionsApiFailure(error),
        preserveCurrentItemsOnFailure: preserveCurrentItemsOnFailure,
      );
    } on FormatException {
      _setFirstPageFailure(
        beforeLoad: beforeLoad,
        filters: filters,
        failure: WalletFailure.inconsistentResponse(),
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

WalletFailure _mapWalletTransactionsApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return WalletFailure.authenticationRequired();

    case 'WALLET_TRANSACTIONS_FORBIDDEN':
      return WalletFailure.forbidden();

    case 'WALLET_TRANSACTIONS_UNAVAILABLE':
    case 'WALLET_TRANSACTION_FILTER_OPTIONS_UNAVAILABLE':
      return WalletFailure.unavailable();

    case 'INVALID_TRANSACTION_QUERY':
    case 'TRANSACTION_SOURCE_NOT_FOUND':
      return WalletFailure.inconsistentResponse();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      WalletFailure.authenticationRequired(),

    ApiFailureType.forbidden => WalletFailure.forbidden(),

    ApiFailureType.network || ApiFailureType.timeout => WalletFailure.network(),

    ApiFailureType.server => WalletFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => WalletFailure.unavailable(),

    ApiFailureType.validation ||
    ApiFailureType.notFound ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => WalletFailure.inconsistentResponse(),

    _ => WalletFailure.unknown(),
  };
}
