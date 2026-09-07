import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_payment_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transaction_details_models.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_transactions_models.dart';

abstract interface class WalletRepository {
  Future<UnifiedWalletData> getUnifiedWallet();

  Future<WalletTransactionFilterOptions> getTransactionFilterOptions();

  Future<WalletTransactionsPage> getTransactions(WalletTransactionsQuery query);

  Future<WalletTransactionDetails> getTransactionDetails(String transactionId);

  Future<WalletPaymentDetails> getPaymentDetails(String paymentId);
}

class DioWalletRepository implements WalletRepository {
  const DioWalletRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UnifiedWalletData> getUnifiedWallet() {
    return _guardInvalidResponse(_getUnifiedWallet);
  }

  Future<UnifiedWalletData> _getUnifiedWallet() async {
    final summaryResponse = await _apiClient.get<Map<String, dynamic>>(
      'wallet',
      decodeData: (Object? value) => _requireObject(value, 'wallet summary'),
    );

    final recentTransactionsResponse = await _apiClient
        .get<Map<String, dynamic>>(
          'transactions',
          queryParameters: const <String, dynamic>{'limit': '5'},
          decodeData: (Object? value) {
            return _requireObject(value, 'recent wallet transactions');
          },
        );

    if (summaryResponse.code != 'WALLET_SUMMARY_RETRIEVED') {
      throw const FormatException('Unexpected Wallet summary response code.');
    }

    if (recentTransactionsResponse.code != 'WALLET_TRANSACTIONS_RETRIEVED') {
      throw const FormatException(
        'Unexpected Wallet recent-transactions response code.',
      );
    }

    final List<WalletTransactionRecord> recentTransactions =
        _decodeTransactionCollection(
          recentTransactionsResponse.data['transactions'],
          'transactions',
        );

    return _decodeUnifiedWallet(
      summaryResponse.data,
      recentTransactions: recentTransactions,
    );
  }

  @override
  Future<WalletTransactionFilterOptions> getTransactionFilterOptions() {
    return _guardInvalidResponse(_getTransactionFilterOptions);
  }

  Future<WalletTransactionFilterOptions> _getTransactionFilterOptions() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      'transactions/filter-options',
      decodeData: (Object? value) {
        return _requireObject(value, 'wallet transaction filter options');
      },
    );

    if (response.code != 'WALLET_TRANSACTION_FILTER_OPTIONS_RETRIEVED') {
      throw const FormatException(
        'Unexpected Wallet transaction filter-options response code.',
      );
    }

    return WalletTransactionFilterOptions(
      jam3eteSources: _decodeSourceOptions(
        response.data['jam3eteSources'],
        field: 'jam3eteSources',
        expectedModule: WalletTransactionModule.jam3ete,
      ),
      rentalSources: _decodeSourceOptions(
        response.data['rentalSources'],
        field: 'rentalSources',
        expectedModule: WalletTransactionModule.rentals,
      ),
    );
  }

  @override
  Future<WalletTransactionsPage> getTransactions(
    WalletTransactionsQuery query,
  ) {
    return _guardInvalidResponse(() => _getTransactions(query));
  }

  Future<WalletTransactionsPage> _getTransactions(
    WalletTransactionsQuery query,
  ) async {
    if (!query.isValid) {
      throw const FormatException('The Wallet transactions query is invalid.');
    }

    final Map<String, dynamic> queryParameters = <String, dynamic>{
      'limit': query.limit.toString(),
    };

    final String? module = query.filters.module.apiValue;
    final String? direction = query.filters.direction.apiValue;
    final String? status = query.filters.status.apiValue;
    final DateTime? from = query.filters.dateRange.from;
    final DateTime? to = query.filters.dateRange.to;
    final WalletTransactionSourceOption? source = query.filters.source;
    final String? cursor = query.cursor?.trim();

    if (module != null) {
      queryParameters['module'] = module;
    }

    if (direction != null) {
      queryParameters['direction'] = direction;
    }

    if (status != null) {
      queryParameters['status'] = status;
    }

    if (from != null) {
      queryParameters['from'] = _formatDateOnly(from);
    }

    if (to != null) {
      queryParameters['to'] = _formatDateOnly(to);
    }

    if (source != null) {
      queryParameters['sourceObjectId'] = source.sourceObjectId.trim();
    }

    if (cursor != null && cursor.isNotEmpty) {
      queryParameters['cursor'] = cursor;
    }

    final response = await _apiClient.get<Map<String, dynamic>>(
      'transactions',
      queryParameters: queryParameters,
      decodeData: (Object? value) {
        return _requireObject(value, 'wallet transaction page');
      },
    );

    if (response.code != 'WALLET_TRANSACTIONS_RETRIEVED') {
      throw const FormatException(
        'Unexpected Wallet transactions response code.',
      );
    }

    final List<WalletTransactionRecord> transactions =
        _decodeTransactionCollection(
          response.data['transactions'],
          'transactions',
        );

    final bool hasMore = _requireBool(response.data['hasMore'], 'hasMore');
    final String? nextCursor = _optionalString(
      response.data['nextCursor'],
      'nextCursor',
    );

    return WalletTransactionsPage(
      transactions: transactions,
      hasMore: hasMore,
      nextCursor: nextCursor,
    );
  }

  @override
  Future<WalletTransactionDetails> getTransactionDetails(String transactionId) {
    return _guardInvalidResponse(() => _getTransactionDetails(transactionId));
  }

  Future<WalletTransactionDetails> _getTransactionDetails(
    String transactionId,
  ) async {
    final String normalizedId = _requireIdentifier(
      transactionId,
      'Wallet transaction ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'transactions/${Uri.encodeComponent(normalizedId)}',
      decodeData: (Object? value) {
        return _requireObject(value, 'wallet transaction details');
      },
    );

    if (response.code != 'WALLET_TRANSACTION_RETRIEVED') {
      throw const FormatException(
        'Unexpected Wallet transaction-details response code.',
      );
    }

    return WalletTransactionDetails(
      transaction: _decodeTransaction(response.data),
      currencyCode: _requireString(
        response.data['currencyCode'],
        'currencyCode',
      ),
    );
  }

  @override
  Future<WalletPaymentDetails> getPaymentDetails(String paymentId) {
    return _guardInvalidResponse(() => _getPaymentDetails(paymentId));
  }

  Future<WalletPaymentDetails> _getPaymentDetails(String paymentId) async {
    final String normalizedId = _requireIdentifier(
      paymentId,
      'Wallet payment ID',
    );

    final response = await _apiClient.get<Map<String, dynamic>>(
      'payments/${Uri.encodeComponent(normalizedId)}',
      decodeData: (Object? value) {
        return _requireObject(value, 'wallet payment details');
      },
    );

    if (response.code != 'WALLET_PAYMENT_RETRIEVED') {
      throw const FormatException(
        'Unexpected Wallet payment-details response code.',
      );
    }

    return _decodePaymentDetails(response.data);
  }

  Future<T> _guardInvalidResponse<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on ApiFailure {
      rethrow;
    } on FormatException {
      throw ApiFailure.invalidResponse();
    }
  }
}

UnifiedWalletData _decodeUnifiedWallet(
  Map<String, dynamic> json, {
  required List<WalletTransactionRecord> recentTransactions,
}) {
  final Map<String, dynamic> lifetime = _requireObject(
    json['lifetime'],
    'lifetime',
  );
  final Map<String, dynamic> currentMonth = _requireObject(
    json['currentMonth'],
    'currentMonth',
  );
  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'permissions',
  );

  return UnifiedWalletData(
    currencyCode: _requireString(json['currencyCode'], 'currencyCode'),
    lifetime: WalletLifetimeSummary(
      totalBalance: _requireDouble(
        lifetime['totalBalance'],
        'lifetime.totalBalance',
      ),
      totalCredited: _requireDouble(
        lifetime['totalCredited'],
        'lifetime.totalCredited',
      ),
      totalDeducted: _requireDouble(
        lifetime['totalDeducted'],
        'lifetime.totalDeducted',
      ),
    ),
    currentMonth: WalletMonthlySummary(
      year: _requireInt(currentMonth['year'], 'currentMonth.year'),
      month: _requireInt(currentMonth['month'], 'currentMonth.month'),
      rentalReceived: _requireDouble(
        currentMonth['rentalReceived'],
        'currentMonth.rentalReceived',
      ),
      rentalPaid: _requireDouble(
        currentMonth['rentalPaid'],
        'currentMonth.rentalPaid',
      ),
      jam3etePayouts: _requireDouble(
        currentMonth['jam3etePayouts'],
        'currentMonth.jam3etePayouts',
      ),
      jam3eteContributions: _requireDouble(
        currentMonth['jam3eteContributions'],
        'currentMonth.jam3eteContributions',
      ),
    ),
    recentTransactions: List<WalletTransactionRecord>.unmodifiable(
      recentTransactions,
    ),
    permissions: WalletPermissions(
      canManageMockCard: _requireBool(
        permissions['canManageMockCard'],
        'permissions.canManageMockCard',
      ),
    ),
  );
}

List<WalletTransactionSourceOption> _decodeSourceOptions(
  Object? value, {
  required String field,
  required WalletTransactionModule expectedModule,
}) {
  return _requireList(value, field)
      .map<WalletTransactionSourceOption>((Object? itemValue) {
        final Map<String, dynamic> item = _requireObject(
          itemValue,
          '$field item',
        );

        final WalletTransactionModule module = _parseTransactionModule(
          _requireString(item['module'], '$field.module'),
        );

        if (module != expectedModule) {
          throw FormatException(
            'The $field item uses an unexpected source module.',
          );
        }

        return WalletTransactionSourceOption(
          sourceObjectId: _requireString(
            item['sourceObjectId'],
            '$field.sourceObjectId',
          ),
          module: module,
          displayName: _requireString(
            item['displayName'],
            '$field.displayName',
          ),
        );
      })
      .toList(growable: false);
}

List<WalletTransactionRecord> _decodeTransactionCollection(
  Object? value,
  String field,
) {
  return List<WalletTransactionRecord>.unmodifiable(
    _requireList(value, field).map<WalletTransactionRecord>((Object? item) {
      return _decodeTransaction(_requireObject(item, '$field item'));
    }),
  );
}

WalletTransactionRecord _decodeTransaction(Map<String, dynamic> json) {
  return WalletTransactionRecord(
    transactionId: _requireString(json['transactionId'], 'transactionId'),
    paymentId: _optionalString(json['paymentId'], 'paymentId'),
    type: _parseTransactionType(_requireString(json['type'], 'type')),
    status: _parseTransactionStatus(_requireString(json['status'], 'status')),
    title: _requireString(json['title'], 'title'),
    sourceObjectId: _requireString(json['sourceObjectId'], 'sourceObjectId'),
    sourceDisplayName: _requireString(
      json['sourceDisplayName'],
      'sourceDisplayName',
    ),
    canOpenSource: _requireBool(json['canOpenSource'], 'canOpenSource'),
    amount: _requireDouble(json['amount'], 'amount'),
    occurredAt: _requireDateTime(json['occurredAt'], 'occurredAt'),
  );
}

WalletPaymentDetails _decodePaymentDetails(Map<String, dynamic> json) {
  final Map<String, dynamic> source = _requireObject(json['source'], 'source');
  final WalletTransactionModule module = _parseTransactionModule(
    _requireString(source['module'], 'source.module'),
  );
  final Map<String, dynamic> coverageJson = _requireObject(
    json['coverage'],
    'coverage',
  );

  final WalletPaymentCoverage coverage = switch (module) {
    WalletTransactionModule.rentals => WalletRentalPaymentCoverage(
      periodStart: _requireDateOnly(
        coverageJson['periodStart'],
        'coverage.periodStart',
      ),
      periodEnd: _requireDateOnly(
        coverageJson['periodEnd'],
        'coverage.periodEnd',
      ),
    ),
    WalletTransactionModule.jam3ete => WalletJam3etePaymentCoverage(
      cycleNumber: _requireInt(
        coverageJson['cycleNumber'],
        'coverage.cycleNumber',
      ),
      shareNumber: _requireInt(
        coverageJson['shareNumber'],
        'coverage.shareNumber',
      ),
    ),
  };

  final List<WalletPaymentTimelineEvent> timeline =
      _requireList(json['timeline'], 'timeline')
          .map<WalletPaymentTimelineEvent>((Object? itemValue) {
            final Map<String, dynamic> item = _requireObject(
              itemValue,
              'timeline item',
            );

            return WalletPaymentTimelineEvent(
              status: _parsePaymentStatus(
                _requireString(item['status'], 'timeline.status'),
              ),
              occurredAt: _requireDateTime(
                item['occurredAt'],
                'timeline.occurredAt',
              ),
            );
          })
          .toList(growable: false);

  return WalletPaymentDetails(
    paymentId: _requireString(json['paymentId'], 'paymentId'),
    paymentNumber: _requireString(json['paymentNumber'], 'paymentNumber'),
    source: WalletPaymentSource(
      module: module,
      objectId: _requireString(source['objectId'], 'source.objectId'),
      displayName: _requireString(source['displayName'], 'source.displayName'),
      canOpen: _requireBool(source['canOpen'], 'source.canOpen'),
    ),
    amount: _requireDouble(json['amount'], 'amount'),
    currencyCode: _requireString(json['currencyCode'], 'currencyCode'),
    status: _parsePaymentStatus(_requireString(json['status'], 'status')),
    dueDate: _requireDateOnly(json['dueDate'], 'dueDate'),
    coverage: coverage,
    paidAt: _optionalDateTime(json['paidAt'], 'paidAt'),
    transactionId: _optionalString(json['transactionId'], 'transactionId'),
    canOpenTransaction: _requireBool(
      json['canOpenTransaction'],
      'canOpenTransaction',
    ),
    timeline: List<WalletPaymentTimelineEvent>.unmodifiable(timeline),
  );
}

WalletTransactionType _parseTransactionType(String value) {
  return switch (value.trim().toUpperCase()) {
    'RENTAL_RECEIVED' => WalletTransactionType.rentalReceived,
    'RENTAL_PAID' => WalletTransactionType.rentalPaid,
    'JAM3ETE_PAYOUT' => WalletTransactionType.jam3etePayout,
    'JAM3ETE_CONTRIBUTION' => WalletTransactionType.jam3eteContribution,
    final String other => throw FormatException(
      'Unsupported Wallet transaction type: $other.',
    ),
  };
}

WalletTransactionStatus _parseTransactionStatus(String value) {
  return switch (value.trim().toUpperCase()) {
    'COMPLETED' => WalletTransactionStatus.completed,
    'PENDING' => WalletTransactionStatus.pending,
    'FAILED' => WalletTransactionStatus.failed,
    final String other => throw FormatException(
      'Unsupported Wallet transaction status: $other.',
    ),
  };
}

WalletTransactionModule _parseTransactionModule(String value) {
  return switch (value.trim().toUpperCase()) {
    'RENTALS' => WalletTransactionModule.rentals,
    'JAM3ETE' => WalletTransactionModule.jam3ete,
    final String other => throw FormatException(
      'Unsupported Wallet source module: $other.',
    ),
  };
}

WalletPaymentStatus _parsePaymentStatus(String value) {
  return switch (value.trim().toUpperCase()) {
    'SCHEDULED' => WalletPaymentStatus.scheduled,
    'DUE' => WalletPaymentStatus.due,
    'PROCESSING' => WalletPaymentStatus.processing,
    'PAID' => WalletPaymentStatus.paid,
    'FAILED' => WalletPaymentStatus.failed,
    'RETRYING' => WalletPaymentStatus.retrying,
    'OVERDUE' => WalletPaymentStatus.overdue,
    final String other => throw FormatException(
      'Unsupported Wallet payment status: $other.',
    ),
  };
}

String _requireIdentifier(String value, String field) {
  final String normalized = value.trim();

  if (normalized.isEmpty) {
    throw FormatException('$field is required.');
  }

  return normalized;
}

Map<String, dynamic> _requireObject(Object? value, String field) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    try {
      return Map<String, dynamic>.from(value);
    } catch (_) {
      // Continue to the common failure below.
    }
  }

  throw FormatException('Expected $field to be an object.');
}

List<Object?> _requireList(Object? value, String field) {
  if (value is List) {
    return List<Object?>.from(value);
  }

  throw FormatException('Expected $field to be a list.');
}

String _requireString(Object? value, String field) {
  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }

  throw FormatException('Expected $field to be a non-empty string.');
}

String? _optionalString(Object? value, String field) {
  if (value == null) {
    return null;
  }

  if (value is String) {
    final String normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }

  throw FormatException('Expected $field to be text or null.');
}

bool _requireBool(Object? value, String field) {
  if (value is bool) {
    return value;
  }

  throw FormatException('Expected $field to be a boolean.');
}

int _requireInt(Object? value, String field) {
  if (value is int) {
    return value;
  }

  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }

  throw FormatException('Expected $field to be an integer.');
}

double _requireDouble(Object? value, String field) {
  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw FormatException('Expected $field to be a finite number.');
}

DateTime _requireDateTime(Object? value, String field) {
  final String raw = _requireString(value, field);
  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('Expected $field to be a valid timestamp.');
  }

  return parsed;
}

DateTime? _optionalDateTime(Object? value, String field) {
  if (value == null) {
    return null;
  }

  return _requireDateTime(value, field);
}

DateTime _requireDateOnly(Object? value, String field) {
  final String raw = _requireString(value, field);
  final RegExpMatch? match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})$',
  ).firstMatch(raw);

  if (match == null) {
    throw FormatException('Expected $field to be a YYYY-MM-DD date.');
  }

  final int year = int.parse(match.group(1)!);
  final int month = int.parse(match.group(2)!);
  final int day = int.parse(match.group(3)!);
  final DateTime parsed = DateTime(year, month, day);

  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    throw FormatException('Expected $field to be a valid calendar date.');
  }

  return parsed;
}

String _formatDateOnly(DateTime value) {
  final String year = value.year.toString().padLeft(4, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}
