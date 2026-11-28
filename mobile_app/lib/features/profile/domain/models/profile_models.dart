import 'package:darra_app/core/localization/l10n.dart';

enum DarraProfileFailureType {
  authenticationRequired,
  forbidden,
  network,
  unavailable,
  inconsistentResponse,
  server,
  unknown,
}

class DarraProfilePermissions {
  const DarraProfilePermissions({
    required this.canEditProfile,
    required this.canManageMockCard,
    required this.canOpenSettings,
  });

  final bool canEditProfile;
  final bool canManageMockCard;
  final bool canOpenSettings;
}

class DarraProfileSummary {
  const DarraProfileSummary({
    required this.userId,
    required this.fullName,
    required this.username,
    required this.jam3eteCount,
    required this.rentalContractsCount,
    required this.walletBalance,
    required this.currencyCode,
    required this.permissions,
  });

  final String userId;
  final String fullName;
  final String username;
  final int jam3eteCount;
  final int rentalContractsCount;
  final double walletBalance;
  final String currencyCode;
  final DarraProfilePermissions permissions;

  String get normalizedUserId => userId.trim();

  String get normalizedFullName => fullName.trim();

  String get normalizedUsername {
    final String value = username.trim();

    if (value.startsWith('@')) {
      return value.substring(1);
    }

    return value;
  }

  String get displayUsername => '@$normalizedUsername';

  String get normalizedCurrencyCode => currencyCode.trim().toUpperCase();

  String get initials {
    final List<String> parts = normalizedFullName
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) {
      return '?';
    }

    if (parts.length == 1) {
      final String value = parts.first;
      return value.length == 1
          ? value.toUpperCase()
          : value.substring(0, 2).toUpperCase();
    }

    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  bool get isConsistent {
    if (normalizedUserId.isEmpty ||
        normalizedFullName.isEmpty ||
        normalizedUsername.isEmpty ||
        normalizedUsername.contains(RegExp(r'\s')) ||
        jam3eteCount < 0 ||
        rentalContractsCount < 0 ||
        !walletBalance.isFinite ||
        normalizedCurrencyCode != 'JOD') {
      return false;
    }

    return true;
  }

  DarraProfileSummary copyWith({
    String? fullName,
    String? username,
    int? jam3eteCount,
    int? rentalContractsCount,
    double? walletBalance,
    DarraProfilePermissions? permissions,
  }) {
    return DarraProfileSummary(
      userId: userId,
      fullName: fullName ?? this.fullName,
      username: username ?? this.username,
      jam3eteCount: jam3eteCount ?? this.jam3eteCount,
      rentalContractsCount: rentalContractsCount ?? this.rentalContractsCount,
      walletBalance: walletBalance ?? this.walletBalance,
      currencyCode: currencyCode,
      permissions: permissions ?? this.permissions,
    );
  }
}

class DarraProfileFailure implements Exception {
  const DarraProfileFailure._({
    required this.type,
    required this.message,
    required this.canRetry,
    required this.shouldHideProtectedData,
  });

  final DarraProfileFailureType type;
  final String message;
  final bool canRetry;
  final bool shouldHideProtectedData;

  factory DarraProfileFailure.authenticationRequired() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.authenticationRequired,
      message: L10n.current.errorSessionExpired,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraProfileFailure.forbidden() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.forbidden,
      message: L10n.current.profileNoAccess,
      canRetry: false,
      shouldHideProtectedData: true,
    );
  }

  factory DarraProfileFailure.network() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.network,
      message: L10n.current.errorLoadInfoConnection,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraProfileFailure.unavailable() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.unavailable,
      message: L10n.current.profileTemporarilyUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraProfileFailure.inconsistentResponse() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.inconsistentResponse,
      message: L10n.current.profileCouldNotVerify,
      canRetry: false,
      shouldHideProtectedData: false,
    );
  }

  factory DarraProfileFailure.server() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.server,
      message: L10n.current.profileLoadUnavailable,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  factory DarraProfileFailure.unknown() {
    return DarraProfileFailure._(
      type: DarraProfileFailureType.unknown,
      message: L10n.current.profileLoadUnknown,
      canRetry: true,
      shouldHideProtectedData: false,
    );
  }

  @override
  String toString() => message;
}
