import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/wallet/domain/models/wallet_models.dart';

enum WalletPaymentStatus {
  scheduled,
  due,
  processing,
  paid,
  failed,
  retrying,
  overdue;

  String get apiValue {
    switch (this) {
      case WalletPaymentStatus.scheduled:
        return 'SCHEDULED';
      case WalletPaymentStatus.due:
        return 'DUE';
      case WalletPaymentStatus.processing:
        return 'PROCESSING';
      case WalletPaymentStatus.paid:
        return 'PAID';
      case WalletPaymentStatus.failed:
        return 'FAILED';
      case WalletPaymentStatus.retrying:
        return 'RETRYING';
      case WalletPaymentStatus.overdue:
        return 'OVERDUE';
    }
  }

  String get displayLabel {
    switch (this) {
      case WalletPaymentStatus.scheduled:
        return L10n.current.paymentStatusScheduled;
      case WalletPaymentStatus.due:
        return L10n.current.paymentStatusDue;
      case WalletPaymentStatus.processing:
        return L10n.current.paymentStatusProcessing;
      case WalletPaymentStatus.paid:
        return L10n.current.paymentStatusPaid;
      case WalletPaymentStatus.failed:
        return L10n.current.statusFailed;
      case WalletPaymentStatus.retrying:
        return L10n.current.paymentStatusRetrying;
      case WalletPaymentStatus.overdue:
        return L10n.current.paymentStatusOverdue;
    }
  }
}

class WalletPaymentSource {
  const WalletPaymentSource({
    required this.module,
    required this.objectId,
    required this.displayName,
    required this.canOpen,
  });

  final WalletTransactionModule module;
  final String objectId;
  final String displayName;
  final bool canOpen;

  String get normalizedObjectId => objectId.trim();

  String get normalizedDisplayName => displayName.trim();

  bool get isConsistent {
    return normalizedObjectId.isNotEmpty && normalizedDisplayName.isNotEmpty;
  }

  bool get canOpenDetails => canOpen && normalizedObjectId.isNotEmpty;
}

sealed class WalletPaymentCoverage {
  const WalletPaymentCoverage();

  bool get isConsistent;
}

class WalletRentalPaymentCoverage extends WalletPaymentCoverage {
  const WalletRentalPaymentCoverage({
    required this.periodStart,
    required this.periodEnd,
  });

  final DateTime periodStart;
  final DateTime periodEnd;

  @override
  bool get isConsistent {
    return !periodEnd.isBefore(periodStart);
  }
}

class WalletJam3etePaymentCoverage extends WalletPaymentCoverage {
  const WalletJam3etePaymentCoverage({
    required this.cycleNumber,
    required this.shareNumber,
  });

  final int cycleNumber;
  final int shareNumber;

  @override
  bool get isConsistent {
    return cycleNumber > 0 && shareNumber > 0;
  }
}

class WalletPaymentTimelineEvent {
  const WalletPaymentTimelineEvent({
    required this.status,
    required this.occurredAt,
  });

  final WalletPaymentStatus status;
  final DateTime occurredAt;

  bool get isConsistent => true;
}

class WalletPaymentDetails {
  const WalletPaymentDetails({
    required this.paymentId,
    required this.paymentNumber,
    required this.source,
    required this.amount,
    required this.currencyCode,
    required this.status,
    required this.dueDate,
    required this.coverage,
    required this.timeline,
    required this.canOpenTransaction,
    this.paidAt,
    this.transactionId,
  });

  final String paymentId;
  final String paymentNumber;
  final WalletPaymentSource source;
  final double amount;
  final String currencyCode;
  final WalletPaymentStatus status;
  final DateTime dueDate;
  final WalletPaymentCoverage coverage;
  final DateTime? paidAt;
  final String? transactionId;

  /// Backend-authoritative permission for opening MOB-10 from MOB-11.
  ///
  /// A related transaction identity may remain visible for traceability even
  /// when the current user is not the owner of that transaction.
  final bool canOpenTransaction;

  final List<WalletPaymentTimelineEvent> timeline;

  String get normalizedPaymentId => paymentId.trim();

  String get normalizedPaymentNumber => paymentNumber.trim();

  String get normalizedCurrencyCode => currencyCode.trim().toUpperCase();

  String? get normalizedTransactionId {
    final String? value = transactionId?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    return value;
  }

  bool get hasTransactionReference => normalizedTransactionId != null;

  bool get canOpenTransactionDetails {
    return canOpenTransaction && hasTransactionReference;
  }

  bool get canOpenSourceDetails => source.canOpenDetails;

  bool get isConsistent {
    if (normalizedPaymentId.isEmpty) {
      return false;
    }

    if (normalizedPaymentNumber.isEmpty) {
      return false;
    }

    if (!source.isConsistent) {
      return false;
    }

    if (!amount.isFinite || amount <= 0) {
      return false;
    }

    if (normalizedCurrencyCode != 'JOD') {
      return false;
    }

    if (!coverage.isConsistent) {
      return false;
    }

    if (!_coverageMatchesSourceModule()) {
      return false;
    }

    if (!_paidAtIsConsistent()) {
      return false;
    }

    if (!_transactionIdentityIsConsistent()) {
      return false;
    }

    if (!_timelineIsConsistent()) {
      return false;
    }

    return true;
  }

  bool _coverageMatchesSourceModule() {
    switch (source.module) {
      case WalletTransactionModule.rentals:
        return coverage is WalletRentalPaymentCoverage;
      case WalletTransactionModule.jam3ete:
        return coverage is WalletJam3etePaymentCoverage;
    }
  }

  bool _paidAtIsConsistent() {
    if (status == WalletPaymentStatus.paid) {
      return paidAt != null;
    }

    return paidAt == null;
  }

  bool _transactionIdentityIsConsistent() {
    if (transactionId == null) {
      return !canOpenTransaction;
    }

    if (transactionId!.trim().isEmpty) {
      return false;
    }

    return true;
  }

  bool _timelineIsConsistent() {
    if (timeline.isEmpty) {
      return false;
    }

    for (final WalletPaymentTimelineEvent event in timeline) {
      if (!event.isConsistent) {
        return false;
      }
    }

    for (int index = 1; index < timeline.length; index++) {
      if (timeline[index].occurredAt.isBefore(timeline[index - 1].occurredAt)) {
        return false;
      }
    }

    return timeline.last.status == status;
  }
}

enum WalletPaymentDetailsFailureType {
  authenticationRequired,
  forbidden,
  notFound,
  unavailable,
  network,
  inconsistentResponse,
  server,
  unknown,
}

class WalletPaymentDetailsFailure implements Exception {
  const WalletPaymentDetailsFailure({
    required this.type,
    required this.message,
  });

  final WalletPaymentDetailsFailureType type;
  final String message;

  bool get canRetry {
    switch (type) {
      case WalletPaymentDetailsFailureType.unavailable:
      case WalletPaymentDetailsFailureType.network:
      case WalletPaymentDetailsFailureType.server:
      case WalletPaymentDetailsFailureType.unknown:
        return true;

      case WalletPaymentDetailsFailureType.authenticationRequired:
      case WalletPaymentDetailsFailureType.forbidden:
      case WalletPaymentDetailsFailureType.notFound:
      case WalletPaymentDetailsFailureType.inconsistentResponse:
        return false;
    }
  }

  bool get shouldHideProtectedData {
    switch (type) {
      case WalletPaymentDetailsFailureType.authenticationRequired:
      case WalletPaymentDetailsFailureType.forbidden:
      case WalletPaymentDetailsFailureType.notFound:
        return true;

      case WalletPaymentDetailsFailureType.unavailable:
      case WalletPaymentDetailsFailureType.network:
      case WalletPaymentDetailsFailureType.inconsistentResponse:
      case WalletPaymentDetailsFailureType.server:
      case WalletPaymentDetailsFailureType.unknown:
        return false;
    }
  }

  factory WalletPaymentDetailsFailure.authenticationRequired() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
    );
  }

  factory WalletPaymentDetailsFailure.forbidden() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.forbidden,
      message: L10n.current.paymentNoAccess,
    );
  }

  factory WalletPaymentDetailsFailure.notFound() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.notFound,
      message: L10n.current.paymentNotFound,
    );
  }

  factory WalletPaymentDetailsFailure.unavailable() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.unavailable,
      message: L10n.current.paymentTemporarilyUnavailable,
    );
  }

  factory WalletPaymentDetailsFailure.network() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.network,
      message: L10n.current.errorLoadInfoConnection,
    );
  }

  factory WalletPaymentDetailsFailure.inconsistentResponse() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.inconsistentResponse,
      message: L10n.current.paymentCouldNotVerify,
    );
  }

  factory WalletPaymentDetailsFailure.server() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.server,
      message: L10n.current.paymentCouldNotLoadNow,
    );
  }

  factory WalletPaymentDetailsFailure.unknown() {
    return WalletPaymentDetailsFailure(
      type: WalletPaymentDetailsFailureType.unknown,
      message: L10n.current.paymentLoadUnknown,
    );
  }

  @override
  String toString() => message;
}
