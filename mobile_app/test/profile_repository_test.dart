import 'package:darra_app/core/network/api_client.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/profile/data/profile_repository.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioProfileRepository', () {
    test(
      'GET users/me/profile decodes authoritative profile projection',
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
                      data: <String, dynamic>{
                        'success': true,
                        'code': 'PROFILE_RETRIEVED',
                        'message': 'User profile retrieved successfully.',
                        'data': <String, dynamic>{
                          'userId': 'user-001',
                          'fullName': 'Synthetic User',
                          'username': 'synthetic_user',
                          'summary': <String, dynamic>{
                            'jam3eteCount': 3,
                            'rentalContractsCount': 2,
                            'walletBalance': 1275.5,
                            'currencyCode': 'JOD',
                          },
                          'permissions': <String, dynamic>{
                            'canEditProfile': true,
                            'canManageMockCard': true,
                            'canOpenSettings': true,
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

        final ProfileRepository repository = DioProfileRepository(
          ApiClient(dio),
        );

        final DarraProfileSummary profile = await repository.getMyProfile();

        expect(capturedRequest.method, 'GET');
        expect(capturedRequest.path, 'users/me/profile');

        expect(profile.userId, 'user-001');
        expect(profile.fullName, 'Synthetic User');
        expect(profile.username, 'synthetic_user');

        expect(profile.jam3eteCount, 3);
        expect(profile.rentalContractsCount, 2);
        expect(profile.walletBalance, 1275.5);
        expect(profile.currencyCode, 'JOD');

        expect(profile.permissions.canEditProfile, isTrue);
        expect(profile.permissions.canManageMockCard, isTrue);
        expect(profile.permissions.canOpenSettings, isTrue);

        expect(profile.isConsistent, isTrue);
      },
    );

    test('accepts an integer zero wallet balance as a double', () async {
      final Dio dio = _successDio(<String, dynamic>{
        'userId': 'user-002',
        'fullName': 'Zero Balance User',
        'username': 'zero_user',
        'summary': <String, dynamic>{
          'jam3eteCount': 0,
          'rentalContractsCount': 0,
          'walletBalance': 0,
          'currencyCode': 'JOD',
        },
        'permissions': <String, dynamic>{
          'canEditProfile': true,
          'canManageMockCard': false,
          'canOpenSettings': true,
        },
      });

      addTearDown(() {
        dio.close(force: true);
      });

      final DarraProfileSummary profile = await DioProfileRepository(
        ApiClient(dio),
      ).getMyProfile();

      expect(profile.walletBalance, 0.0);
      expect(profile.permissions.canManageMockCard, isFalse);
    });

    test('rejects malformed profile summary as invalid API response', () async {
      final Dio dio = _successDio(<String, dynamic>{
        'userId': 'user-003',
        'fullName': 'Malformed User',
        'username': 'malformed_user',
        'summary': <String, dynamic>{
          'jam3eteCount': 1,
          'rentalContractsCount': 1,
          'walletBalance': '1200.00',
          'currencyCode': 'JOD',
        },
        'permissions': <String, dynamic>{
          'canEditProfile': true,
          'canManageMockCard': true,
          'canOpenSettings': true,
        },
      });

      addTearDown(() {
        dio.close(force: true);
      });

      final ProfileRepository repository = DioProfileRepository(ApiClient(dio));

      await expectLater(
        repository.getMyProfile(),
        throwsA(
          isA<ApiFailure>().having(
            (ApiFailure failure) => failure.type,
            'type',
            ApiFailureType.invalidResponse,
          ),
        ),
      );
    });

    test(
      'rejects non-JOD profile projection as invalid API response',
      () async {
        final Dio dio = _successDio(<String, dynamic>{
          'userId': 'user-004',
          'fullName': 'Wrong Currency User',
          'username': 'wrong_currency',
          'summary': <String, dynamic>{
            'jam3eteCount': 1,
            'rentalContractsCount': 1,
            'walletBalance': 50,
            'currencyCode': 'USD',
          },
          'permissions': <String, dynamic>{
            'canEditProfile': true,
            'canManageMockCard': true,
            'canOpenSettings': true,
          },
        });

        addTearDown(() {
          dio.close(force: true);
        });

        final ProfileRepository repository = DioProfileRepository(
          ApiClient(dio),
        );

        await expectLater(
          repository.getMyProfile(),
          throwsA(
            isA<ApiFailure>().having(
              (ApiFailure failure) => failure.type,
              'type',
              ApiFailureType.invalidResponse,
            ),
          ),
        );
      },
    );

    test(
      'PATCH users/me/profile sends approved identity fields and decodes projection',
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
                      data: <String, dynamic>{
                        'success': true,
                        'code': 'PROFILE_UPDATED',
                        'message': 'Profile updated successfully.',
                        'data': <String, dynamic>{
                          'userId': 'user-001',
                          'fullName': 'Rana Ahmad Khalil',
                          'username': 'rana.updated',
                          'summary': <String, dynamic>{
                            'jam3eteCount': 3,
                            'rentalContractsCount': 1,
                            'walletBalance': 1200,
                            'currencyCode': 'JOD',
                          },
                          'permissions': <String, dynamic>{
                            'canEditProfile': true,
                            'canManageMockCard': true,
                            'canOpenSettings': true,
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

        final ProfileRepository repository = DioProfileRepository(
          ApiClient(dio),
        );

        final DarraProfileSummary profile = await repository.updateMyProfile(
          fullName: 'Rana Ahmad Khalil',
          username: 'rana.updated',
        );

        expect(capturedRequest.method, 'PATCH');
        expect(capturedRequest.path, 'users/me/profile');

        expect(capturedRequest.data, <String, dynamic>{
          'fullName': 'Rana Ahmad Khalil',
          'username': 'rana.updated',
        });

        expect((capturedRequest.data as Map).keys.toSet(), <String>{
          'fullName',
          'username',
        });

        expect(profile.normalizedFullName, 'Rana Ahmad Khalil');

        expect(profile.normalizedUsername, 'rana.updated');
      },
    );
  });
}

Dio _successDio(Map<String, dynamic> data) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/'));

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        handler.resolve(
          Response<Object?>(
            requestOptions: options,
            statusCode: 200,
            data: <String, dynamic>{
              'success': true,
              'code': 'PROFILE_RETRIEVED',
              'message': 'User profile retrieved successfully.',
              'data': data,
            },
          ),
        );
      },
    ),
  );

  return dio;
}
