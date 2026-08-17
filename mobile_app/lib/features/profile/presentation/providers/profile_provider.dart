import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/profile_models.dart';

typedef ProfileLoader = Future<DarraProfileSummary> Function();

final profileLoaderProvider = Provider<ProfileLoader>((ref) {
  return _loadMockProfile;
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

Future<DarraProfileSummary> _loadMockProfile() async {
  await Future<void>.delayed(const Duration(milliseconds: 260));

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
