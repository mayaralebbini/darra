import 'package:darra_app/core/localization/app_locale_provider.dart';
import 'package:darra_app/core/localization/app_locale_scope.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DarraApp extends ConsumerWidget {
  const DarraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final Locale? selectedLocale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      onGenerateTitle: (BuildContext context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: selectedLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback:
          (List<Locale>? deviceLocales, Iterable<Locale> supportedLocales) {
            return L10n.resolveDeviceLocales(deviceLocales);
          },
      builder: (BuildContext context, Widget? child) {
        return AppLocaleScope(child: child ?? const SizedBox.shrink());
      },
      routerConfig: router,
    );
  }
}
