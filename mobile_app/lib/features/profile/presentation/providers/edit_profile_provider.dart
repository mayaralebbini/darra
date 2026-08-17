import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/edit_profile_models.dart';
import '../../domain/models/profile_models.dart';
import 'profile_provider.dart';

typedef ProfileUpdater =
    Future<DarraProfileSummary> Function(
      DarraProfileSummary currentProfile,
      EditProfileRequest request,
    );

final profileUpdaterProvider = Provider<ProfileUpdater>((ref) {
  final ProfileSimulationStore store = ref.watch(
    profileSimulationStoreProvider,
  );

  return (
    DarraProfileSummary currentProfile,
    EditProfileRequest request,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 420));

    if (!request.isValid) {
      throw EditProfileFailure.validation();
    }

    final DarraProfileSummary updatedProfile = currentProfile.copyWith(
      fullName: request.normalizedFullName,
      username: request.normalizedUsername,
    );

    await store.replace(updatedProfile);
    return updatedProfile;
  };
});

final editProfileProvider =
    NotifierProvider<EditProfileController, AsyncValue<void>>(
      EditProfileController.new,
    );

class EditProfileController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() {
    return const AsyncData<void>(null);
  }

  Future<bool> save(EditProfileRequest request) async {
    if (state.isLoading) {
      return false;
    }

    final AsyncValue<DarraProfileSummary> profileState = ref.read(
      profileProvider,
    );

    final DarraProfileSummary? currentProfile = profileState.asData?.value;

    if (currentProfile == null) {
      state = AsyncError<void>(
        EditProfileFailure.authenticationRequired(),
        StackTrace.current,
      );
      return false;
    }

    if (!currentProfile.permissions.canEditProfile) {
      state = AsyncError<void>(
        EditProfileFailure.forbidden(),
        StackTrace.current,
      );
      return false;
    }

    if (!request.isValid) {
      state = AsyncError<void>(
        EditProfileFailure.validation(),
        StackTrace.current,
      );
      return false;
    }

    state = const AsyncLoading<void>();

    try {
      final ProfileUpdater updater = ref.read(profileUpdaterProvider);

      final DarraProfileSummary updatedProfile = await updater(
        currentProfile,
        request,
      );

      if (!updatedProfile.isConsistent ||
          updatedProfile.normalizedUserId != currentProfile.normalizedUserId) {
        throw EditProfileFailure.server();
      }

      ref
          .read(profileProvider.notifier)
          .setAuthoritativeProfile(updatedProfile);

      state = const AsyncData<void>(null);
      return true;
    } on EditProfileFailure catch (failure, stackTrace) {
      if (failure.shouldHideProtectedData) {
        final DarraProfileFailure profileFailure =
            failure.type == EditProfileFailureType.authenticationRequired
            ? DarraProfileFailure.authenticationRequired()
            : DarraProfileFailure.forbidden();

        ref.read(profileProvider.notifier).setProtectedFailure(profileFailure);
      }

      state = AsyncError<void>(failure, stackTrace);
      return false;
    } catch (error, stackTrace) {
      state = AsyncError<void>(EditProfileFailure.unknown(), stackTrace);
      return false;
    }
  }

  void clearFailure() {
    if (state.hasError) {
      state = const AsyncData<void>(null);
    }
  }
}
