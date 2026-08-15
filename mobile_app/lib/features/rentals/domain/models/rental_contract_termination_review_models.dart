import 'rental_contract_details_models.dart';
import 'rental_contract_termination_models.dart';
import 'rental_home_models.dart';

// -----------------------------------------------------------------------------
// RNT-09 - Review Contract Termination
// -----------------------------------------------------------------------------
//
// This file contains the mobile-domain models used by the RNT-09 Review
// Contract Termination workflow.
//
// Architecture rules:
//
// - NestJS remains authoritative for termination-request state.
// - Only the linked non-requesting contract party may decide a pending request.
// - The requester cannot approve or reject their own request.
// - Approving a request changes the contract to TERMINATED only after the
//   backend confirms the mutation.
// - Rejecting a request keeps the rental relationship continuing.
// - Flutter must not fabricate termination eligibility or decision results.
// - Already-decided and state-conflict responses require authoritative reload.
// - Historical payment, transaction, revision, note, and termination records
//   remain preserved.
// - Future scheduled rental obligations stop only after an approved
//   termination and according to the backend effective termination point.
// - No partial payment, overpayment, payment splitting, interest, penalties,
//   late fees, settlement, or legal-signature behavior is introduced here.
// - All data remains simulated training data until real NestJS integration.
//
// Backend boundaries:
//
// GET   /api/rentals/contracts/:contractId/termination-request
// PATCH /api/rental-termination-requests/:requestId/approve
// PATCH /api/rental-termination-requests/:requestId/reject
//
// RNT-09 also consumes the existing backend-authoritative contract projection
// used by RNT-07 so the contract summary and contextual user role do not become
// a second source of truth.
// -----------------------------------------------------------------------------

class RentalTerminationReviewRequester {
  const RentalTerminationReviewRequester({
    required this.userId,
    required this.role,
    required this.fullName,
  });

  final String userId;
  final RentalContractRole role;
  final String fullName;

  bool get hasValidIdentity {
    return userId.trim().isNotEmpty && fullName.trim().isNotEmpty;
  }
}

class RentalTerminationReviewPermissions {
  const RentalTerminationReviewPermissions({
    required this.canApprove,
    required this.canReject,
  });

  const RentalTerminationReviewPermissions.none()
    : canApprove = false,
      canReject = false;

  final bool canApprove;
  final bool canReject;

  bool get canDecide {
    return canApprove || canReject;
  }
}

/// Mobile-domain projection of an already processed termination decision.
///
/// The current API contract explicitly defines the pending read response but
/// does not permanently require Flutter to depend on a particular nested
/// `decision` wire shape for historical responses.
///
/// A Dio mapper may later adapt the final NestJS response into this safe mobile
/// projection.
class RentalTerminationReviewDecision {
  const RentalTerminationReviewDecision({
    required this.status,
    required this.decidedAt,
    this.note,
    this.effectiveAt,
  });

  /// Must be APPROVED or REJECTED for a processed decision.
  final RentalTerminationRequestStatus status;

  final DateTime decidedAt;

  /// Optional note supplied when the receiving party rejects the request.
  final String? note;

  /// Backend-authoritative effective termination timestamp.
  ///
  /// Applicable to an approved termination only.
  final DateTime? effectiveAt;

  bool get hasNote {
    return note != null && note!.trim().isNotEmpty;
  }

  bool get isApproved {
    return status == RentalTerminationRequestStatus.approved;
  }

  bool get isRejected {
    return status == RentalTerminationRequestStatus.rejected;
  }

  bool get hasEffectiveAt {
    return effectiveAt != null;
  }
}

class RentalTerminationReviewRequest {
  const RentalTerminationReviewRequest({
    required this.requestId,
    required this.contractId,
    required this.status,
    required this.requester,
    required this.reason,
    required this.requestedAt,
    required this.permissions,
    required this.decision,
  });

  final String requestId;
  final String contractId;
  final RentalTerminationRequestStatus status;

  final RentalTerminationReviewRequester requester;

  /// Backend-persisted meaningful reason originally submitted from RNT-08.
  final String reason;

  final DateTime requestedAt;

  /// Backend-authoritative decision permissions for the authenticated user.
  final RentalTerminationReviewPermissions permissions;

  /// Null while the request is still pending.
  final RentalTerminationReviewDecision? decision;

  bool get isPending {
    return status == RentalTerminationRequestStatus.pending;
  }

  bool get isApproved {
    return status == RentalTerminationRequestStatus.approved;
  }

  bool get isRejected {
    return status == RentalTerminationRequestStatus.rejected;
  }

  bool get isProcessed {
    return !isPending;
  }

  bool get hasReason {
    return reason.trim().isNotEmpty;
  }

  bool get hasDecision {
    return decision != null;
  }
}

/// Complete RNT-09 read model.
///
/// [contract] comes from the existing RNT-07 authoritative contract projection.
/// [request] comes from the RNT-09 termination-request read boundary.
///
/// The provider must validate that both objects belong to the same contract and
/// that the route request ID matches [request.requestId].
class RentalTerminationReviewData {
  const RentalTerminationReviewData({
    required this.contract,
    required this.request,
  });

  final RentalContractDetails contract;
  final RentalTerminationReviewRequest request;

  bool get hasMatchingContract {
    return contract.contractId.trim().isNotEmpty &&
        contract.contractId == request.contractId;
  }

  bool get isCurrentUserRequester {
    return contract.role == request.requester.role;
  }

  bool get isPending {
    return request.isPending;
  }

  bool get isReadOnly {
    return request.isProcessed ||
        isCurrentUserRequester ||
        !request.permissions.canDecide;
  }

  bool get canApprove {
    return request.isPending &&
        !isCurrentUserRequester &&
        request.permissions.canApprove;
  }

  bool get canReject {
    return request.isPending &&
        !isCurrentUserRequester &&
        request.permissions.canReject;
  }

  bool get canDecide {
    return canApprove || canReject;
  }

  String? get otherPartyName {
    if (contract.role == RentalContractRole.landlord) {
      return contract.tenant?.fullName;
    }

    return contract.landlord.fullName;
  }

  bool get hasOtherPartyName {
    return otherPartyName != null && otherPartyName!.trim().isNotEmpty;
  }
}

// -----------------------------------------------------------------------------
// Decision Commands
// -----------------------------------------------------------------------------

class RentalTerminationApproveCommand {
  const RentalTerminationApproveCommand({required this.requestId});

  final String requestId;
}

class RentalTerminationRejectCommand {
  const RentalTerminationRejectCommand({
    required this.requestId,
    required this.note,
  });

  final String requestId;

  /// Optional normalized rejection response.
  ///
  /// Null means no rejection note is submitted.
  final String? note;

  bool get hasNote {
    return note != null && note!.trim().isNotEmpty;
  }
}

// -----------------------------------------------------------------------------
// Decision Results
// -----------------------------------------------------------------------------

class RentalTerminationApprovalResult {
  const RentalTerminationApprovalResult({
    required this.requestId,
    required this.contractId,
    required this.requestStatus,
    required this.contractStatus,
    required this.effectiveAt,
  });

  final String requestId;
  final String contractId;

  /// Expected authoritative result: APPROVED.
  final RentalTerminationRequestStatus requestStatus;

  /// Expected authoritative result: TERMINATED.
  final RentalContractStatus contractStatus;

  /// Backend-authoritative effective termination timestamp.
  final DateTime effectiveAt;
}

class RentalTerminationRejectionResult {
  const RentalTerminationRejectionResult({
    required this.requestId,
    required this.contractId,
    required this.requestStatus,
    required this.contractStatus,
    required this.decidedAt,
  });

  final String requestId;
  final String contractId;

  /// Expected authoritative result: REJECTED.
  final RentalTerminationRequestStatus requestStatus;

  /// Current API contract returns TERMINATION_REJECTED.
  ///
  /// Flutter must not interpret this value as an inactive / terminated
  /// contract state.
  final RentalContractStatus contractStatus;

  final DateTime decidedAt;
}

// -----------------------------------------------------------------------------
// Failures
// -----------------------------------------------------------------------------

enum RentalTerminationReviewFailureType {
  authenticationRequired,
  forbidden,
  notFound,
  alreadyDecided,
  stateConflict,
  inconsistentResponse,
  network,
  unavailable,
  server,
  unknown,
}

class RentalTerminationReviewFailure implements Exception {
  const RentalTerminationReviewFailure({
    required this.type,
    required this.message,
  });

  factory RentalTerminationReviewFailure.authenticationRequired() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.authenticationRequired,
      message: 'Your session has expired. Please sign in again.',
    );
  }

  factory RentalTerminationReviewFailure.forbidden() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.forbidden,
      message: 'You are not allowed to review this termination request.',
    );
  }

  factory RentalTerminationReviewFailure.notFound() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.notFound,
      message: 'This termination request could not be found.',
    );
  }

  factory RentalTerminationReviewFailure.alreadyDecided() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.alreadyDecided,
      message:
          'This termination request has already been decided. '
          'The latest status will be loaded.',
    );
  }

  factory RentalTerminationReviewFailure.stateConflict() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.stateConflict,
      message:
          'The contract status changed before this decision was completed. '
          'The latest status will be loaded.',
    );
  }

  factory RentalTerminationReviewFailure.inconsistentResponse() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.inconsistentResponse,
      message:
          'The termination request information is inconsistent. '
          'Return to the contract and try again.',
    );
  }

  factory RentalTerminationReviewFailure.network() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.network,
      message:
          'We could not connect to DARRA. '
          'Check your connection and try again.',
    );
  }

  factory RentalTerminationReviewFailure.unavailable() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.unavailable,
      message:
          'The termination request is temporarily unavailable. '
          'Try again.',
    );
  }

  factory RentalTerminationReviewFailure.server() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.server,
      message:
          'The termination service is temporarily unavailable. '
          'Try again.',
    );
  }

  factory RentalTerminationReviewFailure.unknown() {
    return const RentalTerminationReviewFailure(
      type: RentalTerminationReviewFailureType.unknown,
      message:
          'We could not complete the termination review. '
          'Try again.',
    );
  }

  final RentalTerminationReviewFailureType type;
  final String message;

  bool get canRetry {
    return switch (type) {
      RentalTerminationReviewFailureType.network ||
      RentalTerminationReviewFailureType.unavailable ||
      RentalTerminationReviewFailureType.server ||
      RentalTerminationReviewFailureType.unknown => true,

      RentalTerminationReviewFailureType.authenticationRequired ||
      RentalTerminationReviewFailureType.forbidden ||
      RentalTerminationReviewFailureType.notFound ||
      RentalTerminationReviewFailureType.alreadyDecided ||
      RentalTerminationReviewFailureType.stateConflict ||
      RentalTerminationReviewFailureType.inconsistentResponse => false,
    };
  }

  /// These failures must trigger an authoritative read instead of repeating
  /// the same stale mutation.
  bool get requiresAuthoritativeReload {
    return switch (type) {
      RentalTerminationReviewFailureType.alreadyDecided ||
      RentalTerminationReviewFailureType.stateConflict => true,

      _ => false,
    };
  }

  bool get shouldHideProtectedData {
    return switch (type) {
      RentalTerminationReviewFailureType.authenticationRequired ||
      RentalTerminationReviewFailureType.forbidden ||
      RentalTerminationReviewFailureType.notFound => true,

      _ => false,
    };
  }

  @override
  String toString() {
    return 'RentalTerminationReviewFailure'
        '(type: $type, message: $message)';
  }
}
