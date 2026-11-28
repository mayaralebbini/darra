import 'package:darra_app/app.dart';
import 'package:darra_app/core/localization/app_locale_provider.dart';
import 'package:darra_app/core/storage/secure_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final Locale? savedLocale = await loadSavedAppLocale(
    FlutterSecureStorageService(),
  );

  runApp(
    ProviderScope(
      overrides: [initialAppLocaleProvider.overrideWithValue(savedLocale)],
      child: const DarraApp(),
    ),
  );
}
