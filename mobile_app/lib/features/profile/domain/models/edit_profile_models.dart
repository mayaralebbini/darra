class EditProfileRequest {
  const EditProfileRequest({required this.fullName, required this.username});

  final String fullName;
  final String username;

  String get normalizedFullName {
    return fullName.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String get normalizedUsername {
    String value = username.trim().toLowerCase();

    if (value.startsWith('@')) {
      value = value.substring(1);
    }

    return value;
  }

  bool get isValid {
    final String name = normalizedFullName;
    final String handle = normalizedUsername;

    return name.length >= 2 &&
        name.length <= 80 &&
        handle.length >= 3 &&
        handle.length <= 30 &&
        RegExp(r'^[a-z0-9._]+$').hasMatch(handle);
  }
}

enum EditProfileFailureType {
  authenticationRequired,
  forbidden,
  usernameTaken,
  validation,
  network,
  server,
  unknown,
}

class EditProfileFailure implements Exception {
  const EditProfileFailure._({
    required this.type,
    required this.message,
    required this.canRetry,
    required this.shouldHideProtectedData,
  });

  final EditProfileFailureType type;
  final String message;
  final bool canRetry;
  final bool shouldHideProtectedData;

  factory EditProfileFailure.authenticationRequired() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.authenticationRequired,
      message: 'Your session has expired. Please sign in again.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory EditProfileFailure.forbidden() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.forbidden,
      message: 'You are not allowed to edit this profile.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory EditProfileFailure.usernameTaken() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.usernameTaken,
      message: 'That username is already in use.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.validation() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.validation,
      message: 'Check the profile information and try again.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.network() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.network,
      message:
          'We could not save your profile. Check your connection and try again.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.server() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.server,
      message: 'DARRA could not save your profile right now.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.unknown() {
    return const EditProfileFailure._(
      type: EditProfileFailureType.unknown,
      message: 'Something went wrong while saving your profile.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  @override
  String toString() => message;
}
