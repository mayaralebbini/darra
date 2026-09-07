import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notification_unread_count_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'authenticated identity replacement clears user-scoped application state',
    () async {
      final _FakeAuthRepository repository = _FakeAuthRepository();
      final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          authSessionStorageProvider.overrideWithValue(storage),
        ],
      );

      addTearDown(container.dispose);

      await container.read(authSessionProvider.future);

      final AuthSessionController controller = container.read(
        authSessionProvider.notifier,
      );

      await controller.login(
        const LoginRequest(
          identifier: 'user-a',
          password: 'Password123',
          rememberMe: true,
        ),
      );

      expect(controller.currentSession?.user.id, 'user-a-id');

      // Instantiate the production router so its auth-session listener is
      // active exactly as it is in the running application.
      container.read(appRouterProvider);

      container
          .read(jam3eteCreationDraftProvider.notifier)
          .setName('User A private draft');

      container
          .read(notificationUnreadCountProvider.notifier)
          .setAuthoritativeCount(7);

      expect(
        container.read(jam3eteCreationDraftProvider).name,
        'User A private draft',
      );

      expect(container.read(notificationUnreadCountProvider), 7);

      // Simulate replacement of the authenticated identity in the same
      // application process. The router must treat this as a hard
      // user-scoped state boundary.
      await controller.login(
        const LoginRequest(
          identifier: 'user-b',
          password: 'Password123',
          rememberMe: true,
        ),
      );

      await Future<void>.delayed(Duration.zero);

      expect(controller.currentSession?.user.id, 'user-b-id');

      expect(container.read(jam3eteCreationDraftProvider).name, isEmpty);

      expect(container.read(notificationUnreadCountProvider), 0);
    },
  );
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    return switch (request.identifier) {
      'user-a' => _result(
        userId: 'user-a-id',
        username: 'user_a',
        email: 'user-a@darra.test',
        accessToken: 'user-a-access',
        refreshToken: 'user-a-refresh',
      ),
      'user-b' => _result(
        userId: 'user-b-id',
        username: 'user_b',
        email: 'user-b@darra.test',
        accessToken: 'user-b-access',
        refreshToken: 'user-b-refresh',
      ),
      _ => throw StateError('Unexpected synthetic login identifier.'),
    };
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<AuthTokenSet> refresh(String refreshToken) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout(String refreshToken) async {}
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
  PersistedAuthSession? persistedSession;

  @override
  Future<PersistedAuthSession?> readSession() async {
    return persistedSession;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {
    persistedSession = session;
  }

  @override
  Future<void> clearSession() async {
    persistedSession = null;
  }
}

AuthSessionResult _result({
  required String userId,
  required String username,
  required String email,
  required String accessToken,
  required String refreshToken,
}) {
  return AuthSessionResult(
    user: AuthUser(
      id: userId,
      fullName: 'DARRA Test User',
      username: username,
      mobileNumber: '+962790000000',
      email: email,
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: accessToken,
      refreshToken: refreshToken,
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
    ),
    requiresTermsAcceptance: false,
    termsVersion: '1.0',
  );
}
