import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  /// Production API used by release builds when no override is passed.
  static const String productionBaseUrl =
      'https://darra-production.up.railway.app/api';

  /// Local backend as seen from the Android emulator, used by debug and
  /// profile builds when no override is passed.
  static const String localDevelopmentBaseUrl = 'http://10.0.2.2:3000/api';

  /// `--dart-define=DARRA_API_BASE_URL=...` always takes precedence.
  static const String _configuredBaseUrl =
      bool.hasEnvironment('DARRA_API_BASE_URL')
      ? String.fromEnvironment('DARRA_API_BASE_URL')
      : kReleaseMode
      ? productionBaseUrl
      : localDevelopmentBaseUrl;

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static String get baseUrl {
    final String normalized = _configuredBaseUrl.trim();

    if (normalized.isEmpty) {
      throw StateError('DARRA_API_BASE_URL must not be empty.');
    }

    return normalized.endsWith('/') ? normalized : '$normalized/';
  }

  static const Map<String, String> defaultHeaders = <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}
