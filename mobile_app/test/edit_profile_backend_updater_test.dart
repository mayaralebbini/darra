import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/profile/data/profile_repository.dart';
import 'package:darra_app/features/profile/domain/models/edit_profile_models.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/edit_profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-15 backend profile updater', () {
    test(
      'sends normalized identity and synchronizes profile and auth session',
      () async {
        final _Harness harness = await _buildHarness(
          updateResult: _profile().copyWith(
            fullName: 'Rana Ahmad Khalil',
            username: 'rana.updated',
          ),
        );

        addTearDown(harness.container.dispose);

        final bool saved = await harness.container
            .read(editProfileProvider.notifier)
            .save(
              const EditProfileRequest(
                fullName: '  Rana   Ahmad   Khalil ',
                username: ' @RANA.UPDATED ',
              ),
            );

        expect(saved, isTrue);

        expect(harness.profileRepository.lastFullName, 'Rana Ahmad Khalil');

        expect(harness.profileRepository.lastUsername, 'rana.updated');

        final DarraProfileSummary profile = harness.container
            .read(profileProvider)
            .requireValue;

        expect(profile.normalizedFullName, 'Rana Ahmad Khalil');

        expect(profile.normalizedUsername, 'rana.updated');

        final PersistedAuthSession? session = harness.container
            .read(authSessionProvider.notifier)
            .currentSession;

        expect(session, isNotNull);
        expect(session!.user.fullName, 'Rana Ahmad Khalil');
        expect(session.user.username, 'rana.updated');

        expect(
          harness.storage.persistedSession?.user.fullName,
          'Rana Ahmad Khalil',
        );

        expect(harness.storage.persistedSession?.user.username, 'rana.updated');
      },
    );

    test('maps username conflict to usernameTaken', () async {
      final _Harness harness = await _buildHarness(
        failure: const ApiFailure(
          type: ApiFailureType.conflict,
          statusCode: 409,
          code: 'USERNAME_TAKEN',
          message: 'That username is already in use.',
        ),
      );

      addTearDown(harness.container.dispose);

      final bool saved = await harness.container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'existing.user',
            ),
          );

      expect(saved, isFalse);

      expect(
        (harness.container.read(editProfileProvider).error!
                as EditProfileFailure)
            .type,
        EditProfileFailureType.usernameTaken,
      );
    });

    test('maps backend validation failure to validation', () async {
      final _Harness harness = await _buildHarness(
        failure: const ApiFailure(
          type: ApiFailureType.validation,
          statusCode: 422,
          code: 'PROFILE_VALIDATION_FAILED',
          message: 'One or more profile fields are invalid.',
        ),
      );

      addTearDown(harness.container.dispose);

      final bool saved = await harness.container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'valid.username',
            ),
          );

      expect(saved, isFalse);

      expect(
        (harness.container.read(editProfileProvider).error!
                as EditProfileFailure)
            .type,
        EditProfileFailureType.validation,
      );
    });

    test('maps network failure to retryable edit failure', () async {
      final _Harness harness = await _buildHarness(
        failure: const ApiFailure(
          type: ApiFailureType.network,
          code: 'NETWORK_UNAVAILABLE',
          message: 'Synthetic network failure.',
        ),
      );

      addTearDown(harness.container.dispose);

      final bool saved = await harness.container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'rana.updated',
            ),
          );

      expect(saved, isFalse);

      final EditProfileFailure failure =
          harness.container.read(editProfileProvider).error!
              as EditProfileFailure;

      expect(failure.type, EditProfileFailureType.network);

      expect(failure.canRetry, isTrue);
    });

    test('maps server failure without replacing current profile', () async {
      final _Harness harness = await _buildHarness(
        failure: const ApiFailure(
          type: ApiFailureType.server,
          statusCode: 500,
          code: 'PROFILE_UPDATE_FAILED',
          message: 'Synthetic server failure.',
        ),
      );

      addTearDown(harness.container.dispose);

      final bool saved = await harness.container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Changed User',
              username: 'changed.user',
            ),
          );

      expect(saved, isFalse);

      final DarraProfileSummary profile = harness.container
          .read(profileProvider)
          .requireValue;

      expect(profile.normalizedFullName, 'Rana Khalil');
      expect(profile.normalizedUsername, 'ranakh');
    });

    test('authentication failure hides protected profile state', () async {
      final _Harness harness = await _buildHarness(
        failure: const ApiFailure(
          type: ApiFailureType.authenticationRequired,
          statusCode: 401,
          code: 'AUTHENTICATION_REQUIRED',
          message: 'Authentication is required.',
        ),
      );

      addTearDown(harness.container.dispose);

      final bool saved = await harness.container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'rana.updated',
            ),
          );

      expect(saved, isFalse);

      final AsyncValue<DarraProfileSummary> profileState = harness.container
          .read(profileProvider);

      expect(profileState.hasError, isTrue);
      expect(profileState.asData, isNull);

      expect(
        (profileState.error! as DarraProfileFailure).type,
        DarraProfileFailureType.authenticationRequired,
      );
    });
  });
}

Future<_Harness> _buildHarness({
  DarraProfileSummary? updateResult,
  ApiFailure? failure,
}) async {
  final _FakeProfileRepository profileRepository = _FakeProfileRepository(
    updateResult: updateResult,
    failure: failure,
  );

  final _FakeAuthRepository authRepository = _FakeAuthRepository();

  final _FakeAuthSessionStorage storage = _FakeAuthSessionStorage();

  final ProviderContainer container = ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(profileRepository),
      profileLoaderProvider.overrideWithValue(() async => _profile()),
      authRepositoryProvider.overrideWithValue(authRepository),
      authSessionStorageProvider.overrideWithValue(storage),
    ],
  );

  await container.read(authSessionProvider.future);

  await container
      .read(authSessionProvider.notifier)
      .login(
        const LoginRequest(
          identifier: 'profile@example.test',
          password: 'Demo1234',
          rememberMe: true,
        ),
      );

  await container.read(profileProvider.future);

  return _Harness(
    container: container,
    profileRepository: profileRepository,
    storage: storage,
  );
}

class _Harness {
  const _Harness({
    required this.container,
    required this.profileRepository,
    required this.storage,
  });

  final ProviderContainer container;
  final _FakeProfileRepository profileRepository;
  final _FakeAuthSessionStorage storage;
}

DarraProfileSummary _profile() {
  return const DarraProfileSummary(
    userId: 'user-001',
    fullName: 'Rana Khalil',
    username: 'ranakh',
    jam3eteCount: 3,
    rentalContractsCount: 1,
    walletBalance: 1200,
    currencyCode: 'JOD',
    permissions: DarraProfilePermissions(
      canEditProfile: true,
      canManageMockCard: true,
      canOpenSettings: true,
    ),
  );
}

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({this.updateResult, this.failure});

  final DarraProfileSummary? updateResult;
  final ApiFailure? failure;

  String? lastFullName;
  String? lastUsername;

  @override
  Future<DarraProfileSummary> getMyProfile() async {
    return _profile();
  }

  @override
  Future<DarraProfileSummary> updateMyProfile({
    required String fullName,
    required String username,
  }) async {
    lastFullName = fullName;
    lastUsername = username;

    final ApiFailure? resolvedFailure = failure;

    if (resolvedFailure != null) {
      throw resolvedFailure;
    }

    return updateResult ??
        _profile().copyWith(fullName: fullName, username: username);
  }
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<AuthSessionResult> login(LoginRequest request) async {
    return AuthSessionResult(
      user: const AuthUser(
        id: 'user-001',
        fullName: 'Rana Khalil',
        username: 'ranakh',
        mobileNumber: '+962791234567',
        email: 'profile@example.test',
        role: AuthUserRole.user,
        status: AuthUserStatus.active,
      ),
      tokens: AuthTokenSet(
        accessToken: 'profile-access-token',
        refreshToken: 'profile-refresh-token',
        tokenType: 'Bearer',
        accessTokenExpiresIn: 900,
        refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
      ),
      requiresTermsAcceptance: false,
    );
  }

  @override
  Future<void> logout(String refreshToken) async {}

  @override
  Future<AuthTokenSet> refresh(String refreshToken) {
    throw UnimplementedError();
  }

  @override
  Future<AuthSessionResult> register(RegisterRequest request) {
    throw UnimplementedError();
  }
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
