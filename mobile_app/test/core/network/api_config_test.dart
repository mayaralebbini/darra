import 'package:darra_app/core/network/api_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('non-release builds default to the local development API', () {
    // Tests run in debug mode without DARRA_API_BASE_URL.
    expect(ApiConfig.baseUrl, '${ApiConfig.localDevelopmentBaseUrl}/');
  });

  test('release builds default to the production API', () {
    expect(
      ApiConfig.productionBaseUrl,
      'https://darra-production.up.railway.app/api',
    );
  });
}
