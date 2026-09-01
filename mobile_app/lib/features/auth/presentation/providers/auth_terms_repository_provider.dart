import 'package:darra_app/core/network/api_providers.dart';
import 'package:darra_app/features/auth/data/auth_terms_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AuthTermsRepository> authTermsRepositoryProvider =
    Provider<AuthTermsRepository>((Ref ref) {
      return DioAuthTermsRepository(ref.watch(apiClientProvider));
    });
