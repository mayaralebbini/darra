import 'package:darra_app/features/auth/presentation/providers/authenticated_api_provider.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<RentalsRepository> rentalsRepositoryProvider =
    Provider<RentalsRepository>((Ref ref) {
      return DioRentalsRepository(ref.watch(authenticatedApiClientProvider));
    });
