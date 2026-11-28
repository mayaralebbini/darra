import 'package:darra_app/core/localization/l10n.dart';

enum WalletTransactionDirection { credit, debit }

extension WalletTransactionDirectionX on WalletTransactionDirection {
  String get apiValue {
    return switch (this) {
      WalletTransactionDirection.credit => 'CREDIT',
      WalletTransactionDirection.debit => 'DEBIT',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionDirection.credit => L10n.current.walletDirectionAdded,
      WalletTransactionDirection.debit => L10n.current.walletDirectionDeducted,
    };
  }
}

enum WalletTransactionModule { rentals, jam3ete }

extension WalletTransactionModuleX on WalletTransactionModule {
  String get apiValue {
    return switch (this) {
      WalletTransactionModule.rentals => 'RENTALS',
      WalletTransactionModule.jam3ete => 'JAM3ETE',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionModule.rentals => L10n.current.moduleRentals,
      WalletTransactionModule.jam3ete => L10n.current.moduleJam3ete,
    };
  }
}

enum WalletTransactionType {
  rentalReceived,
  rentalPaid,
  jam3etePayout,
  jam3eteContribution,
}

extension WalletTransactionTypeX on WalletTransactionType {
  String get apiValue {
    return switch (this) {
      WalletTransactionType.rentalReceived => 'RENTAL_RECEIVED',
      WalletTransactionType.rentalPaid => 'RENTAL_PAID',
      WalletTransactionType.jam3etePayout => 'JAM3ETE_PAYOUT',
      WalletTransactionType.jam3eteContribution => 'JAM3ETE_CONTRIBUTION',
    };
  }

  WalletTransactionModule get module {
    return switch (this) {
      WalletTransactionType.rentalReceived ||
      WalletTransactionType.rentalPaid => WalletTransactionModule.rentals,
      WalletTransactionType.jam3etePayout ||
      WalletTransactionType.jam3eteContribution =>
        WalletTransactionModule.jam3ete,
    };
  }

  WalletTransactionDirection get direction {
    return switch (this) {
      WalletTransactionType.rentalReceived ||
      WalletTransactionType.jam3etePayout => WalletTransactionDirection.credit,
      WalletTransactionType.rentalPaid ||
      WalletTransactionType.jam3eteContribution =>
        WalletTransactionDirection.debit,
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionType.rentalReceived =>
        L10n.current.walletTypeRentalReceived,
      WalletTransactionType.rentalPaid => L10n.current.walletTypeRentalPaid,
      WalletTransactionType.jam3etePayout =>
        L10n.current.walletTypeJam3etePayout,
      WalletTransactionType.jam3eteContribution =>
        L10n.current.walletTypeJam3eteContribution,
    };
  }
}

enum WalletTransactionStatus { completed, pending, failed }

extension WalletTransactionStatusX on WalletTransactionStatus {
  String get apiValue {
    return switch (this) {
      WalletTransactionStatus.completed => 'COMPLETED',
      WalletTransactionStatus.pending => 'PENDING',
      WalletTransactionStatus.failed => 'FAILED',
    };
  }

  String get displayLabel {
    return switch (this) {
      WalletTransactionStatus.completed => L10n.current.statusCompleted,
      WalletTransactionStatus.pending => L10n.current.statusPending,
      WalletTransactionStatus.failed => L10n.current.statusFailed,
    };
  }
}

class WalletPermissions {
  const WalletPermissions({required this.canManageMockCard});

  final bool canManageMockCard;

  static const WalletPermissions none = WalletPermissions(
    canManageMockCard: false,
  );

  WalletPermissions copyWith({bool? canManageMockCard}) {
    return WalletPermissions(
      canManageMockCard: canManageMockCard ?? this.canManageMockCard,
    );
  }
}

class WalletLifetimeSummary {
  const WalletLifetimeSummary({
    required this.totalBalance,
    required this.totalCredited,
    required this.totalDeducted,
  });

  final double totalBalance;
  final double totalCredited;
  final double totalDeducted;

  bool get hasValidValues {
    return totalCredited >= 0 &&
        totalDeducted >= 0 &&
        totalBalance.isFinite &&
        totalCredited.isFinite &&
        totalDeducted.isFinite;
  }

  bool get isReconciled {
    const double tolerance = 0.001;

    final double expectedBalance = totalCredited - totalDeducted;

    return (totalBalance - expectedBalance).abs() < tolerance;
  }

  static const WalletLifetimeSummary zero = WalletLifetimeSummary(
    totalBalance: 0,
    totalCredited: 0,
    totalDeducted: 0,
  );
}

class WalletMonthlySummary {
  const WalletMonthlySummary({
    required this.year,
    required this.month,
    required this.rentalReceived,
    required this.rentalPaid,
    required this.jam3etePayouts,
    required this.jam3eteContributions,
  });

  final int year;
  final int month;

  final double rentalReceived;
  final double rentalPaid;
  final double jam3etePayouts;
  final double jam3eteContributions;

  bool get hasValidPeriod {
    return year >= 2000 && month >= 1 && month <= 12;
  }

  bool get hasValidValues {
    return rentalReceived >= 0 &&
        rentalPaid >= 0 &&
        jam3etePayouts >= 0 &&
        jam3eteContributions >= 0 &&
        rentalReceived.isFinite &&
        rentalPaid.isFinite &&
        jam3etePayouts.isFinite &&
        jam3eteContributions.isFinite;
  }

  double get totalAdded {
    return rentalReceived + jam3etePayouts;
  }

  double get totalDeducted {
    return rentalPaid + jam3eteContributions;
  }
}

class WalletTransactionRecord {
  const WalletTransactionRecord({
    required this.transactionId,
    required this.type,
    required this.title,
    required this.sourceObjectId,
    required this.sourceDisplayName,
    required this.amount,
    required this.occurredAt,
    this.paymentId,
    this.status = WalletTransactionStatus.completed,
    this.canOpenSource = false,
  });

  /// Backend-authoritative transaction identifier.
  ///
  /// MOB-10 Transaction Details will use this value.
  final String transactionId;

  /// Optional backend-authoritative payment identifier.
  ///
  /// When present, MOB-11 Payment Details may be opened from the
  /// transaction context without replacing the transaction identity.
  final String? paymentId;

  final WalletTransactionType type;

  /// Backend-authoritative transaction lifecycle state used by MOB-09 and
  /// later transaction-detail presentation.
  ///
  /// MOB-08 does not need to render this value, but preserving it in the
  /// shared record keeps the Wallet transaction model consistent across
  /// MOB-08, MOB-09, and MOB-10.
  final WalletTransactionStatus status;

  /// Short user-facing transaction title.
  final String title;

  /// Backend identifier of the originating Jam3ete or Rental object.
  final String sourceObjectId;

  /// User-facing source name, for example a rental contract name
  /// or Jam3ete name.
  final String sourceDisplayName;

  /// Backend-authoritative source-navigation permission.
  ///
  /// Flutter must not infer source access only from [module] or from the
  /// presence of [sourceObjectId].
  final bool canOpenSource;

  /// Absolute monetary amount.
  ///
  /// Direction is represented separately by [direction]. The amount must
  /// therefore never be negative.
  final double amount;

  /// Backend-authoritative transaction occurrence timestamp.
  final DateTime occurredAt;

  WalletTransactionModule get module => type.module;

  WalletTransactionDirection get direction => type.direction;

  double get signedAmount {
    return direction == WalletTransactionDirection.credit ? amount : -amount;
  }

  bool get canOpenTransactionDetails {
    return transactionId.trim().isNotEmpty;
  }

  bool get canOpenPaymentDetails {
    return paymentId?.trim().isNotEmpty ?? false;
  }

  bool get canOpenSourceDetails {
    return canOpenSource && sourceObjectId.trim().isNotEmpty;
  }

  bool get hasValidIdentity {
    return transactionId.trim().isNotEmpty &&
        sourceObjectId.trim().isNotEmpty &&
        sourceDisplayName.trim().isNotEmpty &&
        title.trim().isNotEmpty;
  }

  bool get hasValidAmount {
    return amount > 0 && amount.isFinite;
  }
}

class UnifiedWalletData {
  const UnifiedWalletData({
    required this.currencyCode,
    required this.lifetime,
    required this.currentMonth,
    required this.recentTransactions,
    required this.permissions,
  });

  final String currencyCode;
  final WalletLifetimeSummary lifetime;
  final WalletMonthlySummary currentMonth;

  /// MOB-08 must receive at most the latest five transaction records.
  ///
  /// The provider validates newest-first ordering before exposing the data.
  final List<WalletTransactionRecord> recentTransactions;

  final WalletPermissions permissions;

  bool get hasValidCurrency {
    return currencyCode.trim().toUpperCase() == 'JOD';
  }

  bool get hasValidRecentTransactionCount {
    return recentTransactions.length <= 5;
  }

  bool get hasValidTransactions {
    return recentTransactions.every((WalletTransactionRecord transaction) {
      return transaction.hasValidIdentity && transaction.hasValidAmount;
    });
  }

  bool get areRecentTransactionsNewestFirst {
    for (int index = 1; index < recentTransactions.length; index++) {
      final DateTime previous = recentTransactions[index - 1].occurredAt;
      final DateTime current = recentTransactions[index].occurredAt;

      if (current.isAfter(previous)) {
        return false;
      }
    }

    return true;
  }

  bool get hasUniqueTransactionIds {
    final Set<String> ids = <String>{};

    for (final WalletTransactionRecord transaction in recentTransactions) {
      final String transactionId = transaction.transactionId.trim();

      if (!ids.add(transactionId)) {
        return false;
      }
    }

    return true;
  }

  bool get isConsistent {
    return hasValidCurrency &&
        lifetime.hasValidValues &&
        currentMonth.hasValidPeriod &&
        currentMonth.hasValidValues &&
        hasValidRecentTransactionCount &&
        hasValidTransactions &&
        areRecentTransactionsNewestFirst &&
        hasUniqueTransactionIds;
  }
}

enum WalletFailureType {
  authenticationRequired,
  forbidden,
  unavailable,
  network,
  inconsistentResponse,
  server,
  unknown,
}

class WalletFailure implements Exception {
  const WalletFailure({required this.type, required this.message, this.code});

  final WalletFailureType type;
  final String message;
  final String? code;

  bool get canRetry {
    return switch (type) {
      WalletFailureType.unavailable ||
      WalletFailureType.network ||
      WalletFailureType.server ||
      WalletFailureType.unknown => true,
      WalletFailureType.authenticationRequired ||
      WalletFailureType.forbidden ||
      WalletFailureType.inconsistentResponse => false,
    };
  }

  bool get shouldHideProtectedData {
    return switch (type) {
      WalletFailureType.authenticationRequired ||
      WalletFailureType.forbidden => true,
      WalletFailureType.unavailable ||
      WalletFailureType.network ||
      WalletFailureType.inconsistentResponse ||
      WalletFailureType.server ||
      WalletFailureType.unknown => false,
    };
  }

  factory WalletFailure.authenticationRequired() {
    return WalletFailure(
      type: WalletFailureType.authenticationRequired,
      code: 'AUTHENTICATION_REQUIRED',
      message: L10n.current.errorSessionExpired,
    );
  }

  factory WalletFailure.forbidden() {
    return WalletFailure(
      type: WalletFailureType.forbidden,
      code: 'WALLET_ACCESS_FORBIDDEN',
      message: L10n.current.walletNoPermission,
    );
  }

  factory WalletFailure.unavailable() {
    return WalletFailure(
      type: WalletFailureType.unavailable,
      code: 'WALLET_UNAVAILABLE',
      message: L10n.current.walletTemporarilyUnavailable,
    );
  }

  factory WalletFailure.network() {
    return WalletFailure(
      type: WalletFailureType.network,
      code: 'NETWORK_ERROR',
      message: L10n.current.errorUnableToConnect,
    );
  }

  factory WalletFailure.inconsistentResponse() {
    return WalletFailure(
      type: WalletFailureType.inconsistentResponse,
      code: 'WALLET_INCONSISTENT_RESPONSE',
      message: L10n.current.walletCouldNotVerify,
    );
  }

  factory WalletFailure.server() {
    return WalletFailure(
      type: WalletFailureType.server,
      code: 'WALLET_SERVER_ERROR',
      message: L10n.current.walletCouldNotLoadNow,
    );
  }

  factory WalletFailure.unknown() {
    return WalletFailure(
      type: WalletFailureType.unknown,
      code: 'WALLET_UNKNOWN_ERROR',
      message: L10n.current.walletLoadUnknown,
    );
  }

  @override
  String toString() => message;
}
