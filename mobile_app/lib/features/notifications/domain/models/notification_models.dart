import 'package:darra_app/core/localization/l10n.dart';

enum DarraNotificationModule {
  jam3ete,
  rentals,
  wallet,
  system;

  String get apiValue {
    switch (this) {
      case DarraNotificationModule.jam3ete:
        return 'JAM3ETE';
      case DarraNotificationModule.rentals:
        return 'RENTALS';
      case DarraNotificationModule.wallet:
        return 'WALLET';
      case DarraNotificationModule.system:
        return 'SYSTEM';
    }
  }

  String get displayLabel {
    switch (this) {
      case DarraNotificationModule.jam3ete:
        return L10n.current.moduleJam3ete;
      case DarraNotificationModule.rentals:
        return L10n.current.moduleRentals;
      case DarraNotificationModule.wallet:
        return L10n.current.wallet;
      case DarraNotificationModule.system:
        return L10n.current.notificationModuleSystem;
    }
  }
}

enum DarraNotificationType {
  associationInvitation,
  associationJoinRequest,
  associationJoinRequestApproved,
  associationUpdate,
  rentalTenantVerification,
  rentalContractReview,
  rentalUpdate,
  rentalTerminationRequested,
  rentalTerminationUpdated,
  paymentDue,
  paymentReceived,
  paymentUpdated,
  transactionUpdated,
  systemUpdate;

  String get apiValue {
    switch (this) {
      case DarraNotificationType.associationInvitation:
        return 'ASSOCIATION_INVITATION';
      case DarraNotificationType.associationJoinRequest:
        return 'ASSOCIATION_JOIN_REQUEST';
      case DarraNotificationType.associationJoinRequestApproved:
        return 'ASSOCIATION_JOIN_REQUEST_APPROVED';
      case DarraNotificationType.associationUpdate:
        return 'ASSOCIATION_UPDATE';
      case DarraNotificationType.rentalTenantVerification:
        return 'RENTAL_TENANT_VERIFICATION';
      case DarraNotificationType.rentalContractReview:
        return 'RENTAL_CONTRACT_REVIEW';
      case DarraNotificationType.rentalUpdate:
        return 'RENTAL_UPDATE';
      case DarraNotificationType.rentalTerminationRequested:
        return 'RENTAL_TERMINATION_REQUESTED';
      case DarraNotificationType.rentalTerminationUpdated:
        return 'RENTAL_TERMINATION_UPDATED';
      case DarraNotificationType.paymentDue:
        return 'PAYMENT_DUE';
      case DarraNotificationType.paymentReceived:
        return 'PAYMENT_RECEIVED';
      case DarraNotificationType.paymentUpdated:
        return 'PAYMENT_UPDATED';
      case DarraNotificationType.transactionUpdated:
        return 'TRANSACTION_UPDATED';
      case DarraNotificationType.systemUpdate:
        return 'SYSTEM_UPDATE';
    }
  }
}

enum DarraNotificationFilter {
  all,
  jam3ete,
  rentals,
  wallet;

  String? get apiValue {
    switch (this) {
      case DarraNotificationFilter.all:
        return null;
      case DarraNotificationFilter.jam3ete:
        return 'JAM3ETE';
      case DarraNotificationFilter.rentals:
        return 'RENTALS';
      case DarraNotificationFilter.wallet:
        return 'WALLET';
    }
  }

  String get displayLabel {
    switch (this) {
      case DarraNotificationFilter.all:
        return L10n.current.filterAll;
      case DarraNotificationFilter.jam3ete:
        return L10n.current.moduleJam3ete;
      case DarraNotificationFilter.rentals:
        return L10n.current.moduleRentals;
      case DarraNotificationFilter.wallet:
        return L10n.current.wallet;
    }
  }

  bool matches(DarraNotificationModule module) {
    switch (this) {
      case DarraNotificationFilter.all:
        return true;
      case DarraNotificationFilter.jam3ete:
        return module == DarraNotificationModule.jam3ete;
      case DarraNotificationFilter.rentals:
        return module == DarraNotificationModule.rentals;
      case DarraNotificationFilter.wallet:
        return module == DarraNotificationModule.wallet;
    }
  }
}

enum DarraNotificationTargetType {
  associationDetails,
  associationInvitations,
  associationJoinRequest,
  rentalDetails,
  rentalVerificationRequest,
  rentalTenantReview,
  rentalTerminationReview,
  paymentDetails,
  transactionDetails;

  String get apiValue {
    switch (this) {
      case DarraNotificationTargetType.associationDetails:
        return 'ASSOCIATION_DETAILS';
      case DarraNotificationTargetType.associationInvitations:
        return 'ASSOCIATION_INVITATIONS';
      case DarraNotificationTargetType.associationJoinRequest:
        return 'ASSOCIATION_JOIN_REQUEST';
      case DarraNotificationTargetType.rentalDetails:
        return 'RENTAL_DETAILS';
      case DarraNotificationTargetType.rentalVerificationRequest:
        return 'RENTAL_VERIFICATION_REQUEST';
      case DarraNotificationTargetType.rentalTenantReview:
        return 'RENTAL_TENANT_REVIEW';
      case DarraNotificationTargetType.rentalTerminationReview:
        return 'RENTAL_TERMINATION_REVIEW';
      case DarraNotificationTargetType.paymentDetails:
        return 'PAYMENT_DETAILS';
      case DarraNotificationTargetType.transactionDetails:
        return 'TRANSACTION_DETAILS';
    }
  }
}

sealed class DarraNotificationTarget {
  const DarraNotificationTarget({required this.available});

  final bool available;

  DarraNotificationTargetType get type;

  bool get isConsistent;
}

class AssociationDetailsNotificationTarget extends DarraNotificationTarget {
  const AssociationDetailsNotificationTarget({
    required this.associationId,
    required super.available,
  });

  final String associationId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.associationDetails;

  @override
  bool get isConsistent => associationId.trim().isNotEmpty;
}

class AssociationInvitationsNotificationTarget extends DarraNotificationTarget {
  const AssociationInvitationsNotificationTarget({required super.available});

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.associationInvitations;

  @override
  bool get isConsistent => true;
}

class AssociationJoinRequestNotificationTarget extends DarraNotificationTarget {
  const AssociationJoinRequestNotificationTarget({
    required this.associationId,
    required this.requestId,
    required super.available,
  });

  final String associationId;
  final String requestId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.associationJoinRequest;

  @override
  bool get isConsistent {
    return associationId.trim().isNotEmpty && requestId.trim().isNotEmpty;
  }
}

class RentalDetailsNotificationTarget extends DarraNotificationTarget {
  const RentalDetailsNotificationTarget({
    required this.contractId,
    required super.available,
  });

  final String contractId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.rentalDetails;

  @override
  bool get isConsistent => contractId.trim().isNotEmpty;
}

class RentalVerificationRequestNotificationTarget
    extends DarraNotificationTarget {
  const RentalVerificationRequestNotificationTarget({
    required this.requestId,
    required super.available,
  });

  final String requestId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.rentalVerificationRequest;

  @override
  bool get isConsistent => requestId.trim().isNotEmpty;
}

class RentalTenantReviewNotificationTarget extends DarraNotificationTarget {
  const RentalTenantReviewNotificationTarget({
    required this.contractId,
    required super.available,
  });

  final String contractId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.rentalTenantReview;

  @override
  bool get isConsistent => contractId.trim().isNotEmpty;
}

class RentalTerminationReviewNotificationTarget
    extends DarraNotificationTarget {
  const RentalTerminationReviewNotificationTarget({
    required this.contractId,
    required this.requestId,
    required super.available,
  });

  final String contractId;
  final String requestId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.rentalTerminationReview;

  @override
  bool get isConsistent {
    return contractId.trim().isNotEmpty && requestId.trim().isNotEmpty;
  }
}

class PaymentDetailsNotificationTarget extends DarraNotificationTarget {
  const PaymentDetailsNotificationTarget({
    required this.paymentId,
    required super.available,
  });

  final String paymentId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.paymentDetails;

  @override
  bool get isConsistent => paymentId.trim().isNotEmpty;
}

class TransactionDetailsNotificationTarget extends DarraNotificationTarget {
  const TransactionDetailsNotificationTarget({
    required this.transactionId,
    required super.available,
  });

  final String transactionId;

  @override
  DarraNotificationTargetType get type =>
      DarraNotificationTargetType.transactionDetails;

  @override
  bool get isConsistent => transactionId.trim().isNotEmpty;
}

class DarraNotificationRecord {
  const DarraNotificationRecord({
    required this.notificationId,
    required this.module,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.readAt,
    this.target,
  });

  final String notificationId;
  final DarraNotificationModule module;
  final DarraNotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime? readAt;
  final DarraNotificationTarget? target;

  String get normalizedNotificationId => notificationId.trim();

  String get normalizedTitle => title.trim();

  String get normalizedMessage => message.trim();

  bool get isRead => readAt != null;

  bool get isUnread => !isRead;

  bool get hasTarget => target != null;

  bool get canOpenTarget {
    final DarraNotificationTarget? value = target;

    return value != null && value.available && value.isConsistent;
  }

  DarraNotificationRecord copyWith({
    DateTime? readAt,
    bool clearReadAt = false,
  }) {
    return DarraNotificationRecord(
      notificationId: notificationId,
      module: module,
      type: type,
      title: title,
      message: message,
      createdAt: createdAt,
      readAt: clearReadAt ? null : readAt ?? this.readAt,
      target: target,
    );
  }

  bool get isConsistent {
    if (normalizedNotificationId.isEmpty) {
      return false;
    }

    if (normalizedTitle.isEmpty) {
      return false;
    }

    if (normalizedMessage.isEmpty) {
      return false;
    }

    final DateTime? normalizedReadAt = readAt;

    if (normalizedReadAt != null && normalizedReadAt.isBefore(createdAt)) {
      return false;
    }

    final DarraNotificationTarget? notificationTarget = target;

    if (notificationTarget != null && !notificationTarget.isConsistent) {
      return false;
    }

    return true;
  }
}

class DarraNotificationsPage {
  const DarraNotificationsPage({
    required this.notifications,
    required this.unreadCount,
    required this.hasMore,
    this.nextCursor,
  });

  final List<DarraNotificationRecord> notifications;
  final int unreadCount;
  final bool hasMore;
  final String? nextCursor;

  String? get normalizedNextCursor {
    final String? value = nextCursor?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    return value;
  }

  bool get isConsistent {
    if (unreadCount < 0) {
      return false;
    }

    final Set<String> ids = <String>{};
    DateTime? previousCreatedAt;

    for (final DarraNotificationRecord notification in notifications) {
      if (!notification.isConsistent) {
        return false;
      }

      if (!ids.add(notification.normalizedNotificationId)) {
        return false;
      }

      if (previousCreatedAt != null &&
          notification.createdAt.isAfter(previousCreatedAt)) {
        return false;
      }

      previousCreatedAt = notification.createdAt;
    }

    if (hasMore && normalizedNextCursor == null) {
      return false;
    }

    if (!hasMore && normalizedNextCursor != null) {
      return false;
    }

    return true;
  }
}

class DarraNotificationsQuery {
  const DarraNotificationsQuery({
    required this.filter,
    this.cursor,
    this.limit = pageSize,
  });

  static const int pageSize = 20;

  final DarraNotificationFilter filter;
  final String? cursor;
  final int limit;

  String? get normalizedCursor {
    final String? value = cursor?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    return value;
  }

  bool get isConsistent {
    return limit > 0 && limit <= 100;
  }

  DarraNotificationsQuery copyWith({
    DarraNotificationFilter? filter,
    String? cursor,
    bool clearCursor = false,
    int? limit,
  }) {
    return DarraNotificationsQuery(
      filter: filter ?? this.filter,
      cursor: clearCursor ? null : cursor ?? this.cursor,
      limit: limit ?? this.limit,
    );
  }
}

class DarraNotificationReadResult {
  const DarraNotificationReadResult({
    required this.notificationId,
    required this.readAt,
    required this.unreadCount,
  });

  final String notificationId;
  final DateTime readAt;
  final int unreadCount;

  bool get isConsistent {
    return notificationId.trim().isNotEmpty && unreadCount >= 0;
  }
}

class DarraNotificationsReadAllResult {
  const DarraNotificationsReadAllResult({
    required this.readAt,
    required this.unreadCount,
  });

  final DateTime readAt;
  final int unreadCount;

  bool get isConsistent => unreadCount >= 0;
}

enum DarraNotificationsFailureType {
  authenticationRequired,
  forbidden,
  unavailable,
  network,
  inconsistentResponse,
  server,
  unknown,
}

class DarraNotificationsFailure implements Exception {
  const DarraNotificationsFailure({required this.type, required this.message});

  final DarraNotificationsFailureType type;
  final String message;

  bool get canRetry {
    switch (type) {
      case DarraNotificationsFailureType.unavailable:
      case DarraNotificationsFailureType.network:
      case DarraNotificationsFailureType.server:
      case DarraNotificationsFailureType.unknown:
        return true;

      case DarraNotificationsFailureType.authenticationRequired:
      case DarraNotificationsFailureType.forbidden:
      case DarraNotificationsFailureType.inconsistentResponse:
        return false;
    }
  }

  bool get shouldHideProtectedData {
    switch (type) {
      case DarraNotificationsFailureType.authenticationRequired:
      case DarraNotificationsFailureType.forbidden:
        return true;

      case DarraNotificationsFailureType.unavailable:
      case DarraNotificationsFailureType.network:
      case DarraNotificationsFailureType.inconsistentResponse:
      case DarraNotificationsFailureType.server:
      case DarraNotificationsFailureType.unknown:
        return false;
    }
  }

  factory DarraNotificationsFailure.authenticationRequired() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
    );
  }

  factory DarraNotificationsFailure.forbidden() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.forbidden,
      message: L10n.current.notificationsNoAccess,
    );
  }

  factory DarraNotificationsFailure.unavailable() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.unavailable,
      message: L10n.current.notificationsTemporarilyUnavailable,
    );
  }

  factory DarraNotificationsFailure.network() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.network,
      message: L10n.current.notificationsLoadConnection,
    );
  }

  factory DarraNotificationsFailure.inconsistentResponse() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.inconsistentResponse,
      message: L10n.current.notificationsCouldNotVerify,
    );
  }

  factory DarraNotificationsFailure.server() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.server,
      message: L10n.current.notificationsCouldNotLoadNow,
    );
  }

  factory DarraNotificationsFailure.unknown() {
    return DarraNotificationsFailure(
      type: DarraNotificationsFailureType.unknown,
      message: L10n.current.notificationsLoadUnknown,
    );
  }

  @override
  String toString() => message;
}
