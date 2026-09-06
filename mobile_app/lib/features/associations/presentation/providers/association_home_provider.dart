import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final associationHomeProvider = FutureProvider.autoDispose<AssociationHomeData>(
  (Ref ref) async {
    final AssociationsRepository repository = ref.watch(
      associationsRepositoryProvider,
    );

    return repository.getHome();
  },
);
