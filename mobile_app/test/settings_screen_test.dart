import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/profile/domain/models/settings_models.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_provider.dart';
import 'package:darra_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-17 Settings screen', () {
    testWidgets('renders approved settings only', (WidgetTester tester) async {
      await _pumpSettings(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('In-app Notifications'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Terms and Conditions'), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      expect(find.text('Change Password'), findsNothing);
      expect(find.text('Email Alerts'), findsNothing);
      expect(find.text('Push Notifications'), findsNothing);
      expect(find.text('AR'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('notification preference updates and confirms success', (
      WidgetTester tester,
    ) async {
      await _pumpSettings(
        tester,
        updater: (DarraSettingsUpdateRequest request) async {
          return _settings(
            inAppNotificationsEnabled: request.inAppNotificationsEnabled,
          );
        },
      );

      final Switch notificationSwitch = tester.widget<Switch>(
        find.byKey(const Key('settings-notifications-switch')),
      );
      expect(notificationSwitch.value, isTrue);

      await tester.tap(find.byKey(const Key('settings-notifications-switch')));
      await tester.pump();
      await tester.pumpAndSettle();

      final Switch updatedSwitch = tester.widget<Switch>(
        find.byKey(const Key('settings-notifications-switch')),
      );

      expect(updatedSwitch.value, isFalse);
      expect(find.text('Notification preference updated.'), findsOneWidget);
    });

    testWidgets('permission-disabled preference cannot be changed', (
      WidgetTester tester,
    ) async {
      int updateCalls = 0;

      await _pumpSettings(
        tester,
        settings: _settings(canUpdateNotificationPreference: false),
        updater: (DarraSettingsUpdateRequest request) async {
          updateCalls++;
          return _settings(
            inAppNotificationsEnabled: request.inAppNotificationsEnabled,
          );
        },
      );

      final Switch notificationSwitch = tester.widget<Switch>(
        find.byKey(const Key('settings-notifications-switch')),
      );

      expect(notificationSwitch.onChanged, isNull);
      expect(
        find.text('This preference is managed by your account permissions.'),
        findsOneWidget,
      );
      expect(updateCalls, 0);
    });

    testWidgets('failed update restores authoritative previous value', (
      WidgetTester tester,
    ) async {
      await _pumpSettings(
        tester,
        updater: (DarraSettingsUpdateRequest request) async {
          throw DarraSettingsFailure.network();
        },
      );

      await tester.tap(find.byKey(const Key('settings-notifications-switch')));
      await tester.pump();
      await tester.pumpAndSettle();

      final Switch notificationSwitch = tester.widget<Switch>(
        find.byKey(const Key('settings-notifications-switch')),
      );

      expect(notificationSwitch.value, isTrue);
      expect(
        find.textContaining('Check your connection and try again'),
        findsOneWidget,
      );
    });

    testWidgets('authentication failure hides protected settings', (
      WidgetTester tester,
    ) async {
      await _pumpSettings(
        tester,
        failure: DarraSettingsFailure.authenticationRequired(),
      );

      expect(find.text('Session Required'), findsOneWidget);
      expect(find.byKey(const Key('settings-content')), findsNothing);
      expect(find.text('In-app Notifications'), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('Terms opens MOB-06 using settings read-only source', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpSettings(tester);

      await tester.tap(find.byKey(const Key('settings-terms-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.terms);
      expect(router.state.uri.queryParameters['source'], 'settings');
      expect(router.state.uri.queryParameters['section'], 'terms');
      expect(find.text('Terms Destination'), findsOneWidget);
    });

    testWidgets('logout cancel keeps user on Settings', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpSettings(tester);

      await _ensureVisibleAndTap(
        tester,
        find.byKey(const Key('settings-logout-button')),
      );

      expect(find.text('Log out of DARRA?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileSettings);
    });

    testWidgets('confirmed logout returns to Login', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpSettings(tester);

      await _ensureVisibleAndTap(
        tester,
        find.byKey(const Key('settings-logout-button')),
      );

      final Finder confirmLogoutButton = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Log Out'),
      );

      expect(confirmLogoutButton, findsOneWidget);

      await tester.tap(confirmLogoutButton);
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.login);
      expect(find.text('Login Destination'), findsOneWidget);
    });

    testWidgets('retryable load failure recovers', (WidgetTester tester) async {
      int loadCalls = 0;

      await _pumpSettings(
        tester,
        loader: () async {
          loadCalls++;

          if (loadCalls == 1) {
            throw DarraSettingsFailure.network();
          }

          return _settings();
        },
      );

      expect(find.text('Settings Unavailable'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('In-app Notifications'), findsOneWidget);
      expect(loadCalls, 2);
    });
  });
}

Future<void> _ensureVisibleAndTap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<GoRouter> _pumpSettings(
  WidgetTester tester, {
  DarraUserSettings? settings,
  DarraSettingsFailure? failure,
  SettingsLoader? loader,
  SettingsUpdater? updater,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.profileSettings,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.profileSettings,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: SettingsScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Profile Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Terms Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Login Destination'));
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authSessionStorageProvider.overrideWithValue(_TestAuthSessionStorage()),
        settingsLoaderProvider.overrideWithValue(
          loader ??
              () async {
                if (failure != null) {
                  throw failure;
                }

                return settings ?? _settings();
              },
        ),
        if (updater != null) settingsUpdaterProvider.overrideWithValue(updater),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();

  return router;
}

DarraUserSettings _settings({
  bool inAppNotificationsEnabled = true,
  bool canUpdateNotificationPreference = true,
}) {
  return DarraUserSettings(
    languageCode: 'en',
    inAppNotificationsEnabled: inAppNotificationsEnabled,
    permissions: DarraSettingsPermissions(
      canUpdateNotificationPreference: canUpdateNotificationPreference,
    ),
  );
}

class _TestAuthSessionStorage implements AuthSessionStorage {
  @override
  Future<PersistedAuthSession?> readSession() async {
    return null;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {}

  @override
  Future<void> clearSession() async {}
}
