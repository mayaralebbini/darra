enum RentalLinkRequestStatus { pending, approved, rejected }

extension RentalLinkRequestStatusLabel on RentalLinkRequestStatus {
  String get label {
    return switch (this) {
      RentalLinkRequestStatus.pending => 'Pending',
      RentalLinkRequestStatus.approved => 'Approved',
      RentalLinkRequestStatus.rejected => 'Rejected',
    };
  }
}

abstract final class RentalContractCodeRules {
  static String normalize(String rawCode) {
    return rawCode.trim().toUpperCase();
  }

  /// The final Contract Code format is intentionally not enforced here.
  ///
  /// The approved backend contract owns format validation.
  /// Flutter only prevents an empty submission and normalizes casing
  /// for presentation/request consistency.
  static bool isSubmittable(String rawCode) {
    return normalize(rawCode).isNotEmpty;
  }
}

class RentalContractCodeSubmissionRequest {
  const RentalContractCodeSubmissionRequest({
    required this.code,
    required this.idempotencyKey,
  });

  /// Normalized Contract Code sent in the request body.
  final String code;

  /// Sent as the Idempotency-Key HTTP header.
  ///
  /// Retrying the same unresolved intentional submission must reuse
  /// the same key so the backend cannot create a duplicate request.
  final String idempotencyKey;
}

class RentalContractCodeSubmissionResult {
  const RentalContractCodeSubmissionResult({
    required this.requestId,
    required this.status,
    required this.submittedAt,
  });

  final String requestId;
  final RentalLinkRequestStatus status;
  final DateTime submittedAt;

  bool get isPending => status == RentalLinkRequestStatus.pending;
}

enum RentalContractCodeFailureType {
  emptyCode,
  invalidCode,
  codeUnavailable,
  duplicateRequest,
  requestConflict,
  rateLimited,
  authenticationRequired,
  network,
  server,
  unexpected,
}

class RentalContractCodeFailure implements Exception {
  const RentalContractCodeFailure._(this.type);

  const RentalContractCodeFailure.emptyCode()
    : this._(RentalContractCodeFailureType.emptyCode);

  const RentalContractCodeFailure.invalidCode()
    : this._(RentalContractCodeFailureType.invalidCode);

  const RentalContractCodeFailure.codeUnavailable()
    : this._(RentalContractCodeFailureType.codeUnavailable);

  const RentalContractCodeFailure.duplicateRequest()
    : this._(RentalContractCodeFailureType.duplicateRequest);

  const RentalContractCodeFailure.requestConflict()
    : this._(RentalContractCodeFailureType.requestConflict);

  const RentalContractCodeFailure.rateLimited()
    : this._(RentalContractCodeFailureType.rateLimited);

  const RentalContractCodeFailure.authenticationRequired()
    : this._(RentalContractCodeFailureType.authenticationRequired);

  const RentalContractCodeFailure.network()
    : this._(RentalContractCodeFailureType.network);

  const RentalContractCodeFailure.server()
    : this._(RentalContractCodeFailureType.server);

  const RentalContractCodeFailure.unexpected()
    : this._(RentalContractCodeFailureType.unexpected);

  final RentalContractCodeFailureType type;

  String get message {
    return switch (type) {
      RentalContractCodeFailureType.emptyCode => 'Enter a Contract Code.',
      RentalContractCodeFailureType.invalidCode =>
        'This Contract Code is invalid or unavailable.',
      RentalContractCodeFailureType.codeUnavailable =>
        'This Contract Code can no longer be used.',
      RentalContractCodeFailureType.duplicateRequest =>
        'You already have a pending request for this contract.',
      RentalContractCodeFailureType.requestConflict =>
        'This request can no longer be safely repeated. Please submit the Contract Code again.',
      RentalContractCodeFailureType.rateLimited =>
        'Too many Contract Code attempts. Please try again later.',
      RentalContractCodeFailureType.authenticationRequired =>
        'Your session has expired. Please sign in again.',
      RentalContractCodeFailureType.network =>
        'We could not send your request. Check your connection and try again.',
      RentalContractCodeFailureType.server =>
        'We could not send your request. Please try again.',
      RentalContractCodeFailureType.unexpected =>
        'Something went wrong. Please try again.',
    };
  }

  bool get isRetryable {
    return switch (type) {
      RentalContractCodeFailureType.network ||
      RentalContractCodeFailureType.server ||
      RentalContractCodeFailureType.rateLimited ||
      RentalContractCodeFailureType.unexpected => true,

      RentalContractCodeFailureType.emptyCode ||
      RentalContractCodeFailureType.invalidCode ||
      RentalContractCodeFailureType.codeUnavailable ||
      RentalContractCodeFailureType.duplicateRequest ||
      RentalContractCodeFailureType.requestConflict ||
      RentalContractCodeFailureType.authenticationRequired => false,
    };
  }

  /// Retryable failures keep the same idempotency key because they may
  /// represent an unresolved submission whose backend outcome is unknown.
  bool get shouldReuseIdempotencyKey {
    return switch (type) {
      RentalContractCodeFailureType.network ||
      RentalContractCodeFailureType.server ||
      RentalContractCodeFailureType.rateLimited ||
      RentalContractCodeFailureType.unexpected => true,

      RentalContractCodeFailureType.emptyCode ||
      RentalContractCodeFailureType.invalidCode ||
      RentalContractCodeFailureType.codeUnavailable ||
      RentalContractCodeFailureType.duplicateRequest ||
      RentalContractCodeFailureType.requestConflict ||
      RentalContractCodeFailureType.authenticationRequired => false,
    };
  }

  @override
  String toString() {
    return 'RentalContractCodeFailure(type: $type)';
  }
}

enum RentalContractCodeSubmissionStatus { idle, submitting, success, failure }

class RentalContractCodeSubmissionState {
  const RentalContractCodeSubmissionState._({
    required this.status,
    this.result,
    this.failure,
  });

  const RentalContractCodeSubmissionState.idle()
    : this._(status: RentalContractCodeSubmissionStatus.idle);

  const RentalContractCodeSubmissionState.submitting()
    : this._(status: RentalContractCodeSubmissionStatus.submitting);

  const RentalContractCodeSubmissionState.succeeded(
    RentalContractCodeSubmissionResult result,
  ) : this._(
        status: RentalContractCodeSubmissionStatus.success,
        result: result,
      );

  const RentalContractCodeSubmissionState.failed(
    RentalContractCodeFailure failure,
  ) : this._(
        status: RentalContractCodeSubmissionStatus.failure,
        failure: failure,
      );

  final RentalContractCodeSubmissionStatus status;
  final RentalContractCodeSubmissionResult? result;
  final RentalContractCodeFailure? failure;

  bool get isIdle => status == RentalContractCodeSubmissionStatus.idle;

  bool get isSubmitting {
    return status == RentalContractCodeSubmissionStatus.submitting;
  }

  bool get hasSucceeded {
    return status == RentalContractCodeSubmissionStatus.success;
  }

  bool get hasFailure {
    return status == RentalContractCodeSubmissionStatus.failure;
  }

  String? get feedbackMessage {
    if (hasSucceeded) {
      return 'Your request was sent to the landlord for username verification.';
    }

    return failure?.message;
  }
}
