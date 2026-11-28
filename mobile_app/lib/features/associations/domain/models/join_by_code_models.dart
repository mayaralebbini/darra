import 'package:darra_app/core/localization/l10n.dart';

enum JoinCodeValidationStatus {
  valid,
  invalid,
  expired,
  alreadyUsed,
  unavailable,
}

extension JoinCodeValidationStatusLabel on JoinCodeValidationStatus {
  String get label {
    return switch (this) {
      JoinCodeValidationStatus.valid => L10n.current.codeVerified,
      JoinCodeValidationStatus.invalid => L10n.current.invalidCode,
      JoinCodeValidationStatus.expired => L10n.current.codeExpired,
      JoinCodeValidationStatus.alreadyUsed => L10n.current.codeAlreadyUsed,
      JoinCodeValidationStatus.unavailable => L10n.current.codeUnavailable,
    };
  }
}

class JoinCodeRules {
  const JoinCodeRules._();

  static const int requiredLength = 6;

  static final RegExp _validPattern = RegExp(r'^[A-Z0-9]{6}$');

  static String normalize(String value) {
    return value.trim().toUpperCase();
  }

  static bool isValidFormat(String value) {
    return _validPattern.hasMatch(normalize(value));
  }
}

class JoinCodePreview {
  const JoinCodePreview({
    required this.associationId,
    required this.name,
    required this.ownerName,
    required this.monthlyContribution,
    required this.totalShares,
    required this.filledShares,
    required this.startDate,
  });

  final String associationId;
  final String name;
  final String ownerName;
  final double monthlyContribution;
  final int totalShares;
  final int filledShares;
  final DateTime startDate;

  int get availableShares {
    final int available = totalShares - filledShares;

    if (available < 0) {
      return 0;
    }

    return available;
  }

  bool get hasAvailableShares {
    return availableShares > 0;
  }
}

class JoinCodeValidationResult {
  const JoinCodeValidationResult._({
    required this.status,
    required this.message,
    this.preview,
  });

  JoinCodeValidationResult.valid({required JoinCodePreview preview})
    : this._(
        status: JoinCodeValidationStatus.valid,
        message: L10n.current.codeVerifiedMessage,
        preview: preview,
      );

  JoinCodeValidationResult.invalid()
    : this._(
        status: JoinCodeValidationStatus.invalid,
        message: L10n.current.codeInvalidMessage,
      );

  JoinCodeValidationResult.expired()
    : this._(
        status: JoinCodeValidationStatus.expired,
        message: L10n.current.codeExpiredMessage,
      );

  JoinCodeValidationResult.alreadyUsed()
    : this._(
        status: JoinCodeValidationStatus.alreadyUsed,
        message: L10n.current.codeAlreadyUsedMessage,
      );

  JoinCodeValidationResult.unavailable()
    : this._(
        status: JoinCodeValidationStatus.unavailable,
        message: L10n.current.codeUnavailableMessage,
      );

  final JoinCodeValidationStatus status;
  final String message;
  final JoinCodePreview? preview;

  bool get isValid {
    return status == JoinCodeValidationStatus.valid && preview != null;
  }
}

class JoinCodeValidationException implements Exception {
  const JoinCodeValidationException({this._message});

  final String? _message;

  String get message => _message ?? L10n.current.unableToValidateCode;

  @override
  String toString() {
    return message;
  }
}
