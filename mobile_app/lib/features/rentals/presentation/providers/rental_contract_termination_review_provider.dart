import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTerminationReviewKey = ({String contractId, String requestId});

typedef RentalTerminationReviewRequestLoader =
    Future<RentalTerminationReviewRequest> Function(String contractId);

typedef RentalTerminationReviewApproveExecutor =
    Future<RentalTerminationApprovalResult> Function(
      RentalTerminationApproveCommand command,
    );

typedef RentalTerminationReviewRejectExecutor =
    Future<RentalTerminationRejectionResult> Function(
      RentalTerminationRejectCommand command,
    );

// -----------------------------------------------------------------------------
// Repository-backed boundaries
// -----------------------------------------------------------------------------

final rentalTerminationReviewRequestLoaderProvider =
    Provider<RentalTerminationReviewRequestLoader>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);
      return repository.getTerminationRequest;
    });

final rentalTerminationReviewApproveExecutorProvider =
    Provider<RentalTerminationReviewApproveExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

      return (RentalTerminationApproveCommand command) {
        return repository.approveTermination(command.requestId);
      };
    });

final rentalTerminationReviewRejectExecutorProvider =
    Provider<RentalTerminationReviewRejectExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

      return (RentalTerminationRejectCommand command) {
        return repository.rejectTermination(
          command.requestId,
          note: command.note,
        );
      };
    });

// -----------------------------------------------------------------------------
// Authoritative RNT-09 read
// -----------------------------------------------------------------------------

final rentalTerminationReviewProvider = FutureProvider.autoDispose
    .family<RentalTerminationReviewData, RentalTerminationReviewKey>((
      ref,
      key,
    ) async {
      final String normalizedContractId = key.contractId.trim();
      final String normalizedRequestId = key.requestId.trim();

      if (normalizedContractId.isEmpty || normalizedRequestId.isEmpty) {
        throw RentalTerminationReviewFailure.notFound();
      }

      final Future<RentalContractDetails> contractFuture = ref.read(
        rentalContractDetailsProvider(normalizedContractId).future,
      );

      final RentalTerminationReviewRequestLoader requestLoader = ref.watch(
        rentalTerminationReviewRequestLoaderProvider,
      );

      try {
        final RentalContractDetails contract = await contractFuture;

        final RentalTerminationReviewRequest request = await requestLoader(
          normalizedContractId,
        );

        final RentalTerminationReviewData data = RentalTerminationReviewData(
          contract: contract,
          request: request,
        );

        _validateReviewData(
          data,
          expectedContractId: normalizedContractId,
          expectedRequestId: normalizedRequestId,
        );

        return data;
      } on RentalTerminationReviewFailure {
        rethrow;
      } on RentalContractDetailsFailure catch (failure) {
        throw _mapContractFailure(failure);
      } on ApiFailure catch (error) {
        throw _mapTerminationReviewApiFailure(error);
      } on FormatException {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      } catch (_) {
        throw RentalTerminationReviewFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

// -----------------------------------------------------------------------------
// Decision controller
// -----------------------------------------------------------------------------

enum RentalTerminationReviewAction { approve, reject }

class RentalTerminationReviewDecisionState {
  const RentalTerminationReviewDecisionState({
    required this.isSubmitting,
    required this.action,
    required this.approvalResult,
    required this.rejectionResult,
    required this.failure,
  });

  const RentalTerminationReviewDecisionState.initial()
    : isSubmitting = false,
      action = null,
      approvalResult = null,
      rejectionResult = null,
      failure = null;

  final bool isSubmitting;
  final RentalTerminationReviewAction? action;

  final RentalTerminationApprovalResult? approvalResult;
  final RentalTerminationRejectionResult? rejectionResult;

  final RentalTerminationReviewFailure? failure;

  bool get isApproving {
    return isSubmitting && action == RentalTerminationReviewAction.approve;
  }

  bool get isRejecting {
    return isSubmitting && action == RentalTerminationReviewAction.reject;
  }

  bool get hasSuccess {
    return approvalResult != null || rejectionResult != null;
  }

  RentalTerminationReviewDecisionState copyWith({
    bool? isSubmitting,
    RentalTerminationReviewAction? action,
    bool clearAction = false,
    RentalTerminationApprovalResult? approvalResult,
    bool clearApprovalResult = false,
    RentalTerminationRejectionResult? rejectionResult,
    bool clearRejectionResult = false,
    RentalTerminationReviewFailure? failure,
    bool clearFailure = false,
  }) {
    return RentalTerminationReviewDecisionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      action: clearAction ? null : action ?? this.action,
      approvalResult: clearApprovalResult
          ? null
          : approvalResult ?? this.approvalResult,
      rejectionResult: clearRejectionResult
          ? null
          : rejectionResult ?? this.rejectionResult,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

final rentalTerminationReviewDecisionControllerProvider =
    NotifierProvider<
      RentalTerminationReviewDecisionController,
      RentalTerminationReviewDecisionState
    >(RentalTerminationReviewDecisionController.new, isAutoDispose: true);

class RentalTerminationReviewDecisionController
    extends Notifier<RentalTerminationReviewDecisionState> {
  @override
  RentalTerminationReviewDecisionState build() {
    return const RentalTerminationReviewDecisionState.initial();
  }

  Future<RentalTerminationApprovalResult?> approve({
    required String contractId,
    required String requestId,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    final String normalizedContractId = contractId.trim();
    final String normalizedRequestId = requestId.trim();

    if (normalizedContractId.isEmpty || normalizedRequestId.isEmpty) {
      state = state.copyWith(
        failure: RentalTerminationReviewFailure.notFound(),
        clearAction: true,
        clearApprovalResult: true,
        clearRejectionResult: true,
      );

      return null;
    }

    final RentalTerminationApproveCommand command =
        RentalTerminationApproveCommand(requestId: normalizedRequestId);

    state = RentalTerminationReviewDecisionState(
      isSubmitting: true,
      action: RentalTerminationReviewAction.approve,
      approvalResult: null,
      rejectionResult: null,
      failure: null,
    );

    try {
      final RentalTerminationReviewApproveExecutor executor = ref.read(
        rentalTerminationReviewApproveExecutorProvider,
      );

      final RentalTerminationApprovalResult result = await executor(command);

      _validateApprovalResult(
        result,
        expectedContractId: normalizedContractId,
        expectedRequestId: normalizedRequestId,
      );

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: result,
        rejectionResult: null,
        failure: null,
      );

      _invalidateAfterSuccessfulDecision(normalizedContractId);

      return result;
    } on RentalTerminationReviewFailure catch (failure) {
      _setDecisionFailure(
        failure,
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } on ApiFailure catch (error) {
      _setDecisionFailure(
        _mapTerminationReviewApiFailure(error),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } on FormatException {
      _setDecisionFailure(
        RentalTerminationReviewFailure.inconsistentResponse(),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } catch (_) {
      _setDecisionFailure(
        RentalTerminationReviewFailure.unknown(),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    }
  }

  Future<RentalTerminationRejectionResult?> reject({
    required String contractId,
    required String requestId,
    String? note,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    final String normalizedContractId = contractId.trim();
    final String normalizedRequestId = requestId.trim();

    if (normalizedContractId.isEmpty || normalizedRequestId.isEmpty) {
      state = state.copyWith(
        failure: RentalTerminationReviewFailure.notFound(),
        clearAction: true,
        clearApprovalResult: true,
        clearRejectionResult: true,
      );

      return null;
    }

    final RentalTerminationRejectCommand command =
        RentalTerminationRejectCommand(
          requestId: normalizedRequestId,
          note: _normalizeOptionalText(note),
        );

    state = RentalTerminationReviewDecisionState(
      isSubmitting: true,
      action: RentalTerminationReviewAction.reject,
      approvalResult: null,
      rejectionResult: null,
      failure: null,
    );

    try {
      final RentalTerminationReviewRejectExecutor executor = ref.read(
        rentalTerminationReviewRejectExecutorProvider,
      );

      final RentalTerminationRejectionResult result = await executor(command);

      _validateRejectionResult(
        result,
        expectedContractId: normalizedContractId,
        expectedRequestId: normalizedRequestId,
      );

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: result,
        failure: null,
      );

      _invalidateAfterSuccessfulDecision(normalizedContractId);

      return result;
    } on RentalTerminationReviewFailure catch (failure) {
      _setDecisionFailure(
        failure,
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } on ApiFailure catch (error) {
      _setDecisionFailure(
        _mapTerminationReviewApiFailure(error),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } on FormatException {
      _setDecisionFailure(
        RentalTerminationReviewFailure.inconsistentResponse(),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    } catch (_) {
      _setDecisionFailure(
        RentalTerminationReviewFailure.unknown(),
        contractId: normalizedContractId,
        requestId: normalizedRequestId,
      );
      return null;
    }
  }

  void clearFailure() {
    if (state.failure == null) {
      return;
    }

    state = state.copyWith(clearFailure: true);
  }

  void reset() {
    state = const RentalTerminationReviewDecisionState.initial();
  }

  void _setDecisionFailure(
    RentalTerminationReviewFailure failure, {
    required String contractId,
    required String requestId,
  }) {
    state = RentalTerminationReviewDecisionState(
      isSubmitting: false,
      action: null,
      approvalResult: null,
      rejectionResult: null,
      failure: failure,
    );

    if (failure.requiresAuthoritativeReload) {
      _invalidateAuthoritativeData(
        contractId: contractId,
        requestId: requestId,
      );
    }
  }

  void _invalidateAfterSuccessfulDecision(String contractId) {
    ref.invalidate(rentalHomeProvider);
    ref.invalidate(rentalContractDetailsProvider(contractId));
  }

  void _invalidateAuthoritativeData({
    required String contractId,
    required String requestId,
  }) {
    ref.invalidate(rentalHomeProvider);
    ref.invalidate(rentalContractDetailsProvider(contractId));

    ref.invalidate(
      rentalTerminationReviewProvider((
        contractId: contractId,
        requestId: requestId,
      )),
    );
  }
}

// -----------------------------------------------------------------------------
// Validation
// -----------------------------------------------------------------------------

void _validateReviewData(
  RentalTerminationReviewData data, {
  required String expectedContractId,
  required String expectedRequestId,
}) {
  final RentalContractDetails contract = data.contract;
  final RentalTerminationReviewRequest request = data.request;

  if (contract.contractId.trim().isEmpty ||
      request.contractId.trim().isEmpty ||
      request.requestId.trim().isEmpty ||
      contract.contractId.trim() != expectedContractId.trim() ||
      request.contractId.trim() != expectedContractId.trim() ||
      request.requestId.trim() != expectedRequestId.trim() ||
      !data.hasMatchingContract) {
    throw RentalTerminationReviewFailure.inconsistentResponse();
  }

  if (!request.requester.hasValidIdentity || !request.hasReason) {
    throw RentalTerminationReviewFailure.inconsistentResponse();
  }

  if (data.isCurrentUserRequester && request.permissions.canDecide) {
    throw RentalTerminationReviewFailure.inconsistentResponse();
  }

  final RentalTerminationReviewDecision? decision = request.decision;

  switch (request.status) {
    case RentalTerminationRequestStatus.pending:
      if (decision != null ||
          contract.status != RentalContractStatus.terminationRequested) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }

      final RentalContractDetailsTerminationSummary? termination =
          contract.termination;

      if (termination == null ||
          !termination.isPending ||
          termination.requestId.trim() != request.requestId.trim()) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }

      if (termination.requestedByRole != null &&
          termination.requestedByRole != request.requester.role) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }

      if (contract.permissions.canReviewTermination !=
          request.permissions.canDecide) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }

    case RentalTerminationRequestStatus.approved:
      if (decision == null ||
          !decision.isApproved ||
          !decision.hasEffectiveAt ||
          request.permissions.canDecide ||
          contract.status != RentalContractStatus.terminated) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }

    case RentalTerminationRequestStatus.rejected:
      if (decision == null ||
          !decision.isRejected ||
          decision.hasEffectiveAt ||
          request.permissions.canDecide ||
          contract.status != RentalContractStatus.terminationRejected) {
        throw RentalTerminationReviewFailure.inconsistentResponse();
      }
  }

  if (decision != null) {
    if (decision.status != request.status ||
        decision.decidedAt.isBefore(request.requestedAt)) {
      throw RentalTerminationReviewFailure.inconsistentResponse();
    }

    final DateTime? effectiveAt = decision.effectiveAt;

    if (effectiveAt != null && effectiveAt.isBefore(request.requestedAt)) {
      throw RentalTerminationReviewFailure.inconsistentResponse();
    }
  }
}

void _validateApprovalResult(
  RentalTerminationApprovalResult result, {
  required String expectedContractId,
  required String expectedRequestId,
}) {
  if (result.requestId.trim().isEmpty ||
      result.contractId.trim().isEmpty ||
      result.requestId.trim() != expectedRequestId.trim() ||
      result.contractId.trim() != expectedContractId.trim() ||
      result.requestStatus != RentalTerminationRequestStatus.approved ||
      result.contractStatus != RentalContractStatus.terminated) {
    throw RentalTerminationReviewFailure.inconsistentResponse();
  }
}

void _validateRejectionResult(
  RentalTerminationRejectionResult result, {
  required String expectedContractId,
  required String expectedRequestId,
}) {
  if (result.requestId.trim().isEmpty ||
      result.contractId.trim().isEmpty ||
      result.requestId.trim() != expectedRequestId.trim() ||
      result.contractId.trim() != expectedContractId.trim() ||
      result.requestStatus != RentalTerminationRequestStatus.rejected ||
      result.contractStatus != RentalContractStatus.terminationRejected) {
    throw RentalTerminationReviewFailure.inconsistentResponse();
  }
}

// -----------------------------------------------------------------------------
// Failure mapping
// -----------------------------------------------------------------------------

RentalTerminationReviewFailure _mapContractFailure(
  RentalContractDetailsFailure failure,
) {
  return switch (failure.type) {
    RentalContractDetailsFailureType.authenticationRequired =>
      RentalTerminationReviewFailure.authenticationRequired(),

    RentalContractDetailsFailureType.permissionDenied =>
      RentalTerminationReviewFailure.forbidden(),

    RentalContractDetailsFailureType.notFound =>
      RentalTerminationReviewFailure.notFound(),

    RentalContractDetailsFailureType.network =>
      RentalTerminationReviewFailure.network(),

    RentalContractDetailsFailureType.unavailable =>
      RentalTerminationReviewFailure.unavailable(),

    RentalContractDetailsFailureType.inconsistentResponse =>
      RentalTerminationReviewFailure.inconsistentResponse(),

    RentalContractDetailsFailureType.server =>
      RentalTerminationReviewFailure.server(),

    RentalContractDetailsFailureType.unexpected =>
      RentalTerminationReviewFailure.unknown(),
  };
}

RentalTerminationReviewFailure _mapTerminationReviewApiFailure(
  ApiFailure error,
) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return RentalTerminationReviewFailure.authenticationRequired();

    case 'RENTAL_TERMINATION_REQUEST_FORBIDDEN':
    case 'RENTAL_TERMINATION_DECISION_FORBIDDEN':
      return RentalTerminationReviewFailure.forbidden();

    case 'RENTAL_TERMINATION_REQUEST_NOT_FOUND':
      return RentalTerminationReviewFailure.notFound();

    case 'RENTAL_TERMINATION_ALREADY_DECIDED':
      return RentalTerminationReviewFailure.alreadyDecided();

    case 'RENTAL_TERMINATION_STATE_CONFLICT':
      return RentalTerminationReviewFailure.stateConflict();

    case 'RENTAL_TERMINATION_REQUEST_UNAVAILABLE':
    case 'RENTAL_TERMINATION_DECISION_UNAVAILABLE':
      return RentalTerminationReviewFailure.unavailable();

    case 'INVALID_RENTAL_TERMINATION_DECISION':
      return RentalTerminationReviewFailure.inconsistentResponse();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      RentalTerminationReviewFailure.authenticationRequired(),

    ApiFailureType.forbidden => RentalTerminationReviewFailure.forbidden(),

    ApiFailureType.notFound => RentalTerminationReviewFailure.notFound(),

    ApiFailureType.conflict => RentalTerminationReviewFailure.stateConflict(),

    ApiFailureType.network ||
    ApiFailureType.timeout => RentalTerminationReviewFailure.network(),

    ApiFailureType.server => RentalTerminationReviewFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => RentalTerminationReviewFailure.unavailable(),

    ApiFailureType.validation ||
    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse =>
      RentalTerminationReviewFailure.inconsistentResponse(),

    _ => RentalTerminationReviewFailure.unknown(),
  };
}

String? _normalizeOptionalText(String? value) {
  if (value == null) {
    return null;
  }

  final String normalized = value.trim();

  return normalized.isEmpty ? null : normalized;
}
