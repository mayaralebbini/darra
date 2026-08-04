import 'package:darra_app/features/associations/data/mock/association_mock_catalog.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final associationDetailsProvider = FutureProvider.autoDispose
    .family<AssociationDetails, String>((ref, String associationId) async {
      // Temporary simulated data.
      //
      // Replace this catalog call with:
      // AssociationRepository.getAssociationDetails(associationId)
      // after GET /api/associations/:id is implemented.
      await Future<void>.delayed(const Duration(milliseconds: 400));

      final AssociationDetails? details = AssociationMockCatalog.detailsById(
        associationId,
        DateTime.now(),
      );

      if (details == null) {
        throw const AssociationDetailsNotFoundException();
      }

      return details;
    });
