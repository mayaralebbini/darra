import 'package:darra_app/core/network/api_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_repository.dart';
import '../../domain/models/settings_models.dart';
import 'settings_repository_provider.dart';

typedef SettingsLoader = Future<DarraUserSettings> Function();
typedef SettingsUpdater =
    Future<DarraUserSettings> Function(DarraSettingsUpdateRequest request);

final settingsLoaderProvider = Provider<SettingsLoader>((ref) {
  final SettingsRepository repository = ref.watch(settingsRepositoryProvider);

  return () async {
    try {
      return await repository.getMySettings();
    } on ApiFailure catch (failure) {
      throw _mapSettingsLoadFailure(failure);
    }
  };
});

final settingsUpdaterProvider = Provider<SettingsUpdater>((ref) {
  final SettingsRepository repository = ref.watch(settingsRepositoryProvider);

  return (DarraSettingsUpdateRequest request) async {
    try {
      return await repository.updateMySettings(request);
    } on ApiFailure catch (failure) {
      throw _mapSettingsUpdateFailure(failure);
    }
  };
});

final settingsProvider =
    AsyncNotifierProvider<SettingsController, DarraSettingsViewState>(
      SettingsController.new,
      retry: (int retryCount, Object error) => null,
    );

class SettingsController extends AsyncNotifier<DarraSettingsViewState> {
  @override
  Future<DarraSettingsViewState> build() async {
    return DarraSettingsViewState(settings: await _loadSettings());
  }

  Future<void> refresh() async {
    state = const AsyncLoading<DarraSettingsViewState>();

    try {
      state = AsyncData<DarraSettingsViewState>(
        DarraSettingsViewState(settings: await _loadSettings()),
      );
    } catch (error, stackTrace) {
      state = AsyncError<DarraSettingsViewState>(error, stackTrace);
    }
  }

  Future<bool> updateInAppNotifications(bool enabled) async {
    final DarraSettingsViewState? current = state.asData?.value;

    if (current == null ||
        current.isSavingNotificationPreference ||
        !current.settings.permissions.canUpdateNotificationPreference ||
        current.settings.inAppNotificationsEnabled == enabled) {
      return false;
    }

    state = AsyncData<DarraSettingsViewState>(
      current.copyWith(
        isSavingNotificationPreference: true,
        clearActionFailure: true,
      ),
    );

    try {
      final SettingsUpdater updater = ref.read(settingsUpdaterProvider);

      final DarraUserSettings authoritative = await updater(
        DarraSettingsUpdateRequest(inAppNotificationsEnabled: enabled),
      );

      _validateSettings(authoritative);

      state = AsyncData<DarraSettingsViewState>(
        DarraSettingsViewState(settings: authoritative),
      );

      return true;
    } on DarraSettingsFailure catch (failure, stackTrace) {
      if (failure.shouldHideProtectedData) {
        state = AsyncError<DarraSettingsViewState>(failure, stackTrace);
        return false;
      }

      state = AsyncData<DarraSettingsViewState>(
        current.copyWith(
          isSavingNotificationPreference: false,
          actionFailure: failure,
        ),
      );

      return false;
    } catch (_) {
      state = AsyncData<DarraSettingsViewState>(
        current.copyWith(
          isSavingNotificationPreference: false,
          actionFailure: DarraSettingsFailure.unknown(),
        ),
      );

      return false;
    }
  }

  void clearActionFailure() {
    final DarraSettingsViewState? current = state.asData?.value;

    if (current == null || current.actionFailure == null) {
      return;
    }

    state = AsyncData<DarraSettingsViewState>(
      current.copyWith(clearActionFailure: true),
    );
  }

  Future<DarraUserSettings> _loadSettings() async {
    final SettingsLoader loader = ref.read(settingsLoaderProvider);

    try {
      final DarraUserSettings settings = await loader();
      _validateSettings(settings);
      return settings;
    } on DarraSettingsFailure {
      rethrow;
    } catch (_) {
      throw DarraSettingsFailure.unknown();
    }
  }

  void _validateSettings(DarraUserSettings settings) {
    if (!settings.isConsistent) {
      throw DarraSettingsFailure.inconsistentResponse();
    }
  }
}

DarraSettingsFailure _mapSettingsLoadFailure(ApiFailure failure) {
  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      DarraSettingsFailure.authenticationRequired(),

    ApiFailureType.forbidden => DarraSettingsFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => DarraSettingsFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.notFound ||
    ApiFailureType.server => DarraSettingsFailure.unavailable(),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => DarraSettingsFailure.inconsistentResponse(),

    _ => DarraSettingsFailure.unknown(),
  };
}

DarraSettingsFailure _mapSettingsUpdateFailure(ApiFailure failure) {
  return switch (failure.type) {
    ApiFailureType.authenticationRequired =>
      DarraSettingsFailure.authenticationRequired(),

    ApiFailureType.forbidden => DarraSettingsFailure.forbidden(),

    ApiFailureType.network ||
    ApiFailureType.timeout => DarraSettingsFailure.network(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited ||
    ApiFailureType.notFound => DarraSettingsFailure.unavailable(),

    ApiFailureType.server => DarraSettingsFailure.server(),

    ApiFailureType.validation ||
    ApiFailureType.conflict ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => DarraSettingsFailure.inconsistentResponse(),

    _ => DarraSettingsFailure.unknown(),
  };
}
