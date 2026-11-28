import 'package:darra_app/core/localization/l10n.dart';

enum MockPaymentCardStatus { active }

class MockPaymentCard {
  const MockPaymentCard({
    required this.mockCardId,
    required this.status,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.createdAt,
  });

  final String mockCardId;
  final MockPaymentCardStatus status;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final DateTime createdAt;

  String get normalizedMockCardId => mockCardId.trim();

  String get normalizedLast4 => last4.trim();

  String get maskedNumber => '••••  ••••  ••••  $normalizedLast4';

  String get formattedExpiry {
    final String month = expiryMonth.toString().padLeft(2, '0');
    final String year = (expiryYear % 100).toString().padLeft(2, '0');

    return '$month/$year';
  }

  bool get isConsistent {
    return normalizedMockCardId.isNotEmpty &&
        status == MockPaymentCardStatus.active &&
        RegExp(r'^\d{4}$').hasMatch(normalizedLast4) &&
        expiryMonth >= 1 &&
        expiryMonth <= 12 &&
        createdAt.year >= 2026 &&
        expiryYear >= createdAt.year;
  }
}

enum MockPaymentCardFailureType {
  authenticationRequired,
  forbidden,
  alreadyExists,
  alreadyRemoved,
  network,
  unavailable,
  inconsistentResponse,
  server,
  unknown,
}

class MockPaymentCardFailure implements Exception {
  const MockPaymentCardFailure._({
    required this.type,
    required this.message,
    required this.canRetry,
    required this.shouldHideProtectedData,
  });

  final MockPaymentCardFailureType type;
  final String message;
  final bool canRetry;
  final bool shouldHideProtectedData;

  factory MockPaymentCardFailure.authenticationRequired() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory MockPaymentCardFailure.forbidden() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.forbidden,
      message: L10n.current.mockCardNotAllowed,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory MockPaymentCardFailure.alreadyExists() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.alreadyExists,
      message: L10n.current.mockCardAlreadyExists,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.alreadyRemoved() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.alreadyRemoved,
      message: L10n.current.mockCardAlreadyRemoved,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.network() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.network,
      message: L10n.current.mockCardLoadConnection,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.unavailable() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.unavailable,
      message: L10n.current.mockCardTemporarilyUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.inconsistentResponse() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.inconsistentResponse,
      message: L10n.current.mockCardCouldNotVerify,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.server() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.server,
      message: L10n.current.mockCardUpdateUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.unknown() {
    return MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.unknown,
      message: L10n.current.mockCardUnknown,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  @override
  String toString() => message;
}

class MockPaymentCardViewState {
  const MockPaymentCardViewState({
    required this.card,
    this.isCreating = false,
    this.isRemoving = false,
    this.actionFailure,
  });

  final MockPaymentCard? card;
  final bool isCreating;
  final bool isRemoving;
  final MockPaymentCardFailure? actionFailure;

  bool get isBusy => isCreating || isRemoving;

  MockPaymentCardViewState copyWith({
    MockPaymentCard? card,
    bool replaceCard = false,
    bool? isCreating,
    bool? isRemoving,
    MockPaymentCardFailure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return MockPaymentCardViewState(
      card: replaceCard ? card : (card ?? this.card),
      isCreating: isCreating ?? this.isCreating,
      isRemoving: isRemoving ?? this.isRemoving,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
    );
  }
}
