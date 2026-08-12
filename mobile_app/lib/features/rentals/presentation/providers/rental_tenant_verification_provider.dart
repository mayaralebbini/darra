import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_tenant_verification_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTenantVerificationLoader =
    Future<RentalTenantVerificationRequest> Function(String requestId);

typedef RentalTenantVerificationApproveExecutor =
    Future<RentalTenantVerificationApproveResult> Function(String requestId);

typedef RentalTenantVerificationRejectExecutor =
    Future<RentalTenantVerificationRejectResult> Function(
      String requestId, {
      String? reason,
    });

final _rentalTenantVerificationMockStoreProvider =
    Provider<_RentalTenantVerificationMockStore>((ref) {
      return _RentalTenantVerificationMockStore();
    });

final rentalTenantVerificationLoaderProvider =
    Provider<RentalTenantVerificationLoader>((ref) {
      final _RentalTenantVerificationMockStore store = ref.read(
        _rentalTenantVerificationMockStoreProvider,
      );

      return store.load;
    });

final rentalTenantVerificationApproveExecutorProvider =
    Provider<RentalTenantVerificationApproveExecutor>((ref) {
      final _RentalTenantVerificationMockStore store = ref.read(
        _rentalTenantVerificationMockStoreProvider,
      );

      return store.approve;
    });

final rentalTenantVerificationRejectExecutorProvider =
    Provider<RentalTenantVerificationRejectExecutor>((ref) {
      final _RentalTenantVerificationMockStore store = ref.read(
        _rentalTenantVerificationMockStoreProvider,
      );

      return store.reject;
    });

final rentalTenantVerificationProvider =
    NotifierProvider<
      RentalTenantVerificationNotifier,
      RentalTenantVerificationState
    >(RentalTenantVerificationNotifier.new);

enum RentalTenantVerificationViewStatus {
  idle,
  loading,
  ready,
  deciding,
  failure,
}

enum RentalTenantVerificationDecision { approve, reject }

class RentalTenantVerificationState {
  const RentalTenantVerificationState._({
    required this.status,
    this.requestId,
    this.request,
    this.failure,
    this.activeDecision,
    this.feedbackMessage,
  });

  const RentalTenantVerificationState.idle()
    : this._(status: RentalTenantVerificationViewStatus.idle);

  const RentalTenantVerificationState.loading({
    required String requestId,
    RentalTenantVerificationRequest? request,
  }) : this._(
         status: RentalTenantVerificationViewStatus.loading,
         requestId: requestId,
         request: request,
       );

  RentalTenantVerificationState.ready({
    required RentalTenantVerificationRequest request,
    String? feedbackMessage,
  }) : this._(
         status: RentalTenantVerificationViewStatus.ready,
         requestId: request.requestId,
         request: request,
         feedbackMessage: feedbackMessage,
       );

  RentalTenantVerificationState.deciding({
    required RentalTenantVerificationRequest request,
    required RentalTenantVerificationDecision decision,
  }) : this._(
         status: RentalTenantVerificationViewStatus.deciding,
         requestId: request.requestId,
         request: request,
         activeDecision: decision,
       );

  const RentalTenantVerificationState.failed({
    required String requestId,
    required RentalTenantVerificationFailure failure,
    RentalTenantVerificationRequest? request,
  }) : this._(
         status: RentalTenantVerificationViewStatus.failure,
         requestId: requestId,
         request: request,
         failure: failure,
       );

  final RentalTenantVerificationViewStatus status;
  final String? requestId;
  final RentalTenantVerificationRequest? request;
  final RentalTenantVerificationFailure? failure;
  final RentalTenantVerificationDecision? activeDecision;
  final String? feedbackMessage;

  bool get isIdle {
    return status == RentalTenantVerificationViewStatus.idle;
  }

  bool get isLoading {
    return status == RentalTenantVerificationViewStatus.loading;
  }

  bool get isReady {
    return status == RentalTenantVerificationViewStatus.ready;
  }

  bool get isDeciding {
    return status == RentalTenantVerificationViewStatus.deciding;
  }

  bool get hasFailure {
    return status == RentalTenantVerificationViewStatus.failure;
  }

  bool get isBusy {
    return isLoading || isDeciding;
  }

  bool get isApproving {
    return activeDecision == RentalTenantVerificationDecision.approve;
  }

  bool get isRejecting {
    return activeDecision == RentalTenantVerificationDecision.reject;
  }

  bool get canApprove {
    return isReady && (request?.canApprove ?? false);
  }

  bool get canReject {
    return isReady && (request?.canReject ?? false);
  }

  bool get canRetry {
    return failure?.canRetry ?? false;
  }

  bool get hasProtectedData {
    return request != null;
  }
}

class RentalTenantVerificationNotifier
    extends Notifier<RentalTenantVerificationState> {
  @override
  RentalTenantVerificationState build() {
    return const RentalTenantVerificationState.idle();
  }

  Future<RentalTenantVerificationRequest?> load(
    String requestId, {
    bool force = false,
  }) async {
    final String normalizedRequestId = requestId.trim();

    if (normalizedRequestId.isEmpty) {
      state = RentalTenantVerificationState.failed(
        requestId: '',
        failure: RentalTenantVerificationFailure.notFound(),
      );

      return null;
    }

    if (state.isDeciding) {
      return null;
    }

    if (!force &&
        state.isReady &&
        state.requestId == normalizedRequestId &&
        state.request != null) {
      return state.request;
    }

    final RentalTenantVerificationRequest? previousRequest =
        state.requestId == normalizedRequestId ? state.request : null;

    state = RentalTenantVerificationState.loading(
      requestId: normalizedRequestId,
      request: previousRequest,
    );

    return _executeLoad(
      requestId: normalizedRequestId,
      fallbackRequest: previousRequest,
    );
  }

  Future<RentalTenantVerificationRequest?> retry() async {
    final String requestId = state.requestId?.trim() ?? '';

    if (requestId.isEmpty || state.isBusy) {
      return null;
    }

    return load(requestId, force: true);
  }

  Future<RentalTenantVerificationApproveResult?> approve() async {
    final RentalTenantVerificationRequest? currentRequest = state.request;

    if (currentRequest == null || state.isBusy || !currentRequest.canApprove) {
      return null;
    }

    state = RentalTenantVerificationState.deciding(
      request: currentRequest,
      decision: RentalTenantVerificationDecision.approve,
    );

    try {
      final RentalTenantVerificationApproveExecutor executor = ref.read(
        rentalTenantVerificationApproveExecutorProvider,
      );

      final RentalTenantVerificationApproveResult result = await executor(
        currentRequest.requestId,
      );

      _validateApproveResult(request: currentRequest, result: result);

      final RentalTenantVerificationRequest updatedRequest = currentRequest
          .copyWith(
            status: RentalTenantVerificationStatus.approved,
            permissions: const RentalTenantVerificationPermissions.readOnly(),
          );

      _synchronizeRentalHomeWithProcessedRequest(updatedRequest);

      state = RentalTenantVerificationState.ready(
        request: updatedRequest,
        feedbackMessage:
            'Tenant username approved. The contract is ready for tenant review.',
      );

      return result;
    } on RentalTenantVerificationFailure catch (failure) {
      await _handleDecisionFailure(request: currentRequest, failure: failure);

      return null;
    } catch (_) {
      _setFailure(
        requestId: currentRequest.requestId,
        fallbackRequest: currentRequest,
        failure: RentalTenantVerificationFailure.unexpected(),
      );

      return null;
    }
  }

  Future<RentalTenantVerificationRejectResult?> reject({String? reason}) async {
    final RentalTenantVerificationRequest? currentRequest = state.request;

    if (currentRequest == null || state.isBusy || !currentRequest.canReject) {
      return null;
    }

    final String normalizedReason = reason?.trim() ?? '';

    state = RentalTenantVerificationState.deciding(
      request: currentRequest,
      decision: RentalTenantVerificationDecision.reject,
    );

    try {
      final RentalTenantVerificationRejectExecutor executor = ref.read(
        rentalTenantVerificationRejectExecutorProvider,
      );

      final RentalTenantVerificationRejectResult result = await executor(
        currentRequest.requestId,
        reason: normalizedReason.isEmpty ? null : normalizedReason,
      );

      _validateRejectResult(request: currentRequest, result: result);

      final RentalTenantVerificationRequest updatedRequest = currentRequest
          .copyWith(
            status: RentalTenantVerificationStatus.rejected,
            permissions: const RentalTenantVerificationPermissions.readOnly(),
          );

      _synchronizeRentalHomeWithProcessedRequest(updatedRequest);

      state = RentalTenantVerificationState.ready(
        request: updatedRequest,
        feedbackMessage: 'Tenant username request rejected.',
      );

      return result;
    } on RentalTenantVerificationFailure catch (failure) {
      await _handleDecisionFailure(request: currentRequest, failure: failure);

      return null;
    } catch (_) {
      _setFailure(
        requestId: currentRequest.requestId,
        fallbackRequest: currentRequest,
        failure: RentalTenantVerificationFailure.unexpected(),
      );

      return null;
    }
  }

  Future<void> _handleDecisionFailure({
    required RentalTenantVerificationRequest request,
    required RentalTenantVerificationFailure failure,
  }) async {
    if (failure.shouldReloadAuthoritativeState) {
      state = RentalTenantVerificationState.loading(
        requestId: request.requestId,
        request: request,
      );

      await _executeLoad(
        requestId: request.requestId,
        fallbackRequest: request,
        feedbackMessage:
            'This verification request was refreshed to its latest status.',
      );

      return;
    }

    _setFailure(
      requestId: request.requestId,
      fallbackRequest: request,
      failure: failure,
    );
  }

  Future<RentalTenantVerificationRequest?> _executeLoad({
    required String requestId,
    RentalTenantVerificationRequest? fallbackRequest,
    String? feedbackMessage,
  }) async {
    try {
      final RentalTenantVerificationLoader loader = ref.read(
        rentalTenantVerificationLoaderProvider,
      );

      final RentalTenantVerificationRequest loadedRequest = await loader(
        requestId,
      );

      _validateLoadedRequest(requestedId: requestId, request: loadedRequest);

      _synchronizeRentalHomeWithProcessedRequest(loadedRequest);

      state = RentalTenantVerificationState.ready(
        request: loadedRequest,
        feedbackMessage: feedbackMessage,
      );

      return loadedRequest;
    } on RentalTenantVerificationFailure catch (failure) {
      _setFailure(
        requestId: requestId,
        fallbackRequest: fallbackRequest,
        failure: failure,
      );

      return null;
    } catch (_) {
      _setFailure(
        requestId: requestId,
        fallbackRequest: fallbackRequest,
        failure: RentalTenantVerificationFailure.unexpected(),
      );

      return null;
    }
  }

  void _setFailure({
    required String requestId,
    required RentalTenantVerificationFailure failure,
    RentalTenantVerificationRequest? fallbackRequest,
  }) {
    state = RentalTenantVerificationState.failed(
      requestId: requestId,
      failure: failure,
      request: failure.shouldHideProtectedData ? null : fallbackRequest,
    );
  }

  void clearFeedback() {
    if (!state.isReady || state.request == null) {
      return;
    }

    state = RentalTenantVerificationState.ready(request: state.request!);
  }

  void reset() {
    state = const RentalTenantVerificationState.idle();
  }

  void _synchronizeRentalHomeWithProcessedRequest(
    RentalTenantVerificationRequest request,
  ) {
    final RentalContractStatus? contractStatus = switch (request.status) {
      RentalTenantVerificationStatus.pending => null,
      RentalTenantVerificationStatus.approved =>
        RentalContractStatus.waitingForTenantReview,
      RentalTenantVerificationStatus.rejected =>
        RentalContractStatus.tenantVerificationRejected,
    };

    if (contractStatus == null) {
      return;
    }

    ref
        .read(rentalHomeStoreProvider.notifier)
        .synchronizeTenantVerificationDecision(
          requestId: request.requestId,
          contractId: request.contractId,
          contractStatus: contractStatus,
          linkedTenantName: request.isApproved
              ? request.requester.fullName
              : null,
        );
  }
}

void _validateLoadedRequest({
  required String requestedId,
  required RentalTenantVerificationRequest request,
}) {
  if (request.requestId.trim() != requestedId.trim()) {
    throw const RentalTenantVerificationFailure(
      type: RentalTenantVerificationFailureType.inconsistentResponse,
      message: 'The verification response does not match the requested record.',
    );
  }

  if (request.contractId.trim().isEmpty ||
      request.contractDisplayId.trim().isEmpty ||
      request.contractName.trim().isEmpty ||
      request.propertyName.trim().isEmpty) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (request.requester.userId.trim().isEmpty ||
      request.requester.username.trim().isEmpty ||
      request.requester.fullName.trim().isEmpty ||
      request.requester.initials.trim().isEmpty) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (request.status.isProcessed && request.permissions.canDecide) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }
}

void _validateApproveResult({
  required RentalTenantVerificationRequest request,
  required RentalTenantVerificationApproveResult result,
}) {
  if (result.requestId.trim() != request.requestId.trim() ||
      result.contractId.trim() != request.contractId.trim()) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (result.requestStatus != RentalTenantVerificationStatus.approved) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (result.contractStatus.trim() != 'WAITING_FOR_TENANT_REVIEW') {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (result.tenant.userId.trim() != request.requester.userId.trim() ||
      result.tenant.username.trim() != request.requester.username.trim()) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }
}

void _validateRejectResult({
  required RentalTenantVerificationRequest request,
  required RentalTenantVerificationRejectResult result,
}) {
  if (result.requestId.trim() != request.requestId.trim() ||
      result.contractId.trim() != request.contractId.trim()) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (result.requestStatus != RentalTenantVerificationStatus.rejected) {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }

  if (result.contractStatus.trim() != 'TENANT_VERIFICATION_REJECTED') {
    throw RentalTenantVerificationFailure.inconsistentResponse();
  }
}

class _RentalTenantVerificationMockStore {
  _RentalTenantVerificationMockStore()
    : _requests = <String, RentalTenantVerificationRequest>{
        'rental-link-request-001': RentalTenantVerificationRequest(
          requestId: 'rental-link-request-001',
          contractId: 'rental-contract-001',
          contractDisplayId: 'RNT-1001',
          contractName: 'Apartment 12 Rental',
          propertyName: 'Al Yasmeen Apartment',
          requester: const RentalTenantVerificationRequester(
            userId: 'user-tenant-001',
            username: 'tenant.demo',
            fullName: 'Demo Tenant',
            initials: 'DT',
          ),
          status: RentalTenantVerificationStatus.pending,
          requestedAt: DateTime.utc(2026, 8, 10, 9, 20),
          permissions: const RentalTenantVerificationPermissions(
            canApprove: true,
            canReject: true,
          ),
        ),
      };

  final Map<String, RentalTenantVerificationRequest> _requests;

  Future<RentalTenantVerificationRequest> load(String requestId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final RentalTenantVerificationRequest? request =
        _requests[requestId.trim()];

    if (request == null) {
      throw RentalTenantVerificationFailure.notFound();
    }

    return request;
  }

  Future<RentalTenantVerificationApproveResult> approve(
    String requestId,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final RentalTenantVerificationRequest currentRequest = _requireRequest(
      requestId,
    );

    if (!currentRequest.isPending) {
      throw RentalTenantVerificationFailure.alreadyProcessed();
    }

    if (!currentRequest.permissions.canApprove) {
      throw RentalTenantVerificationFailure.stateConflict();
    }

    final RentalTenantVerificationRequest updatedRequest = currentRequest
        .copyWith(
          status: RentalTenantVerificationStatus.approved,
          permissions: const RentalTenantVerificationPermissions.readOnly(),
        );

    _requests[currentRequest.requestId] = updatedRequest;

    return RentalTenantVerificationApproveResult(
      requestId: currentRequest.requestId,
      contractId: currentRequest.contractId,
      requestStatus: RentalTenantVerificationStatus.approved,
      contractStatus: 'WAITING_FOR_TENANT_REVIEW',
      tenant: RentalTenantVerificationTenant(
        userId: currentRequest.requester.userId,
        username: currentRequest.requester.username,
        fullName: currentRequest.requester.fullName,
      ),
    );
  }

  Future<RentalTenantVerificationRejectResult> reject(
    String requestId, {
    String? reason,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final RentalTenantVerificationRequest currentRequest = _requireRequest(
      requestId,
    );

    if (!currentRequest.isPending) {
      throw RentalTenantVerificationFailure.alreadyProcessed();
    }

    if (!currentRequest.permissions.canReject) {
      throw RentalTenantVerificationFailure.stateConflict();
    }

    final RentalTenantVerificationRequest updatedRequest = currentRequest
        .copyWith(
          status: RentalTenantVerificationStatus.rejected,
          permissions: const RentalTenantVerificationPermissions.readOnly(),
        );

    _requests[currentRequest.requestId] = updatedRequest;

    return RentalTenantVerificationRejectResult(
      requestId: currentRequest.requestId,
      contractId: currentRequest.contractId,
      requestStatus: RentalTenantVerificationStatus.rejected,
      contractStatus: 'TENANT_VERIFICATION_REJECTED',
    );
  }

  RentalTenantVerificationRequest _requireRequest(String requestId) {
    final RentalTenantVerificationRequest? request =
        _requests[requestId.trim()];

    if (request == null) {
      throw RentalTenantVerificationFailure.notFound();
    }

    return request;
  }
}
