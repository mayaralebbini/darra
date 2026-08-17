enum PasswordRecoveryIdentifierType { email, mobile }

class ForgotPasswordRequest {
  const ForgotPasswordRequest({required this.identifier});

  final String identifier;

  String get normalizedIdentifier {
    return identifier.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String get compactMobileIdentifier {
    return normalizedIdentifier.replaceAll(RegExp(r'[\s-]+'), '');
  }

  PasswordRecoveryIdentifierType? get identifierType {
    final String value = normalizedIdentifier;

    if (_isValidEmail(value)) {
      return PasswordRecoveryIdentifierType.email;
    }

    if (_isValidMobile(compactMobileIdentifier)) {
      return PasswordRecoveryIdentifierType.mobile;
    }

    return null;
  }

  bool get isValid => identifierType != null;

  static bool _isValidEmail(String value) {
    if (value.length > 254 || value.contains(' ')) {
      return false;
    }

    return RegExp(
      r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$",
    ).hasMatch(value);
  }

  static bool _isValidMobile(String value) {
    return RegExp(r'^\+?[0-9]{8,15}$').hasMatch(value);
  }
}

class PasswordRecoveryContext {
  const PasswordRecoveryContext({
    required this.recoveryId,
    required this.issuedAt,
    required this.isTraining,
  });

  final String recoveryId;
  final DateTime issuedAt;
  final bool isTraining;

  bool get isConsistent {
    return recoveryId.trim().isNotEmpty && isTraining;
  }
}

class ForgotPasswordResult {
  const ForgotPasswordResult({
    required this.recoveryContext,
    this.message = genericAcceptedMessage,
  });

  static const String genericAcceptedMessage =
      'If the account exists, the recovery step is ready.';

  final PasswordRecoveryContext recoveryContext;
  final String message;

  bool get isConsistent {
    return recoveryContext.isConsistent &&
        message.trim() == genericAcceptedMessage;
  }
}

enum PasswordRecoveryFailureType {
  validation,
  network,
  unavailable,
  inconsistentResponse,
  server,
  unknown,
}

class PasswordRecoveryFailure implements Exception {
  const PasswordRecoveryFailure._({
    required this.type,
    required this.message,
    required this.canRetry,
  });

  final PasswordRecoveryFailureType type;
  final String message;
  final bool canRetry;

  factory PasswordRecoveryFailure.validation() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.validation,
      message: 'Enter a valid email address or mobile number.',
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.network() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.network,
      message:
          'We could not load this information. Check your connection and try again.',
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.unavailable() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.unavailable,
      message:
          'Password recovery is temporarily unavailable. Please try again.',
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.inconsistentResponse() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.inconsistentResponse,
      message: 'The password recovery response could not be verified.',
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.server() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.server,
      message: 'We could not start password recovery. Please try again.',
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.unknown() {
    return const PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.unknown,
      message: 'We could not start password recovery. Please try again.',
      canRetry: true,
    );
  }

  @override
  String toString() => message;
}
