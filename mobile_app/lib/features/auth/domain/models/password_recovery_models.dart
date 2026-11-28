import 'package:darra_app/core/localization/l10n.dart';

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
  const ForgotPasswordResult({required this.recoveryContext, this._message});

  static String get genericAcceptedMessage => L10n.current.recoveryStepReady;

  final PasswordRecoveryContext recoveryContext;
  final String? _message;

  String get message => _message ?? genericAcceptedMessage;

  bool get isConsistent {
    return recoveryContext.isConsistent &&
        message.trim() == genericAcceptedMessage;
  }
}

class TrainingPasswordPolicy {
  const TrainingPasswordPolicy({
    this.minimumLength = 8,
    this.requireLetter = true,
    this.requireNumber = true,
  });

  final int minimumLength;
  final bool requireLetter;
  final bool requireNumber;

  PasswordPolicyStatus evaluate(String password) {
    return PasswordPolicyStatus(
      minimumLengthMet: password.length >= minimumLength,
      letterMet: !requireLetter || RegExp(r'[A-Za-z]').hasMatch(password),
      numberMet: !requireNumber || RegExp(r'[0-9]').hasMatch(password),
    );
  }

  bool isValid(String password) => evaluate(password).isValid;
}

class PasswordPolicyStatus {
  const PasswordPolicyStatus({
    required this.minimumLengthMet,
    required this.letterMet,
    required this.numberMet,
  });

  final bool minimumLengthMet;
  final bool letterMet;
  final bool numberMet;

  bool get isValid => minimumLengthMet && letterMet && numberMet;

  int get completedRuleCount {
    int count = 0;

    if (minimumLengthMet) {
      count++;
    }
    if (letterMet) {
      count++;
    }
    if (numberMet) {
      count++;
    }

    return count;
  }
}

class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.recoveryContext,
    required this.newPassword,
    required this.confirmPassword,
  });

  final PasswordRecoveryContext recoveryContext;
  final String newPassword;
  final String confirmPassword;

  bool get hasValidContext => recoveryContext.isConsistent;

  bool passwordsMatch() => newPassword == confirmPassword;

  bool meetsPolicy(TrainingPasswordPolicy policy) {
    return policy.isValid(newPassword);
  }

  bool isValid(TrainingPasswordPolicy policy) {
    return hasValidContext && meetsPolicy(policy) && passwordsMatch();
  }
}

class ResetPasswordResult {
  const ResetPasswordResult({this._message});

  static String get successMessage => L10n.current.recoveryPasswordUpdated;

  final String? _message;

  String get message => _message ?? successMessage;

  bool get isConsistent => message.trim() == successMessage;
}

enum PasswordRecoveryFailureType {
  validation,
  weakPassword,
  mismatch,
  expired,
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
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.validation,
      message: L10n.current.recoveryInvalidIdentifier,
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.weakPassword() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.weakPassword,
      message: L10n.current.recoveryInvalidPassword,
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.mismatch() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.mismatch,
      message: L10n.current.recoveryPasswordsMismatch,
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.expired() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.expired,
      message: L10n.current.recoveryStepExpired,
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.network() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.network,
      message: L10n.current.errorLoadInfoConnection,
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.forgotServer() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.server,
      message: L10n.current.recoveryStartFailed,
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.forgotUnknown() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.unknown,
      message: L10n.current.recoveryStartFailed,
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.unavailable() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.unavailable,
      message: L10n.current.recoveryUnavailable,
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.inconsistentResponse() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.inconsistentResponse,
      message: L10n.current.recoveryResponseUnverified,
      canRetry: false,
    );
  }

  factory PasswordRecoveryFailure.server() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.server,
      message: L10n.current.recoveryUpdateFailed,
      canRetry: true,
    );
  }

  factory PasswordRecoveryFailure.unknown() {
    return PasswordRecoveryFailure._(
      type: PasswordRecoveryFailureType.unknown,
      message: L10n.current.recoveryUpdateFailed,
      canRetry: true,
    );
  }

  @override
  String toString() => message;
}
