import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_invitations_models.dart';
import 'package:darra_app/features/associations/domain/models/association_management_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_details_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/association_management_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AssociationInvitationsLoader =
    Future<AssociationInvitationsData> Function({
      required AssociationManagementData management,
    });

final associationInvitationsLoaderProvider =
    Provider<AssociationInvitationsLoader>((Ref ref) {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      return ({required AssociationManagementData management}) {
        return repository.getManagementInvitations(management.associationId);
      };
    });

// Compatibility surface for older tests. Production data is never served from
// this local store.
final associationInvitationsStoreProvider =
    NotifierProvider<
      AssociationInvitationsStoreNotifier,
      Map<String, AssociationInvitationsData>
    >(AssociationInvitationsStoreNotifier.new);

class AssociationInvitationsStoreNotifier
    extends Notifier<Map<String, AssociationInvitationsData>> {
  @override
  Map<String, AssociationInvitationsData> build() {
    return <String, AssociationInvitationsData>{};
  }

  void save(AssociationInvitationsData data) {
    state = <String, AssociationInvitationsData>{
      ...state,
      data.associationId: data,
    };
  }

  void remove(String associationId) {
    if (!state.containsKey(associationId)) {
      return;
    }

    state = Map<String, AssociationInvitationsData>.of(state)
      ..remove(associationId);
  }

  void clear() {
    state = <String, AssociationInvitationsData>{};
  }
}

final associationInvitationsProvider = FutureProvider.autoDispose
    .family<AssociationInvitationsData, String>((
      Ref ref,
      String associationId,
    ) async {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      try {
        final AssociationInvitationsData data = await repository
            .getManagementInvitations(associationId);

        if (data.hasInconsistentData) {
          throw const AssociationInvitationsFailure.inconsistentData();
        }

        return data;
      } on AssociationInvitationsFailure {
        rethrow;
      } on ApiFailure catch (error) {
        throw _mapInvitationLoadFailure(error);
      } on FormatException {
        throw const AssociationInvitationsFailure.inconsistentData();
      } catch (_) {
        throw const AssociationInvitationsFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

final associationInvitationActionProvider =
    NotifierProvider<
      AssociationInvitationActionNotifier,
      AssociationInvitationActionState
    >(AssociationInvitationActionNotifier.new);

class AssociationInvitationActionNotifier
    extends Notifier<AssociationInvitationActionState> {
  @override
  AssociationInvitationActionState build() {
    return const AssociationInvitationActionState();
  }

  Future<AssociationInvitationActionResult?> send({
    required String associationId,
    required String username,
    required int requestedShares,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = const AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.submitting,
      actionType: AssociationInvitationActionType.send,
    );

    try {
      final String normalizedUsername = _normalizeUsername(username);

      if (!_isValidUsername(normalizedUsername)) {
        throw const AssociationInvitationActionFailure.invalidUsername();
      }

      if (requestedShares <= 0) {
        throw const AssociationInvitationActionFailure.invalidShareCount();
      }

      final AssociationInvitationsData current = await ref.read(
        associationInvitationsProvider(associationId).future,
      );

      if (!current.permissions.canManage) {
        throw const AssociationInvitationActionFailure.forbidden();
      }

      if (!current.isPrivate || !current.lifecycleAllowsNewInvitations) {
        throw const AssociationInvitationActionFailure.lifecycleReadOnly();
      }

      if (requestedShares > current.availableShares) {
        throw const AssociationInvitationActionFailure.insufficientCapacity();
      }

      if (current.hasPendingInvitationForUsername(normalizedUsername)) {
        throw const AssociationInvitationActionFailure.duplicatePendingInvitation();
      }

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      final AssociationInvitationSummary invitation = await repository
          .sendInvitation(
            associationId: associationId,
            username: normalizedUsername,
            requestedShares: requestedShares,
          );

      _invalidateReads(associationId);

      final AssociationInvitationActionResult result =
          AssociationInvitationActionResult(
            associationId: associationId,
            invitationId: invitation.invitationId,
            actionType: AssociationInvitationActionType.send,
            username: invitation.username,
            fullName: invitation.fullName,
            requestedShares: invitation.requestedShares,
          );

      state = AssociationInvitationActionState(
        status: AssociationInvitationActionStatus.success,
        actionType: AssociationInvitationActionType.send,
        invitationId: invitation.invitationId,
        result: result,
      );

      return result;
    } on AssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: error,
      );
      return null;
    } on AssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: _mapInvitationLoadFailureToAction(error),
      );
      return null;
    } on ApiFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: _mapInvitationActionFailure(error),
      );
      return null;
    } catch (_) {
      _setFailure(
        actionType: AssociationInvitationActionType.send,
        failure: const AssociationInvitationActionFailure.unknown(),
      );
      return null;
    }
  }

  Future<AssociationInvitationActionResult?> cancel({
    required String associationId,
    required String invitationId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    state = AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.submitting,
      actionType: AssociationInvitationActionType.cancel,
      invitationId: invitationId,
    );

    try {
      final AssociationInvitationsData current = await ref.read(
        associationInvitationsProvider(associationId).future,
      );

      final AssociationInvitationSummary? invitation = current.invitationById(
        invitationId,
      );

      if (invitation == null) {
        throw const AssociationInvitationActionFailure.notFound();
      }

      if (!invitation.isPending) {
        throw const AssociationInvitationActionFailure.conflict();
      }

      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      await repository.cancelInvitation(invitationId);

      _invalidateReads(associationId);

      final AssociationInvitationActionResult result =
          AssociationInvitationActionResult(
            associationId: associationId,
            invitationId: invitationId,
            actionType: AssociationInvitationActionType.cancel,
            username: invitation.username,
            fullName: invitation.fullName,
            requestedShares: invitation.requestedShares,
          );

      state = AssociationInvitationActionState(
        status: AssociationInvitationActionStatus.success,
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        result: result,
      );

      return result;
    } on AssociationInvitationActionFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: error,
      );
      return null;
    } on AssociationInvitationsFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: _mapInvitationLoadFailureToAction(error),
      );
      return null;
    } on ApiFailure catch (error) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: _mapInvitationActionFailure(error),
      );
      return null;
    } catch (_) {
      _setFailure(
        actionType: AssociationInvitationActionType.cancel,
        invitationId: invitationId,
        failure: const AssociationInvitationActionFailure.unknown(),
      );
      return null;
    }
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const AssociationInvitationActionState();
  }

  void _invalidateReads(String associationId) {
    ref.invalidate(associationInvitationsProvider(associationId));
    ref.invalidate(associationDetailsProvider(associationId));
    ref.invalidate(associationManagementProvider(associationId));
    ref.invalidate(associationHomeProvider);
  }

  void _setFailure({
    required AssociationInvitationActionType actionType,
    String? invitationId,
    required AssociationInvitationActionFailure failure,
  }) {
    state = AssociationInvitationActionState(
      status: AssociationInvitationActionStatus.failure,
      actionType: actionType,
      invitationId: invitationId,
      failure: failure,
    );
  }
}

AssociationInvitationsFailure _mapInvitationLoadFailure(ApiFailure error) {
  return switch (error.code) {
    'ASSOCIATION_NOT_FOUND' => const AssociationInvitationsFailure.notFound(),
    'ASSOCIATION_MANAGEMENT_FORBIDDEN' =>
      const AssociationInvitationsFailure.permissionDenied(),
    'ASSOCIATION_MANAGEMENT_DISABLED' =>
      const AssociationInvitationsFailure.managementDisabled(),
    _ when error.isRetryable =>
      const AssociationInvitationsFailure.unavailable(),
    _ => const AssociationInvitationsFailure.unknown(),
  };
}

AssociationInvitationActionFailure _mapInvitationActionFailure(
  ApiFailure error,
) {
  return switch (error.code) {
    'INVALID_INVITATION_REQUEST' =>
      const AssociationInvitationActionFailure.invalidUsername(),
    'INVITED_USER_NOT_FOUND' =>
      const AssociationInvitationActionFailure.userNotFound(),
    'USER_ALREADY_ASSOCIATION_MEMBER' =>
      const AssociationInvitationActionFailure.memberAlreadyExists(),
    'DUPLICATE_PENDING_INVITATION' =>
      const AssociationInvitationActionFailure.duplicatePendingInvitation(),
    'INSUFFICIENT_SHARE_CAPACITY' =>
      const AssociationInvitationActionFailure.insufficientCapacity(),
    'INVITATION_CREATION_FORBIDDEN' || 'INVITATION_CANCELLATION_FORBIDDEN' =>
      const AssociationInvitationActionFailure.forbidden(),
    'ASSOCIATION_INVITATION_NOT_FOUND' =>
      const AssociationInvitationActionFailure.notFound(),
    'INVITATION_ALREADY_PROCESSED' =>
      const AssociationInvitationActionFailure.conflict(),
    'ASSOCIATION_INVITATIONS_PRIVATE_ONLY' ||
    'ASSOCIATION_LIFECYCLE_CONFLICT' =>
      const AssociationInvitationActionFailure.lifecycleReadOnly(),
    _ when error.isRetryable =>
      const AssociationInvitationActionFailure.unavailable(),
    _ => const AssociationInvitationActionFailure.unknown(),
  };
}

AssociationInvitationActionFailure _mapInvitationLoadFailureToAction(
  AssociationInvitationsFailure error,
) {
  return switch (error.type) {
    AssociationInvitationsFailureType.notFound =>
      const AssociationInvitationActionFailure.notFound(),
    AssociationInvitationsFailureType.permissionDenied =>
      const AssociationInvitationActionFailure.forbidden(),
    AssociationInvitationsFailureType.managementDisabled =>
      const AssociationInvitationActionFailure.lifecycleReadOnly(),
    AssociationInvitationsFailureType.unavailable =>
      const AssociationInvitationActionFailure.unavailable(),
    AssociationInvitationsFailureType.inconsistentData ||
    AssociationInvitationsFailureType.unknown =>
      const AssociationInvitationActionFailure.unknown(),
  };
}

String _normalizeUsername(String value) {
  final String trimmed = value.trim();
  final String withoutAt = trimmed.startsWith('@')
      ? trimmed.substring(1)
      : trimmed;

  return withoutAt.trim().toLowerCase();
}

bool _isValidUsername(String username) {
  return RegExp(r'^[a-z0-9][a-z0-9._-]{2,29}$').hasMatch(username);
}
