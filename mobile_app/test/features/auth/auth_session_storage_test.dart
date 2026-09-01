import 'package:darra_app/core/storage/secure_storage_service.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthSessionStorage', () {
    late _MemorySecureStorage secureStorage;
    late AuthSessionStorage sessionStorage;

    setUp(() {
      secureStorage = _MemorySecureStorage();
      sessionStorage = AuthSessionStorage(secureStorage);
    });

    test('round-trips one secure authentication session', () async {
      final PersistedAuthSession expected = _session();

      await sessionStorage.writeSession(expected);

      final PersistedAuthSession? restored = await sessionStorage.readSession();

      expect(restored, isNotNull);
      expect(restored?.user.id, expected.user.id);
      expect(restored?.tokens.accessToken, expected.tokens.accessToken);
      expect(restored?.tokens.refreshToken, expected.tokens.refreshToken);
      expect(restored?.rememberMe, isTrue);
      expect(restored?.termsVersion, '1.0');
    });

    test('returns null when no secure session exists', () async {
      expect(await sessionStorage.readSession(), isNull);
    });

    test('clears malformed persisted session data safely', () async {
      await secureStorage.write(
        key: 'darra.auth.session.v1',
        value: '{not-valid-json',
      );

      expect(await sessionStorage.readSession(), isNull);

      expect(await secureStorage.read('darra.auth.session.v1'), isNull);
    });

    test(
      'clears the authentication session without deleting unrelated data',
      () async {
        await secureStorage.write(key: 'unrelated.key', value: 'keep-me');

        await sessionStorage.writeSession(_session());

        await sessionStorage.clearSession();

        expect(await sessionStorage.readSession(), isNull);

        expect(await secureStorage.read('unrelated.key'), 'keep-me');
      },
    );
  });
}

PersistedAuthSession _session() {
  return PersistedAuthSession(
    user: const AuthUser(
      id: 'user-1',
      fullName: 'Synthetic User',
      username: 'synthetic_user',
      mobileNumber: '+962790000000',
      email: 'synthetic@example.test',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2026, 10, 1),
    ),
    requiresTermsAcceptance: false,
    rememberMe: true,
    termsVersion: '1.0',
  );
}

class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async {
    return _values[key];
  }

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _values.clear();
  }
}
