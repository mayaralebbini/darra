import 'dart:convert';

import 'package:darra_app/core/storage/secure_storage_service.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';

class AuthSessionStorage {
  AuthSessionStorage(this._storage);

  static const String _sessionKey = 'darra.auth.session.v1';

  final SecureStorageService _storage;

  Future<PersistedAuthSession?> readSession() async {
    final String? rawValue = await _storage.read(_sessionKey);

    if (rawValue == null || rawValue.trim().isEmpty) {
      return null;
    }

    try {
      final Object? decoded = jsonDecode(rawValue);

      return PersistedAuthSession.fromJson(decoded);
    } on FormatException {
      await clearSession();
      return null;
    }
  }

  Future<void> writeSession(PersistedAuthSession session) {
    return _storage.write(
      key: _sessionKey,
      value: jsonEncode(session.toJson()),
    );
  }

  Future<void> clearSession() {
    return _storage.delete(_sessionKey);
  }
}
