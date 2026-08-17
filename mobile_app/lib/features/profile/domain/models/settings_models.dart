class DarraSettingsPermissions {
  const DarraSettingsPermissions({
    required this.canUpdateNotificationPreference,
  });

  final bool canUpdateNotificationPreference;
}

class DarraUserSettings {
  const DarraUserSettings({
    required this.languageCode,
    required this.inAppNotificationsEnabled,
    required this.permissions,
  });

  final String languageCode;
  final bool inAppNotificationsEnabled;
  final DarraSettingsPermissions permissions;

  String get normalizedLanguageCode => languageCode.trim().toLowerCase();

  String get languageDisplayName {
    return normalizedLanguageCode == 'en' ? 'English' : normalizedLanguageCode;
  }

  bool get isConsistent => normalizedLanguageCode == 'en';

  DarraUserSettings copyWith({
    String? languageCode,
    bool? inAppNotificationsEnabled,
    DarraSettingsPermissions? permissions,
  }) {
    return DarraUserSettings(
      languageCode: languageCode ?? this.languageCode,
      inAppNotificationsEnabled:
          inAppNotificationsEnabled ?? this.inAppNotificationsEnabled,
      permissions: permissions ?? this.permissions,
    );
  }
}

class DarraSettingsUpdateRequest {
  const DarraSettingsUpdateRequest({required this.inAppNotificationsEnabled});

  final bool inAppNotificationsEnabled;
}

enum DarraSettingsFailureType {
  authenticationRequired,
  forbidden,
  network,
  unavailable,
  inconsistentResponse,
  server,
  unknown,
}

class DarraSettingsFailure implements Exception {
  const DarraSettingsFailure._({
    required this.type,
    required this.message,
    required this.canRetry,
    required this.shouldHideProtectedData,
  });

  final DarraSettingsFailureType type;
  final String message;
  final bool canRetry;
  final bool shouldHideProtectedData;

  factory DarraSettingsFailure.authenticationRequired() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.authenticationRequired,
      message: 'Your session has expired. Please sign in again.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraSettingsFailure.forbidden() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.forbidden,
      message: 'You are not allowed to open account settings.',
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraSettingsFailure.network() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.network,
      message:
          'We could not load your settings. Check your connection and try again.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.unavailable() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.unavailable,
      message: 'Your account settings are temporarily unavailable.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.inconsistentResponse() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.inconsistentResponse,
      message: 'Your account settings could not be verified.',
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.server() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.server,
      message: 'DARRA could not update your settings right now.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.unknown() {
    return const DarraSettingsFailure._(
      type: DarraSettingsFailureType.unknown,
      message: 'Something went wrong with your account settings.',
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  @override
  String toString() => message;
}

class DarraSettingsViewState {
  const DarraSettingsViewState({
    required this.settings,
    this.isSavingNotificationPreference = false,
    this.actionFailure,
  });

  final DarraUserSettings settings;
  final bool isSavingNotificationPreference;
  final DarraSettingsFailure? actionFailure;

  DarraSettingsViewState copyWith({
    DarraUserSettings? settings,
    bool? isSavingNotificationPreference,
    DarraSettingsFailure? actionFailure,
    bool clearActionFailure = false,
  }) {
    return DarraSettingsViewState(
      settings: settings ?? this.settings,
      isSavingNotificationPreference:
          isSavingNotificationPreference ?? this.isSavingNotificationPreference,
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
    );
  }
}
