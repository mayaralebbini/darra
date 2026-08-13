import 'package:darra_app/features/rentals/data/mock/rental_mock_catalog.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTerminationContextLoader =
    Future<RentalTerminationRequestContext> Function(String contractId);

typedef RentalTerminationRequestExecutor =
    Future<RentalTerminationRequestResult> Function(
      RentalTerminationRequestCommand command,
    );

// -----------------------------------------------------------------------------
// Temporary mock backend
// -----------------------------------------------------------------------------

final _rentalTerminationMockBackendProvider =
    Provider<_RentalTerminationMockBackend>((ref) {
      return _RentalTerminationMockBackend();
    });

// -----------------------------------------------------------------------------
// Replaceable backend-ready boundaries
// -----------------------------------------------------------------------------

final rentalTerminationContextLoaderProvider =
    Provider<RentalTerminationContextLoader>((ref) {
      final RentalHomeData? storedData = ref.watch(rentalHomeStoreProvider);

      return (String contractId) {
        return _mockLoadTerminationContext(contractId, storedData: storedData);
      };
    });

final rentalTerminationRequestExecutorProvider =
    Provider<RentalTerminationRequestExecutor>((ref) {
      final RentalHomeData? storedData = ref.watch(rentalHomeStoreProvider);

      final _RentalTerminationMockBackend backend = ref.watch(
        _rentalTerminationMockBackendProvider,
      );

      return (RentalTerminationRequestCommand command) {
        return backend.createTerminationRequest(
          command,
          storedData: storedData,
        );
      };
    });

// -----------------------------------------------------------------------------
// RNT-08 authoritative request context
// -----------------------------------------------------------------------------

final rentalTerminationRequestContextProvider = FutureProvider.autoDispose
    .family<RentalTerminationRequestContext, String>((ref, contractId) async {
      final String normalizedContractId = contractId.trim();

      if (normalizedContractId.isEmpty) {
        throw const RentalTerminationFailure.notFound();
      }

      final RentalTerminationContextLoader loader = ref.watch(
        rentalTerminationContextLoaderProvider,
      );

      try {
        final RentalTerminationRequestContext context = await loader(
          normalizedContractId,
        );

        _validateTerminationContext(
          context,
          expectedContractId: normalizedContractId,
        );

        return context;
      } on RentalTerminationFailure {
        rethrow;
      } catch (_) {
        throw const RentalTerminationFailure.unknown();
      }
    }, retry: (int retryCount, Object error) => null);

// -----------------------------------------------------------------------------
// RNT-08 submission controller
// -----------------------------------------------------------------------------

final rentalTerminationRequestControllerProvider =
    NotifierProvider<
      RentalTerminationRequestController,
      RentalTerminationSubmissionState
    >(RentalTerminationRequestController.new, isAutoDispose: true);

class RentalTerminationSubmissionState {
  const RentalTerminationSubmissionState({
    required this.isSubmitting,
    required this.pendingCommand,
    required this.result,
    required this.failure,
  });

  const RentalTerminationSubmissionState.initial()
    : isSubmitting = false,
      pendingCommand = null,
      result = null,
      failure = null;

  final bool isSubmitting;

  /// Preserved only while the same unresolved request may safely be retried.
  ///
  /// Retrying the same unresolved intentional mutation reuses the original
  /// Idempotency-Key.
  final RentalTerminationRequestCommand? pendingCommand;

  final RentalTerminationRequestResult? result;

  final RentalTerminationFailure? failure;

  bool get hasRetryableFailure {
    return failure?.canRetry == true && pendingCommand != null;
  }

  RentalTerminationSubmissionState copyWith({
    bool? isSubmitting,
    RentalTerminationRequestCommand? pendingCommand,
    bool clearPendingCommand = false,
    RentalTerminationRequestResult? result,
    bool clearResult = false,
    RentalTerminationFailure? failure,
    bool clearFailure = false,
  }) {
    return RentalTerminationSubmissionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      pendingCommand: clearPendingCommand
          ? null
          : pendingCommand ?? this.pendingCommand,
      result: clearResult ? null : result ?? this.result,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}

class RentalTerminationRequestController
    extends Notifier<RentalTerminationSubmissionState> {
  static int _idempotencySequence = 0;

  @override
  RentalTerminationSubmissionState build() {
    return const RentalTerminationSubmissionState.initial();
  }

  Future<RentalTerminationRequestResult?> submit({
    required String contractId,
    required String reason,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    final String normalizedContractId = contractId.trim();
    final String normalizedReason = reason.trim();

    if (normalizedContractId.isEmpty) {
      state = state.copyWith(
        failure: const RentalTerminationFailure.notFound(),
        clearPendingCommand: true,
        clearResult: true,
      );

      return null;
    }

    if (normalizedReason.isEmpty) {
      state = state.copyWith(
        failure: const RentalTerminationFailure.invalidRequest(),
        clearPendingCommand: true,
        clearResult: true,
      );

      return null;
    }

    final RentalTerminationRequestCommand command =
        _resolveCommandForSubmission(
          contractId: normalizedContractId,
          reason: normalizedReason,
        );

    return _execute(command);
  }

  Future<RentalTerminationRequestResult?> retry() async {
    if (state.isSubmitting || !state.hasRetryableFailure) {
      return null;
    }

    final RentalTerminationRequestCommand? command = state.pendingCommand;

    if (command == null) {
      return null;
    }

    return _execute(command);
  }

  void clearFailure() {
    if (state.failure == null) {
      return;
    }

    state = state.copyWith(clearFailure: true);
  }

  void reset() {
    state = const RentalTerminationSubmissionState.initial();
  }

  RentalTerminationRequestCommand _resolveCommandForSubmission({
    required String contractId,
    required String reason,
  }) {
    final RentalTerminationRequestCommand? pending = state.pendingCommand;

    final bool isSameUnresolvedSubmission =
        pending != null &&
        pending.contractId == contractId &&
        pending.reason == reason &&
        state.failure?.canRetry == true;

    if (isSameUnresolvedSubmission) {
      return pending;
    }

    return RentalTerminationRequestCommand(
      contractId: contractId,
      reason: reason,
      idempotencyKey: _newIdempotencyKey(contractId),
    );
  }

  Future<RentalTerminationRequestResult?> _execute(
    RentalTerminationRequestCommand command,
  ) async {
    state = state.copyWith(
      isSubmitting: true,
      pendingCommand: command,
      clearFailure: true,
      clearResult: true,
    );

    try {
      _validateTerminationCommand(command);

      final RentalTerminationRequestExecutor executor = ref.read(
        rentalTerminationRequestExecutorProvider,
      );

      final RentalTerminationRequestResult result = await executor(command);

      _validateTerminationResult(
        result,
        expectedContractId: command.contractId,
      );

      ref
          .read(rentalHomeStoreProvider.notifier)
          .synchronizeTerminationRequestCreated(
            contractId: result.contractId,
            contractStatus: result.contractStatus,
          );

      state = RentalTerminationSubmissionState(
        isSubmitting: false,
        pendingCommand: null,
        result: result,
        failure: null,
      );

      return result;
    } on RentalTerminationFailure catch (failure) {
      state = RentalTerminationSubmissionState(
        isSubmitting: false,
        pendingCommand: failure.canRetry ? command : null,
        result: null,
        failure: failure,
      );

      return null;
    } catch (_) {
      const RentalTerminationFailure failure =
          RentalTerminationFailure.unknown();

      state = RentalTerminationSubmissionState(
        isSubmitting: false,
        pendingCommand: command,
        result: null,
        failure: failure,
      );

      return null;
    }
  }

  String _newIdempotencyKey(String contractId) {
    _idempotencySequence += 1;

    final int timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;

    return 'rental-termination-$contractId-'
        '$timestamp-$_idempotencySequence';
  }
}

// -----------------------------------------------------------------------------
// Failure contract
// -----------------------------------------------------------------------------

enum RentalTerminationFailureType {
  invalidRequest,
  authenticationRequired,
  forbidden,
  notFound,
  alreadyPending,
  stateConflict,
  inconsistentResponse,
  network,
  unavailable,
  server,
  unknown,
}

class RentalTerminationFailure implements Exception {
  const RentalTerminationFailure._(this.type);

  const RentalTerminationFailure.invalidRequest()
    : this._(RentalTerminationFailureType.invalidRequest);

  const RentalTerminationFailure.authenticationRequired()
    : this._(RentalTerminationFailureType.authenticationRequired);

  const RentalTerminationFailure.forbidden()
    : this._(RentalTerminationFailureType.forbidden);

  const RentalTerminationFailure.notFound()
    : this._(RentalTerminationFailureType.notFound);

  const RentalTerminationFailure.alreadyPending()
    : this._(RentalTerminationFailureType.alreadyPending);

  const RentalTerminationFailure.stateConflict()
    : this._(RentalTerminationFailureType.stateConflict);

  const RentalTerminationFailure.inconsistentResponse()
    : this._(RentalTerminationFailureType.inconsistentResponse);

  const RentalTerminationFailure.network()
    : this._(RentalTerminationFailureType.network);

  const RentalTerminationFailure.unavailable()
    : this._(RentalTerminationFailureType.unavailable);

  const RentalTerminationFailure.server()
    : this._(RentalTerminationFailureType.server);

  const RentalTerminationFailure.unknown()
    : this._(RentalTerminationFailureType.unknown);

  final RentalTerminationFailureType type;

  String get message {
    return switch (type) {
      RentalTerminationFailureType.invalidRequest =>
        'Enter a reason for the termination request.',
      RentalTerminationFailureType.authenticationRequired =>
        'Your session has expired. Please sign in again.',
      RentalTerminationFailureType.forbidden =>
        'You are not allowed to request termination for this contract.',
      RentalTerminationFailureType.notFound =>
        'This rental contract could not be found.',
      RentalTerminationFailureType.alreadyPending =>
        'A termination request is already pending for this contract.',
      RentalTerminationFailureType.stateConflict =>
        'The contract changed and can no longer use this termination request.',
      RentalTerminationFailureType.inconsistentResponse =>
        'Termination information could not be displayed safely.',
      RentalTerminationFailureType.network =>
        'The termination request could not be sent. Check your connection.',
      RentalTerminationFailureType.unavailable =>
        'Contract termination is temporarily unavailable. Please try again.',
      RentalTerminationFailureType.server =>
        'The termination request could not be completed. Please try again.',
      RentalTerminationFailureType.unknown =>
        'Something went wrong while processing the termination request.',
    };
  }

  bool get canRetry {
    return switch (type) {
      RentalTerminationFailureType.network ||
      RentalTerminationFailureType.unavailable ||
      RentalTerminationFailureType.server ||
      RentalTerminationFailureType.unknown => true,

      RentalTerminationFailureType.invalidRequest ||
      RentalTerminationFailureType.authenticationRequired ||
      RentalTerminationFailureType.forbidden ||
      RentalTerminationFailureType.notFound ||
      RentalTerminationFailureType.alreadyPending ||
      RentalTerminationFailureType.stateConflict ||
      RentalTerminationFailureType.inconsistentResponse => false,
    };
  }

  bool get isProtected {
    return switch (type) {
      RentalTerminationFailureType.authenticationRequired ||
      RentalTerminationFailureType.forbidden ||
      RentalTerminationFailureType.notFound => true,

      RentalTerminationFailureType.invalidRequest ||
      RentalTerminationFailureType.alreadyPending ||
      RentalTerminationFailureType.stateConflict ||
      RentalTerminationFailureType.inconsistentResponse ||
      RentalTerminationFailureType.network ||
      RentalTerminationFailureType.unavailable ||
      RentalTerminationFailureType.server ||
      RentalTerminationFailureType.unknown => false,
    };
  }

  @override
  String toString() {
    return 'RentalTerminationFailure(type: $type)';
  }
}

// -----------------------------------------------------------------------------
// Temporary context loader
// -----------------------------------------------------------------------------

Future<RentalTerminationRequestContext> _mockLoadTerminationContext(
  String contractId, {
  required RentalHomeData? storedData,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 300));

  final RentalHomeData sourceData =
      storedData ?? RentalMockCatalog.homeData(DateTime.now());

  RentalContractSummary? contract;

  for (final RentalContractSummary item in sourceData.contracts) {
    if (item.contractId.trim() == contractId.trim()) {
      contract = item;
      break;
    }
  }

  if (contract == null) {
    throw const RentalTerminationFailure.notFound();
  }

  if (!contract.permissions.canOpen) {
    throw const RentalTerminationFailure.forbidden();
  }

  final bool hasPendingTermination =
      contract.status == RentalContractStatus.terminationRequested;

  return RentalTerminationRequestContext(
    contractId: contract.contractId,
    displayId: contract.displayId,
    contractName: contract.contractName,
    role: contract.role,
    contractStatus: contract.status,
    otherPartyName: contract.otherPartyName,
    canRequestTermination: contract.permissions.canRequestTermination,
    hasPendingTermination: hasPendingTermination,
  );
}

// -----------------------------------------------------------------------------
// Temporary mock backend
// -----------------------------------------------------------------------------

class _RentalTerminationMockBackend {
  final Map<String, _MockTerminationIdempotentEntry> _idempotentResults =
      <String, _MockTerminationIdempotentEntry>{};

  int _requestSequence = 0;

  Future<RentalTerminationRequestResult> createTerminationRequest(
    RentalTerminationRequestCommand command, {
    required RentalHomeData? storedData,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));

    _validateTerminationCommand(command);

    final _MockTerminationIdempotentEntry? existing =
        _idempotentResults[command.idempotencyKey];

    if (existing != null) {
      if (existing.contractId != command.contractId ||
          existing.reason != command.reason) {
        throw const RentalTerminationFailure.stateConflict();
      }

      return existing.result;
    }

    final RentalHomeData sourceData =
        storedData ?? RentalMockCatalog.homeData(DateTime.now());

    RentalContractSummary? contract;

    for (final RentalContractSummary item in sourceData.contracts) {
      if (item.contractId.trim() == command.contractId) {
        contract = item;
        break;
      }
    }

    if (contract == null) {
      throw const RentalTerminationFailure.notFound();
    }

    if (contract.status == RentalContractStatus.terminationRequested) {
      throw const RentalTerminationFailure.alreadyPending();
    }

    if (!contract.permissions.canRequestTermination) {
      throw const RentalTerminationFailure.forbidden();
    }

    _requestSequence += 1;

    final RentalTerminationRequestResult result =
        RentalTerminationRequestResult(
          requestId:
              'rental-termination-'
              '${_requestSequence.toString().padLeft(3, '0')}',
          contractId: contract.contractId,
          status: RentalTerminationRequestStatus.pending,
          contractStatus: RentalContractStatus.terminationRequested,
          requestedByRole: contract.role,
          requestedAt: DateTime.now().toUtc(),
        );

    _idempotentResults[command.idempotencyKey] =
        _MockTerminationIdempotentEntry(
          contractId: command.contractId,
          reason: command.reason,
          result: result,
        );

    return result;
  }
}

class _MockTerminationIdempotentEntry {
  const _MockTerminationIdempotentEntry({
    required this.contractId,
    required this.reason,
    required this.result,
  });

  final String contractId;
  final String reason;
  final RentalTerminationRequestResult result;
}

// -----------------------------------------------------------------------------
// Validation
// -----------------------------------------------------------------------------

void _validateTerminationContext(
  RentalTerminationRequestContext context, {
  required String expectedContractId,
}) {
  if (context.contractId.trim().isEmpty ||
      context.displayId.trim().isEmpty ||
      context.contractName.trim().isEmpty ||
      context.contractId.trim() != expectedContractId.trim()) {
    throw const RentalTerminationFailure.inconsistentResponse();
  }

  if (context.hasPendingTermination && context.canRequestTermination) {
    throw const RentalTerminationFailure.inconsistentResponse();
  }

  final bool statusMeansPending =
      context.contractStatus == RentalContractStatus.terminationRequested;

  if (statusMeansPending != context.hasPendingTermination) {
    throw const RentalTerminationFailure.inconsistentResponse();
  }
}

void _validateTerminationCommand(RentalTerminationRequestCommand command) {
  if (command.contractId.trim().isEmpty ||
      command.reason.trim().isEmpty ||
      command.idempotencyKey.trim().isEmpty) {
    throw const RentalTerminationFailure.invalidRequest();
  }

  if (command.reason != command.reason.trim()) {
    throw const RentalTerminationFailure.invalidRequest();
  }
}

void _validateTerminationResult(
  RentalTerminationRequestResult result, {
  required String expectedContractId,
}) {
  if (result.requestId.trim().isEmpty ||
      result.contractId.trim().isEmpty ||
      result.contractId.trim() != expectedContractId.trim()) {
    throw const RentalTerminationFailure.inconsistentResponse();
  }

  if (result.status != RentalTerminationRequestStatus.pending ||
      result.contractStatus != RentalContractStatus.terminationRequested) {
    throw const RentalTerminationFailure.inconsistentResponse();
  }
}
