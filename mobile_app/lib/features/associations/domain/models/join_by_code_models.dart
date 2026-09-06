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
      JoinCodeValidationStatus.valid => 'Code Verified',
      JoinCodeValidationStatus.invalid => 'Invalid Code',
      JoinCodeValidationStatus.expired => 'Code Expired',
      JoinCodeValidationStatus.alreadyUsed => 'Code Already Used',
      JoinCodeValidationStatus.unavailable => 'Code Unavailable',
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

  const JoinCodeValidationResult.valid({required JoinCodePreview preview})
    : this._(
        status: JoinCodeValidationStatus.valid,
        message: 'Code verified. Review the Jam3ete details before continuing.',
        preview: preview,
      );

  const JoinCodeValidationResult.invalid()
    : this._(
        status: JoinCodeValidationStatus.invalid,
        message: 'This code is invalid. Check the code and try again.',
      );

  const JoinCodeValidationResult.expired()
    : this._(
        status: JoinCodeValidationStatus.expired,
        message: 'This code has expired. Ask the Jam3ete owner for a new code.',
      );

  const JoinCodeValidationResult.alreadyUsed()
    : this._(
        status: JoinCodeValidationStatus.alreadyUsed,
        message: 'This code has already been used and cannot be used again.',
      );

  const JoinCodeValidationResult.unavailable()
    : this._(
        status: JoinCodeValidationStatus.unavailable,
        message: 'This Jam3ete code cannot currently be used.',
      );

  final JoinCodeValidationStatus status;
  final String message;
  final JoinCodePreview? preview;

  bool get isValid {
    return status == JoinCodeValidationStatus.valid && preview != null;
  }
}

class JoinCodeValidationException implements Exception {
  const JoinCodeValidationException({
    this.message = 'Unable to validate the code right now. Please try again.',
  });

  final String message;

  @override
  String toString() {
    return message;
  }
}
