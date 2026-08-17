import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/settings_models.dart';

typedef SettingsLoader = Future<DarraUserSettings> Function();
typedef SettingsUpdater =
    Future<DarraUserSettings> Function(DarraSettingsUpdateRequest request);

final settingsSimulationStoreProvider = Provider<SettingsSimulationStore>((
  ref,
) {
  return SettingsSimulationStore.seeded();
});

final settingsLoaderProvider = Provider<SettingsLoader>((ref) {
  final SettingsSimulationStore store = ref.watch(
    settingsSimulationStoreProvider,
  );

  return store.load;
});

final settingsUpdaterProvider = Provider<SettingsUpdater>((ref) {
  final SettingsSimulationStore store = ref.watch(
    settingsSimulationStoreProvider,
  );

  return store.update;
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
      final DarraUserSettings authoritative = await ref.read(
        settingsUpdaterProvider,
      )(DarraSettingsUpdateRequest(inAppNotificationsEnabled: enabled));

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

class SettingsSimulationStore {
  SettingsSimulationStore._(this._settings);

  factory SettingsSimulationStore.seeded() {
    return SettingsSimulationStore._(
      const DarraUserSettings(
        languageCode: 'en',
        inAppNotificationsEnabled: true,
        permissions: DarraSettingsPermissions(
          canUpdateNotificationPreference: true,
        ),
      ),
    );
  }

  DarraUserSettings _settings;

  Future<DarraUserSettings> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return _settings;
  }

  Future<DarraUserSettings> update(DarraSettingsUpdateRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 340));

    if (!_settings.permissions.canUpdateNotificationPreference) {
      throw DarraSettingsFailure.forbidden();
    }

    _settings = _settings.copyWith(
      inAppNotificationsEnabled: request.inAppNotificationsEnabled,
    );

    return _settings;
  }
}
