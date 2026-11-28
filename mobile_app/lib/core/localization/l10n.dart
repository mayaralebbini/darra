import 'package:darra_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

export 'package:darra_app/l10n/app_localizations.dart';

/// Central access point for DARRA's generated localizations.
///
/// Widgets should prefer [AppLocalizationsContext.l10n], which registers a
/// dependency on the active [Localizations] scope. [L10n.current] exists for
/// presentation helpers that run without a [BuildContext] (for example view
/// model labels and provider-generated messages). It is kept in sync with the
/// active app locale by `AppLocaleScope` and defaults to English.
abstract final class L10n {
  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const List<Locale> supportedLocales = <Locale>[english, arabic];

  static AppLocalizations _current = lookupAppLocalizations(english);

  static AppLocalizations get current => _current;

  static bool get isArabic => _current.localeName == arabic.languageCode;

  static void update(AppLocalizations localizations) {
    _current = localizations;
  }

  /// Returns the supported locale matching [languageCode], or `null`.
  static Locale? fromLanguageCode(String? languageCode) {
    final String? normalized = languageCode?.trim().toLowerCase();

    for (final Locale locale in supportedLocales) {
      if (locale.languageCode == normalized) {
        return locale;
      }
    }

    return null;
  }

  /// Follows the device languages when Arabic or English is preferred and
  /// falls back to English for every other language.
  static Locale resolveDeviceLocales(List<Locale>? deviceLocales) {
    for (final Locale locale in deviceLocales ?? const <Locale>[]) {
      final Locale? supported = fromLanguageCode(locale.languageCode);

      if (supported != null) {
        return supported;
      }
    }

    return english;
  }

  /// Wraps a technical left-to-right value (username, email, phone number,
  /// code or identifier) in a Unicode LTR isolate when the active language is
  /// right-to-left, so leading symbols such as `@` or `+` keep their position.
  /// The value itself is returned unchanged in English.
  static String isolateLtr(String value) {
    if (!isArabic || value.isEmpty) {
      return value;
    }

    return '\u2066$value\u2069';
  }

  /// Letter spacing for decorative labels. Arabic is a cursive script, so
  /// positive letter spacing would break the joins between letters; it is
  /// therefore disabled for Arabic and unchanged for English.
  static double tracking(double value) {
    return isArabic ? 0 : value;
  }

  /// Localized full month name for a 1-based [month].
  static String monthName(int month) {
    return monthNames[(month - 1).clamp(0, 11)];
  }

  /// Localized short month name for a 1-based [month].
  static String monthShortName(int month) {
    return monthShortNames[(month - 1).clamp(0, 11)];
  }

  static List<String> get monthNames {
    final AppLocalizations l10n = _current;

    return <String>[
      l10n.monthJanuary,
      l10n.monthFebruary,
      l10n.monthMarch,
      l10n.monthApril,
      l10n.monthMay,
      l10n.monthJune,
      l10n.monthJuly,
      l10n.monthAugust,
      l10n.monthSeptember,
      l10n.monthOctober,
      l10n.monthNovember,
      l10n.monthDecember,
    ];
  }

  static List<String> get monthShortNames {
    final AppLocalizations l10n = _current;

    return <String>[
      l10n.monthShortJan,
      l10n.monthShortFeb,
      l10n.monthShortMar,
      l10n.monthShortApr,
      l10n.monthShortMay,
      l10n.monthShortJun,
      l10n.monthShortJul,
      l10n.monthShortAug,
      l10n.monthShortSep,
      l10n.monthShortOct,
      l10n.monthShortNov,
      l10n.monthShortDec,
    ];
  }
}

extension AppLocalizationsContext on BuildContext {
  /// The active [AppLocalizations], falling back to [L10n.current] when the
  /// widget is built outside a localized app (for example isolated tests).
  AppLocalizations get l10n {
    return Localizations.of<AppLocalizations>(this, AppLocalizations) ??
        L10n.current;
  }
}
