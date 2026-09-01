import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Auth session models', () {
    test('parses the backend login response contract', () {
      final AuthSessionResult result = AuthSessionResult.fromJson(
        <String, dynamic>{
          'user': <String, dynamic>{
            'id': 'user-1',
            'fullName': 'Synthetic User',
            'username': 'synthetic_user',
            'mobileNumber': '+962790000000',
            'email': 'synthetic@example.test',
            'role': 'USER',
            'status': 'ACTIVE',
          },
          'requiresTermsAcceptance': false,
          'termsVersion': '1.0',
          'tokens': <String, dynamic>{
            'accessToken': 'access-token',
            'refreshToken': 'refresh-token',
            'tokenType': 'Bearer',
            'accessTokenExpiresIn': 900,
            'refreshTokenExpiresAt': '2026-10-01T10:00:00.000Z',
          },
        },
      );

      expect(result.user.fullName, 'Synthetic User');
      expect(result.user.role, AuthUserRole.user);
      expect(result.user.status, AuthUserStatus.active);
      expect(result.requiresTermsAcceptance, isFalse);
      expect(result.termsVersion, '1.0');
      expect(result.tokens.tokenType, 'Bearer');
    });

    test(
      'accepts registration result without termsVersion when terms are done',
      () {
        final AuthSessionResult result = AuthSessionResult.fromJson(
          <String, dynamic>{
            'user': <String, dynamic>{
              'id': 'user-2',
              'fullName': 'Registration User',
              'username': 'registration_user',
              'mobileNumber': '+962791111111',
              'email': 'registration@example.test',
              'role': 'USER',
              'status': 'ACTIVE',
            },
            'requiresTermsAcceptance': false,
            'tokens': <String, dynamic>{
              'accessToken': 'access-token',
              'refreshToken': 'refresh-token',
              'tokenType': 'Bearer',
              'accessTokenExpiresIn': 900,
              'refreshTokenExpiresAt': '2026-10-01T10:00:00.000Z',
            },
          },
        );

        expect(result.requiresTermsAcceptance, isFalse);
        expect(result.termsVersion, isNull);
      },
    );

    test('rejects terms-required result without a terms version', () {
      expect(
        () => AuthSessionResult.fromJson(<String, dynamic>{
          'user': <String, dynamic>{
            'id': 'user-3',
            'fullName': 'Synthetic User',
            'username': 'synthetic_user',
            'mobileNumber': '+962792222222',
            'email': 'synthetic2@example.test',
            'role': 'USER',
            'status': 'ACTIVE',
          },
          'requiresTermsAcceptance': true,
          'tokens': <String, dynamic>{
            'accessToken': 'access-token',
            'refreshToken': 'refresh-token',
            'tokenType': 'Bearer',
            'accessTokenExpiresIn': 900,
            'refreshTokenExpiresAt': '2026-10-01T10:00:00.000Z',
          },
        }),
        throwsFormatException,
      );
    });

    test('rejects an unsupported token type', () {
      expect(
        () => AuthTokenSet.fromJson(<String, dynamic>{
          'accessToken': 'access-token',
          'refreshToken': 'refresh-token',
          'tokenType': 'Basic',
          'accessTokenExpiresIn': 900,
          'refreshTokenExpiresAt': '2026-10-01T10:00:00.000Z',
        }),
        throwsFormatException,
      );
    });

    test('remember-me and refresh expiry control restorability', () {
      final AuthTokenSet tokens = AuthTokenSet(
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        tokenType: 'Bearer',
        accessTokenExpiresIn: 900,
        refreshTokenExpiresAt: DateTime.utc(2026, 10, 1),
      );

      const AuthUser user = AuthUser(
        id: 'user-4',
        fullName: 'Synthetic User',
        username: 'synthetic_user',
        mobileNumber: '+962793333333',
        email: 'synthetic3@example.test',
        role: AuthUserRole.user,
        status: AuthUserStatus.active,
      );

      final PersistedAuthSession remembered = PersistedAuthSession(
        user: user,
        tokens: tokens,
        requiresTermsAcceptance: false,
        rememberMe: true,
        termsVersion: '1.0',
      );

      final PersistedAuthSession temporary = remembered.copyWith(
        rememberMe: false,
      );

      expect(remembered.isRestorable(now: DateTime.utc(2026, 9, 1)), isTrue);

      expect(temporary.isRestorable(now: DateTime.utc(2026, 9, 1)), isFalse);

      expect(remembered.isRestorable(now: DateTime.utc(2026, 10, 1)), isFalse);
    });
  });
}
