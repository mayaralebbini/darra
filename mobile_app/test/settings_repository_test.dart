import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/profile/data/settings_repository.dart';
import 'package:darra_app/features/profile/domain/models/settings_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SettingsRepository', () {
    test('GET users/me/settings decodes authoritative settings', () async {
      late RequestOptions capturedRequest;

      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                capturedRequest = options;

                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: _successEnvelope(inAppNotificationsEnabled: true),
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final SettingsRepository repository = DioSettingsRepository(
        ApiClient(dio),
      );

      final DarraUserSettings settings = await repository.getMySettings();

      expect(capturedRequest.method, 'GET');
      expect(capturedRequest.path, 'users/me/settings');

      expect(settings.normalizedLanguageCode, 'en');

      expect(settings.inAppNotificationsEnabled, isTrue);

      expect(settings.permissions.canUpdateNotificationPreference, isTrue);
    });

    test(
      'PATCH users/me/settings sends only the approved preference',
      () async {
        late RequestOptions capturedRequest;

        final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest:
                (RequestOptions options, RequestInterceptorHandler handler) {
                  capturedRequest = options;

                  handler.resolve(
                    Response<Object?>(
                      requestOptions: options,
                      statusCode: 200,
                      data: _successEnvelope(
                        code: 'SETTINGS_UPDATED',
                        message: 'Settings updated successfully.',
                        inAppNotificationsEnabled: false,
                      ),
                    ),
                  );
                },
          ),
        );

        addTearDown(() {
          dio.close(force: true);
        });

        final SettingsRepository repository = DioSettingsRepository(
          ApiClient(dio),
        );

        final DarraUserSettings settings = await repository.updateMySettings(
          const DarraSettingsUpdateRequest(inAppNotificationsEnabled: false),
        );

        expect(capturedRequest.method, 'PATCH');
        expect(capturedRequest.path, 'users/me/settings');

        expect(capturedRequest.data, <String, dynamic>{
          'inAppNotificationsEnabled': false,
        });

        expect((capturedRequest.data as Map).keys.toSet(), <String>{
          'inAppNotificationsEnabled',
        });

        expect(settings.inAppNotificationsEnabled, isFalse);
      },
    );

    test('rejects a non-English authoritative response', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, dynamic>{
                      'success': true,
                      'code': 'SETTINGS_RETRIEVED',
                      'message': 'Settings retrieved successfully.',
                      'data': <String, dynamic>{
                        'languageCode': 'ar',
                        'inAppNotificationsEnabled': true,
                        'permissions': <String, dynamic>{
                          'canUpdateNotificationPreference': true,
                        },
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final SettingsRepository repository = DioSettingsRepository(
        ApiClient(dio),
      );

      await expectLater(
        repository.getMySettings(),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });

    test('rejects malformed permissions payload', () async {
      final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest:
              (RequestOptions options, RequestInterceptorHandler handler) {
                handler.resolve(
                  Response<Object?>(
                    requestOptions: options,
                    statusCode: 200,
                    data: <String, dynamic>{
                      'success': true,
                      'code': 'SETTINGS_RETRIEVED',
                      'message': 'Settings retrieved successfully.',
                      'data': <String, dynamic>{
                        'languageCode': 'en',
                        'inAppNotificationsEnabled': true,
                        'permissions': null,
                      },
                    },
                  ),
                );
              },
        ),
      );

      addTearDown(() {
        dio.close(force: true);
      });

      final SettingsRepository repository = DioSettingsRepository(
        ApiClient(dio),
      );

      await expectLater(
        repository.getMySettings(),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });
  });
}

Map<String, dynamic> _successEnvelope({
  String code = 'SETTINGS_RETRIEVED',
  String message = 'Settings retrieved successfully.',
  required bool inAppNotificationsEnabled,
}) {
  return <String, dynamic>{
    'success': true,
    'code': code,
    'message': message,
    'data': <String, dynamic>{
      'languageCode': 'en',
      'inAppNotificationsEnabled': inAppNotificationsEnabled,
      'permissions': <String, dynamic>{'canUpdateNotificationPreference': true},
    },
  };
}
