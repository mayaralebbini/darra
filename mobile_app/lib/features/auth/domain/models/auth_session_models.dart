enum AuthUserRole { user, admin }

enum AuthUserStatus { active, inactive }

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.mobileNumber,
    required this.email,
    required this.role,
    required this.status,
  });

  final String id;
  final String fullName;
  final String username;
  final String mobileNumber;
  final String email;
  final AuthUserRole role;
  final AuthUserStatus status;

  factory AuthUser.fromJson(Object? value) {
    final Map<String, dynamic> json = _requireObject(
      value,
      'authentication user',
    );

    return AuthUser(
      id: _requireString(json, 'id'),
      fullName: _requireString(json, 'fullName'),
      username: _requireString(json, 'username'),
      mobileNumber: _requireString(json, 'mobileNumber'),
      email: _requireString(json, 'email'),
      role: _parseRole(_requireString(json, 'role')),
      status: _parseStatus(_requireString(json, 'status')),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fullName': fullName,
      'username': username,
      'mobileNumber': mobileNumber,
      'email': email,
      'role': switch (role) {
        AuthUserRole.user => 'USER',
        AuthUserRole.admin => 'ADMIN',
      },
      'status': switch (status) {
        AuthUserStatus.active => 'ACTIVE',
        AuthUserStatus.inactive => 'INACTIVE',
      },
    };
  }
}

class AuthTokenSet {
  const AuthTokenSet({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.accessTokenExpiresIn,
    required this.refreshTokenExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int accessTokenExpiresIn;
  final DateTime refreshTokenExpiresAt;

  bool isRefreshExpired({DateTime? now}) {
    final DateTime reference = now ?? DateTime.now().toUtc();

    return !refreshTokenExpiresAt.toUtc().isAfter(reference);
  }

  factory AuthTokenSet.fromJson(Object? value) {
    final Map<String, dynamic> json = _requireObject(
      value,
      'authentication tokens',
    );

    final String tokenType = _requireString(json, 'tokenType');

    if (tokenType != 'Bearer') {
      throw const FormatException('The authentication token type is invalid.');
    }

    final Object? rawAccessExpiry = json['accessTokenExpiresIn'];

    if (rawAccessExpiry is! num ||
        rawAccessExpiry.toInt() <= 0 ||
        rawAccessExpiry.toDouble() != rawAccessExpiry.toInt().toDouble()) {
      throw const FormatException('The access-token expiry is invalid.');
    }

    final String rawRefreshExpiry = _requireString(
      json,
      'refreshTokenExpiresAt',
    );

    final DateTime? refreshExpiry = DateTime.tryParse(rawRefreshExpiry);

    if (refreshExpiry == null) {
      throw const FormatException('The refresh-token expiry is invalid.');
    }

    return AuthTokenSet(
      accessToken: _requireString(json, 'accessToken'),
      refreshToken: _requireString(json, 'refreshToken'),
      tokenType: tokenType,
      accessTokenExpiresIn: rawAccessExpiry.toInt(),
      refreshTokenExpiresAt: refreshExpiry.toUtc(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'tokenType': tokenType,
      'accessTokenExpiresIn': accessTokenExpiresIn,
      'refreshTokenExpiresAt': refreshTokenExpiresAt.toUtc().toIso8601String(),
    };
  }
}

class AuthSessionResult {
  const AuthSessionResult({
    required this.user,
    required this.tokens,
    required this.requiresTermsAcceptance,
    this.termsVersion,
  });

  final AuthUser user;
  final AuthTokenSet tokens;
  final bool requiresTermsAcceptance;
  final String? termsVersion;

  factory AuthSessionResult.fromJson(Object? value) {
    final Map<String, dynamic> json = _requireObject(
      value,
      'authentication result',
    );

    final Object? rawRequiresTerms = json['requiresTermsAcceptance'];

    if (rawRequiresTerms is! bool) {
      throw const FormatException('The terms-acceptance state is invalid.');
    }

    final String? termsVersion = _optionalString(json, 'termsVersion');

    if (rawRequiresTerms &&
        (termsVersion == null || termsVersion.trim().isEmpty)) {
      throw const FormatException('The required terms version is missing.');
    }

    return AuthSessionResult(
      user: AuthUser.fromJson(json['user']),
      tokens: AuthTokenSet.fromJson(json['tokens']),
      requiresTermsAcceptance: rawRequiresTerms,
      termsVersion: termsVersion,
    );
  }
}

class PersistedAuthSession {
  const PersistedAuthSession({
    required this.user,
    required this.tokens,
    required this.requiresTermsAcceptance,
    required this.rememberMe,
    this.termsVersion,
  });

  final AuthUser user;
  final AuthTokenSet tokens;
  final bool requiresTermsAcceptance;

  /// Controls whether Splash may restore this session after a process restart.
  final bool rememberMe;

  final String? termsVersion;

  bool isRestorable({DateTime? now}) {
    return rememberMe && !tokens.isRefreshExpired(now: now);
  }

  factory PersistedAuthSession.fromJson(Object? value) {
    final Map<String, dynamic> json = _requireObject(
      value,
      'persisted authentication session',
    );

    final Object? rawRequiresTerms = json['requiresTermsAcceptance'];
    final Object? rawRememberMe = json['rememberMe'];

    if (rawRequiresTerms is! bool || rawRememberMe is! bool) {
      throw const FormatException(
        'The persisted authentication state is invalid.',
      );
    }

    final String? termsVersion = _optionalString(json, 'termsVersion');

    if (rawRequiresTerms &&
        (termsVersion == null || termsVersion.trim().isEmpty)) {
      throw const FormatException('The persisted terms version is invalid.');
    }

    return PersistedAuthSession(
      user: AuthUser.fromJson(json['user']),
      tokens: AuthTokenSet.fromJson(json['tokens']),
      requiresTermsAcceptance: rawRequiresTerms,
      rememberMe: rawRememberMe,
      termsVersion: termsVersion,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'user': user.toJson(),
      'tokens': tokens.toJson(),
      'requiresTermsAcceptance': requiresTermsAcceptance,
      'rememberMe': rememberMe,
      'termsVersion': termsVersion,
    };
  }

  PersistedAuthSession copyWith({
    AuthUser? user,
    AuthTokenSet? tokens,
    bool? requiresTermsAcceptance,
    bool? rememberMe,
    String? termsVersion,
    bool clearTermsVersion = false,
  }) {
    return PersistedAuthSession(
      user: user ?? this.user,
      tokens: tokens ?? this.tokens,
      requiresTermsAcceptance:
          requiresTermsAcceptance ?? this.requiresTermsAcceptance,
      rememberMe: rememberMe ?? this.rememberMe,
      termsVersion: clearTermsVersion
          ? null
          : termsVersion ?? this.termsVersion,
    );
  }
}

Map<String, dynamic> _requireObject(Object? value, String label) {
  if (value is! Map) {
    throw FormatException('The $label must be a JSON object.');
  }

  try {
    return Map<String, dynamic>.from(value);
  } catch (_) {
    throw FormatException('The $label must contain string keys.');
  }
}

String _requireString(Map<String, dynamic> json, String key) {
  final Object? value = json[key];

  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The "$key" value is invalid.');
  }

  return value.trim();
}

String? _optionalString(Map<String, dynamic> json, String key) {
  final Object? value = json[key];

  if (value == null) {
    return null;
  }

  if (value is! String || value.trim().isEmpty) {
    throw FormatException('The "$key" value is invalid.');
  }

  return value.trim();
}

AuthUserRole _parseRole(String value) {
  return switch (value) {
    'USER' => AuthUserRole.user,
    'ADMIN' => AuthUserRole.admin,
    _ => throw const FormatException(
      'The authentication user role is invalid.',
    ),
  };
}

AuthUserStatus _parseStatus(String value) {
  return switch (value) {
    'ACTIVE' => AuthUserStatus.active,
    'INACTIVE' => AuthUserStatus.inactive,
    _ => throw const FormatException(
      'The authentication user status is invalid.',
    ),
  };
}
