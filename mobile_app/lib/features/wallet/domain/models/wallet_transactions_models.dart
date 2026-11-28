import 'package:darra_app/core/localization/l10n.dart';
import 'wallet_models.dart';

enum WalletTransactionsModuleFilter { all, rentals, jam3ete }

extension WalletTransactionsModuleFilterX on WalletTransactionsModuleFilter {
  String? get apiValue {
    return switch (this) {
      WalletTransactionsModuleFilter.all => null,
      WalletTransactionsModuleFilter.rentals => 'RENTALS',
      WalletTransactionsModuleFilter.jam3ete => 'JAM3ETE',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionsModuleFilter.all => L10n.current.filterAllModules,
      WalletTransactionsModuleFilter.rentals => L10n.current.moduleRentals,
      WalletTransactionsModuleFilter.jam3ete => L10n.current.moduleJam3ete,
    };
  }

  WalletTransactionModule? get moduleValue {
    return switch (this) {
      WalletTransactionsModuleFilter.all => null,
      WalletTransactionsModuleFilter.rentals => WalletTransactionModule.rentals,
      WalletTransactionsModuleFilter.jam3ete => WalletTransactionModule.jam3ete,
    };
  }
}

enum WalletTransactionsDirectionFilter { all, added, deducted }

extension WalletTransactionsDirectionFilterX
    on WalletTransactionsDirectionFilter {
  String? get apiValue {
    return switch (this) {
      WalletTransactionsDirectionFilter.all => null,
      WalletTransactionsDirectionFilter.added => 'CREDIT',
      WalletTransactionsDirectionFilter.deducted => 'DEBIT',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionsDirectionFilter.all => L10n.current.filterAllDirections,
      WalletTransactionsDirectionFilter.added =>
        L10n.current.walletDirectionAdded,
      WalletTransactionsDirectionFilter.deducted =>
        L10n.current.walletDirectionDeducted,
    };
  }

  WalletTransactionDirection? get directionValue {
    return switch (this) {
      WalletTransactionsDirectionFilter.all => null,
      WalletTransactionsDirectionFilter.added =>
        WalletTransactionDirection.credit,
      WalletTransactionsDirectionFilter.deducted =>
        WalletTransactionDirection.debit,
    };
  }
}

enum WalletTransactionsStatusFilter { all, completed, pending, failed }

extension WalletTransactionsStatusFilterX on WalletTransactionsStatusFilter {
  String? get apiValue {
    return switch (this) {
      WalletTransactionsStatusFilter.all => null,
      WalletTransactionsStatusFilter.completed => 'COMPLETED',
      WalletTransactionsStatusFilter.pending => 'PENDING',
      WalletTransactionsStatusFilter.failed => 'FAILED',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionsStatusFilter.all => L10n.current.filterAllStatuses,
      WalletTransactionsStatusFilter.completed => L10n.current.statusCompleted,
      WalletTransactionsStatusFilter.pending => L10n.current.statusPending,
      WalletTransactionsStatusFilter.failed => L10n.current.statusFailed,
    };
  }

  WalletTransactionStatus? get statusValue {
    return switch (this) {
      WalletTransactionsStatusFilter.all => null,
      WalletTransactionsStatusFilter.completed =>
        WalletTransactionStatus.completed,
      WalletTransactionsStatusFilter.pending => WalletTransactionStatus.pending,
      WalletTransactionsStatusFilter.failed => WalletTransactionStatus.failed,
    };
  }
}

class WalletTransactionSourceOption {
  const WalletTransactionSourceOption({
    required this.sourceObjectId,
    required this.module,
    required this.displayName,
  });

  final String sourceObjectId;
  final WalletTransactionModule module;
  final String displayName;

  bool get isValid {
    return sourceObjectId.trim().isNotEmpty && displayName.trim().isNotEmpty;
  }
}

class WalletTransactionDateRange {
  const WalletTransactionDateRange({this.from, this.to});

  final DateTime? from;
  final DateTime? to;

  static const WalletTransactionDateRange empty = WalletTransactionDateRange();

  bool get isEmpty => from == null && to == null;

  bool get isValid {
    if (from == null || to == null) {
      return true;
    }

    return !_dateOnly(from!).isAfter(_dateOnly(to!));
  }

  bool get hasFrom => from != null;

  bool get hasTo => to != null;

  WalletTransactionDateRange copyWith({
    DateTime? from,
    DateTime? to,
    bool clearFrom = false,
    bool clearTo = false,
  }) {
    return WalletTransactionDateRange(
      from: clearFrom ? null : from ?? this.from,
      to: clearTo ? null : to ?? this.to,
    );
  }
}

class WalletTransactionFilters {
  const WalletTransactionFilters({
    this.module = WalletTransactionsModuleFilter.all,
    this.direction = WalletTransactionsDirectionFilter.all,
    this.status = WalletTransactionsStatusFilter.all,
    this.dateRange = WalletTransactionDateRange.empty,
    this.source,
  });

  final WalletTransactionsModuleFilter module;
  final WalletTransactionsDirectionFilter direction;
  final WalletTransactionsStatusFilter status;
  final WalletTransactionDateRange dateRange;
  final WalletTransactionSourceOption? source;

  static const WalletTransactionFilters initial = WalletTransactionFilters();

  bool get isValid {
    if (!dateRange.isValid) {
      return false;
    }

    final WalletTransactionSourceOption? selectedSource = source;

    if (selectedSource == null) {
      return true;
    }

    if (!selectedSource.isValid) {
      return false;
    }

    final WalletTransactionModule? selectedModule = module.moduleValue;

    if (selectedModule == null) {
      return false;
    }

    return selectedSource.module == selectedModule;
  }

  bool get hasActiveFilters {
    return module != WalletTransactionsModuleFilter.all ||
        direction != WalletTransactionsDirectionFilter.all ||
        status != WalletTransactionsStatusFilter.all ||
        !dateRange.isEmpty ||
        source != null;
  }

  int get activeFilterCount {
    int count = 0;

    if (module != WalletTransactionsModuleFilter.all) {
      count++;
    }

    if (direction != WalletTransactionsDirectionFilter.all) {
      count++;
    }

    if (status != WalletTransactionsStatusFilter.all) {
      count++;
    }

    if (!dateRange.isEmpty) {
      count++;
    }

    if (source != null) {
      count++;
    }

    return count;
  }

  WalletTransactionFilters copyWith({
    WalletTransactionsModuleFilter? module,
    WalletTransactionsDirectionFilter? direction,
    WalletTransactionsStatusFilter? status,
    WalletTransactionDateRange? dateRange,
    WalletTransactionSourceOption? source,
    bool clearDateRange = false,
    bool clearSource = false,
  }) {
    final WalletTransactionsModuleFilter nextModule = module ?? this.module;

    WalletTransactionSourceOption? nextSource = clearSource
        ? null
        : source ?? this.source;

    final WalletTransactionModule? nextModuleValue = nextModule.moduleValue;

    if (nextModuleValue == null ||
        (nextSource != null && nextSource.module != nextModuleValue)) {
      nextSource = null;
    }

    return WalletTransactionFilters(
      module: nextModule,
      direction: direction ?? this.direction,
      status: status ?? this.status,
      dateRange: clearDateRange
          ? WalletTransactionDateRange.empty
          : dateRange ?? this.dateRange,
      source: nextSource,
    );
  }

  WalletTransactionFilters clearAll() {
    return initial;
  }
}

class WalletTransactionFilterOptions {
  const WalletTransactionFilterOptions({
    required this.jam3eteSources,
    required this.rentalSources,
  });

  final List<WalletTransactionSourceOption> jam3eteSources;
  final List<WalletTransactionSourceOption> rentalSources;

  static const WalletTransactionFilterOptions empty =
      WalletTransactionFilterOptions(
        jam3eteSources: <WalletTransactionSourceOption>[],
        rentalSources: <WalletTransactionSourceOption>[],
      );

  List<WalletTransactionSourceOption> sourcesFor(
    WalletTransactionsModuleFilter module,
  ) {
    return switch (module) {
      WalletTransactionsModuleFilter.all =>
        const <WalletTransactionSourceOption>[],
      WalletTransactionsModuleFilter.rentals => rentalSources,
      WalletTransactionsModuleFilter.jam3ete => jam3eteSources,
    };
  }

  bool get isConsistent {
    return _hasValidUniqueSources(
          jam3eteSources,
          WalletTransactionModule.jam3ete,
        ) &&
        _hasValidUniqueSources(rentalSources, WalletTransactionModule.rentals);
  }

  bool _hasValidUniqueSources(
    List<WalletTransactionSourceOption> sources,
    WalletTransactionModule expectedModule,
  ) {
    final Set<String> ids = <String>{};

    for (final WalletTransactionSourceOption source in sources) {
      if (!source.isValid || source.module != expectedModule) {
        return false;
      }

      if (!ids.add(source.sourceObjectId.trim())) {
        return false;
      }
    }

    return true;
  }
}

class WalletTransactionsPage {
  const WalletTransactionsPage({
    required this.transactions,
    required this.hasMore,
    this.nextCursor,
  });

  static const int mob09PageSize = 20;

  final List<WalletTransactionRecord> transactions;
  final bool hasMore;
  final String? nextCursor;

  bool get hasValidTransactionCount {
    return transactions.length <= mob09PageSize;
  }

  bool get hasValidTransactions {
    return transactions.every((WalletTransactionRecord transaction) {
      return transaction.hasValidIdentity && transaction.hasValidAmount;
    });
  }

  bool get areTransactionsNewestFirst {
    for (int index = 1; index < transactions.length; index++) {
      final DateTime previous = transactions[index - 1].occurredAt;
      final DateTime current = transactions[index].occurredAt;

      if (current.isAfter(previous)) {
        return false;
      }
    }

    return true;
  }

  bool get hasUniqueTransactionIds {
    final Set<String> ids = <String>{};

    for (final WalletTransactionRecord transaction in transactions) {
      if (!ids.add(transaction.transactionId.trim())) {
        return false;
      }
    }

    return true;
  }

  bool get hasValidPaginationState {
    final String? cursor = nextCursor;

    if (hasMore) {
      return transactions.isNotEmpty && cursor?.trim().isNotEmpty == true;
    }

    return cursor == null || cursor.trim().isEmpty;
  }

  bool get isConsistent {
    return hasValidTransactionCount &&
        hasValidTransactions &&
        areTransactionsNewestFirst &&
        hasUniqueTransactionIds &&
        hasValidPaginationState;
  }
}

class WalletTransactionsQuery {
  const WalletTransactionsQuery({
    required this.filters,
    this.cursor,
    this.limit = WalletTransactionsPage.mob09PageSize,
  });

  final WalletTransactionFilters filters;
  final String? cursor;
  final int limit;

  bool get isFirstPage => cursor == null;

  bool get isValid {
    return filters.isValid &&
        limit == WalletTransactionsPage.mob09PageSize &&
        (cursor == null || cursor!.trim().isNotEmpty);
  }

  WalletTransactionsQuery nextPage(String nextCursor) {
    return WalletTransactionsQuery(
      filters: filters,
      cursor: nextCursor,
      limit: limit,
    );
  }
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}
