import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';

import '../domain/models/settings_models.dart';

abstract interface class SettingsRepository {
  Future<DarraUserSettings> getMySettings();

  Future<DarraUserSettings> updateMySettings(
    DarraSettingsUpdateRequest request,
  );
}

class DioSettingsRepository implements SettingsRepository {
  const DioSettingsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<DarraUserSettings> getMySettings() async {
    final ApiSuccessEnvelope<DarraUserSettings> response = await _apiClient
        .get<DarraUserSettings>(
          'users/me/settings',
          decodeData: _decodeSettings,
        );

    return response.data;
  }

  @override
  Future<DarraUserSettings> updateMySettings(
    DarraSettingsUpdateRequest request,
  ) async {
    final ApiSuccessEnvelope<DarraUserSettings> response = await _apiClient
        .patch<DarraUserSettings>(
          'users/me/settings',
          data: <String, dynamic>{
            'inAppNotificationsEnabled': request.inAppNotificationsEnabled,
          },
          decodeData: _decodeSettings,
        );

    return response.data;
  }
}

DarraUserSettings _decodeSettings(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'settings');

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'settings permissions',
  );

  final DarraUserSettings settings = DarraUserSettings(
    languageCode: _requireString(json['languageCode'], 'languageCode'),
    inAppNotificationsEnabled: _requireBool(
      json['inAppNotificationsEnabled'],
      'inAppNotificationsEnabled',
    ),
    permissions: DarraSettingsPermissions(
      canUpdateNotificationPreference: _requireBool(
        permissions['canUpdateNotificationPreference'],
        'permissions.canUpdateNotificationPreference',
      ),
    ),
  );

  if (!settings.isConsistent) {
    throw const FormatException('The settings response is inconsistent.');
  }

  return settings;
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

bool _requireBool(Object? value, String label) {
  if (value is! bool) {
    throw FormatException('The $label must be a boolean.');
  }

  return value;
}
