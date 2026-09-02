import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_repository.dart';

final Provider<SettingsRepository> settingsRepositoryProvider =
    Provider<SettingsRepository>((Ref ref) {
      return DioSettingsRepository(ref.watch(authenticatedApiClientProvider));
    });
