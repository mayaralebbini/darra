import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/wallet/domain/models/mock_payment_card_models.dart';

abstract interface class MockPaymentCardRepository {
  Future<MockPaymentCard?> getMyMockPaymentCard();

  Future<MockPaymentCard> createMyMockPaymentCard();

  Future<void> removeMyMockPaymentCard(String mockCardId);
}

class DioMockPaymentCardRepository implements MockPaymentCardRepository {
  const DioMockPaymentCardRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<MockPaymentCard?> getMyMockPaymentCard() {
    return _guardInvalidResponse(_getMyMockPaymentCard);
  }

  Future<MockPaymentCard?> _getMyMockPaymentCard() async {
    final ApiSuccessEnvelope<Map<String, dynamic>> response = await _apiClient
        .get<Map<String, dynamic>>(
          'users/me/mock-payment-card',
          decodeData: (Object? value) {
            return _requireObject(value, 'mock payment card response');
          },
        );

    if (response.code != 'MOCK_PAYMENT_CARD_RETRIEVED') {
      throw const FormatException(
        'Unexpected mock payment card response code.',
      );
    }

    if (!response.data.containsKey('card')) {
      throw const FormatException(
        'The mock payment card response is missing card.',
      );
    }

    return _decodeOptionalCard(response.data['card']);
  }

  @override
  Future<MockPaymentCard> createMyMockPaymentCard() {
    return _guardInvalidResponse(_createMyMockPaymentCard);
  }

  Future<MockPaymentCard> _createMyMockPaymentCard() async {
    final ApiSuccessEnvelope<Map<String, dynamic>> response = await _apiClient
        .post<Map<String, dynamic>>(
          'users/me/mock-payment-card',
          data: const <String, dynamic>{},
          decodeData: (Object? value) {
            return _requireObject(value, 'mock payment card create response');
          },
        );

    if (response.code != 'MOCK_PAYMENT_CARD_CREATED') {
      throw const FormatException(
        'Unexpected mock payment card create response code.',
      );
    }

    final MockPaymentCard? card = _decodeOptionalCard(response.data['card']);

    if (card == null) {
      throw const FormatException(
        'The created mock payment card response is missing card data.',
      );
    }

    return card;
  }

  @override
  Future<void> removeMyMockPaymentCard(String mockCardId) {
    return _guardInvalidResponse(() => _removeMyMockPaymentCard(mockCardId));
  }

  Future<void> _removeMyMockPaymentCard(String mockCardId) async {
    final String normalizedMockCardId = mockCardId.trim();

    if (normalizedMockCardId.isEmpty) {
      throw const FormatException(
        'The mock payment card identifier is required.',
      );
    }

    final ApiSuccessEnvelope<Map<String, dynamic>> response = await _apiClient
        .delete<Map<String, dynamic>>(
          'users/me/mock-payment-card',
          decodeData: (Object? value) {
            return _requireObject(value, 'mock payment card removal response');
          },
        );

    if (response.code != 'MOCK_PAYMENT_CARD_REMOVED') {
      throw const FormatException(
        'Unexpected mock payment card removal response code.',
      );
    }

    final String removedMockCardId = _requireString(
      response.data['mockCardId'],
      'mockCardId',
    );

    if (removedMockCardId != normalizedMockCardId) {
      throw const FormatException(
        'The removed mock payment card identifier is inconsistent.',
      );
    }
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

MockPaymentCard? _decodeOptionalCard(Object? value) {
  if (value == null) {
    return null;
  }

  return _decodeCard(value);
}

MockPaymentCard _decodeCard(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'mock payment card');

  _rejectSensitiveFields(json);

  final MockPaymentCardStatus status = switch (_requireString(
    json['status'],
    'status',
  )) {
    'ACTIVE' => MockPaymentCardStatus.active,
    _ => throw const FormatException('Unsupported mock payment card status.'),
  };

  final MockPaymentCard card = MockPaymentCard(
    mockCardId: _requireString(json['mockCardId'], 'mockCardId'),
    status: status,
    last4: _requireString(json['last4'], 'last4'),
    expiryMonth: _requireInt(json['expiryMonth'], 'expiryMonth'),
    expiryYear: _requireInt(json['expiryYear'], 'expiryYear'),
    createdAt: _requireDateTime(json['createdAt'], 'createdAt'),
  );

  if (!card.isConsistent) {
    throw const FormatException(
      'The mock payment card response is inconsistent.',
    );
  }

  return card;
}

void _rejectSensitiveFields(Map<String, dynamic> json) {
  const Set<String> forbiddenFields = <String>{
    'cardNumber',
    'cvv',
    'cvc',
    'pin',
  };

  if (json.keys.any(forbiddenFields.contains)) {
    throw const FormatException(
      'The mock payment card response contains unsupported sensitive data.',
    );
  }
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

int _requireInt(Object? value, String label) {
  if (value is int) {
    return value;
  }

  if (value is num &&
      value.isFinite &&
      value.toDouble() == value.roundToDouble()) {
    return value.toInt();
  }

  throw FormatException('The $label must be an integer.');
}

DateTime _requireDateTime(Object? value, String label) {
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The $label must be an ISO date-time string.');
  }

  final DateTime? parsed = DateTime.tryParse(value.trim());

  if (parsed == null) {
    throw FormatException('The $label must be a valid ISO date-time.');
  }

  return parsed;
}
