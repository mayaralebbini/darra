import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';

abstract interface class ProfileRepository {
  Future<DarraProfileSummary> getMyProfile();

  Future<DarraProfileSummary> updateMyProfile({
    required String fullName,
    required String username,
  });
}

class DioProfileRepository implements ProfileRepository {
  const DioProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<DarraProfileSummary> getMyProfile() async {
    final ApiSuccessEnvelope<DarraProfileSummary> response = await _apiClient
        .get<DarraProfileSummary>(
          'users/me/profile',
          decodeData: _decodeProfile,
        );

    return response.data;
  }

  @override
  Future<DarraProfileSummary> updateMyProfile({
    required String fullName,
    required String username,
  }) async {
    final ApiSuccessEnvelope<DarraProfileSummary> response = await _apiClient
        .patch<DarraProfileSummary>(
          'users/me/profile',
          data: <String, dynamic>{'fullName': fullName, 'username': username},
          decodeData: _decodeProfile,
        );

    return response.data;
  }
}

DarraProfileSummary _decodeProfile(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'profile');

  final Map<String, dynamic> summary = _requireObject(
    json['summary'],
    'profile summary',
  );

  final Map<String, dynamic> permissions = _requireObject(
    json['permissions'],
    'profile permissions',
  );

  final DarraProfileSummary profile = DarraProfileSummary(
    userId: _requireString(json['userId'], 'userId'),
    fullName: _requireString(json['fullName'], 'fullName'),
    username: _requireString(json['username'], 'username'),
    jam3eteCount: _requireInt(summary['jam3eteCount'], 'summary.jam3eteCount'),
    rentalContractsCount: _requireInt(
      summary['rentalContractsCount'],
      'summary.rentalContractsCount',
    ),
    walletBalance: _requireDouble(
      summary['walletBalance'],
      'summary.walletBalance',
    ),
    currencyCode: _requireString(
      summary['currencyCode'],
      'summary.currencyCode',
    ),
    permissions: DarraProfilePermissions(
      canEditProfile: _requireBool(
        permissions['canEditProfile'],
        'permissions.canEditProfile',
      ),
      canManageMockCard: _requireBool(
        permissions['canManageMockCard'],
        'permissions.canManageMockCard',
      ),
      canOpenSettings: _requireBool(
        permissions['canOpenSettings'],
        'permissions.canOpenSettings',
      ),
    ),
  );

  if (!profile.isConsistent) {
    throw const FormatException('The profile response is inconsistent.');
  }

  return profile;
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

double _requireDouble(Object? value, String label) {
  if (value is! num) {
    throw FormatException('The $label must be numeric.');
  }

  final double parsed = value.toDouble();

  if (!parsed.isFinite) {
    throw FormatException('The $label must be finite.');
  }

  return parsed;
}

bool _requireBool(Object? value, String label) {
  if (value is! bool) {
    throw FormatException('The $label must be a boolean.');
  }

  return value;
}
