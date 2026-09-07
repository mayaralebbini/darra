import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_details_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_termination_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_details_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalTerminationContextLoader =
    Future<RentalTerminationRequestContext> Function(String contractId);

typedef RentalTerminationRequestExecutor =
    Future<RentalTerminationRequestResult> Function(
      RentalTerminationRequestCommand command,
    );

// -----------------------------------------------------------------------------
// Repository-backed boundaries
// -----------------------------------------------------------------------------

final rentalTerminationContextLoaderProvider =
    Provider<RentalTerminationContextLoader>((Ref ref) {
      return (String contractId) async {
        final RentalContractDetails details = await ref.read(
          rentalContractDetailsProvider(contractId).future,
        );

        return _terminationContextFromDetails(details);
      };
    });

final rentalTerminationRequestExecutorProvider =
    Provider<RentalTerminationRequestExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

      return repository.createTerminationRequest;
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
      } on RentalContractDetailsFailure catch (failure) {
        throw _mapContractDetailsFailure(failure);
      } on ApiFailure catch (error) {
        throw _mapTerminationApiFailure(error);
      } on FormatException {
        throw const RentalTerminationFailure.inconsistentResponse();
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

      state = RentalTerminationSubmissionState(
        isSubmitting: false,
        pendingCommand: null,
        result: result,
        failure: null,
      );

      ref.invalidate(rentalHomeProvider);
      ref.invalidate(rentalContractDetailsProvider(result.contractId));

      return result;
    } on RentalTerminationFailure catch (failure) {
      _setFailure(command: command, failure: failure);
      return null;
    } on ApiFailure catch (error) {
      _setFailure(command: command, failure: _mapTerminationApiFailure(error));
      return null;
    } on FormatException {
      _setFailure(
        command: command,
        failure: const RentalTerminationFailure.inconsistentResponse(),
      );
      return null;
    } catch (_) {
      _setFailure(
        command: command,
        failure: const RentalTerminationFailure.unknown(),
      );
      return null;
    }
  }

  void _setFailure({
    required RentalTerminationRequestCommand command,
    required RentalTerminationFailure failure,
  }) {
    state = RentalTerminationSubmissionState(
      isSubmitting: false,
      pendingCommand: failure.canRetry ? command : null,
      result: null,
      failure: failure,
    );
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
  requestConflict,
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

  const RentalTerminationFailure.requestConflict()
    : this._(RentalTerminationFailureType.requestConflict);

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
      RentalTerminationFailureType.requestConflict =>
        'This request can no longer be safely repeated. '
            'Please submit the termination request again.',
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
      RentalTerminationFailureType.requestConflict ||
      RentalTerminationFailureType.stateConflict ||
      RentalTerminationFailureType.inconsistentResponse => false,
    };
  }

  bool get isProtected {
    return switch (type) {
      RentalTerminationFailureType.authenticationRequired ||
      RentalTerminationFailureType.forbidden ||
      RentalTerminationFailureType.notFound => true,

      _ => false,
    };
  }

  @override
  String toString() {
    return 'RentalTerminationFailure(type: $type)';
  }
}

// -----------------------------------------------------------------------------
// Mapping + validation
// -----------------------------------------------------------------------------

RentalTerminationRequestContext _terminationContextFromDetails(
  RentalContractDetails details,
) {
  final String? otherPartyName = switch (details.role) {
    RentalContractRole.landlord => details.tenant?.fullName,
    RentalContractRole.tenant => details.landlord.fullName,
  };

  return RentalTerminationRequestContext(
    contractId: details.contractId,
    displayId: details.displayId,
    contractName: details.contractName,
    role: details.role,
    contractStatus: details.status,
    otherPartyName: otherPartyName,
    canRequestTermination: details.permissions.canRequestTermination,
    hasPendingTermination: details.hasPendingTermination,
  );
}

RentalTerminationFailure _mapContractDetailsFailure(
  RentalContractDetailsFailure failure,
) {
  return switch (failure.type) {
    RentalContractDetailsFailureType.authenticationRequired =>
      const RentalTerminationFailure.authenticationRequired(),

    RentalContractDetailsFailureType.permissionDenied =>
      const RentalTerminationFailure.forbidden(),

    RentalContractDetailsFailureType.notFound =>
      const RentalTerminationFailure.notFound(),

    RentalContractDetailsFailureType.network =>
      const RentalTerminationFailure.network(),

    RentalContractDetailsFailureType.unavailable =>
      const RentalTerminationFailure.unavailable(),

    RentalContractDetailsFailureType.inconsistentResponse =>
      const RentalTerminationFailure.inconsistentResponse(),

    RentalContractDetailsFailureType.server =>
      const RentalTerminationFailure.server(),

    RentalContractDetailsFailureType.unexpected =>
      const RentalTerminationFailure.unknown(),
  };
}

RentalTerminationFailure _mapTerminationApiFailure(ApiFailure error) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return const RentalTerminationFailure.authenticationRequired();

    case 'RENTAL_CONTRACT_FORBIDDEN':
    case 'RENTAL_TERMINATION_REQUEST_FORBIDDEN':
      return const RentalTerminationFailure.forbidden();

    case 'RENTAL_CONTRACT_NOT_FOUND':
    case 'RENTAL_TERMINATION_REQUEST_NOT_FOUND':
      return const RentalTerminationFailure.notFound();

    case 'INVALID_TERMINATION_REQUEST':
      return const RentalTerminationFailure.invalidRequest();

    case 'RENTAL_TERMINATION_ALREADY_PENDING':
      return const RentalTerminationFailure.alreadyPending();

    case 'IDEMPOTENCY_CONFLICT':
    case 'IDEMPOTENCY_KEY_REQUIRED':
      return const RentalTerminationFailure.requestConflict();

    case 'RENTAL_TERMINATION_STATE_CONFLICT':
      return const RentalTerminationFailure.stateConflict();

    case 'IDEMPOTENCY_IN_PROGRESS':
    case 'RENTAL_CONTRACT_UNAVAILABLE':
    case 'RENTAL_TERMINATION_REQUEST_UNAVAILABLE':
      return const RentalTerminationFailure.unavailable();
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired =>
      const RentalTerminationFailure.authenticationRequired(),

    ApiFailureType.forbidden => const RentalTerminationFailure.forbidden(),

    ApiFailureType.notFound => const RentalTerminationFailure.notFound(),

    ApiFailureType.validation =>
      const RentalTerminationFailure.invalidRequest(),

    ApiFailureType.conflict => const RentalTerminationFailure.stateConflict(),

    ApiFailureType.network ||
    ApiFailureType.timeout => const RentalTerminationFailure.network(),

    ApiFailureType.server => const RentalTerminationFailure.server(),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => const RentalTerminationFailure.unavailable(),

    ApiFailureType.invalidResponse || ApiFailureType.badResponse =>
      const RentalTerminationFailure.inconsistentResponse(),

    _ => const RentalTerminationFailure.unknown(),
  };
}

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
