import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/profile/data/settings_repository.dart';
import 'package:darra_app/features/profile/domain/models/settings_models.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-17 backend settings provider', () {
    test('loads and updates through the repository boundary', () async {
      final _FakeSettingsRepository repository = _FakeSettingsRepository();

      final ProviderContainer container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      addTearDown(container.dispose);

      final DarraSettingsViewState initial = await container.read(
        settingsProvider.future,
      );

      expect(initial.settings.inAppNotificationsEnabled, isTrue);

      expect(repository.readCalls, 1);

      final bool updated = await container
          .read(settingsProvider.notifier)
          .updateInAppNotifications(false);

      expect(updated, isTrue);
      expect(repository.updateCalls, 1);

      expect(
        container
            .read(settingsProvider)
            .requireValue
            .settings
            .inAppNotificationsEnabled,
        isFalse,
      );

      await container.read(settingsProvider.notifier).refresh();

      expect(repository.readCalls, 2);

      expect(
        container
            .read(settingsProvider)
            .requireValue
            .settings
            .inAppNotificationsEnabled,
        isFalse,
      );
    });

    test(
      'maps authenticated read failure and hides protected settings',
      () async {
        final _FakeSettingsRepository repository = _FakeSettingsRepository(
          readFailure: const ApiFailure(
            type: ApiFailureType.authenticationRequired,
            statusCode: 401,
            code: 'AUTHENTICATION_REQUIRED',
            message: 'Authentication required.',
          ),
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        );

        addTearDown(container.dispose);

        await expectLater(
          container.read(settingsProvider.future),
          throwsA(
            isA<DarraSettingsFailure>().having(
              (DarraSettingsFailure failure) => failure.type,
              'type',
              DarraSettingsFailureType.authenticationRequired,
            ),
          ),
        );
      },
    );

    test('maps settings unavailable read failure', () async {
      final _FakeSettingsRepository repository = _FakeSettingsRepository(
        readFailure: const ApiFailure(
          type: ApiFailureType.unavailable,
          statusCode: 503,
          code: 'SETTINGS_UNAVAILABLE',
          message: 'Settings temporarily unavailable.',
        ),
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      addTearDown(container.dispose);

      await expectLater(
        container.read(settingsProvider.future),
        throwsA(
          isA<DarraSettingsFailure>().having(
            (DarraSettingsFailure failure) => failure.type,
            'type',
            DarraSettingsFailureType.unavailable,
          ),
        ),
      );
    });

    test(
      'maps network update failure and preserves authoritative value',
      () async {
        final _FakeSettingsRepository repository = _FakeSettingsRepository(
          updateFailure: const ApiFailure(
            type: ApiFailureType.network,
            code: 'NETWORK_UNAVAILABLE',
            message: 'Synthetic network failure.',
          ),
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
        );

        addTearDown(container.dispose);

        await container.read(settingsProvider.future);

        final bool updated = await container
            .read(settingsProvider.notifier)
            .updateInAppNotifications(false);

        expect(updated, isFalse);

        final DarraSettingsViewState state = container
            .read(settingsProvider)
            .requireValue;

        expect(state.settings.inAppNotificationsEnabled, isTrue);

        expect(state.actionFailure?.type, DarraSettingsFailureType.network);
      },
    );

    test('maps forbidden mutation and hides protected settings', () async {
      final _FakeSettingsRepository repository = _FakeSettingsRepository(
        updateFailure: const ApiFailure(
          type: ApiFailureType.forbidden,
          statusCode: 403,
          code: 'SETTINGS_UPDATE_FORBIDDEN',
          message: 'Preference update forbidden.',
        ),
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      addTearDown(container.dispose);

      await container.read(settingsProvider.future);

      final bool updated = await container
          .read(settingsProvider.notifier)
          .updateInAppNotifications(false);

      expect(updated, isFalse);

      final AsyncValue<DarraSettingsViewState> state = container.read(
        settingsProvider,
      );

      expect(state.hasError, isTrue);
      expect(state.asData, isNull);

      expect(
        (state.error! as DarraSettingsFailure).type,
        DarraSettingsFailureType.forbidden,
      );
    });
  });
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository({this.readFailure, this.updateFailure});

  final ApiFailure? readFailure;
  final ApiFailure? updateFailure;

  bool _enabled = true;

  int readCalls = 0;
  int updateCalls = 0;

  @override
  Future<DarraUserSettings> getMySettings() async {
    readCalls++;

    final ApiFailure? failure = readFailure;

    if (failure != null) {
      throw failure;
    }

    return _settings(_enabled);
  }

  @override
  Future<DarraUserSettings> updateMySettings(
    DarraSettingsUpdateRequest request,
  ) async {
    updateCalls++;

    final ApiFailure? failure = updateFailure;

    if (failure != null) {
      throw failure;
    }

    _enabled = request.inAppNotificationsEnabled;

    return _settings(_enabled);
  }
}

DarraUserSettings _settings(bool enabled) {
  return DarraUserSettings(
    languageCode: 'en',
    inAppNotificationsEnabled: enabled,
    permissions: const DarraSettingsPermissions(
      canUpdateNotificationPreference: true,
    ),
  );
}
