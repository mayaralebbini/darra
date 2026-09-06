import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/domain/models/jam3ete_creation_result_models.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationManagementLoader =
    Future<AssociationManagementData> Function({
      required String associationId,
      required Jam3eteCreationResult? createdResult,
    });

final associationManagementLoaderProvider =
    Provider<AssociationManagementLoader>((Ref ref) {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return ({
        required String associationId,
        required Jam3eteCreationResult? createdResult,
      }) {
        return repository.getManagement(associationId);
      };
    });

class AssociationManagementStoreEntry {
  const AssociationManagementStoreEntry({
    required this.pendingJoinRequestsCount,
  });

  final int pendingJoinRequestsCount;
}

final associationManagementStoreProvider =
    NotifierProvider<
      AssociationManagementStoreNotifier,
      Map<String, AssociationManagementStoreEntry>
    >(AssociationManagementStoreNotifier.new);

class AssociationManagementStoreNotifier
    extends Notifier<Map<String, AssociationManagementStoreEntry>> {
  @override
  Map<String, AssociationManagementStoreEntry> build() {
    return const <String, AssociationManagementStoreEntry>{};
  }

  void savePendingJoinRequestsCount({
    required String associationId,
    required int pendingJoinRequestsCount,
  }) {
    state = <String, AssociationManagementStoreEntry>{
      ...state,
      associationId: AssociationManagementStoreEntry(
        pendingJoinRequestsCount: pendingJoinRequestsCount < 0
            ? 0
            : pendingJoinRequestsCount,
      ),
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    final Map<String, AssociationManagementStoreEntry> updated =
        <String, AssociationManagementStoreEntry>{...state};

    updated.remove(associationId);
    state = updated;
  }

  void clear() {
    state = const <String, AssociationManagementStoreEntry>{};
  }
}

final associationManagementProvider = FutureProvider.autoDispose
    .family<AssociationManagementData, String>((
      Ref ref,
      String associationId,
    ) async {
      final AssociationManagementLoader loader = ref.watch(
        associationManagementLoaderProvider,
      );

      try {
        return await loader(associationId: associationId, createdResult: null);
      } on AssociationManagementLoadFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapManagementLoadFailure(error);
      } on FormatException {
        throw const AssociationManagementLoadFailure.unknown();
      } catch (_) {
        throw const AssociationManagementLoadFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

class AssociationManagementActions {
  const AssociationManagementActions(this.ref, this.repository);

  final Ref ref;
  final AssociationsRepository repository;

  Future<AssociationWithdrawalResult> withdrawShares({
    required String associationId,
    required List<String> shareIds,
  }) async {
    try {
      final AssociationWithdrawalResult result = await repository
          .withdrawAssociationShares(
            associationId: associationId,
            shareIds: shareIds,
          );

      if (!result.membershipEnded) {
        ref.invalidate(associationManagementProvider(associationId));
      }

      return result;
    } on ApiFailure catch (error) {
      throw _mapManagementActionFailure(error);
    }
  }

  Future<void> cancelAssociation(String associationId) async {
    try {
      await repository.cancelAssociation(associationId);

      ref.invalidate(associationManagementProvider(associationId));
    } on ApiFailure catch (error) {
      throw _mapManagementActionFailure(error);
    }
  }
}

final associationManagementActionsProvider =
    Provider<AssociationManagementActions>((Ref ref) {
      return AssociationManagementActions(
        ref,
        ref.watch(associationsRepositoryProvider),
      );
    });

AssociationManagementLoadFailure _mapManagementLoadFailure(ApiFailure failure) {
  switch (failure.code) {
    case 'ASSOCIATION_NOT_FOUND':
      return const AssociationManagementLoadFailure.notFound();

    case 'ASSOCIATION_MANAGEMENT_FORBIDDEN':
      return const AssociationManagementLoadFailure.permissionDenied();

    case 'ASSOCIATION_MANAGEMENT_DISABLED':
      return const AssociationManagementLoadFailure.managementDisabled();

    default:
      return const AssociationManagementLoadFailure.unavailable();
  }
}

AssociationManagementActionFailure _mapManagementActionFailure(
  ApiFailure failure,
) {
  switch (failure.code) {
    case 'ASSOCIATION_WITHDRAWAL_FORBIDDEN':
    case 'ASSOCIATION_CANCELLATION_FORBIDDEN':
      return const AssociationManagementActionFailure(
        'You do not have permission to perform this action.',
      );

    case 'ASSOCIATION_WITHDRAWAL_NOT_ALLOWED':
      return const AssociationManagementActionFailure(
        'Withdrawal is not allowed after the association starts.',
      );

    case 'ASSOCIATION_SHARE_NOT_OWNED':
      return const AssociationManagementActionFailure(
        'One or more selected shares are no longer available to withdraw.',
      );

    case 'ASSOCIATION_CANCELLATION_NOT_ALLOWED':
      return const AssociationManagementActionFailure(
        'This association can no longer be cancelled.',
      );

    case 'ASSOCIATION_WITHDRAWAL_CONFLICT':
    case 'ASSOCIATION_CANCELLATION_CONFLICT':
      return const AssociationManagementActionFailure(
        'The association changed. Refresh and try again.',
      );

    default:
      return const AssociationManagementActionFailure(
        'We could not complete this action. Check your connection and try again.',
      );
  }
}
