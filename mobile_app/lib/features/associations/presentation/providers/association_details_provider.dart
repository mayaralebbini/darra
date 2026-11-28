import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/associations/data/associations_repository.dart';
import 'package:darra_app/features/associations/domain/models/association_details_models.dart';
import 'package:darra_app/features/associations/presentation/providers/association_home_provider.dart';
import 'package:darra_app/features/associations/presentation/providers/associations_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final associationDetailsProvider = FutureProvider.autoDispose
    .family<AssociationDetails, String>((Ref ref, String associationId) async {
      final AssociationsRepository repository = ref.watch(
        associationsRepositoryProvider,
      );

      try {
        return await repository.getAssociationDetails(associationId);
      } on ApiFailure catch (error) {
        if (error.code == 'ASSOCIATION_NOT_FOUND') {
          throw const AssociationDetailsNotFoundException();
        }

        rethrow;
      }
    }, retry: (int retryCount, Object error) => null);

enum AssociationMembershipRequestActionType { submit, cancel }

enum AssociationMembershipRequestActionStatus {
  idle,
  submitting,
  success,
  failure,
}

class AssociationMembershipRequestFailure implements Exception {
  const AssociationMembershipRequestFailure({
    required this.message,
    required this.canRetry,
  });

  AssociationMembershipRequestFailure.unknown()
    : message = L10n.current.joinRequestCouldNotProcessNow,
      canRetry = true;

  final String message;
  final bool canRetry;

  @override
  String toString() => message;
}

class AssociationMembershipRequestActionState {
  const AssociationMembershipRequestActionState({
    this.status = AssociationMembershipRequestActionStatus.idle,
    this.actionType,
    this.failure,
  });

  final AssociationMembershipRequestActionStatus status;
  final AssociationMembershipRequestActionType? actionType;
  final AssociationMembershipRequestFailure? failure;

  bool get isSubmitting =>
      status == AssociationMembershipRequestActionStatus.submitting;

  bool get hasFailure =>
      status == AssociationMembershipRequestActionStatus.failure &&
      failure != null;
}

final associationMembershipRequestActionProvider =
    NotifierProvider<
      AssociationMembershipRequestActionNotifier,
      AssociationMembershipRequestActionState
    >(AssociationMembershipRequestActionNotifier.new);

class AssociationMembershipRequestActionNotifier
    extends Notifier<AssociationMembershipRequestActionState> {
  @override
  AssociationMembershipRequestActionState build() {
    return const AssociationMembershipRequestActionState();
  }

  Future<bool> submit({
    required String associationId,
    required int requestedShares,
    String? joinCode,
  }) async {
    if (state.isSubmitting) {
      return false;
    }

    state = const AssociationMembershipRequestActionState(
      status: AssociationMembershipRequestActionStatus.submitting,
      actionType: AssociationMembershipRequestActionType.submit,
    );

    try {
      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      await repository.submitJoinRequest(
        associationId: associationId,
        requestedShares: requestedShares,
        joinCode: joinCode,
      );

      _invalidateAuthoritativeReads(associationId);

      state = const AssociationMembershipRequestActionState(
        status: AssociationMembershipRequestActionStatus.success,
        actionType: AssociationMembershipRequestActionType.submit,
      );

      return true;
    } on ApiFailure catch (error) {
      _setFailure(
        AssociationMembershipRequestActionType.submit,
        AssociationMembershipRequestFailure(
          message: error.message,
          canRetry: error.isRetryable,
        ),
      );
      return false;
    } on FormatException {
      _setFailure(
        AssociationMembershipRequestActionType.submit,
        AssociationMembershipRequestFailure(
          message: L10n.current.joinRequestIsInvalid,
          canRetry: false,
        ),
      );
      return false;
    } catch (_) {
      _setFailure(
        AssociationMembershipRequestActionType.submit,
        AssociationMembershipRequestFailure.unknown(),
      );
      return false;
    }
  }

  Future<bool> cancel({
    required String associationId,
    required String requestId,
  }) async {
    if (state.isSubmitting) {
      return false;
    }

    state = const AssociationMembershipRequestActionState(
      status: AssociationMembershipRequestActionStatus.submitting,
      actionType: AssociationMembershipRequestActionType.cancel,
    );

    try {
      final AssociationsRepository repository = ref.read(
        associationsRepositoryProvider,
      );

      await repository.cancelJoinRequest(requestId);

      _invalidateAuthoritativeReads(associationId);

      state = const AssociationMembershipRequestActionState(
        status: AssociationMembershipRequestActionStatus.success,
        actionType: AssociationMembershipRequestActionType.cancel,
      );

      return true;
    } on ApiFailure catch (error) {
      _setFailure(
        AssociationMembershipRequestActionType.cancel,
        AssociationMembershipRequestFailure(
          message: error.message,
          canRetry: error.isRetryable,
        ),
      );
      return false;
    } on FormatException {
      _setFailure(
        AssociationMembershipRequestActionType.cancel,
        AssociationMembershipRequestFailure(
          message: L10n.current.pendingJoinRequestInvalid,
          canRetry: false,
        ),
      );
      return false;
    } catch (_) {
      _setFailure(
        AssociationMembershipRequestActionType.cancel,
        AssociationMembershipRequestFailure.unknown(),
      );
      return false;
    }
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    state = const AssociationMembershipRequestActionState();
  }

  void _invalidateAuthoritativeReads(String associationId) {
    ref.invalidate(associationDetailsProvider(associationId));
    ref.invalidate(associationHomeProvider);
  }

  void _setFailure(
    AssociationMembershipRequestActionType actionType,
    AssociationMembershipRequestFailure failure,
  ) {
    state = AssociationMembershipRequestActionState(
      status: AssociationMembershipRequestActionStatus.failure,
      actionType: actionType,
      failure: failure,
    );
  }
}
