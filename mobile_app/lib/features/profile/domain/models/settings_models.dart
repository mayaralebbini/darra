import 'package:darra_app/core/localization/l10n.dart';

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
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraSettingsFailure.forbidden() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.forbidden,
      message: L10n.current.settingsNotAllowed,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraSettingsFailure.network() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.network,
      message: L10n.current.settingsLoadConnection,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.unavailable() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.unavailable,
      message: L10n.current.settingsTemporarilyUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.inconsistentResponse() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.inconsistentResponse,
      message: L10n.current.settingsCouldNotVerify,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.server() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.server,
      message: L10n.current.settingsUpdateUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraSettingsFailure.unknown() {
    return DarraSettingsFailure._(
      type: DarraSettingsFailureType.unknown,
      message: L10n.current.settingsUnknown,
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
