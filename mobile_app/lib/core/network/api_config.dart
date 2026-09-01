abstract final class ApiConfig {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'DARRA_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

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
