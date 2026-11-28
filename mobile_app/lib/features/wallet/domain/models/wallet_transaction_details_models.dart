import 'package:darra_app/core/localization/l10n.dart';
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
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.authenticationRequired,
      code: 'AUTHENTICATION_REQUIRED',
      message: L10n.current.errorSessionExpired,
    );
  }

  factory WalletTransactionDetailsFailure.forbidden() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.forbidden,
      code: 'TRANSACTION_FORBIDDEN',
      message: L10n.current.transactionNoAccess,
    );
  }

  factory WalletTransactionDetailsFailure.notFound() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.notFound,
      code: 'TRANSACTION_NOT_FOUND',
      message: L10n.current.transactionNotFound,
    );
  }

  factory WalletTransactionDetailsFailure.unavailable() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.unavailable,
      code: 'TRANSACTION_UNAVAILABLE',
      message: L10n.current.transactionTemporarilyUnavailable,
    );
  }

  factory WalletTransactionDetailsFailure.network() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.network,
      code: 'NETWORK_ERROR',
      message: L10n.current.errorLoadInfoConnection,
    );
  }

  factory WalletTransactionDetailsFailure.inconsistentResponse() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.inconsistentResponse,
      code: 'TRANSACTION_INCONSISTENT_RESPONSE',
      message: L10n.current.transactionCouldNotVerify,
    );
  }

  factory WalletTransactionDetailsFailure.server() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.server,
      code: 'TRANSACTION_SERVER_ERROR',
      message: L10n.current.transactionCouldNotLoadNow,
    );
  }

  factory WalletTransactionDetailsFailure.unknown() {
    return WalletTransactionDetailsFailure(
      type: WalletTransactionDetailsFailureType.unknown,
      code: 'TRANSACTION_UNKNOWN_ERROR',
      message: L10n.current.transactionLoadUnknown,
    );
  }

  @override
  String toString() => message;
}
