import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';

import '../domain/models/notification_models.dart';

abstract interface class NotificationsRepository {
  Future<DarraNotificationsPage> getNotifications(
    DarraNotificationsQuery query,
  );

  Future<DarraNotificationReadResult> markRead(String notificationId);

  Future<DarraNotificationsReadAllResult> markAllRead();
}

class DioNotificationsRepository implements NotificationsRepository {
  const DioNotificationsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<DarraNotificationsPage> getNotifications(
    DarraNotificationsQuery query,
  ) async {
    final ApiSuccessEnvelope<DarraNotificationsPage> response = await _apiClient
        .get<DarraNotificationsPage>(
          'notifications',
          queryParameters: <String, dynamic>{
            'limit': query.limit,
            if (query.filter.apiValue != null) 'module': query.filter.apiValue,
            if (query.normalizedCursor != null)
              'cursor': query.normalizedCursor,
          },
          decodeData: _decodePage,
        );

    return response.data;
  }

  @override
  Future<DarraNotificationReadResult> markRead(String notificationId) async {
    final ApiSuccessEnvelope<DarraNotificationReadResult> response =
        await _apiClient.patch<DarraNotificationReadResult>(
          'notifications/${notificationId.trim()}/read',
          decodeData: _decodeReadResult,
        );

    return response.data;
  }

  @override
  Future<DarraNotificationsReadAllResult> markAllRead() async {
    final ApiSuccessEnvelope<DarraNotificationsReadAllResult> response =
        await _apiClient.patch<DarraNotificationsReadAllResult>(
          'notifications/read-all',
          decodeData: _decodeReadAllResult,
        );

    return response.data;
  }
}

DarraNotificationsPage _decodePage(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'notifications page');

  final Object? rawNotifications = json['notifications'];

  if (rawNotifications is! List) {
    throw const FormatException('Notifications must be a JSON array.');
  }

  final List<DarraNotificationRecord> notifications = rawNotifications
      .map<DarraNotificationRecord>(_decodeNotification)
      .toList(growable: false);

  final int unreadCount = _requireInt(json['unreadCount'], 'unreadCount');

  final bool hasMore = _requireBool(json['hasMore'], 'hasMore');

  final String? nextCursor = _optionalString(json['nextCursor'], 'nextCursor');

  final DarraNotificationsPage page = DarraNotificationsPage(
    notifications: List<DarraNotificationRecord>.unmodifiable(notifications),
    unreadCount: unreadCount,
    hasMore: hasMore,
    nextCursor: nextCursor,
  );

  if (!page.isConsistent) {
    throw const FormatException('The notifications page is inconsistent.');
  }

  return page;
}

DarraNotificationRecord _decodeNotification(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'notification');

  final DarraNotificationRecord notification = DarraNotificationRecord(
    notificationId: _requireString(json['notificationId'], 'notificationId'),
    module: _decodeModule(_requireString(json['module'], 'module')),
    type: _decodeType(_requireString(json['type'], 'type')),
    title: _requireString(json['title'], 'title'),
    message: _requireString(json['message'], 'message'),
    createdAt: _requireDateTime(json['createdAt'], 'createdAt'),
    readAt: _optionalDateTime(json['readAt'], 'readAt'),
    target: _decodeTarget(json['target']),
  );

  if (!notification.isConsistent) {
    throw const FormatException('The notification is inconsistent.');
  }

  return notification;
}

DarraNotificationTarget? _decodeTarget(Object? value) {
  if (value == null) {
    return null;
  }

  final Map<String, dynamic> json = _requireObject(
    value,
    'notification target',
  );

  final String type = _requireString(json['type'], 'target.type');

  final bool available = _requireBool(json['available'], 'target.available');

  return switch (type) {
    'ASSOCIATION_DETAILS' => AssociationDetailsNotificationTarget(
      associationId: _requireString(
        json['associationId'],
        'target.associationId',
      ),
      available: available,
    ),

    'ASSOCIATION_INVITATIONS' => AssociationInvitationsNotificationTarget(
      available: available,
    ),

    'ASSOCIATION_JOIN_REQUEST' => AssociationJoinRequestNotificationTarget(
      associationId: _requireString(
        json['associationId'],
        'target.associationId',
      ),
      requestId: _requireString(
        json['requestId'],
        'target.requestId',
      ),
      available: available,
    ),

    'RENTAL_DETAILS' => RentalDetailsNotificationTarget(
      contractId: _requireString(json['contractId'], 'target.contractId'),
      available: available,
    ),

    'RENTAL_VERIFICATION_REQUEST' =>
      RentalVerificationRequestNotificationTarget(
        requestId: _requireString(json['requestId'], 'target.requestId'),
        available: available,
      ),

    'RENTAL_TENANT_REVIEW' => RentalTenantReviewNotificationTarget(
      contractId: _requireString(json['contractId'], 'target.contractId'),
      available: available,
    ),

    'RENTAL_TERMINATION_REVIEW' => RentalTerminationReviewNotificationTarget(
      contractId: _requireString(json['contractId'], 'target.contractId'),
      requestId: _requireString(json['requestId'], 'target.requestId'),
      available: available,
    ),

    'PAYMENT_DETAILS' => PaymentDetailsNotificationTarget(
      paymentId: _requireString(json['paymentId'], 'target.paymentId'),
      available: available,
    ),

    'TRANSACTION_DETAILS' => TransactionDetailsNotificationTarget(
      transactionId: _requireString(
        json['transactionId'],
        'target.transactionId',
      ),
      available: available,
    ),

    _ => throw FormatException('Unsupported notification target type: $type.'),
  };
}

DarraNotificationReadResult _decodeReadResult(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'notification read result',
  );

  final DarraNotificationReadResult result = DarraNotificationReadResult(
    notificationId: _requireString(json['notificationId'], 'notificationId'),
    readAt: _requireDateTime(json['readAt'], 'readAt'),
    unreadCount: _requireInt(json['unreadCount'], 'unreadCount'),
  );

  if (!result.isConsistent) {
    throw const FormatException(
      'The notification read result is inconsistent.',
    );
  }

  return result;
}

DarraNotificationsReadAllResult _decodeReadAllResult(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'notifications read-all result',
  );

  final DarraNotificationsReadAllResult result =
      DarraNotificationsReadAllResult(
        readAt: _requireDateTime(json['readAt'], 'readAt'),
        unreadCount: _requireInt(json['unreadCount'], 'unreadCount'),
      );

  if (!result.isConsistent) {
    throw const FormatException(
      'The notifications read-all result is inconsistent.',
    );
  }

  return result;
}

DarraNotificationModule _decodeModule(String value) {
  return switch (value) {
    'JAM3ETE' => DarraNotificationModule.jam3ete,
    'RENTALS' => DarraNotificationModule.rentals,
    'WALLET' => DarraNotificationModule.wallet,
    'SYSTEM' => DarraNotificationModule.system,
    _ => throw FormatException('Unsupported notification module: $value.'),
  };
}

DarraNotificationType _decodeType(String value) {
  return switch (value) {
    'ASSOCIATION_INVITATION' => DarraNotificationType.associationInvitation,
    'ASSOCIATION_JOIN_REQUEST' => DarraNotificationType.associationJoinRequest,
    'ASSOCIATION_JOIN_REQUEST_APPROVED' =>
      DarraNotificationType.associationJoinRequestApproved,
    'ASSOCIATION_UPDATE' => DarraNotificationType.associationUpdate,
    'RENTAL_TENANT_VERIFICATION' =>
      DarraNotificationType.rentalTenantVerification,
    'RENTAL_CONTRACT_REVIEW' => DarraNotificationType.rentalContractReview,
    'RENTAL_UPDATE' => DarraNotificationType.rentalUpdate,
    'RENTAL_TERMINATION_REQUESTED' =>
      DarraNotificationType.rentalTerminationRequested,
    'RENTAL_TERMINATION_UPDATED' =>
      DarraNotificationType.rentalTerminationUpdated,
    'PAYMENT_DUE' => DarraNotificationType.paymentDue,
    'PAYMENT_RECEIVED' => DarraNotificationType.paymentReceived,
    'PAYMENT_UPDATED' => DarraNotificationType.paymentUpdated,
    'TRANSACTION_UPDATED' => DarraNotificationType.transactionUpdated,
    'SYSTEM_UPDATE' => DarraNotificationType.systemUpdate,
    _ => throw FormatException('Unsupported notification type: $value.'),
  };
}

Map<String, dynamic> _requireObject(Object? value, String label) {
  if (value is! Map) {
    throw FormatException('The $label must be a JSON object.');
  }

  try {
    return Map<String, dynamic>.from(value);
  } catch (_) {
    throw FormatException('The $label must contain string keys.');
  }
}

String _requireString(Object? value, String label) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The $label must be a non-empty string.');
  }

  return value.trim();
}

String? _optionalString(Object? value, String label) {
  if (value == null) {
    return null;
  }

  return _requireString(value, label);
}

bool _requireBool(Object? value, String label) {
  if (value is! bool) {
    throw FormatException('The $label must be a boolean.');
  }

  return value;
}

int _requireInt(Object? value, String label) {
  if (value is! int) {
    throw FormatException('The $label must be an integer.');
  }

  return value;
}

DateTime _requireDateTime(Object? value, String label) {
  final String raw = _requireString(value, label);
  final DateTime? parsed = DateTime.tryParse(raw);

  if (parsed == null) {
    throw FormatException('The $label must be a valid ISO 8601 timestamp.');
  }

  return parsed;
}

DateTime? _optionalDateTime(Object? value, String label) {
  if (value == null) {
    return null;
  }

  return _requireDateTime(value, label);
}
