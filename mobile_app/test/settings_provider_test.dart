import 'dart:async';

import 'package:darra_app/features/profile/domain/models/settings_models.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MOB-17 settingsProvider', () {
    test('loads English-only settings', () async {
      final ProviderContainer container = _container(
        loader: () async => _settings(),
      );
      addTearDown(container.dispose);

      final DarraSettingsViewState state = await container.read(
        settingsProvider.future,
      );

      expect(state.settings.languageCode, 'en');
      expect(state.settings.languageDisplayName, 'English');
      expect(state.settings.inAppNotificationsEnabled, isTrue);
    });

    test('rejects a non-English settings response', () async {
      final ProviderContainer container = _container(
        loader: () async => _settings(languageCode: 'ar'),
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(settingsProvider.future),
        throwsA(
          isA<DarraSettingsFailure>().having(
            (DarraSettingsFailure failure) => failure.type,
            'type',
            DarraSettingsFailureType.inconsistentResponse,
          ),
        ),
      );
    });

    test('adopts authoritative notification preference update', () async {
      final ProviderContainer container = _container(
        loader: () async => _settings(),
        updater: (DarraSettingsUpdateRequest request) async {
          return _settings(
            inAppNotificationsEnabled: request.inAppNotificationsEnabled,
          );
        },
      );
      addTearDown(container.dispose);

      await container.read(settingsProvider.future);

      final bool updated = await container
          .read(settingsProvider.notifier)
          .updateInAppNotifications(false);

      expect(updated, isTrue);
      expect(
        container
            .read(settingsProvider)
            .requireValue
            .settings
            .inAppNotificationsEnabled,
        isFalse,
      );
    });

    test('blocks duplicate notification updates while saving', () async {
      final Completer<DarraUserSettings> completer =
          Completer<DarraUserSettings>();
      int updateCalls = 0;

      final ProviderContainer container = _container(
        loader: () async => _settings(),
        updater: (DarraSettingsUpdateRequest request) {
          updateCalls++;
          return completer.future;
        },
      );
      addTearDown(container.dispose);

      await container.read(settingsProvider.future);

      final Future<bool> first = container
          .read(settingsProvider.notifier)
          .updateInAppNotifications(false);

      final bool second = await container
          .read(settingsProvider.notifier)
          .updateInAppNotifications(false);

      expect(second, isFalse);
      expect(updateCalls, 1);

      completer.complete(_settings(inAppNotificationsEnabled: false));

      expect(await first, isTrue);
    });

    test(
      'permission denial blocks the update before calling backend',
      () async {
        int updateCalls = 0;

        final ProviderContainer container = _container(
          loader: () async => _settings(canUpdateNotificationPreference: false),
          updater: (DarraSettingsUpdateRequest request) async {
            updateCalls++;
            return _settings(
              inAppNotificationsEnabled: request.inAppNotificationsEnabled,
            );
          },
        );
        addTearDown(container.dispose);

        await container.read(settingsProvider.future);

        final bool updated = await container
            .read(settingsProvider.notifier)
            .updateInAppNotifications(false);

        expect(updated, isFalse);
        expect(updateCalls, 0);
        expect(
          container
              .read(settingsProvider)
              .requireValue
              .settings
              .inAppNotificationsEnabled,
          isTrue,
        );
      },
    );

    test('network update failure rolls back to previous value', () async {
      final ProviderContainer container = _container(
        loader: () async => _settings(),
        updater: (DarraSettingsUpdateRequest request) async {
          throw DarraSettingsFailure.network();
        },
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
      expect(state.isSavingNotificationPreference, isFalse);
      expect(state.actionFailure?.type, DarraSettingsFailureType.network);
    });

    test(
      'authentication failure during update hides protected settings',
      () async {
        final ProviderContainer container = _container(
          loader: () async => _settings(),
          updater: (DarraSettingsUpdateRequest request) async {
            throw DarraSettingsFailure.authenticationRequired();
          },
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
          DarraSettingsFailureType.authenticationRequired,
        );
      },
    );

    test('refresh adopts the latest authoritative settings value', () async {
      bool authoritativeValue = true;

      final ProviderContainer container = _container(
        loader: () async {
          return _settings(inAppNotificationsEnabled: authoritativeValue);
        },
        updater: (DarraSettingsUpdateRequest request) async {
          authoritativeValue = request.inAppNotificationsEnabled;

          return _settings(inAppNotificationsEnabled: authoritativeValue);
        },
      );

      addTearDown(container.dispose);

      await container.read(settingsProvider.future);

      expect(
        container
            .read(settingsProvider)
            .requireValue
            .settings
            .inAppNotificationsEnabled,
        isTrue,
      );

      expect(
        await container
            .read(settingsProvider.notifier)
            .updateInAppNotifications(false),
        isTrue,
      );

      await container.read(settingsProvider.notifier).refresh();

      expect(
        container
            .read(settingsProvider)
            .requireValue
            .settings
            .inAppNotificationsEnabled,
        isFalse,
      );
    });
  });
}

ProviderContainer _container({
  SettingsLoader? loader,
  SettingsUpdater? updater,
}) {
  return ProviderContainer(
    overrides: [
      if (loader != null) settingsLoaderProvider.overrideWithValue(loader),
      if (updater != null) settingsUpdaterProvider.overrideWithValue(updater),
    ],
  );
}

DarraUserSettings _settings({
  String languageCode = 'en',
  bool inAppNotificationsEnabled = true,
  bool canUpdateNotificationPreference = true,
}) {
  return DarraUserSettings(
    languageCode: languageCode,
    inAppNotificationsEnabled: inAppNotificationsEnabled,
    permissions: DarraSettingsPermissions(
      canUpdateNotificationPreference: canUpdateNotificationPreference,
    ),
  );
}
