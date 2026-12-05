import 'package:darra_app/core/localization/l10n.dart';
import 'dart:convert';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/rentals/data/rentals_repository.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_home_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rentals_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef RentalContractCreateExecutor =
    Future<RentalContractCreateResult> Function(
      RentalContractCreateRequest request, {
      required String idempotencyKey,
    });

typedef RentalContractResubmitExecutor =
    Future<RentalContractResubmitResult> Function(
      RentalContractResubmitRequest request, {
      required String idempotencyKey,
    });

final rentalContractCreateExecutorProvider =
    Provider<RentalContractCreateExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

      return repository.createContract;
    });

final rentalContractResubmitExecutorProvider =
    Provider<RentalContractResubmitExecutor>((Ref ref) {
      final RentalsRepository repository = ref.watch(rentalsRepositoryProvider);

      return repository.resubmitContract;
    });

final rentalContractSubmissionProvider =
    NotifierProvider<
      RentalContractSubmissionNotifier,
      RentalContractSubmissionState
    >(RentalContractSubmissionNotifier.new);

enum RentalContractSubmissionStatus {
  idle,
  submitting,
  createSuccess,
  resubmitSuccess,
  failure,
}

class RentalContractSubmissionState {
  const RentalContractSubmissionState._({
    required this.status,
    this.mode,
    this.createResult,
    this.resubmitResult,
    this.failure,
    this.idempotencyKey,
  });

  const RentalContractSubmissionState.idle()
    : this._(status: RentalContractSubmissionStatus.idle);

  const RentalContractSubmissionState.submitting({
    required RentalContractSubmissionMode mode,
    required String idempotencyKey,
  }) : this._(
         status: RentalContractSubmissionStatus.submitting,
         mode: mode,
         idempotencyKey: idempotencyKey,
       );

  const RentalContractSubmissionState.createSucceeded({
    required RentalContractCreateResult result,
    required String idempotencyKey,
  }) : this._(
         status: RentalContractSubmissionStatus.createSuccess,
         mode: RentalContractSubmissionMode.create,
         createResult: result,
         idempotencyKey: idempotencyKey,
       );

  const RentalContractSubmissionState.resubmitSucceeded({
    required RentalContractResubmitResult result,
    required String idempotencyKey,
  }) : this._(
         status: RentalContractSubmissionStatus.resubmitSuccess,
         mode: RentalContractSubmissionMode.resubmit,
         resubmitResult: result,
         idempotencyKey: idempotencyKey,
       );

  const RentalContractSubmissionState.failed({
    required RentalContractSubmissionMode? mode,
    required RentalContractSubmissionFailure failure,
    String? idempotencyKey,
  }) : this._(
         status: RentalContractSubmissionStatus.failure,
         mode: mode,
         failure: failure,
         idempotencyKey: idempotencyKey,
       );

  final RentalContractSubmissionStatus status;
  final RentalContractSubmissionMode? mode;

  final RentalContractCreateResult? createResult;
  final RentalContractResubmitResult? resubmitResult;

  final RentalContractSubmissionFailure? failure;
  final String? idempotencyKey;

  bool get isIdle => status == RentalContractSubmissionStatus.idle;

  bool get isSubmitting => status == RentalContractSubmissionStatus.submitting;

  bool get hasSucceeded =>
      status == RentalContractSubmissionStatus.createSuccess ||
      status == RentalContractSubmissionStatus.resubmitSuccess;

  bool get hasCreateSucceeded =>
      status == RentalContractSubmissionStatus.createSuccess;

  bool get hasResubmitSucceeded =>
      status == RentalContractSubmissionStatus.resubmitSuccess;

  bool get hasFailure => status == RentalContractSubmissionStatus.failure;

  bool get canRetry {
    final RentalContractSubmissionFailure? currentFailure = failure;

    if (currentFailure == null) {
      return false;
    }

    return _shouldReuseIdempotencyKey(currentFailure);
  }

  bool get requiresAuthoritativeRefresh =>
      failure?.requiresAuthoritativeRefresh ?? false;

  String? get feedbackMessage {
    if (hasCreateSucceeded) {
      return L10n.current.contractSavedSuccessfully;
    }

    if (hasResubmitSucceeded) {
      return L10n.current.contractUpdatedSentToTenant;
    }

    return failure?.message;
  }
}

class RentalContractSubmissionNotifier
    extends Notifier<RentalContractSubmissionState> {
  _PendingRentalSubmission? _retrySubmission;
  int _idempotencySequence = 0;

  @override
  RentalContractSubmissionState build() {
    return const RentalContractSubmissionState.idle();
  }

  Future<RentalContractCreateResult?> create(RentalContractDraft draft) async {
    if (state.isSubmitting) {
      return null;
    }

    late final RentalContractCreateRequest request;

    try {
      request = RentalContractCreateRequest.fromDraft(draft);
    } on RentalContractSubmissionFailure catch (failure) {
      _retrySubmission = null;

      state = RentalContractSubmissionState.failed(
        mode: RentalContractSubmissionMode.create,
        failure: failure,
      );

      return null;
    } catch (_) {
      _retrySubmission = null;

      state = RentalContractSubmissionState.failed(
        mode: RentalContractSubmissionMode.create,
        failure: _unexpectedFailure(),
      );

      return null;
    }

    final String fingerprint = _createFingerprint(request);

    final _PendingRentalSubmission pending = _resolvePendingSubmission(
      mode: RentalContractSubmissionMode.create,
      fingerprint: fingerprint,
    );

    state = RentalContractSubmissionState.submitting(
      mode: RentalContractSubmissionMode.create,
      idempotencyKey: pending.idempotencyKey,
    );

    try {
      final RentalContractCreateExecutor executor = ref.read(
        rentalContractCreateExecutorProvider,
      );

      final RentalContractCreateResult result = await executor(
        request,
        idempotencyKey: pending.idempotencyKey,
      );

      _validateCreateResultAgainstRequest(request: request, result: result);

      _retrySubmission = null;

      state = RentalContractSubmissionState.createSucceeded(
        result: result,
        idempotencyKey: pending.idempotencyKey,
      );

      ref.invalidate(rentalHomeProvider);

      return result;
    } on RentalContractSubmissionFailure catch (failure) {
      _handleFailure(pending: pending, failure: failure);

      return null;
    } on ApiFailure catch (error) {
      _handleFailure(
        pending: pending,
        failure: _mapSubmissionApiFailure(
          error,
          mode: RentalContractSubmissionMode.create,
        ),
      );

      return null;
    } on FormatException {
      _handleFailure(
        pending: pending,
        failure: RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.inconsistentResponse,
          message: L10n.current.invalidContractResponse,
        ),
      );

      return null;
    } catch (_) {
      _handleFailure(pending: pending, failure: _unexpectedFailure());

      return null;
    }
  }

  Future<RentalContractResubmitResult?> resubmit(
    RentalContractDraft draft, {
    List<String>? attachmentIds,
  }) async {
    if (state.isSubmitting) {
      return null;
    }

    late final RentalContractResubmitRequest request;

    try {
      request = RentalContractResubmitRequest.fromDraft(
        draft,
        attachmentIds: attachmentIds,
      );
    } on RentalContractSubmissionFailure catch (failure) {
      _retrySubmission = null;

      state = RentalContractSubmissionState.failed(
        mode: RentalContractSubmissionMode.resubmit,
        failure: failure,
      );

      return null;
    } catch (_) {
      _retrySubmission = null;

      state = RentalContractSubmissionState.failed(
        mode: RentalContractSubmissionMode.resubmit,
        failure: _unexpectedFailure(),
      );

      return null;
    }

    final String fingerprint = _resubmitFingerprint(request);

    final _PendingRentalSubmission pending = _resolvePendingSubmission(
      mode: RentalContractSubmissionMode.resubmit,
      fingerprint: fingerprint,
    );

    state = RentalContractSubmissionState.submitting(
      mode: RentalContractSubmissionMode.resubmit,
      idempotencyKey: pending.idempotencyKey,
    );

    try {
      final RentalContractResubmitExecutor executor = ref.read(
        rentalContractResubmitExecutorProvider,
      );

      final RentalContractResubmitResult result = await executor(
        request,
        idempotencyKey: pending.idempotencyKey,
      );

      _validateResubmitResultAgainstRequest(request: request, result: result);

      _retrySubmission = null;

      state = RentalContractSubmissionState.resubmitSucceeded(
        result: result,
        idempotencyKey: pending.idempotencyKey,
      );

      ref.invalidate(rentalHomeProvider);
      return result;
    } on RentalContractSubmissionFailure catch (failure) {
      _handleFailure(pending: pending, failure: failure);

      return null;
    } on ApiFailure catch (error) {
      _handleFailure(
        pending: pending,
        failure: _mapSubmissionApiFailure(
          error,
          mode: RentalContractSubmissionMode.resubmit,
        ),
      );

      return null;
    } on FormatException {
      _handleFailure(
        pending: pending,
        failure: RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.inconsistentResponse,
          message: L10n.current.invalidContractResponse,
        ),
      );

      return null;
    } catch (_) {
      _handleFailure(pending: pending, failure: _unexpectedFailure());

      return null;
    }
  }

  _PendingRentalSubmission _resolvePendingSubmission({
    required RentalContractSubmissionMode mode,
    required String fingerprint,
  }) {
    final _PendingRentalSubmission? retrySubmission = _retrySubmission;

    final bool canReusePreviousSubmission =
        retrySubmission != null &&
        retrySubmission.mode == mode &&
        retrySubmission.fingerprint == fingerprint;

    if (canReusePreviousSubmission) {
      return retrySubmission;
    }

    return _PendingRentalSubmission(
      mode: mode,
      fingerprint: fingerprint,
      idempotencyKey: _generateIdempotencyKey(mode),
    );
  }

  void _handleFailure({
    required _PendingRentalSubmission pending,
    required RentalContractSubmissionFailure failure,
  }) {
    if (_shouldReuseIdempotencyKey(failure)) {
      _retrySubmission = pending;
    } else {
      _retrySubmission = null;
    }

    state = RentalContractSubmissionState.failed(
      mode: pending.mode,
      failure: failure,
      idempotencyKey: _shouldReuseIdempotencyKey(failure)
          ? pending.idempotencyKey
          : null,
    );
  }

  void clearFeedback() {
    if (state.isSubmitting) {
      return;
    }

    final RentalContractSubmissionFailure? failure = state.failure;

    if (failure == null || !_shouldReuseIdempotencyKey(failure)) {
      _retrySubmission = null;
    }

    state = const RentalContractSubmissionState.idle();
  }

  void reset() {
    _retrySubmission = null;
    state = const RentalContractSubmissionState.idle();
  }

  String _generateIdempotencyKey(RentalContractSubmissionMode mode) {
    final int timestamp = DateTime.now().microsecondsSinceEpoch;

    _idempotencySequence += 1;

    final String prefix = switch (mode) {
      RentalContractSubmissionMode.create => 'rental-create',
      RentalContractSubmissionMode.resubmit => 'rental-resubmit',
    };

    return '$prefix-$timestamp-$_idempotencySequence';
  }
}

class _PendingRentalSubmission {
  const _PendingRentalSubmission({
    required this.mode,
    required this.fingerprint,
    required this.idempotencyKey,
  });

  final RentalContractSubmissionMode mode;
  final String fingerprint;
  final String idempotencyKey;
}

String _createFingerprint(RentalContractCreateRequest request) {
  return jsonEncode(<String, dynamic>{
    'mode': 'CREATE',
    'body': request.toJson(),
  });
}

String _resubmitFingerprint(RentalContractResubmitRequest request) {
  return jsonEncode(<String, dynamic>{
    'mode': 'RESUBMIT',
    'contractId': request.contractId,
    'body': request.toJson(),
  });
}

bool _shouldReuseIdempotencyKey(RentalContractSubmissionFailure failure) {
  return switch (failure.type) {
    RentalContractSubmissionFailureType.unavailable ||
    RentalContractSubmissionFailureType.network ||
    RentalContractSubmissionFailureType.server ||
    RentalContractSubmissionFailureType.inconsistentResponse ||
    RentalContractSubmissionFailureType.unknown => true,

    RentalContractSubmissionFailureType.invalidDraft ||
    RentalContractSubmissionFailureType.invalidContractId ||
    RentalContractSubmissionFailureType.authenticationRequired ||
    RentalContractSubmissionFailureType.forbidden ||
    RentalContractSubmissionFailureType.notFound ||
    RentalContractSubmissionFailureType.revisionConflict ||
    RentalContractSubmissionFailureType.stateConflict ||
    RentalContractSubmissionFailureType.validationFailed => false,
  };
}

void _validateCreateResultAgainstRequest({
  required RentalContractCreateRequest request,
  required RentalContractCreateResult result,
}) {
  if (result.contractName.trim() != request.contractName.trim()) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.savedContractMismatch,
    );
  }

  if (!_sameDate(result.startDate, request.startDate) ||
      !_sameDate(result.endDate, request.endDate)) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.savedDatesMismatch,
    );
  }

  final double? requestedRent = request.monthlyRent;
  final int? requestedFrequency = request.paymentFrequencyMonths;

  if (requestedRent != null && requestedFrequency != null) {
    if (result.monthlyRent == null ||
        !_approximatelyEqual(result.monthlyRent!, requestedRent)) {
      throw RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.inconsistentResponse,
        message: L10n.current.savedRentMismatch,
      );
    }

    if (result.paymentFrequencyMonths != requestedFrequency) {
      throw RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.inconsistentResponse,
        message: L10n.current.savedFrequencyMismatch,
      );
    }

    if (!_approximatelyEqual(
      result.scheduledPaymentAmount,
      requestedRent * requestedFrequency,
    )) {
      throw RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.inconsistentResponse,
        message: L10n.current.unexpectedScheduledAmount,
      );
    }
  } else {
    // DAY / WEEK: the backend owns the schedule; check the saved price.
    final double? requestedPrice = request.pricing.unitPrice;
    final double? savedPrice = result.pricing?.unitPrice;

    if (requestedPrice == null ||
        savedPrice == null ||
        !_approximatelyEqual(savedPrice, requestedPrice) ||
        result.pricing?.pricingUnit != request.pricing.pricingUnit) {
      throw RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.inconsistentResponse,
        message: L10n.current.savedRentMismatch,
      );
    }
  }

  if (result.upfront.received != request.upfront.received) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.savedUpfrontStateMismatch,
    );
  }

  if (!_approximatelyEqual(result.upfront.amount, request.upfront.amount)) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.savedUpfrontAmountMismatch,
    );
  }
}

void _validateResubmitResultAgainstRequest({
  required RentalContractResubmitRequest request,
  required RentalContractResubmitResult result,
}) {
  if (result.contractId.trim() != request.contractId.trim()) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.resubmissionDifferentContract,
    );
  }

  if (result.revisionNumber <= request.expectedRevisionNumber) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.noNewerRevision,
    );
  }

  final double? requestedRent = request.monthlyRent;
  final int? requestedFrequency = request.paymentFrequencyMonths;

  if (requestedRent != null &&
      requestedFrequency != null &&
      !_approximatelyEqual(
        result.scheduledPaymentAmount,
        requestedRent * requestedFrequency,
      )) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.unexpectedScheduledAmount,
    );
  }
}

RentalContractSubmissionFailure _mapSubmissionApiFailure(
  ApiFailure error, {
  required RentalContractSubmissionMode mode,
}) {
  switch (error.code) {
    case 'AUTHENTICATION_REQUIRED':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.authenticationRequired,
        message: error.message,
        stableCode: error.code,
      );

    case 'RENTAL_CONTRACT_CREATION_FORBIDDEN':
    case 'RENTAL_CONTRACT_RESUBMIT_FORBIDDEN':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.forbidden,
        message: error.message,
        stableCode: error.code,
      );

    case 'RENTAL_CONTRACT_NOT_FOUND':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.notFound,
        message: error.message,
        stableCode: error.code,
      );

    case 'RENTAL_REVISION_CONFLICT':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.revisionConflict,
        message: error.message,
        stableCode: error.code,
      );

    case 'RENTAL_CONTRACT_STATE_CONFLICT':
    case 'RENTAL_CONTRACT_CREATION_CONFLICT':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.stateConflict,
        message: error.message,
        stableCode: error.code,
      );

    case 'INVALID_RENTAL_CONTRACT':
    case 'INVALID_RENTAL_CONTRACT_REVISION':
    case 'RENTAL_CONTRACT_VALIDATION_FAILED':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.validationFailed,
        message: error.message,
        stableCode: error.code,
      );

    case 'IDEMPOTENCY_KEY_REQUIRED':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.validationFailed,
        message: L10n.current.submissionNotPreparedSafely,
        stableCode: error.code,
      );

    case 'RENTAL_CONTRACT_CREATION_FAILED':
    case 'RENTAL_CONTRACT_RESUBMIT_FAILED':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.server,
        message: L10n.current.contractCouldNotSaveNow,
        stableCode: error.code,
      );

    case 'IDEMPOTENCY_IN_PROGRESS':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.unavailable,
        message: L10n.current.previousSubmissionProcessing,
        stableCode: error.code,
      );

    case 'IDEMPOTENCY_CONFLICT':
      return RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.stateConflict,
        message: L10n.current.submissionNotRepeatable,
        stableCode: error.code,
      );
  }

  return switch (error.type) {
    ApiFailureType.authenticationRequired => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.authenticationRequired,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.forbidden => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.forbidden,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.notFound => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.notFound,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.validation => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.conflict => RentalContractSubmissionFailure(
      type: mode == RentalContractSubmissionMode.resubmit
          ? RentalContractSubmissionFailureType.stateConflict
          : RentalContractSubmissionFailureType.stateConflict,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.network ||
    ApiFailureType.timeout => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.network,
      message: L10n.current.checkConnectionTryAgain,
      stableCode: error.code,
    ),

    ApiFailureType.server => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.server,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.unavailable ||
    ApiFailureType.rateLimited => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unavailable,
      message: error.message,
      stableCode: error.code,
    ),

    ApiFailureType.invalidResponse ||
    ApiFailureType.badResponse => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: L10n.current.invalidContractResponse,
      stableCode: error.code,
    ),

    _ => RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unknown,
      message: error.message,
      stableCode: error.code,
    ),
  };
}

RentalContractSubmissionFailure _unexpectedFailure() {
  return RentalContractSubmissionFailure(
    type: RentalContractSubmissionFailureType.unknown,
    message: L10n.current.somethingWentWrongTryAgain,
  );
}

bool _sameDate(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

bool _approximatelyEqual(double first, double second) {
  return (first - second).abs() <= 0.000001;
}
