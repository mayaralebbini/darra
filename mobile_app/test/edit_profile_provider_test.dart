import 'package:darra_app/features/profile/domain/models/edit_profile_models.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/edit_profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-15 editProfileProvider', () {
    test('normalizes full name and username before update', () async {
      late EditProfileRequest captured;

      final ProviderContainer container = _container(
        updater: (currentProfile, request) async {
          captured = request;

          return currentProfile.copyWith(
            fullName: request.normalizedFullName,
            username: request.normalizedUsername,
          );
        },
      );
      addTearDown(container.dispose);

      await container.read(profileProvider.future);

      final bool saved = await container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: '  Rana   Khalil  ',
              username: '  @Rana.K  ',
            ),
          );

      expect(saved, isTrue);
      expect(captured.normalizedFullName, 'Rana Khalil');
      expect(captured.normalizedUsername, 'rana.k');

      final DarraProfileSummary profile = container
          .read(profileProvider)
          .requireValue;

      expect(profile.normalizedFullName, 'Rana Khalil');
      expect(profile.normalizedUsername, 'rana.k');
    });

    test('updates MOB-14 profile state after successful save', () async {
      final ProviderContainer container = _container();
      addTearDown(container.dispose);

      await container.read(profileProvider.future);

      final bool saved = await container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Ahmad Khalil',
              username: 'ranak',
            ),
          );

      expect(saved, isTrue);

      final DarraProfileSummary updated = container
          .read(profileProvider)
          .requireValue;

      expect(updated.normalizedFullName, 'Rana Ahmad Khalil');
      expect(updated.normalizedUsername, 'ranak');
      expect(updated.initials, 'RK');
    });

    test('rejects invalid request without calling updater', () async {
      int updaterCalls = 0;

      final ProviderContainer container = _container(
        updater: (currentProfile, request) async {
          updaterCalls++;
          return currentProfile;
        },
      );
      addTearDown(container.dispose);

      await container.read(profileProvider.future);

      final bool saved = await container
          .read(editProfileProvider.notifier)
          .save(const EditProfileRequest(fullName: 'R', username: 'x'));

      expect(saved, isFalse);
      expect(updaterCalls, 0);

      final AsyncValue<void> state = container.read(editProfileProvider);
      expect(state.hasError, isTrue);
      expect(
        (state.error! as EditProfileFailure).type,
        EditProfileFailureType.validation,
      );
    });

    test('blocks edit when profile permission is false', () async {
      final ProviderContainer container = _container(
        profile: _profile(
          permissions: const DarraProfilePermissions(
            canEditProfile: false,
            canManageMockCard: true,
            canOpenSettings: true,
          ),
        ),
      );
      addTearDown(container.dispose);

      await container.read(profileProvider.future);

      final bool saved = await container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'ranak',
            ),
          );

      expect(saved, isFalse);

      final EditProfileFailure failure =
          container.read(editProfileProvider).error! as EditProfileFailure;

      expect(failure.type, EditProfileFailureType.forbidden);
      expect(failure.shouldHideProtectedData, isTrue);
    });

    test('preserves username-taken failure from updater', () async {
      final ProviderContainer container = _container(
        updater: (currentProfile, request) async {
          throw EditProfileFailure.usernameTaken();
        },
      );
      addTearDown(container.dispose);

      await container.read(profileProvider.future);

      final bool saved = await container
          .read(editProfileProvider.notifier)
          .save(
            const EditProfileRequest(
              fullName: 'Rana Khalil',
              username: 'existing.user',
            ),
          );

      expect(saved, isFalse);

      final EditProfileFailure failure =
          container.read(editProfileProvider).error! as EditProfileFailure;

      expect(failure.type, EditProfileFailureType.usernameTaken);
    });

    test(
      'authentication failure during save clears protected profile data',
      () async {
        final ProviderContainer container = _container(
          updater: (currentProfile, request) async {
            throw EditProfileFailure.authenticationRequired();
          },
        );
        addTearDown(container.dispose);

        await container.read(profileProvider.future);

        final bool saved = await container
            .read(editProfileProvider.notifier)
            .save(
              const EditProfileRequest(
                fullName: 'Rana Khalil',
                username: 'rana.updated',
              ),
            );

        expect(saved, isFalse);

        final AsyncValue<DarraProfileSummary> profileState = container.read(
          profileProvider,
        );

        expect(profileState.hasError, isTrue);
        expect(profileState.asData, isNull);
        expect(
          (profileState.error! as DarraProfileFailure).type,
          DarraProfileFailureType.authenticationRequired,
        );
      },
    );

    test(
      'forbidden failure during save clears protected profile data',
      () async {
        final ProviderContainer container = _container(
          updater: (currentProfile, request) async {
            throw EditProfileFailure.forbidden();
          },
        );
        addTearDown(container.dispose);

        await container.read(profileProvider.future);

        final bool saved = await container
            .read(editProfileProvider.notifier)
            .save(
              const EditProfileRequest(
                fullName: 'Rana Khalil',
                username: 'rana.updated',
              ),
            );

        expect(saved, isFalse);

        final AsyncValue<DarraProfileSummary> profileState = container.read(
          profileProvider,
        );

        expect(profileState.hasError, isTrue);
        expect(profileState.asData, isNull);
        expect(
          (profileState.error! as DarraProfileFailure).type,
          DarraProfileFailureType.forbidden,
        );
      },
    );

    test(
      'simulation edit seam preserves saved identity across refresh',
      () async {
        final ProfileSimulationStore store = ProfileSimulationStore.seeded();

        final ProviderContainer container = ProviderContainer(
          overrides: [
            profileSimulationStoreProvider.overrideWithValue(store),
            profileLoaderProvider.overrideWithValue(store.load),
          ],
        );

        addTearDown(container.dispose);

        await container.read(profileProvider.future);

        final bool saved = await container
            .read(editProfileProvider.notifier)
            .save(
              const EditProfileRequest(
                fullName: 'Rana K.',
                username: 'rana.updated',
              ),
            );

        expect(saved, isTrue);

        await container.read(profileProvider.notifier).refresh();

        final DarraProfileSummary refreshed = container
            .read(profileProvider)
            .requireValue;

        expect(refreshed.normalizedFullName, 'Rana K.');
        expect(refreshed.normalizedUsername, 'rana.updated');
      },
    );
  });
}

ProviderContainer _container({
  DarraProfileSummary? profile,
  ProfileUpdater? updater,
}) {
  return ProviderContainer(
    overrides: [
      profileLoaderProvider.overrideWithValue(
        () async => profile ?? _profile(),
      ),
      if (updater != null) profileUpdaterProvider.overrideWithValue(updater),
    ],
  );
}

DarraProfileSummary _profile({
  DarraProfilePermissions permissions = const DarraProfilePermissions(
    canEditProfile: true,
    canManageMockCard: true,
    canOpenSettings: true,
  ),
}) {
  return DarraProfileSummary(
    userId: 'user-001',
    fullName: 'Rana Khalil',
    username: 'ranakh',
    jam3eteCount: 3,
    rentalContractsCount: 1,
    walletBalance: 1200,
    currencyCode: 'JOD',
    permissions: permissions,
  );
}
