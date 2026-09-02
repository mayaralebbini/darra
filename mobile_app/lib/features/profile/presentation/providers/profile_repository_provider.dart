import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/profile/data/profile_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>((Ref ref) {
      return DioProfileRepository(ref.watch(authenticatedApiClientProvider));
    });
