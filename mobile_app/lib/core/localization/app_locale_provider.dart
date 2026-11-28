import 'dart:async';

import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/storage/secure_storage_provider.dart';
import 'package:darra_app/core/storage/secure_storage_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local-only storage key for the user's selected application language.
const String appLocaleStorageKey = 'darra.preferences.app_locale';

/// The persisted language preference loaded before the first frame.
///
/// `null` means the user has not chosen a language yet, so the app follows
/// the device language (Arabic or English) and falls back to English.
final Provider<Locale?> initialAppLocaleProvider = Provider<Locale?>(
  (Ref ref) => null,
);

final NotifierProvider<AppLocaleController, Locale?> appLocaleProvider =
    NotifierProvider<AppLocaleController, Locale?>(AppLocaleController.new);

class AppLocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    return ref.read(initialAppLocaleProvider);
  }

  /// Applies [locale] immediately and persists it locally. No backend call is
  /// made and the authentication session is untouched.
  Future<void> setLocale(Locale locale) async {
    final Locale? supported = L10n.fromLanguageCode(locale.languageCode);

    if (supported == null) {
      return;
    }

    state = supported;

    try {
      await ref
          .read(secureStorageProvider)
          .write(key: appLocaleStorageKey, value: supported.languageCode);
    } catch (_) {
      // The language still applies for this session when local persistence
      // is unavailable.
    }
  }
}

/// Reads the saved language preference. Any storage failure or unsupported
/// value is treated as "no preference".
Future<Locale?> loadSavedAppLocale(SecureStorageService storage) async {
  try {
    final String? value = await storage
        .read(appLocaleStorageKey)
        .timeout(const Duration(seconds: 3));

    return L10n.fromLanguageCode(value);
  } catch (_) {
    return null;
  }
}
