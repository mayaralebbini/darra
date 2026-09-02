import 'package:darra_app/features/home/data/home_repository.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'home_repository_provider.dart';

final FutureProvider<HomeSummary> homeSummaryProvider =
    FutureProvider<HomeSummary>((Ref ref) async {
      final HomeRepository repository = ref.watch(homeRepositoryProvider);

      final HomeSummary summary = await repository.getSummary();

      if (!summary.isConsistent) {
        throw const FormatException(
          'The home summary response is inconsistent.',
        );
      }

      return summary;
    }, retry: (int retryCount, Object error) => null);
