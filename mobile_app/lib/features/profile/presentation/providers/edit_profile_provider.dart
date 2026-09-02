import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/profile_repository.dart';
import '../../domain/models/edit_profile_models.dart';
import '../../domain/models/profile_models.dart';
import 'profile_provider.dart';
import 'profile_repository_provider.dart';

typedef ProfileUpdater =
    Future<DarraProfileSummary> Function(
      DarraProfileSummary currentProfile,
      EditProfileRequest request,
    );

final profileUpdaterProvider = Provider<ProfileUpdater>((ref) {
  final ProfileRepository repository = ref.watch(profileRepositoryProvider);

  return (
    DarraProfileSummary currentProfile,
    EditProfileRequest request,
  ) async {
    if (!request.isValid) {
      throw EditProfileFailure.validation();
    }

    final authSessionController = ref.read(authSessionProvider.notifier);

    final currentSession = authSessionController.currentSession;

    if (currentSession == null ||
        currentSession.user.id.trim() != currentProfile.normalizedUserId) {
      throw EditProfileFailure.authenticationRequired();
    }

    late DarraProfileSummary updatedProfile;

    try {
      updatedProfile = await repository.updateMyProfile(
        fullName: request.normalizedFullName,
        username: request.normalizedUsername,
      );
    } on ApiFailure catch (failure) {
      throw _mapEditProfileFailure(failure);
    }

    if (!updatedProfile.isConsistent ||
        updatedProfile.normalizedUserId != currentProfile.normalizedUserId) {
      throw EditProfileFailure.server();
    }

    final bool sessionSynchronized = await authSessionController
        .synchronizeProfileIdentity(
          userId: updatedProfile.normalizedUserId,
          fullName: updatedProfile.normalizedFullName,
          username: updatedProfile.normalizedUsername,
        );

    if (!sessionSynchronized) {
      throw EditProfileFailure.authenticationRequired();
    }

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
    } catch (_, stackTrace) {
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

EditProfileFailure _mapEditProfileFailure(ApiFailure failure) {
  if (failure.type == ApiFailureType.conflict &&
      failure.code == 'USERNAME_TAKEN') {
    return EditProfileFailure.usernameTaken();
  }

  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      EditProfileFailure.authenticationRequired(),

    ApiFailureType.forbidden => EditProfileFailure.forbidden(),

    ApiFailureType.validation => EditProfileFailure.validation(),

    ApiFailureType.network ||
    ApiFailureType.timeout => EditProfileFailure.network(),

    ApiFailureType.server ||
    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => EditProfileFailure.server(),

    _ => EditProfileFailure.unknown(),
  };
}
