import 'dart:convert';

import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_submission_models.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';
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
    Provider<RentalContractCreateExecutor>((ref) {
      return _mockCreateRentalContract;
    });

final rentalContractResubmitExecutorProvider =
    Provider<RentalContractResubmitExecutor>((ref) {
      return _mockResubmitRentalContract;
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

  /// Internal request key used for duplicate protection.
  ///
  /// It is part of state so automated tests can verify that an unresolved
  /// retry reuses the same key. It must never be shown as user-facing data.
  final String? idempotencyKey;

  bool get isIdle {
    return status == RentalContractSubmissionStatus.idle;
  }

  bool get isSubmitting {
    return status == RentalContractSubmissionStatus.submitting;
  }

  bool get hasSucceeded {
    return status == RentalContractSubmissionStatus.createSuccess ||
        status == RentalContractSubmissionStatus.resubmitSuccess;
  }

  bool get hasCreateSucceeded {
    return status == RentalContractSubmissionStatus.createSuccess;
  }

  bool get hasResubmitSucceeded {
    return status == RentalContractSubmissionStatus.resubmitSuccess;
  }

  bool get hasFailure {
    return status == RentalContractSubmissionStatus.failure;
  }

  bool get canRetry {
    final RentalContractSubmissionFailure? currentFailure = failure;

    if (currentFailure == null) {
      return false;
    }

    return _shouldReuseIdempotencyKey(currentFailure);
  }

  bool get requiresAuthoritativeRefresh {
    return failure?.requiresAuthoritativeRefresh ?? false;
  }

  String? get feedbackMessage {
    if (hasCreateSucceeded) {
      return 'Contract saved successfully.';
    }

    if (hasResubmitSucceeded) {
      return 'Contract updated and sent to the tenant for review.';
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

      return result;
    } on RentalContractSubmissionFailure catch (failure) {
      _handleFailure(pending: pending, failure: failure);

      return null;
    } catch (_) {
      final RentalContractSubmissionFailure failure = _unexpectedFailure();

      _handleFailure(pending: pending, failure: failure);

      return null;
    }
  }

  Future<RentalContractResubmitResult?> resubmit(
    RentalContractDraft draft,
  ) async {
    if (state.isSubmitting) {
      return null;
    }

    late final RentalContractResubmitRequest request;

    try {
      request = RentalContractResubmitRequest.fromDraft(draft);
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

      return result;
    } on RentalContractSubmissionFailure catch (failure) {
      _handleFailure(pending: pending, failure: failure);

      return null;
    } catch (_) {
      final RentalContractSubmissionFailure failure = _unexpectedFailure();

      _handleFailure(pending: pending, failure: failure);

      return null;
    }
  }

  _PendingRentalSubmission _resolvePendingSubmission({
    required RentalContractSubmissionMode mode,
    required String fingerprint,
  }) {
    final _PendingRentalSubmission? retrySubmission = _retrySubmission;

    // _retrySubmission is retained only after a failure whose backend outcome
    // may be unknown. Clearing visible feedback must not convert that same
    // unresolved mutation into a new request with a new Idempotency-Key.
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

  /// Clears both visible state and any unresolved retry request.
  ///
  /// Do not call this immediately after Create success if RNT-04 still needs
  /// the create result. RNT-04 owns when that success payload is consumed.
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
    // The backend outcome may be unknown. Retrying the same intentional
    // submission must therefore reuse the same key.
    RentalContractSubmissionFailureType.unavailable ||
    RentalContractSubmissionFailureType.network ||
    RentalContractSubmissionFailureType.server ||
    RentalContractSubmissionFailureType.inconsistentResponse ||
    RentalContractSubmissionFailureType.unknown => true,

    // These failures tell us that the current request should not simply
    // be repeated as the same unresolved mutation.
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
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message:
          'The saved contract response does not match the reviewed contract.',
    );
  }

  if (!_sameDate(result.startDate, request.startDate) ||
      !_sameDate(result.endDate, request.endDate)) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The saved contract dates do not match the reviewed contract.',
    );
  }

  if (!_approximatelyEqual(result.monthlyRent, request.monthlyRent)) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The saved monthly rent does not match the reviewed contract.',
    );
  }

  if (result.paymentFrequencyMonths != request.paymentFrequencyMonths) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message:
          'The saved payment frequency does not match the reviewed contract.',
    );
  }

  final double expectedScheduledAmount =
      request.monthlyRent * request.paymentFrequencyMonths;

  if (!_approximatelyEqual(
    result.scheduledPaymentAmount,
    expectedScheduledAmount,
  )) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The backend returned an unexpected scheduled payment amount.',
    );
  }

  if (result.upfront.received != request.upfront.received) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message:
          'The saved upfront-payment state does not match the reviewed contract.',
    );
  }

  if (!_approximatelyEqual(result.upfront.amount, request.upfront.amount)) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The saved upfront amount does not match the reviewed contract.',
    );
  }
}

void _validateResubmitResultAgainstRequest({
  required RentalContractResubmitRequest request,
  required RentalContractResubmitResult result,
}) {
  if (result.contractId.trim() != request.contractId.trim()) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The resubmission response belongs to a different contract.',
    );
  }

  if (result.revisionNumber <= request.expectedRevisionNumber) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The backend did not return a newer contract revision.',
    );
  }

  final double expectedScheduledAmount =
      request.monthlyRent * request.paymentFrequencyMonths;

  if (!_approximatelyEqual(
    result.scheduledPaymentAmount,
    expectedScheduledAmount,
  )) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.inconsistentResponse,
      message: 'The backend returned an unexpected scheduled payment amount.',
    );
  }
}

RentalContractSubmissionFailure _unexpectedFailure() {
  return const RentalContractSubmissionFailure(
    type: RentalContractSubmissionFailureType.unknown,
    message: 'Something went wrong. Please try again.',
  );
}

Future<RentalContractCreateResult> _mockCreateRentalContract(
  RentalContractCreateRequest request, {
  required String idempotencyKey,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 700));

  final double expectedScheduledPayment =
      request.monthlyRent * request.paymentFrequencyMonths;

  final _MockAuthoritativeScheduleResult scheduleResult =
      _buildMockAuthoritativeSchedule(
        startDate: request.startDate,
        endDate: request.endDate,
        monthlyRent: request.monthlyRent,
        paymentFrequencyMonths: request.paymentFrequencyMonths,
        upfrontReceived: request.upfront.received,
        upfrontAmount: request.upfront.amount,
      );

  final String suffix = _mockSuffixFrom(idempotencyKey);

  return RentalContractCreateResult(
    contractId: 'rental-contract-$suffix',
    displayId: 'RNT-$suffix',
    contractName: request.contractName,
    status: RentalContractStatus.draft,
    revisionNumber: 1,
    monthlyRent: request.monthlyRent,
    paymentFrequencyMonths: request.paymentFrequencyMonths,
    scheduledPaymentAmount: expectedScheduledPayment,
    startDate: _dateOnly(request.startDate),
    endDate: _dateOnly(request.endDate),
    upfront: RentalAuthoritativeUpfrontResult(
      received: request.upfront.received,
      amount: request.upfront.amount,
      fullMonthsCovered: scheduleResult.fullMonthsCovered,
      remainderAmount: scheduleResult.remainderAmount,
      firstDeductionDate: scheduleResult.firstDeductionDate,
    ),
    schedule: scheduleResult.items,
    share: RentalContractShareResult(
      appLink: 'https://example.invalid/rentals/join',
      contractCode: _mockContractCodeFrom(idempotencyKey),
      codeAvailable: true,
    ),
    createdAt: DateTime.now().toUtc(),
  );
}

Future<RentalContractResubmitResult> _mockResubmitRentalContract(
  RentalContractResubmitRequest request, {
  required String idempotencyKey,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 700));

  // Run the same mock schedule validation used by Create. RNT-03 does not
  // treat this calculation as authoritative; this only keeps the training
  // executor aligned with the current documented mock rule set.
  _buildMockAuthoritativeSchedule(
    startDate: request.startDate,
    endDate: request.endDate,
    monthlyRent: request.monthlyRent,
    paymentFrequencyMonths: request.paymentFrequencyMonths,
    upfrontReceived: request.upfront.received,
    upfrontAmount: request.upfront.amount,
  );

  return RentalContractResubmitResult(
    contractId: request.contractId,
    status: RentalContractStatus.waitingForTenantReview,
    revisionNumber: request.expectedRevisionNumber + 1,
    scheduledPaymentAmount:
        request.monthlyRent * request.paymentFrequencyMonths,
    updatedAt: DateTime.now().toUtc(),
  );
}

class _MockAuthoritativeScheduleResult {
  const _MockAuthoritativeScheduleResult({
    required this.fullMonthsCovered,
    required this.remainderAmount,
    required this.firstDeductionDate,
    required this.items,
  });

  final int fullMonthsCovered;
  final double remainderAmount;
  final DateTime? firstDeductionDate;
  final List<RentalAuthoritativeScheduleItem> items;
}

_MockAuthoritativeScheduleResult _buildMockAuthoritativeSchedule({
  required DateTime startDate,
  required DateTime endDate,
  required double monthlyRent,
  required int paymentFrequencyMonths,
  required bool upfrontReceived,
  required double upfrontAmount,
}) {
  if (monthlyRent <= 0) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: 'Monthly rent must be greater than zero.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  if (paymentFrequencyMonths != 1 &&
      paymentFrequencyMonths != 3 &&
      paymentFrequencyMonths != 6) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: 'Payment frequency must be 1, 3, or 6 months.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  final DateTime normalizedStart = _dateOnly(startDate);
  final DateTime normalizedEnd = _dateOnly(endDate);

  if (!normalizedEnd.isAfter(normalizedStart)) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: 'End date must be after the start date.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  final int? contractMonths = _exactRentalMonths(
    normalizedStart,
    normalizedEnd,
  );

  if (contractMonths == null) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unavailable,
      message:
          'The training mock cannot authoritatively calculate this contract period without assuming an unapproved partial-period rule.',
    );
  }

  final double effectiveUpfrontAmount = upfrontReceived ? upfrontAmount : 0;

  if (upfrontReceived && effectiveUpfrontAmount <= 0) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: 'Enter the upfront amount received.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  if (!upfrontReceived && effectiveUpfrontAmount.abs() > 0.000001) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message:
          'Upfront amount must be zero when no upfront payment was received.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  final int fullMonthsCovered = effectiveUpfrontAmount <= 0
      ? 0
      : effectiveUpfrontAmount ~/ monthlyRent;

  final double remainderAmount = effectiveUpfrontAmount <= 0
      ? 0
      : effectiveUpfrontAmount - (fullMonthsCovered * monthlyRent);

  if (remainderAmount.abs() > 0.000001) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unavailable,
      message:
          'The training mock does not assume how an upfront remainder changes the payment schedule.',
    );
  }

  if (fullMonthsCovered > contractMonths) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.validationFailed,
      message: 'Upfront amount cannot exceed the contract rent period.',
      stableCode: 'RENTAL_CONTRACT_VALIDATION_FAILED',
    );
  }

  if (_calendarMonthAdditionWouldClamp(normalizedStart, fullMonthsCovered)) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unavailable,
      message:
          'The training mock cannot calculate this schedule without assuming an unapproved calendar-boundary rule.',
    );
  }

  final DateTime firstDeductionDate = _addCalendarMonths(
    normalizedStart,
    fullMonthsCovered,
  );

  final int remainingMonths = contractMonths - fullMonthsCovered;

  if (remainingMonths == 0) {
    return _MockAuthoritativeScheduleResult(
      fullMonthsCovered: fullMonthsCovered,
      remainderAmount: 0,
      firstDeductionDate: firstDeductionDate,
      items: const <RentalAuthoritativeScheduleItem>[],
    );
  }

  if (remainingMonths % paymentFrequencyMonths != 0) {
    throw const RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.unavailable,
      message:
          'The training mock cannot calculate the final payment period without assuming an unapproved partial-payment-period rule.',
    );
  }

  final double scheduledAmount = monthlyRent * paymentFrequencyMonths;

  final List<RentalAuthoritativeScheduleItem> items =
      <RentalAuthoritativeScheduleItem>[];

  DateTime periodStart = firstDeductionDate;
  int sequence = 1;

  while (!periodStart.isAfter(normalizedEnd)) {
    if (_calendarMonthAdditionWouldClamp(periodStart, paymentFrequencyMonths)) {
      throw const RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.unavailable,
        message:
            'The training mock cannot calculate this schedule without assuming an unapproved calendar-boundary rule.',
      );
    }

    final DateTime nextPeriodStart = _addCalendarMonths(
      periodStart,
      paymentFrequencyMonths,
    );

    final DateTime periodEnd = nextPeriodStart.subtract(
      const Duration(days: 1),
    );

    if (periodEnd.isAfter(normalizedEnd)) {
      throw const RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.unavailable,
        message:
            'The training mock cannot calculate a partial final payment period.',
      );
    }

    items.add(
      RentalAuthoritativeScheduleItem(
        sequence: sequence,
        periodStart: periodStart,
        periodEnd: periodEnd,
        scheduledDate: periodStart,
        amount: scheduledAmount,
        status: 'SCHEDULED',
      ),
    );

    sequence += 1;
    periodStart = nextPeriodStart;

    if (sequence > 600) {
      throw const RentalContractSubmissionFailure(
        type: RentalContractSubmissionFailureType.unavailable,
        message: 'The payment schedule is too large to simulate.',
      );
    }
  }

  return _MockAuthoritativeScheduleResult(
    fullMonthsCovered: fullMonthsCovered,
    remainderAmount: 0,
    firstDeductionDate: firstDeductionDate,
    items: List<RentalAuthoritativeScheduleItem>.unmodifiable(items),
  );
}

int? _exactRentalMonths(DateTime startDate, DateTime endDate) {
  for (int months = 1; months <= 600; months += 1) {
    final DateTime expectedEnd = _addCalendarMonths(
      startDate,
      months,
    ).subtract(const Duration(days: 1));

    if (_sameDate(expectedEnd, endDate)) {
      return months;
    }

    if (expectedEnd.isAfter(endDate)) {
      return null;
    }
  }

  return null;
}

bool _calendarMonthAdditionWouldClamp(DateTime source, int months) {
  if (months == 0) {
    return false;
  }

  final int targetMonthIndex = source.month - 1 + months;
  final int targetYear = source.year + targetMonthIndex ~/ 12;
  final int targetMonth = (targetMonthIndex % 12) + 1;
  final int lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

  return source.day > lastDayOfTargetMonth;
}

DateTime _addCalendarMonths(DateTime source, int months) {
  final int targetMonthIndex = source.month - 1 + months;

  final int targetYear = source.year + targetMonthIndex ~/ 12;

  final int normalizedMonthIndex = targetMonthIndex % 12;

  final int targetMonth = normalizedMonthIndex + 1;

  final int lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;

  final int targetDay = source.day > lastDayOfTargetMonth
      ? lastDayOfTargetMonth
      : source.day;

  return DateTime(targetYear, targetMonth, targetDay);
}

DateTime _dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

bool _sameDate(DateTime first, DateTime second) {
  return first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}

bool _approximatelyEqual(double first, double second) {
  return (first - second).abs() <= 0.000001;
}

String _mockSuffixFrom(String idempotencyKey) {
  final String numericPart = idempotencyKey.replaceAll(RegExp('[^0-9]'), '');

  if (numericPart.length >= 6) {
    return numericPart.substring(numericPart.length - 6);
  }

  if (numericPart.isNotEmpty) {
    return numericPart.padLeft(6, '0');
  }

  return '000001';
}

String _mockContractCodeFrom(String idempotencyKey) {
  final int hash = idempotencyKey.hashCode.abs();

  final String base36 = hash.toRadixString(36).toUpperCase();

  final String padded = base36.padLeft(6, '0');

  return padded.substring(padded.length - 6);
}
