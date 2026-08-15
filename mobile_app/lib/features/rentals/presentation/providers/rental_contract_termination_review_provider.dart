import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_review_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// -----------------------------------------------------------------------------
// RNT-09 - Review Contract Termination
// -----------------------------------------------------------------------------
//
// RNT-09 combines:
//
// GET /api/rentals/contracts/:contractId
// GET /api/rentals/contracts/:contractId/termination-request
//
// Decisions:
//
// PATCH /api/rental-termination-requests/:requestId/approve
// PATCH /api/rental-termination-requests/:requestId/reject
//
// Architecture rules:
//
// - NestJS is authoritative for request state and contract lifecycle.
// - The requester cannot decide their own request.
// - Flutter never turns PENDING into TERMINATED locally without a successful
//   backend result.
// - APPROVE must return APPROVED + TERMINATED.
// - REJECT must return REJECTED + TERMINATION_REJECTED.
// - Already-decided and state-conflict failures require authoritative reload.
// - No RNT-09-specific Idempotency-Key contract is invented.
// - Rejection note is optional and normalized by Flutter.
// - No payment, penalty, fee, settlement, or legal-signature behavior is
//   introduced here.
// -----------------------------------------------------------------------------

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
// Temporary mock backend
// -----------------------------------------------------------------------------

final _rentalTerminationReviewMockBackendProvider =
    Provider<_RentalTerminationReviewMockBackend>((ref) {
      return _RentalTerminationReviewMockBackend();
    });

// -----------------------------------------------------------------------------
// Replaceable backend-ready boundaries
// -----------------------------------------------------------------------------

final rentalTerminationReviewRequestLoaderProvider =
    Provider<RentalTerminationReviewRequestLoader>((ref) {
      final _RentalTerminationReviewMockBackend backend = ref.watch(
        _rentalTerminationReviewMockBackendProvider,
      );

      return (String contractId) {
        final RentalHomeData? storedData = ref.read(rentalHomeStoreProvider);

        return backend.loadRequest(contractId, storedData: storedData);
      };
    });

final rentalTerminationReviewApproveExecutorProvider =
    Provider<RentalTerminationReviewApproveExecutor>((ref) {
      final _RentalTerminationReviewMockBackend backend = ref.watch(
        _rentalTerminationReviewMockBackendProvider,
      );

      return (RentalTerminationApproveCommand command) {
        final RentalHomeData? storedData = ref.read(rentalHomeStoreProvider);

        return backend.approve(command, storedData: storedData);
      };
    });

final rentalTerminationReviewRejectExecutorProvider =
    Provider<RentalTerminationReviewRejectExecutor>((ref) {
      final _RentalTerminationReviewMockBackend backend = ref.watch(
        _rentalTerminationReviewMockBackendProvider,
      );

      return (RentalTerminationRejectCommand command) {
        final RentalHomeData? storedData = ref.read(rentalHomeStoreProvider);

        return backend.reject(command, storedData: storedData);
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

      ref
          .read(rentalHomeStoreProvider.notifier)
          .synchronizeTerminationReviewDecision(
            requestId: result.requestId,
            contractId: result.contractId,
            contractStatus: result.contractStatus,
          );

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: result,
        rejectionResult: null,
        failure: null,
      );

      ref.invalidate(rentalContractDetailsProvider(normalizedContractId));

      return result;
    } on RentalTerminationReviewFailure catch (failure) {
      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: null,
        failure: failure,
      );

      if (failure.requiresAuthoritativeReload) {
        _invalidateAuthoritativeData(
          contractId: normalizedContractId,
          requestId: normalizedRequestId,
        );
      }

      return null;
    } catch (_) {
      final RentalTerminationReviewFailure failure =
          RentalTerminationReviewFailure.unknown();

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: null,
        failure: failure,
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

    final String? normalizedNote = _normalizeOptionalText(note);

    final RentalTerminationRejectCommand command =
        RentalTerminationRejectCommand(
          requestId: normalizedRequestId,
          note: normalizedNote,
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

      ref
          .read(rentalHomeStoreProvider.notifier)
          .synchronizeTerminationReviewDecision(
            requestId: result.requestId,
            contractId: result.contractId,
            contractStatus: result.contractStatus,
          );

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: result,
        failure: null,
      );

      ref.invalidate(rentalContractDetailsProvider(normalizedContractId));

      return result;
    } on RentalTerminationReviewFailure catch (failure) {
      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: null,
        failure: failure,
      );

      if (failure.requiresAuthoritativeReload) {
        _invalidateAuthoritativeData(
          contractId: normalizedContractId,
          requestId: normalizedRequestId,
        );
      }

      return null;
    } catch (_) {
      final RentalTerminationReviewFailure failure =
          RentalTerminationReviewFailure.unknown();

      state = RentalTerminationReviewDecisionState(
        isSubmitting: false,
        action: null,
        approvalResult: null,
        rejectionResult: null,
        failure: failure,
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

  void _invalidateAuthoritativeData({
    required String contractId,
    required String requestId,
  }) {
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
// Temporary simulated backend
// -----------------------------------------------------------------------------

class _RentalTerminationReviewMockBackend {
  final Map<String, RentalTerminationReviewRequest> _requestsByContractId =
      <String, RentalTerminationReviewRequest>{};

  Future<RentalTerminationReviewRequest> loadRequest(
    String contractId, {
    required RentalHomeData? storedData,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));

    final RentalHomeData sourceData =
        storedData ?? RentalMockCatalog.homeData(DateTime.now());

    final RentalContractSummary contract = _requireContract(
      contractId,
      sourceData: sourceData,
    );

    if (!contract.permissions.canOpen) {
      throw RentalTerminationReviewFailure.forbidden();
    }

    final RentalTerminationReviewRequest? existing =
        _requestsByContractId[contract.contractId];

    if (existing != null) {
      return existing;
    }

    final RentalTerminationReviewRequest request = _seedRequest(
      contract,
      sourceData: sourceData,
    );

    _requestsByContractId[contract.contractId] = request;

    return request;
  }

  Future<RentalTerminationApprovalResult> approve(
    RentalTerminationApproveCommand command, {
    required RentalHomeData? storedData,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 520));

    if (command.requestId.trim().isEmpty) {
      throw RentalTerminationReviewFailure.notFound();
    }

    final RentalHomeData sourceData =
        storedData ?? RentalMockCatalog.homeData(DateTime.now());

    final RentalTerminationReviewRequest request = _resolveRequestById(
      command.requestId,
      sourceData: sourceData,
    );

    final RentalContractSummary contract = _requireContract(
      request.contractId,
      sourceData: sourceData,
    );

    if (!request.isPending) {
      throw RentalTerminationReviewFailure.alreadyDecided();
    }

    if (request.requester.role == contract.role) {
      throw RentalTerminationReviewFailure.forbidden();
    }

    if (contract.status != RentalContractStatus.terminationRequested) {
      throw RentalTerminationReviewFailure.stateConflict();
    }

    if (!request.permissions.canApprove ||
        !contract.permissions.canReviewTermination) {
      throw RentalTerminationReviewFailure.forbidden();
    }

    final DateTime now = DateTime.now().toUtc();

    final RentalTerminationReviewRequest updatedRequest =
        RentalTerminationReviewRequest(
          requestId: request.requestId,
          contractId: request.contractId,
          status: RentalTerminationRequestStatus.approved,
          requester: request.requester,
          reason: request.reason,
          requestedAt: request.requestedAt,
          permissions: const RentalTerminationReviewPermissions.none(),
          decision: RentalTerminationReviewDecision(
            status: RentalTerminationRequestStatus.approved,
            decidedAt: now,
            effectiveAt: now,
          ),
        );

    _requestsByContractId[request.contractId] = updatedRequest;

    return RentalTerminationApprovalResult(
      requestId: request.requestId,
      contractId: request.contractId,
      requestStatus: RentalTerminationRequestStatus.approved,
      contractStatus: RentalContractStatus.terminated,
      effectiveAt: now,
    );
  }

  Future<RentalTerminationRejectionResult> reject(
    RentalTerminationRejectCommand command, {
    required RentalHomeData? storedData,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 520));

    if (command.requestId.trim().isEmpty) {
      throw RentalTerminationReviewFailure.notFound();
    }

    final RentalHomeData sourceData =
        storedData ?? RentalMockCatalog.homeData(DateTime.now());

    final RentalTerminationReviewRequest request = _resolveRequestById(
      command.requestId,
      sourceData: sourceData,
    );

    final RentalContractSummary contract = _requireContract(
      request.contractId,
      sourceData: sourceData,
    );

    if (!request.isPending) {
      throw RentalTerminationReviewFailure.alreadyDecided();
    }

    if (request.requester.role == contract.role) {
      throw RentalTerminationReviewFailure.forbidden();
    }

    if (contract.status != RentalContractStatus.terminationRequested) {
      throw RentalTerminationReviewFailure.stateConflict();
    }

    if (!request.permissions.canReject ||
        !contract.permissions.canReviewTermination) {
      throw RentalTerminationReviewFailure.forbidden();
    }

    final DateTime now = DateTime.now().toUtc();

    final RentalTerminationReviewRequest updatedRequest =
        RentalTerminationReviewRequest(
          requestId: request.requestId,
          contractId: request.contractId,
          status: RentalTerminationRequestStatus.rejected,
          requester: request.requester,
          reason: request.reason,
          requestedAt: request.requestedAt,
          permissions: const RentalTerminationReviewPermissions.none(),
          decision: RentalTerminationReviewDecision(
            status: RentalTerminationRequestStatus.rejected,
            decidedAt: now,
            note: _normalizeOptionalText(command.note),
          ),
        );

    _requestsByContractId[request.contractId] = updatedRequest;

    return RentalTerminationRejectionResult(
      requestId: request.requestId,
      contractId: request.contractId,
      requestStatus: RentalTerminationRequestStatus.rejected,
      contractStatus: RentalContractStatus.terminationRejected,
      decidedAt: now,
    );
  }

  RentalTerminationReviewRequest _resolveRequestById(
    String requestId, {
    required RentalHomeData sourceData,
  }) {
    final String normalizedRequestId = requestId.trim();

    for (final RentalTerminationReviewRequest request
        in _requestsByContractId.values) {
      if (request.requestId.trim() == normalizedRequestId) {
        return request;
      }
    }

    for (final RentalContractSummary contract in sourceData.contracts) {
      final String candidateId = _requestIdForContract(
        contract,
        sourceData: sourceData,
      );

      if (candidateId == normalizedRequestId) {
        final RentalTerminationReviewRequest request = _seedRequest(
          contract,
          sourceData: sourceData,
        );

        _requestsByContractId[contract.contractId] = request;

        return request;
      }
    }

    throw RentalTerminationReviewFailure.notFound();
  }

  RentalTerminationReviewRequest _seedRequest(
    RentalContractSummary contract, {
    required RentalHomeData sourceData,
  }) {
    final RentalTerminationRequestStatus requestStatus =
        switch (contract.status) {
          RentalContractStatus.terminationRequested =>
            RentalTerminationRequestStatus.pending,
          RentalContractStatus.terminationRejected =>
            RentalTerminationRequestStatus.rejected,
          RentalContractStatus.terminated =>
            RentalTerminationRequestStatus.approved,
          _ => throw RentalTerminationReviewFailure.notFound(),
        };

    final RentalContractRole requesterRole =
        requestStatus == RentalTerminationRequestStatus.pending
        ? contract.permissions.canReviewTermination
              ? _oppositeRole(contract.role)
              : contract.role
        : _oppositeRole(contract.role);

    final RentalTerminationReviewRequester requester =
        RentalTerminationReviewRequester(
          userId: _mockRequesterUserId(
            requesterRole: requesterRole,
            currentRole: contract.role,
          ),
          role: requesterRole,
          fullName: _mockRequesterName(
            contract: contract,
            requesterRole: requesterRole,
          ),
        );

    final bool currentUserIsRequester = requesterRole == contract.role;

    final RentalTerminationReviewPermissions permissions =
        requestStatus == RentalTerminationRequestStatus.pending &&
            !currentUserIsRequester &&
            contract.permissions.canReviewTermination
        ? const RentalTerminationReviewPermissions(
            canApprove: true,
            canReject: true,
          )
        : const RentalTerminationReviewPermissions.none();

    final DateTime requestedAt = _requestCreatedAtForContract(
      contract,
      sourceData: sourceData,
    );

    final RentalTerminationReviewDecision? decision = switch (requestStatus) {
      RentalTerminationRequestStatus.pending => null,
      RentalTerminationRequestStatus.approved =>
        RentalTerminationReviewDecision(
          status: RentalTerminationRequestStatus.approved,
          decidedAt: requestedAt.add(const Duration(hours: 2)),
          effectiveAt: requestedAt.add(const Duration(hours: 2)),
        ),
      RentalTerminationRequestStatus.rejected =>
        RentalTerminationReviewDecision(
          status: RentalTerminationRequestStatus.rejected,
          decidedAt: requestedAt.add(const Duration(hours: 2)),
          note: 'The simulated rental contract should continue.',
        ),
    };

    return RentalTerminationReviewRequest(
      requestId: _requestIdForContract(contract, sourceData: sourceData),
      contractId: contract.contractId,
      status: requestStatus,
      requester: requester,
      reason:
          'The parties want to end the simulated rental relationship early.',
      requestedAt: requestedAt,
      permissions: permissions,
      decision: decision,
    );
  }

  RentalContractSummary _requireContract(
    String contractId, {
    required RentalHomeData sourceData,
  }) {
    final String normalizedContractId = contractId.trim();

    for (final RentalContractSummary contract in sourceData.contracts) {
      if (contract.contractId.trim() == normalizedContractId) {
        return contract;
      }
    }

    throw RentalTerminationReviewFailure.notFound();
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

  if (request.reason.trim().isEmpty) {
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

// -----------------------------------------------------------------------------
// Temporary mock helpers
// -----------------------------------------------------------------------------

String _requestIdForContract(
  RentalContractSummary contract, {
  required RentalHomeData sourceData,
}) {
  for (final RentalNeedsAttentionItem item in sourceData.needsAttention) {
    if (item.type == RentalNeedsAttentionType.terminationRequest &&
        item.contractId.trim() == contract.contractId.trim()) {
      final String? requestId = item.requestId;

      if (requestId != null && requestId.trim().isNotEmpty) {
        return requestId.trim();
      }
    }
  }

  if (contract.contractId == 'rental-contract-004') {
    return 'rental-termination-request-001';
  }

  return '${contract.contractId}-termination-request';
}

DateTime _requestCreatedAtForContract(
  RentalContractSummary contract, {
  required RentalHomeData sourceData,
}) {
  for (final RentalNeedsAttentionItem item in sourceData.needsAttention) {
    if (item.type == RentalNeedsAttentionType.terminationRequest &&
        item.contractId.trim() == contract.contractId.trim()) {
      return item.createdAt.toUtc();
    }
  }

  return DateTime.now().toUtc().subtract(const Duration(days: 1));
}

String _mockRequesterName({
  required RentalContractSummary contract,
  required RentalContractRole requesterRole,
}) {
  if (requesterRole != contract.role) {
    final String? otherPartyName = contract.otherPartyName;

    if (otherPartyName != null && otherPartyName.trim().isNotEmpty) {
      return otherPartyName.trim();
    }
  }

  return switch (requesterRole) {
    RentalContractRole.landlord => 'Demo Landlord',
    RentalContractRole.tenant => 'Demo Tenant',
  };
}

String _mockRequesterUserId({
  required RentalContractRole requesterRole,
  required RentalContractRole currentRole,
}) {
  final bool isCurrentUser = requesterRole == currentRole;

  return switch ((requesterRole, isCurrentUser)) {
    (RentalContractRole.landlord, true) => 'user-landlord-current',
    (RentalContractRole.landlord, false) => 'user-landlord-linked',
    (RentalContractRole.tenant, true) => 'user-tenant-current',
    (RentalContractRole.tenant, false) => 'user-tenant-linked',
  };
}

RentalContractRole _oppositeRole(RentalContractRole role) {
  return switch (role) {
    RentalContractRole.landlord => RentalContractRole.tenant,
    RentalContractRole.tenant => RentalContractRole.landlord,
  };
}

String? _normalizeOptionalText(String? value) {
  if (value == null) {
    return null;
  }

  final String normalized = value.trim();

  return normalized.isEmpty ? null : normalized;
}
