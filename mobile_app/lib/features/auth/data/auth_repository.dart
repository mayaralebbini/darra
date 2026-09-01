import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';

abstract interface class AuthRepository {
  Future<AuthSessionResult> login(LoginRequest request);

  Future<AuthSessionResult> register(RegisterRequest request);

  Future<AuthTokenSet> refresh(String refreshToken);

  Future<void> logout(String refreshToken);
}

class DioAuthRepository implements AuthRepository {
  const DioAuthRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    final ApiSuccessEnvelope<AuthSessionResult> response = await _apiClient
        .post<AuthSessionResult>(
          'auth/login',
          data: request.toJson(),
          decodeData: AuthSessionResult.fromJson,
        );

    return response.data;
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) async {
    final ApiSuccessEnvelope<AuthSessionResult> response = await _apiClient
        .post<AuthSessionResult>(
          'auth/register',
          data: request.toJson(),
          decodeData: AuthSessionResult.fromJson,
        );

    return response.data;
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) async {
    final String normalizedRefreshToken = refreshToken.trim();

    if (normalizedRefreshToken.isEmpty) {
      throw const FormatException('The refresh token must not be empty.');
    }

    final ApiSuccessEnvelope<AuthTokenSet> response = await _apiClient
        .post<AuthTokenSet>(
          'auth/refresh',
          data: <String, dynamic>{'refreshToken': normalizedRefreshToken},
          decodeData: _decodeRefreshTokens,
        );

    return response.data;
  }

  @override
  Future<void> logout(String refreshToken) async {
    final String normalizedRefreshToken = refreshToken.trim();

    if (normalizedRefreshToken.isEmpty) {
      return;
    }

    await _apiClient.post<void>(
      'auth/logout',
      data: <String, dynamic>{'refreshToken': normalizedRefreshToken},
      decodeData: _decodeLogout,
    );
  }
}

AuthTokenSet _decodeRefreshTokens(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'token refresh result',
  );

  return AuthTokenSet.fromJson(json['tokens']);
}

void _decodeLogout(Object? value) {
  final Map<String, dynamic> json = _requireObject(value, 'logout result');

  if (json['loggedOut'] != true) {
    throw const FormatException('The logout response is invalid.');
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
