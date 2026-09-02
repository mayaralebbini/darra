import 'package:darra_app/core/network/api_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/profile_repository.dart';
import '../../domain/models/profile_models.dart';
import 'profile_repository_provider.dart';

typedef ProfileLoader = Future<DarraProfileSummary> Function();

final profileSimulationStoreProvider = Provider<ProfileSimulationStore>((ref) {
  return ProfileSimulationStore.seeded();
});

final profileLoaderProvider = Provider<ProfileLoader>((ref) {
  final ProfileRepository repository = ref.watch(profileRepositoryProvider);

  return () async {
    try {
      return await repository.getMyProfile();
    } on ApiFailure catch (failure) {
      throw _mapProfileFailure(failure);
    }
  };
});

final profileProvider =
    AsyncNotifierProvider<ProfileController, DarraProfileSummary>(
      ProfileController.new,
      retry: (int retryCount, Object error) => null,
    );

class ProfileController extends AsyncNotifier<DarraProfileSummary> {
  @override
  Future<DarraProfileSummary> build() async {
    return _load();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<DarraProfileSummary>();

    try {
      state = AsyncData<DarraProfileSummary>(await _load());
    } catch (error, stackTrace) {
      state = AsyncError<DarraProfileSummary>(error, stackTrace);
    }
  }

  void setAuthoritativeProfile(DarraProfileSummary profile) {
    if (!profile.isConsistent) {
      state = AsyncError<DarraProfileSummary>(
        DarraProfileFailure.inconsistentResponse(),
        StackTrace.current,
      );
      return;
    }

    state = AsyncData<DarraProfileSummary>(profile);
  }

  void setProtectedFailure(DarraProfileFailure failure) {
    if (!failure.shouldHideProtectedData) {
      return;
    }

    state = AsyncError<DarraProfileSummary>(failure, StackTrace.current);
  }

  Future<DarraProfileSummary> _load() async {
    final ProfileLoader loader = ref.read(profileLoaderProvider);

    try {
      final DarraProfileSummary profile = await loader();

      if (!profile.isConsistent) {
        throw DarraProfileFailure.inconsistentResponse();
      }

      return profile;
    } on DarraProfileFailure {
      rethrow;
    } catch (_) {
      throw DarraProfileFailure.unknown();
    }
  }
}

DarraProfileFailure _mapProfileFailure(ApiFailure failure) {
  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      DarraProfileFailure.authenticationRequired(),

    ApiFailureType.forbidden => DarraProfileFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => DarraProfileFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.notFound => DarraProfileFailure.unavailable(),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => DarraProfileFailure.inconsistentResponse(),

    ApiFailureType.server => DarraProfileFailure.server(),

    _ => DarraProfileFailure.unknown(),
  };
}

class ProfileSimulationStore {
  ProfileSimulationStore._(this._profile);

  factory ProfileSimulationStore.seeded() {
    return ProfileSimulationStore._(
      const DarraProfileSummary(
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
      ),
    );
  }

  DarraProfileSummary _profile;

  Future<DarraProfileSummary> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 260));

    return _profile;
  }

  Future<void> replace(DarraProfileSummary profile) async {
    _profile = profile;
  }
}
