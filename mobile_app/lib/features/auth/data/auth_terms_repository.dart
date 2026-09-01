import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';

class AuthTermsAcceptanceResult {
  const AuthTermsAcceptanceResult({
    required this.termsVersion,
    required this.acceptedAt,
    required this.requiresTermsAcceptance,
  });

  final String termsVersion;
  final DateTime acceptedAt;
  final bool requiresTermsAcceptance;

  factory AuthTermsAcceptanceResult.fromJson(Object? value) {
    final Map<String, dynamic> json = _requireObject(
      value,
      'terms acceptance result',
    );

    final String termsVersion = _requireString(json, 'termsVersion');

    final String acceptedAtValue = _requireString(json, 'acceptedAt');

    final DateTime? acceptedAt = DateTime.tryParse(acceptedAtValue);

    if (acceptedAt == null) {
      throw const FormatException('The terms acceptance time is invalid.');
    }

    final Object? rawRequiresTerms = json['requiresTermsAcceptance'];

    if (rawRequiresTerms is! bool) {
      throw const FormatException('The terms acceptance state is invalid.');
    }

    if (rawRequiresTerms) {
      throw const FormatException(
        'The terms acceptance response is inconsistent.',
      );
    }

    return AuthTermsAcceptanceResult(
      termsVersion: termsVersion,
      acceptedAt: acceptedAt.toUtc(),
      requiresTermsAcceptance: rawRequiresTerms,
    );
  }
}

abstract interface class AuthTermsRepository {
  Future<AuthTermsAcceptanceResult> acceptTerms({
    required String accessToken,
    required String termsVersion,
  });
}

class DioAuthTermsRepository implements AuthTermsRepository {
  const DioAuthTermsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthTermsAcceptanceResult> acceptTerms({
    required String accessToken,
    required String termsVersion,
  }) async {
    final String normalizedAccessToken = accessToken.trim();
    final String normalizedTermsVersion = termsVersion.trim();

    if (normalizedAccessToken.isEmpty) {
      throw const FormatException('The access token must not be empty.');
    }

    if (normalizedTermsVersion.isEmpty) {
      throw const FormatException('The terms version must not be empty.');
    }

    final ApiSuccessEnvelope<AuthTermsAcceptanceResult> response =
        await _apiClient.post<AuthTermsAcceptanceResult>(
          'auth/terms/accept',
          data: <String, dynamic>{'termsVersion': normalizedTermsVersion},
          headers: <String, dynamic>{
            'Authorization': 'Bearer $normalizedAccessToken',
          },
          decodeData: AuthTermsAcceptanceResult.fromJson,
        );

    final AuthTermsAcceptanceResult result = response.data;

    if (result.termsVersion != normalizedTermsVersion) {
      throw const FormatException(
        'The accepted terms version is inconsistent.',
      );
    }

    return result;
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

String _requireString(Map<String, dynamic> json, String key) {
  final Object? value = json[key];

  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The "$key" value is invalid.');
  }

  return value.trim();
}
