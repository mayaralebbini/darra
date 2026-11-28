import 'package:darra_app/core/localization/l10n.dart';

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
    return EditProfileFailure._(
      type: EditProfileFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory EditProfileFailure.forbidden() {
    return EditProfileFailure._(
      type: EditProfileFailureType.forbidden,
      message: L10n.current.editProfileNotAllowed,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory EditProfileFailure.usernameTaken() {
    return EditProfileFailure._(
      type: EditProfileFailureType.usernameTaken,
      message: L10n.current.usernameInUse,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.validation() {
    return EditProfileFailure._(
      type: EditProfileFailureType.validation,
      message: L10n.current.editProfileCheckInfo,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.network() {
    return EditProfileFailure._(
      type: EditProfileFailureType.network,
      message: L10n.current.editProfileSaveConnection,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.server() {
    return EditProfileFailure._(
      type: EditProfileFailureType.server,
      message: L10n.current.editProfileSaveUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory EditProfileFailure.unknown() {
    return EditProfileFailure._(
      type: EditProfileFailureType.unknown,
      message: L10n.current.editProfileSaveUnknown,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  @override
  String toString() => message;
}
