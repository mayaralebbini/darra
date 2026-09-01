import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_envelope.dart';
import 'package:darra_app/features/auth/domain/models/password_recovery_models.dart';

abstract interface class PasswordRecoveryRepository {
  Future<ForgotPasswordResult> forgotPassword(ForgotPasswordRequest request);

  Future<ResetPasswordResult> resetPassword(ResetPasswordRequest request);
}

class DioPasswordRecoveryRepository implements PasswordRecoveryRepository {
  const DioPasswordRecoveryRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<ForgotPasswordResult> forgotPassword(
    ForgotPasswordRequest request,
  ) async {
    if (!request.isValid) {
      throw const FormatException(
        'The password recovery identifier is invalid.',
      );
    }

    final String identifier = switch (request.identifierType) {
      PasswordRecoveryIdentifierType.email =>
        request.normalizedIdentifier.toLowerCase(),
      PasswordRecoveryIdentifierType.mobile => request.compactMobileIdentifier,
      null => throw const FormatException(
        'The password recovery identifier is invalid.',
      ),
    };

    final ApiSuccessEnvelope<ForgotPasswordResult> response = await _apiClient
        .post<ForgotPasswordResult>(
          'auth/forgot-password',
          data: <String, dynamic>{'identifier': identifier},
          decodeData: _decodeForgotPassword,
        );

    return response.data;
  }

  @override
  Future<ResetPasswordResult> resetPassword(
    ResetPasswordRequest request,
  ) async {
    if (!request.hasValidContext) {
      throw const FormatException('The password recovery context is invalid.');
    }

    final ApiSuccessEnvelope<ResetPasswordResult> response = await _apiClient
        .post<ResetPasswordResult>(
          'auth/reset-password',
          data: <String, dynamic>{
            'recoveryContext': request.recoveryContext.recoveryId.trim(),
            'newPassword': request.newPassword,
            'confirmPassword': request.confirmPassword,
          },
          decodeData: _decodeResetPassword,
        );

    return response.data;
  }
}

ForgotPasswordResult _decodeForgotPassword(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'password recovery result',
  );

  final String recoveryContext = _requireString(json, 'recoveryContext');

  final String expiresAtValue = _requireString(json, 'expiresAt');

  final DateTime? expiresAt = DateTime.tryParse(expiresAtValue);

  if (expiresAt == null) {
    throw const FormatException('The password recovery expiry is invalid.');
  }

  return ForgotPasswordResult(
    recoveryContext: PasswordRecoveryContext(
      recoveryId: recoveryContext,
      issuedAt: DateTime.now().toUtc(),
      isTraining: true,
    ),
  );
}

ResetPasswordResult _decodeResetPassword(Object? value) {
  final Map<String, dynamic> json = _requireObject(
    value,
    'password reset result',
  );

  if (json['passwordReset'] != true) {
    throw const FormatException('The password reset response is invalid.');
  }

  return const ResetPasswordResult();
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
