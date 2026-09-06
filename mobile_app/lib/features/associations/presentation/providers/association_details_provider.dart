import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final associationDetailsProvider = FutureProvider.autoDispose
    .family<AssociationDetails, String>((Ref ref, String associationId) async {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return repository.getAssociationDetails(associationId);
    });
