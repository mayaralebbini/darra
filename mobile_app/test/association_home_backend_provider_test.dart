import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'associationHomeProvider reads the authoritative repository boundary',
    () async {
      final _FakeAssociationsRepository repository =
          _FakeAssociationsRepository();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          associationsRepositoryProvider.overrideWithValue(repository),
        ],
      );

      addTearDown(container.dispose);

      final AssociationHomeData data = await container.read(
        associationHomeProvider.future,
      );

      expect(repository.homeCalls, 1);
      expect(data.createdCount, 1);
      expect(data.createdGroups.single.id, 'association-001');
      expect(data.createdGroups.single.status, AssociationStatus.open);
      expect(data.pendingActions, isEmpty);
    },
  );
}

class _FakeAssociationsRepository implements AssociationsRepository {
  int homeCalls = 0;

  @override
  Future<AssociationHomeData> getHome() async {
    homeCalls += 1;

    return const AssociationHomeData(
      createdGroups: <AssociationGroupSummary>[
        AssociationGroupSummary(
          id: 'association-001',
          name: 'Backend Circle',
          role: AssociationRole.owner,
          status: AssociationStatus.open,
          monthlyContribution: 125,
          startDateLabel: 'January 2030',
          filledShares: 1,
          totalShares: 4,
          nextActionLabel: 'Manage group',
        ),
      ],
      joinedGroups: <AssociationGroupSummary>[],
      pendingGroups: <AssociationGroupSummary>[],
      pendingActions: <AssociationPendingAction>[],
    );
  }

  @override
  Future<List<PublicAssociationSummary>> getPublicAssociations() {
    throw UnsupportedError('Not used by this test.');
  }

  @override
  Future<AssociationDetails> getAssociationDetails(String associationId) {
    throw UnsupportedError('Not used by this test.');
  }

  @override
  Future<Jam3eteCreationResult> createJam3ete(
    Jam3eteCreationDraft draft, {
    required String idempotencyKey,
  }) {
    throw UnsupportedError('Not used by this test.');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnsupportedError('Not used by this test.');
  }
}
