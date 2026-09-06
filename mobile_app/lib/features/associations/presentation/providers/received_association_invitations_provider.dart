import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/received_association_invitations_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_details_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_members_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ReceivedAssociationInvitationsLoader =
    Future<ReceivedAssociationInvitationsData> Function();

final receivedAssociationInvitationsLoaderProvider =
    Provider<ReceivedAssociationInvitationsLoader>((Ref ref) {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return repository.getReceivedInvitations;
    });

// Compatibility surface for older tests. Production reads are always loaded
// from the authenticated repository.
final receivedAssociationInvitationsStoreProvider =
    NotifierProvider<
      ReceivedAssociationInvitationsStoreNotifier,
      ReceivedAssociationInvitationsData?
    >(ReceivedAssociationInvitationsStoreNotifier.new);

class ReceivedAssociationInvitationsStoreNotifier
    extends Notifier<ReceivedAssociationInvitationsData?> {
  @override
  ReceivedAssociationInvitationsData? build() => null;

  void save(ReceivedAssociationInvitationsData data) {
    state = data;
  }

  void clear() {
    state = null;
  }
}

final receivedAssociationInvitationsProvider =
    FutureProvider.autoDispose<ReceivedAssociationInvitationsData>((
      Ref ref,
    ) async {
      final ReceivedAssociationInvitationsLoader loader = ref.watch(
        receivedAssociationInvitationsLoaderProvider,
      );

      try {
        final ReceivedAssociationInvitationsData data =
            _normalizeExpiredInvitations(await loader());

        if (data.hasInconsistentData) {
          throw const ReceivedAssociationInvitationsFailure.inconsistentData();
        }

        return data;
      } on ReceivedAssociationInvitationsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapReceivedLoadFailure(error);
      } on FormatException {
        throw const ReceivedAssociationInvitationsFailure.inconsistentData();
      } catch (_) {
        throw const ReceivedAssociationInvitationsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

final receivedAssociationPendingInvitationCountProvider = Provider<int>((ref) {
  final AsyncValue<ReceivedAssociationInvitationsData> invitationsState = ref
      .watch(receivedAssociationInvitationsProvider);

  return invitationsState.asData?.value.pendingCount ?? 0;
});

final receivedAssociationInvitationActionProvider =
    NotifierProvider<
      ReceivedAssociationInvitationActionNotifier,
      ReceivedAssociationInvitationActionState
    >(ReceivedAssociationInvitationActionNotifier.new);

class ReceivedAssociationInvitationActionNotifier
    extends Notifier<ReceivedAssociationInvitationActionState> {
  @override
  ReceivedAssociationInvitationActionState build() {
    return const ReceivedAssociationInvitationActionState();
  }

  Future<ReceivedAssociationInvitationActionResult?> accept({
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.submitting,
      actionType: ReceivedAssociationInvitationActionType.accept,
      invitationId: invitationId,
    );

    try {
      final ReceivedAssociationInvitation invitation = await _loadInvitation(
        invitationId,
      );

      _validatePendingInvitation(invitation);

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      final ReceivedAssociationInvitationAcceptanceData acceptance =
          await repository.acceptInvitation(invitationId);

      if (acceptance.associationId != invitation.associationId ||
          acceptance.invitationId != invitationId) {
        throw const ReceivedAssociationInvitationActionFailure.conflict();
      }

      _invalidateReads(invitation.associationId, includeMembers: true);

      final ReceivedAssociationInvitationActionResult result =
          ReceivedAssociationInvitationActionResult(
            invitationId: invitationId,
            associationId: invitation.associationId,
            associationName: invitation.associationName,
            requestedShares: acceptance.sharesCount,
            actionType: ReceivedAssociationInvitationActionType.accept,
            status: ReceivedAssociationInvitationStatus.accepted,
            membershipId: acceptance.memberId,
          );

      state = ReceivedAssociationInvitationActionState(
        status: ReceivedAssociationInvitationActionStatus.success,
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on ReceivedAssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: error,
      );
      return null;
    } on ReceivedAssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: _mapReceivedLoadFailureToAction(error),
      );
      return null;
    } on ApiFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: _mapReceivedActionFailure(error),
      );
      return null;
    } catch (_) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.accept,
        invitationId: invitationId,
        failure: const ReceivedAssociationInvitationActionFailure.unknown(),
      );
      return null;
    }
  }

  Future<ReceivedAssociationInvitationActionResult?> decline({
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.submitting,
      actionType: ReceivedAssociationInvitationActionType.decline,
      invitationId: invitationId,
    );

    try {
      final ReceivedAssociationInvitation invitation = await _loadInvitation(
        invitationId,
      );

      _validatePendingInvitation(invitation);

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      await repository.declineInvitation(invitationId);

      _invalidateReads(invitation.associationId, includeMembers: false);

      final ReceivedAssociationInvitationActionResult result =
          ReceivedAssociationInvitationActionResult(
            invitationId: invitationId,
            associationId: invitation.associationId,
            associationName: invitation.associationName,
            requestedShares: invitation.requestedShares,
            actionType: ReceivedAssociationInvitationActionType.decline,
            status: ReceivedAssociationInvitationStatus.declined,
          );

      state = ReceivedAssociationInvitationActionState(
        status: ReceivedAssociationInvitationActionStatus.success,
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on ReceivedAssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: error,
      );
      return null;
    } on ReceivedAssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: _mapReceivedLoadFailureToAction(error),
      );
      return null;
    } on ApiFailure catch (error) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: _mapReceivedActionFailure(error),
      );
      return null;
    } catch (_) {
      _setFailure(
        actionType: ReceivedAssociationInvitationActionType.decline,
        invitationId: invitationId,
        failure: const ReceivedAssociationInvitationActionFailure.unknown(),
      );
      return null;
    }
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const ReceivedAssociationInvitationActionState();
  }

  Future<ReceivedAssociationInvitation> _loadInvitation(
    String invitationId,
  ) async {
    final ReceivedAssociationInvitationsData data = await ref.read(
      receivedAssociationInvitationsProvider.future,
    );

    final ReceivedAssociationInvitation? invitation = data.invitationById(
      invitationId,
    );

    if (invitation == null) {
      throw const ReceivedAssociationInvitationActionFailure.invitationNotFound();
    }

    return invitation;
  }

  void _validatePendingInvitation(ReceivedAssociationInvitation invitation) {
    if (invitation.isExpired) {
      throw const ReceivedAssociationInvitationActionFailure.invitationExpired();
    }

    if (!invitation.isPending) {
      throw const ReceivedAssociationInvitationActionFailure.invitationAlreadyProcessed();
    }

    if (invitation.alreadyMember) {
      throw const ReceivedAssociationInvitationActionFailure.alreadyMember();
    }
  }

  void _invalidateReads(String associationId, {required bool includeMembers}) {
    ref.invalidate(receivedAssociationInvitationsProvider);
    ref.invalidate(associationDetailsProvider(associationId));
    ref.invalidate(associationManagementProvider(associationId));
    ref.invalidate(associationHomeProvider);

    if (includeMembers) {
      ref.invalidate(associationMembersProvider(associationId));
    }
  }

  void _setFailure({
    required ReceivedAssociationInvitationActionType actionType,
    required String invitationId,
    required ReceivedAssociationInvitationActionFailure failure,
  }) {
    state = ReceivedAssociationInvitationActionState(
      status: ReceivedAssociationInvitationActionStatus.failure,
      actionType: actionType,
      invitationId: invitationId,
      failure: failure,
    );
  }
}

ReceivedAssociationInvitationsData _normalizeExpiredInvitations(
  ReceivedAssociationInvitationsData data,
) {
  bool changed = false;

  final List<ReceivedAssociationInvitation> normalized = data.invitations
      .map((ReceivedAssociationInvitation invitation) {
        if (invitation.status == ReceivedAssociationInvitationStatus.pending &&
            invitation.hasExpiredByDate) {
          changed = true;

          return invitation.copyWith(
            status: ReceivedAssociationInvitationStatus.expired,
            viewDetailsAllowed: false,
            acceptAllowed: false,
            declineAllowed: false,
          );
        }

        return invitation;
      })
      .toList(growable: false);

  if (!changed) {
    return data;
  }

  return ReceivedAssociationInvitationsData(
    invitations: List<ReceivedAssociationInvitation>.unmodifiable(normalized),
  );
}

ReceivedAssociationInvitationsFailure _mapReceivedLoadFailure(
  ApiFailure error,
) {
  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      const ReceivedAssociationInvitationsFailure.authenticationRequired(),
    _ when error.isRetryable =>
      const ReceivedAssociationInvitationsFailure.unavailable(),
    _ => const ReceivedAssociationInvitationsFailure.unknown(),
  };
}

ReceivedAssociationInvitationActionFailure _mapReceivedActionFailure(
  ApiFailure error,
) {
  return switch (error.code) {
    'ASSOCIATION_INVITATION_NOT_FOUND' =>
      const ReceivedAssociationInvitationActionFailure.invitationNotFound(),
    'INVITATION_RESPONSE_FORBIDDEN' =>
      const ReceivedAssociationInvitationActionFailure.forbidden(),
    'INVITATION_ALREADY_PROCESSED' =>
      const ReceivedAssociationInvitationActionFailure.invitationAlreadyProcessed(),
    'INVITATION_EXPIRED' =>
      const ReceivedAssociationInvitationActionFailure.invitationExpired(),
    'USER_ALREADY_ASSOCIATION_MEMBER' =>
      const ReceivedAssociationInvitationActionFailure.alreadyMember(),
    'INSUFFICIENT_SHARE_CAPACITY' =>
      const ReceivedAssociationInvitationActionFailure.insufficientCapacity(),
    'ASSOCIATION_LIFECYCLE_CONFLICT' =>
      const ReceivedAssociationInvitationActionFailure.lifecycleReadOnly(),
    _ when error.isRetryable =>
      const ReceivedAssociationInvitationActionFailure.unavailable(),
    _ => const ReceivedAssociationInvitationActionFailure.unknown(),
  };
}

ReceivedAssociationInvitationActionFailure _mapReceivedLoadFailureToAction(
  ReceivedAssociationInvitationsFailure error,
) {
  return switch (error.type) {
    ReceivedAssociationInvitationsFailureType.authenticationRequired =>
      const ReceivedAssociationInvitationActionFailure.forbidden(),
    ReceivedAssociationInvitationsFailureType.unavailable =>
      const ReceivedAssociationInvitationActionFailure.unavailable(),
    ReceivedAssociationInvitationsFailureType.inconsistentData ||
    ReceivedAssociationInvitationsFailureType.unknown =>
      const ReceivedAssociationInvitationActionFailure.unknown(),
  };
}
