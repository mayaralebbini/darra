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
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.authenticationRequired,
      message: 'Your session has expired. Please sign in again.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory MockPaymentCardFailure.forbidden() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.forbidden,
      message: 'You are not allowed to manage a mock payment card.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory MockPaymentCardFailure.alreadyExists() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.alreadyExists,
      message: 'A mock card already exists.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.alreadyRemoved() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.alreadyRemoved,
      message: 'Mock card was already removed.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.network() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.network,
      message:
          'We could not load the mock card. Check your connection and try again.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.unavailable() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.unavailable,
      message: 'Mock payment card information is temporarily unavailable.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.inconsistentResponse() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.inconsistentResponse,
      message: 'Mock payment card information could not be verified.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.server() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.server,
      message: 'DARRA could not update the mock card right now.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory MockPaymentCardFailure.unknown() {
    return const MockPaymentCardFailure._(
      type: MockPaymentCardFailureType.unknown,
      message: 'Something went wrong with the mock payment card.',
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
