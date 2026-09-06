import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/domain/models/association_home_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/domain/models/public_association_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('jam3eteCreationProvider backend integration boundary', () {
    test(
      'reuses the same idempotency key after an ambiguous network failure',
      () async {
        final _CreationRepository repository = _CreationRepository(
          firstFailure: const ApiFailure(
            type: ApiFailureType.network,
            code: 'NETWORK_UNAVAILABLE',
            message: 'Network unavailable.',
          ),
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            associationsRepositoryProvider.overrideWithValue(repository),
          ],
        );

        addTearDown(container.dispose);

        final Jam3eteCreationNotifier notifier = container.read(
          jam3eteCreationProvider.notifier,
        );

        final Jam3eteCreationDraft draft = _validDraft();

        final Jam3eteCreationResult? first = await notifier.createJam3ete(
          draft,
        );

        expect(first, isNull);
        expect(container.read(jam3eteCreationProvider).hasFailure, isTrue);
        expect(
          container.read(jam3eteCreationProvider).error?.type,
          Jam3eteCreationFailureType.network,
        );

        final Jam3eteCreationResult? second = await notifier.createJam3ete(
          draft,
        );

        expect(second?.associationId, 'association-created-001');
        expect(repository.idempotencyKeys, hasLength(2));
        expect(repository.idempotencyKeys[1], repository.idempotencyKeys[0]);
      },
    );

    test(
      'uses a fresh idempotency key after a deterministic conflict',
      () async {
        final _CreationRepository repository = _CreationRepository(
          firstFailure: const ApiFailure(
            type: ApiFailureType.conflict,
            statusCode: 409,
            code: 'IDEMPOTENCY_KEY_CONFLICT',
            message: 'Conflict.',
          ),
        );

        final ProviderContainer container = ProviderContainer(
          overrides: [
            associationsRepositoryProvider.overrideWithValue(repository),
          ],
        );

        addTearDown(container.dispose);

        final Jam3eteCreationNotifier notifier = container.read(
          jam3eteCreationProvider.notifier,
        );

        final Jam3eteCreationDraft draft = _validDraft();

        await notifier.createJam3ete(draft);
        final Jam3eteCreationResult? result = await notifier.createJam3ete(
          draft,
        );

        expect(result?.associationId, 'association-created-001');
        expect(repository.idempotencyKeys, hasLength(2));
        expect(
          repository.idempotencyKeys[1],
          isNot(repository.idempotencyKeys[0]),
        );
      },
    );
  });
}

Jam3eteCreationDraft _validDraft() {
  return Jam3eteCreationDraft(
    name: 'Backend Builders',
    type: Jam3eteCreationType.publicGroup,
    monthlyReceivingAmount: 1000,
    totalShares: 4,
    startDate: DateTime(2030, 1, 1),
    ownerReceivingTurn: 2,
    description: 'Synthetic description for backend creation testing.',
    conditions: 'Synthetic conditions for backend creation testing.',
  );
}

class _CreationRepository implements AssociationsRepository {
  _CreationRepository({required this.firstFailure});

  final ApiFailure firstFailure;
  final List<String> idempotencyKeys = <String>[];
  int createCalls = 0;

  @override
  Future<Jam3eteCreationResult> createJam3ete(
    Jam3eteCreationDraft draft, {
    required String idempotencyKey,
  }) async {
    createCalls += 1;
    idempotencyKeys.add(idempotencyKey);

    if (createCalls == 1) {
      throw firstFailure;
    }

    return Jam3eteCreationResult(
      associationId: 'association-created-001',
      displayId: 'DR-1001',
      name: draft.name.trim(),
      type: draft.type,
      status: Jam3eteCreatedLifecycleStatus.openForJoining,
      monthlyReceivingAmount: draft.monthlyReceivingAmount!,
      monthlyContributionPerShare: draft.monthlyContributionPerShare!,
      totalShares: draft.totalShares,
      monthlyCycles: draft.monthlyCycles,
      filledShares: 1,
      availableShares: draft.totalShares - 1,
      ownerReceivingTurn: draft.ownerReceivingTurn,
      startDate: draft.startDate!,
      createdAt: DateTime(2026, 9, 6),
    );
  }

  @override
  Future<AssociationHomeData> getHome() {
    throw UnsupportedError('Not used by this test.');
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
  dynamic noSuchMethod(Invocation invocation) {
    throw UnsupportedError('Not used by this test.');
  }
}
