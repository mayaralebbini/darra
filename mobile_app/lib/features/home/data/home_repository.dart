import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';

import '../domain/models/home_summary.dart';

abstract interface class HomeRepository {
  Future<HomeSummary> getSummary();
}

class DioHomeRepository implements HomeRepository {
  const DioHomeRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<HomeSummary> getSummary() async {
    final ApiSuccessEnvelope<HomeSummary> response = await _apiClient
        .get<HomeSummary>('home/summary', decodeData: _decodeHomeSummary);

    return response.data;
  }
}

HomeSummary _decodeHomeSummary(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'home summary');

  final HomeSummary summary = HomeSummary(
    displayName: _requireString(json['displayName'], 'displayName'),
    activeJam3eteCycles: _requireInt(
      json['activeJam3eteCycles'],
      'activeJam3eteCycles',
    ),
    rentalPaymentsDueSoon: _requireInt(
      json['rentalPaymentsDueSoon'],
      'rentalPaymentsDueSoon',
    ),
    unreadNotifications: _requireInt(
      json['unreadNotifications'],
      'unreadNotifications',
    ),
  );

  if (!summary.isConsistent) {
    throw const FormatException('The home summary response is inconsistent.');
  }

  return summary;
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
  if (value is! int) {
    throw FormatException('The $label must be an integer.');
  }

  return value;
}
