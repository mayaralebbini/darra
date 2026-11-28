import 'dart:convert';
import 'dart:io';

import 'package:darra_app/app.dart';
import 'package:darra_app/core/localization/app_locale_provider.dart';
import 'package:darra_app/core/localization/app_locale_scope.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/core/storage/secure_storage_provider.dart';
import 'package:darra_app/core/storage/secure_storage_service.dart';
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
  tearDown(() {
    // L10n.current is process-wide; keep later tests in English.
    L10n.update(lookupAppLocalizations(L10n.english));
  });

  group('ARB translation files', () {
    final Map<String, dynamic> english = _readArb('lib/l10n/app_en.arb');
    final Map<String, dynamic> arabic = _readArb('lib/l10n/app_ar.arb');

    Set<String> messageKeys(Map<String, dynamic> arb) {
      return arb.keys.where((String key) => !key.startsWith('@')).toSet();
    }

    test('English and Arabic contain exactly the same keys', () {
      expect(messageKeys(arabic), messageKeys(english));
      expect(english['@@locale'], 'en');
      expect(arabic['@@locale'], 'ar');
    });

    test(
      'every Arabic message is non-empty and uses the same placeholders',
      () {
        for (final String key in messageKeys(english)) {
          final String arabicMessage = arabic[key] as String;
          final Object? metadata = english['@$key'];
          final Map<String, dynamic> placeholders =
              metadata is Map<String, dynamic> &&
                  metadata['placeholders'] is Map<String, dynamic>
              ? metadata['placeholders'] as Map<String, dynamic>
              : const <String, dynamic>{};

          expect(arabicMessage.trim(), isNotEmpty, reason: key);

          for (final String name in placeholders.keys) {
            expect(
              arabicMessage,
              matches(RegExp('\\{$name[,}]')),
              reason: '$key must use placeholder {$name}',
            );
          }
        }
      },
    );

    test('approved product terminology is translated', () {
      final AppLocalizations ar = lookupAppLocalizations(L10n.arabic);
      final AppLocalizations en = lookupAppLocalizations(L10n.english);

      expect(ar.home, 'الرئيسية');
      expect(ar.wallet, 'المحفظة');
      expect(ar.notifications, 'الإشعارات');
      expect(ar.profile, 'الملف الشخصي');
      expect(ar.settings, 'الإعدادات');
      expect(ar.settingsLanguage, 'اللغة');
      expect(ar.createJam3ete, 'إنشاء جمعية');
      expect(ar.jam3eteDetails, 'تفاصيل الجمعية');
      expect(ar.monthlyContribution, 'المساهمة الشهرية');
      expect(ar.receivingSchedule, 'جدول الاستلام');
      expect(ar.transactionDetails, 'تفاصيل المعاملة');
      expect(ar.login, 'تسجيل الدخول');
      expect(ar.logout, 'تسجيل الخروج');
      expect(ar.cancel, 'إلغاء');
      expect(ar.retry, 'إعادة المحاولة');
      expect(ar.continueAction, 'متابعة');

      expect(en.home, 'Home');
      expect(en.settingsLanguage, 'Language');
      expect(en.login, 'Log In');
    });

    test('plurals and currency format correctly in both languages', () {
      final AppLocalizations ar = lookupAppLocalizations(L10n.arabic);
      final AppLocalizations en = lookupAppLocalizations(L10n.english);

      expect(en.sharesCount(1), '1 Share');
      expect(en.sharesCount(4), '4 Shares');
      expect(ar.sharesCount(1), 'حصة واحدة');
      expect(ar.sharesCount(2), 'حصتان');
      expect(ar.sharesCount(5), contains('حصص'));

      expect(en.amountJod('120.00'), '120.00 JOD');
      expect(en.jodAmount('120.00'), 'JOD 120.00');
      expect(ar.amountJod('120.00'), contains('120.00'));
      expect(ar.amountJod('120.00'), contains('د.أ'));
    });
  });

  group('Locale resolution', () {
    test('follows Arabic or English device languages, else English', () {
      expect(
        L10n.resolveDeviceLocales(const <Locale>[Locale('ar', 'JO')]),
        L10n.arabic,
      );
      expect(
        L10n.resolveDeviceLocales(const <Locale>[Locale('en', 'US')]),
        L10n.english,
      );
      expect(
        L10n.resolveDeviceLocales(const <Locale>[Locale('fr'), Locale('ar')]),
        L10n.arabic,
      );
      expect(
        L10n.resolveDeviceLocales(const <Locale>[Locale('fr'), Locale('de')]),
        L10n.english,
      );
      expect(L10n.resolveDeviceLocales(null), L10n.english);
    });

    test('LTR isolation only applies to the Arabic interface', () {
      expect(L10n.isolateLtr('@maya'), '@maya');

      L10n.update(lookupAppLocalizations(L10n.arabic));

      expect(L10n.isolateLtr('@maya'), '\u2066@maya\u2069');
      expect(L10n.isolateLtr(''), '');
    });
  });

  group('Language preference persistence', () {
    test('selected language is stored locally and restored', () async {
      final _MemorySecureStorage storage = _MemorySecureStorage();
      final ProviderContainer container = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      expect(container.read(appLocaleProvider), isNull);

      await container
          .read(appLocaleProvider.notifier)
          .setLocale(const Locale('ar', 'JO'));

      expect(container.read(appLocaleProvider), L10n.arabic);
      expect(storage.values[appLocaleStorageKey], 'ar');
      expect(await loadSavedAppLocale(storage), L10n.arabic);

      await container.read(appLocaleProvider.notifier).setLocale(L10n.english);

      expect(container.read(appLocaleProvider), L10n.english);
      expect(await loadSavedAppLocale(storage), L10n.english);
    });

    test('unsupported or unreadable values mean no preference', () async {
      final _MemorySecureStorage storage = _MemorySecureStorage()
        ..values[appLocaleStorageKey] = 'fr';

      expect(await loadSavedAppLocale(storage), isNull);
      expect(await loadSavedAppLocale(_FailingSecureStorage()), isNull);
    });

    test('the saved preference becomes the initial locale', () {
      final ProviderContainer container = ProviderContainer(
        overrides: [initialAppLocaleProvider.overrideWithValue(L10n.arabic)],
      );
      addTearDown(container.dispose);

      expect(container.read(appLocaleProvider), L10n.arabic);
    });
  });

  group('Localized app', () {
    testWidgets('a saved Arabic preference starts the app in Arabic RTL', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authSessionStorageProvider.overrideWithValue(
              _EmptyAuthSessionStorage(),
            ),
            initialAppLocaleProvider.overrideWithValue(L10n.arabic),
          ],
          child: const DarraApp(),
        ),
      );

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 1200));
      await tester.pump();

      expect(find.text('مرحبًا بعودتك'), findsOneWidget);
      expect(find.text('Welcome back'), findsNothing);

      final BuildContext context = tester.element(find.text('مرحبًا بعودتك'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(L10n.current.localeName, 'ar');
    });

    testWidgets(
      'Settings switches the language immediately, keeps the route and persists it',
      (WidgetTester tester) async {
        final _MemorySecureStorage storage = _MemorySecureStorage();
        final GoRouter router = GoRouter(
          initialLocation: AppRoutes.profileSettings,
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.profileSettings,
              builder: (BuildContext context, GoRouterState state) {
                return const Scaffold(body: SettingsScreen());
              },
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              secureStorageProvider.overrideWithValue(storage),
              authSessionStorageProvider.overrideWithValue(
                _EmptyAuthSessionStorage(),
              ),
              settingsLoaderProvider.overrideWithValue(() async {
                return const DarraUserSettings(
                  languageCode: 'en',
                  inAppNotificationsEnabled: true,
                  permissions: DarraSettingsPermissions(
                    canUpdateNotificationPreference: true,
                  ),
                );
              }),
            ],
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? child) {
                return MaterialApp.router(
                  locale: ref.watch(appLocaleProvider) ?? L10n.english,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  builder: (BuildContext context, Widget? child) {
                    return AppLocaleScope(child: child!);
                  },
                  routerConfig: router,
                );
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Language'), findsOneWidget);
        expect(find.text('Preferences'.toUpperCase()), findsOneWidget);

        await tester.tap(find.byKey(const Key('settings-language-tile')));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('settings-language-sheet')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('settings-language-option-ar')));
        await tester.pumpAndSettle();

        // Same screen, now Arabic and right-to-left.
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('اللغة'), findsOneWidget);
        expect(find.text('العربية'), findsOneWidget);
        expect(find.text('الإشعارات داخل التطبيق'), findsOneWidget);
        expect(find.text('Language'), findsNothing);
        expect(
          Directionality.of(tester.element(find.byType(SettingsScreen))),
          TextDirection.rtl,
        );
        expect(storage.values[appLocaleStorageKey], 'ar');

        await tester.tap(find.byKey(const Key('settings-language-tile')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('settings-language-option-en')));
        await tester.pumpAndSettle();

        expect(find.text('Language'), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.byType(SettingsScreen))),
          TextDirection.ltr,
        );
        expect(storage.values[appLocaleStorageKey], 'en');
      },
    );
  });
}

Map<String, dynamic> _readArb(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    values.clear();
  }
}

class _FailingSecureStorage implements SecureStorageService {
  @override
  Future<String?> read(String key) => Future<String?>.error(Exception('read'));

  @override
  Future<void> write({required String key, required String value}) async {}

  @override
  Future<void> delete(String key) async {}

  @override
  Future<void> deleteAll() async {}
}

class _EmptyAuthSessionStorage implements AuthSessionStorage {
  @override
  Future<PersistedAuthSession?> readSession() async => null;

  @override
  Future<void> writeSession(PersistedAuthSession session) async {}

  @override
  Future<void> clearSession() async {}
}
