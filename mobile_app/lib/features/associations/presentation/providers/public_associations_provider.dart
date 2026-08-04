import 'package:darra_app/features/associations/data/mock/association_mock_catalog.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final publicAssociationsProvider =
    FutureProvider<List<PublicAssociationSummary>>((ref) async {
      // Temporary simulated data.
      //
      // Replace this catalog call with:
      // AssociationRepository.getPublicAssociations()
      // after GET /api/associations?type=PUBLIC is implemented.
      await Future<void>.delayed(const Duration(milliseconds: 350));

      return AssociationMockCatalog.publicSummaries(DateTime.now());
    });
