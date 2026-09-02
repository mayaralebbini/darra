import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/notifications_repository.dart';

final Provider<NotificationsRepository> notificationsRepositoryProvider =
    Provider<NotificationsRepository>((Ref ref) {
      return DioNotificationsRepository(
        ref.watch(authenticatedApiClientProvider),
      );
    });
