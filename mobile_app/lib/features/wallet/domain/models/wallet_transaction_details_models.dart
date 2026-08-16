import 'wallet_models.dart';

class WalletTransactionDetails {
  const WalletTransactionDetails({
    required this.transaction,
    required this.currencyCode,
  });

  final WalletTransactionRecord transaction;
  final String currencyCode;

  String get normalizedCurrencyCode => currencyCode.trim().toUpperCase();

  bool get hasValidCurrency {
    return normalizedCurrencyCode == 'JOD';
  }

  bool get isConsistent {
    return hasValidCurrency &&
        transaction.hasValidIdentity &&
        transaction.hasValidAmount &&
        transaction.canOpenTransactionDetails;
  }
}

enum WalletTransactionDetailsFailureType {
  authenticationRequired,
  forbidden,
  notFound,
  unavailable,
  network,
  inconsistentResponse,
  server,
  unknown,
}

class WalletTransactionDetailsFailure implements Exception {
  const WalletTransactionDetailsFailure({
    required this.type,
    required this.message,
    this.code,
  });

  final WalletTransactionDetailsFailureType type;
  final String message;
  final String? code;

  bool get canRetry {
    return switch (type) {
      WalletTransactionDetailsFailureType.unavailable ||
      WalletTransactionDetailsFailureType.network ||
      WalletTransactionDetailsFailureType.server ||
      WalletTransactionDetailsFailureType.unknown => true,
      WalletTransactionDetailsFailureType.authenticationRequired ||
      WalletTransactionDetailsFailureType.forbidden ||
      WalletTransactionDetailsFailureType.notFound ||
      WalletTransactionDetailsFailureType.inconsistentResponse => false,
    };
  }

  bool get shouldHideProtectedData {
    return switch (type) {
      WalletTransactionDetailsFailureType.authenticationRequired ||
      WalletTransactionDetailsFailureType.forbidden => true,
      WalletTransactionDetailsFailureType.notFound ||
      WalletTransactionDetailsFailureType.unavailable ||
      WalletTransactionDetailsFailureType.network ||
      WalletTransactionDetailsFailureType.inconsistentResponse ||
      WalletTransactionDetailsFailureType.server ||
      WalletTransactionDetailsFailureType.unknown => false,
    };
  }

  factory WalletTransactionDetailsFailure.authenticationRequired() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.authenticationRequired,
      code: 'AUTHENTICATION_REQUIRED',
      message: 'Your session has expired. Please sign in again.',
    );
  }

  factory WalletTransactionDetailsFailure.forbidden() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.forbidden,
      code: 'TRANSACTION_FORBIDDEN',
      message: 'You do not have access to this transaction.',
    );
  }

  factory WalletTransactionDetailsFailure.notFound() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.notFound,
      code: 'TRANSACTION_NOT_FOUND',
      message: 'This transaction could not be found.',
    );
  }

  factory WalletTransactionDetailsFailure.unavailable() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.unavailable,
      code: 'TRANSACTION_UNAVAILABLE',
      message: 'This transaction is temporarily unavailable.',
    );
  }

  factory WalletTransactionDetailsFailure.network() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.network,
      code: 'NETWORK_ERROR',
      message:
          'We could not load this information. Check your connection and try again.',
    );
  }

  factory WalletTransactionDetailsFailure.inconsistentResponse() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.inconsistentResponse,
      code: 'TRANSACTION_INCONSISTENT_RESPONSE',
      message: 'Transaction information could not be verified.',
    );
  }

  factory WalletTransactionDetailsFailure.server() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.server,
      code: 'TRANSACTION_SERVER_ERROR',
      message: 'Transaction information could not be loaded right now.',
    );
  }

  factory WalletTransactionDetailsFailure.unknown() {
    return const WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.unknown,
      code: 'TRANSACTION_UNKNOWN_ERROR',
      message: 'Something went wrong while loading this transaction.',
    );
  }

  @override
  String toString() => message;
}
