import 'package:darra_app/core/network/api_providers.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) {
      return DioAuthRepository(ref.watch(apiClientProvider));
    });
