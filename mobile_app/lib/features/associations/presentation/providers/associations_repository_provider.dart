import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<AssociationsRepository> associationsRepositoryProvider =
    Provider<AssociationsRepository>((Ref ref) {
      return DioAssociationsRepository(
        ref.watch(authenticatedApiClientProvider),
      );
    });
