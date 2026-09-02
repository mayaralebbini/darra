import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_repository.dart';

final Provider<HomeRepository> homeRepositoryProvider =
    Provider<HomeRepository>((Ref ref) {
      return DioHomeRepository(ref.watch(authenticatedApiClientProvider));
    });
