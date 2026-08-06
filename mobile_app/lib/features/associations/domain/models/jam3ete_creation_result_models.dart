import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';

enum Jam3eteCreatedLifecycleStatus { openForJoining }

extension Jam3eteCreatedLifecycleStatusDetails
    on Jam3eteCreatedLifecycleStatus {
  String get apiValue {
    return switch (this) {
      Jam3eteCreatedLifecycleStatus.openForJoining => 'OPEN_FOR_JOINING',
    };
  }

  String get label {
    return switch (this) {
      Jam3eteCreatedLifecycleStatus.openForJoining => 'Open for Joining',
    };
  }
}

class Jam3etePrivateAccess {
  const Jam3etePrivateAccess({
    required this.joinCode,
    required this.joinCodeAvailable,
    required this.invitationsAvailable,
  });

  final String joinCode;
  final bool joinCodeAvailable;
  final bool invitationsAvailable;

  bool get hasUsableJoinCode {
    return joinCodeAvailable && joinCode.trim().isNotEmpty;
  }
}

class Jam3eteCreationResult {
  const Jam3eteCreationResult({
    required this.associationId,
    required this.displayId,
    required this.name,
    required this.type,
    required this.status,
    required this.monthlyReceivingAmount,
    required this.monthlyContributionPerShare,
    required this.totalShares,
    required this.monthlyCycles,
    required this.filledShares,
    required this.availableShares,
    required this.ownerReceivingTurn,
    required this.startDate,
    required this.createdAt,
    this.privateAccess,
  });

  final String associationId;
  final String displayId;
  final String name;
  final Jam3eteCreationType type;
  final Jam3eteCreatedLifecycleStatus status;
  final double monthlyReceivingAmount;
  final double monthlyContributionPerShare;
  final int totalShares;
  final int monthlyCycles;
  final int filledShares;
  final int availableShares;
  final int ownerReceivingTurn;
  final DateTime startDate;
  final DateTime createdAt;
  final Jam3etePrivateAccess? privateAccess;

  bool get isPrivate {
    return type == Jam3eteCreationType.privateGroup;
  }

  bool get isPublic {
    return type == Jam3eteCreationType.publicGroup;
  }

  bool get hasPrivateJoinCode {
    return isPrivate &&
        privateAccess != null &&
        privateAccess!.hasUsableJoinCode;
  }

  String? get joinCode {
    if (!hasPrivateJoinCode) {
      return null;
    }

    return privateAccess!.joinCode;
  }
}

enum Jam3eteCreationFailureType {
  invalidDraft,
  conflict,
  network,
  server,
  unexpected,
}

class Jam3eteCreationFailure implements Exception {
  const Jam3eteCreationFailure({
    required this.type,
    required this.title,
    required this.message,
    required this.canRetry,
  });

  factory Jam3eteCreationFailure.invalidDraft() {
    return const Jam3eteCreationFailure(
      type: Jam3eteCreationFailureType.invalidDraft,
      title: 'Draft Needs Attention',
      message:
          'Some creation information is missing or no longer valid. '
          'Return to the form and review the highlighted fields.',
      canRetry: false,
    );
  }

  factory Jam3eteCreationFailure.conflict() {
    return const Jam3eteCreationFailure(
      type: Jam3eteCreationFailureType.conflict,
      title: 'Creation Could Not Be Completed',
      message:
          'The creation information conflicts with the latest '
          'Jam3ete rules. Review the draft and try again.',
      canRetry: false,
    );
  }

  factory Jam3eteCreationFailure.network() {
    return const Jam3eteCreationFailure(
      type: Jam3eteCreationFailureType.network,
      title: 'Connection Problem',
      message:
          'The Jam3ete could not be created because the service '
          'could not be reached. Your draft is still saved.',
      canRetry: true,
    );
  }

  factory Jam3eteCreationFailure.server() {
    return const Jam3eteCreationFailure(
      type: Jam3eteCreationFailureType.server,
      title: 'Unable to Create Jam3ete',
      message:
          'The creation service could not complete the request. '
          'Your draft is still saved. Please try again.',
      canRetry: true,
    );
  }

  factory Jam3eteCreationFailure.unexpected() {
    return const Jam3eteCreationFailure(
      type: Jam3eteCreationFailureType.unexpected,
      title: 'Unable to Create Jam3ete',
      message:
          'An unexpected error occurred. Your draft is still saved. '
          'Please try again.',
      canRetry: true,
    );
  }

  final Jam3eteCreationFailureType type;
  final String title;
  final String message;
  final bool canRetry;

  @override
  String toString() {
    return message;
  }
}

enum Jam3eteCreationSubmissionStatus { idle, creating, success, failure }

class Jam3eteCreationSubmissionState {
  const Jam3eteCreationSubmissionState._({
    required this.status,
    this.result,
    this.error,
  });

  const Jam3eteCreationSubmissionState.idle()
    : this._(status: Jam3eteCreationSubmissionStatus.idle);

  const Jam3eteCreationSubmissionState.creating()
    : this._(status: Jam3eteCreationSubmissionStatus.creating);

  const Jam3eteCreationSubmissionState.succeeded(Jam3eteCreationResult result)
    : this._(status: Jam3eteCreationSubmissionStatus.success, result: result);

  const Jam3eteCreationSubmissionState.failed(Jam3eteCreationFailure error)
    : this._(status: Jam3eteCreationSubmissionStatus.failure, error: error);

  final Jam3eteCreationSubmissionStatus status;
  final Jam3eteCreationResult? result;
  final Jam3eteCreationFailure? error;

  bool get isIdle {
    return status == Jam3eteCreationSubmissionStatus.idle;
  }

  bool get isCreating {
    return status == Jam3eteCreationSubmissionStatus.creating;
  }

  bool get isSuccess {
    return status == Jam3eteCreationSubmissionStatus.success && result != null;
  }

  bool get hasFailure {
    return status == Jam3eteCreationSubmissionStatus.failure && error != null;
  }
}
