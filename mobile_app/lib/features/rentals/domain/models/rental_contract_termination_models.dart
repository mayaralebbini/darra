import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_home_models.dart';

enum RentalTerminationRequestStatus { pending, approved, rejected }

extension RentalTerminationRequestStatusX on RentalTerminationRequestStatus {
  String get apiValue {
    return switch (this) {
      RentalTerminationRequestStatus.pending => 'PENDING',
      RentalTerminationRequestStatus.approved => 'APPROVED',
      RentalTerminationRequestStatus.rejected => 'REJECTED',
    };
  }

  String get label {
    return switch (this) {
      RentalTerminationRequestStatus.pending => L10n.current.statusPending,
      RentalTerminationRequestStatus.approved => L10n.current.statusApproved,
      RentalTerminationRequestStatus.rejected => L10n.current.statusRejected,
    };
  }

  static RentalTerminationRequestStatus fromApiValue(String value) {
    return switch (value.trim().toUpperCase()) {
      'PENDING' => RentalTerminationRequestStatus.pending,
      'APPROVED' => RentalTerminationRequestStatus.approved,
      'REJECTED' => RentalTerminationRequestStatus.rejected,
      _ => throw ArgumentError.value(
        value,
        'value',
        'Unsupported rental termination request status.',
      ),
    };
  }
}

class RentalTerminationRequestContext {
  const RentalTerminationRequestContext({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.role,
    required this.contractStatus,
    required this.otherPartyName,
    required this.canRequestTermination,
    required this.hasPendingTermination,
  });

  final String contractId;
  final String displayId;
  final String contractName;
  final RentalContractRole role;
  final RentalContractStatus contractStatus;

  /// Safe display name returned for the authenticated user.
  final String? otherPartyName;

  /// Backend-authoritative permission.
  final bool canRequestTermination;

  /// Backend-authoritative current termination state.
  final bool hasPendingTermination;

  bool get isEligibleToRequest {
    return canRequestTermination && !hasPendingTermination;
  }

  bool get hasOtherParty {
    return otherPartyName != null && otherPartyName!.trim().isNotEmpty;
  }
}

class RentalTerminationRequestCommand {
  const RentalTerminationRequestCommand({
    required this.contractId,
    required this.reason,
    required this.idempotencyKey,
  });

  final String contractId;

  /// Normalized meaningful user-entered reason.
  final String reason;

  /// Reused only when retrying the same unresolved intentional submission.
  final String idempotencyKey;
}

class RentalTerminationRequestResult {
  const RentalTerminationRequestResult({
    required this.requestId,
    required this.contractId,
    required this.status,
    required this.contractStatus,
    required this.requestedByRole,
    required this.requestedAt,
  });

  final String requestId;
  final String contractId;
  final RentalTerminationRequestStatus status;

  /// Authoritative contract lifecycle state returned after creation.
  final RentalContractStatus contractStatus;

  final RentalContractRole requestedByRole;
  final DateTime requestedAt;
}
