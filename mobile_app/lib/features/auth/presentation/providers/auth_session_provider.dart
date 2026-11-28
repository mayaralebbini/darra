import 'package:darra_app/core/localization/l10n.dart';
import 'dart:async';

import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/features/auth/data/auth_repository.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/data/auth_terms_repository.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_repository_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_terms_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final AsyncNotifierProvider<AuthSessionController, PersistedAuthSession?>
authSessionProvider =
    AsyncNotifierProvider<AuthSessionController, PersistedAuthSession?>(
      AuthSessionController.new,
      // Never retry session restoration automatically. Riverpod's default
      // retry keeps the provider loading while it rebuilds after a failed
      // startup refresh (for example an unreachable API), which left the
      // Splash screen waiting forever. A failed restore must complete so the
      // Splash can send the user to Login.
      retry: _neverRetry,
    );

Duration? _neverRetry(int retryCount, Object error) => null;

class AuthSessionController extends AsyncNotifier<PersistedAuthSession?> {
  Future<AuthTokenSet?>? _refreshInFlight;

  AuthRepository get _repository {
    return ref.read(authRepositoryProvider);
  }

  AuthTermsRepository get _termsRepository {
    return ref.read(authTermsRepositoryProvider);
  }

  AuthSessionStorage get _storage {
    return ref.read(authSessionStorageProvider);
  }

  PersistedAuthSession? get currentSession {
    return switch (state) {
      AsyncData<PersistedAuthSession?>(:final value) => value,
      _ => null,
    };
  }

  String? get accessToken {
    return currentSession?.tokens.accessToken;
  }

  bool get isAuthenticated {
    return currentSession != null;
  }

  @override
  Future<PersistedAuthSession?> build() async {
    return _restorePersistedSession();
  }

  Future<AuthSessionResult> login(LoginRequest request) async {
    state = const AsyncLoading<PersistedAuthSession?>();

    try {
      final AuthSessionResult result = await _repository.login(request);

      final PersistedAuthSession session = PersistedAuthSession(
        user: result.user,
        tokens: result.tokens,
        requiresTermsAcceptance: result.requiresTermsAcceptance,
        rememberMe: request.rememberMe,
        termsVersion: result.termsVersion,
      );

      await _persistAccordingToRememberMe(session);

      state = AsyncData<PersistedAuthSession?>(session);

      return result;
    } catch (error, stackTrace) {
      state = AsyncError<PersistedAuthSession?>(error, stackTrace);
      rethrow;
    }
  }

  Future<AuthSessionResult> register(RegisterRequest request) async {
    state = const AsyncLoading<PersistedAuthSession?>();

    try {
      final AuthSessionResult result = await _repository.register(request);

      final PersistedAuthSession session = PersistedAuthSession(
        user: result.user,
        tokens: result.tokens,
        requiresTermsAcceptance: result.requiresTermsAcceptance,
        rememberMe: false,
        termsVersion: result.termsVersion,
      );

      // Backend registration has already succeeded.
      // Make the new in-memory session authoritative immediately.
      state = AsyncData<PersistedAuthSession?>(session);

      try {
        await _storage.clearSession();
      } catch (_) {
        // Registration must not be reported as failed only because
        // stale local secure-storage cleanup failed.
      }

      return result;
    } catch (error, stackTrace) {
      state = AsyncError<PersistedAuthSession?>(error, stackTrace);
      rethrow;
    }
  }

  Future<AuthTermsAcceptanceResult> acceptTerms(String termsVersion) async {
    final PersistedAuthSession? session = currentSession;

    if (session == null) {
      throw ApiFailure(
        type: ApiFailureType.authenticationRequired,
        code: 'AUTHENTICATION_REQUIRED',
        message: L10n.current.errorAuthenticationRequired,
      );
    }

    try {
      final AuthTermsAcceptanceResult result = await _termsRepository
          .acceptTerms(
            accessToken: session.tokens.accessToken,
            termsVersion: termsVersion,
          );

      final PersistedAuthSession updated = session.copyWith(
        requiresTermsAcceptance: result.requiresTermsAcceptance,
        termsVersion: result.termsVersion,
      );

      await _persistAccordingToRememberMe(updated);

      state = AsyncData<PersistedAuthSession?>(updated);

      return result;
    } on ApiFailure catch (failure) {
      if (failure.type == ApiFailureType.authenticationRequired) {
        try {
          await clearLocalSession();
        } catch (_) {
          // The in-memory authentication state is already cleared
          // before secure-storage cleanup is attempted.
        }
      }

      rethrow;
    }
  }

  Future<bool> synchronizeProfileIdentity({
    required String userId,
    required String fullName,
    required String username,
  }) async {
    final String normalizedUserId = userId.trim();

    final String normalizedFullName = fullName.trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );

    String normalizedUsername = username.trim().toLowerCase();

    if (normalizedUsername.startsWith('@')) {
      normalizedUsername = normalizedUsername.substring(1);
    }

    if (normalizedUserId.isEmpty ||
        normalizedFullName.isEmpty ||
        normalizedUsername.isEmpty) {
      return false;
    }

    final PersistedAuthSession? session = currentSession;

    if (session == null || session.user.id.trim() != normalizedUserId) {
      return false;
    }

    final AuthUser updatedUser = AuthUser(
      id: session.user.id,
      fullName: normalizedFullName,
      username: normalizedUsername,
      mobileNumber: session.user.mobileNumber,
      email: session.user.email,
      role: session.user.role,
      status: session.user.status,
    );

    final PersistedAuthSession updatedSession = session.copyWith(
      user: updatedUser,
    );

    state = AsyncData<PersistedAuthSession?>(updatedSession);

    await _persistSessionSnapshotBestEffort(updatedSession);

    final PersistedAuthSession? latest = currentSession;

    return latest != null && latest.user.id.trim() == normalizedUserId;
  }

  Future<AuthTokenSet?> refreshAccessToken() {
    final Future<AuthTokenSet?>? inFlight = _refreshInFlight;

    if (inFlight != null) {
      return inFlight;
    }

    final PersistedAuthSession? session = currentSession;

    if (session == null) {
      return Future<AuthTokenSet?>.value(null);
    }

    final Future<AuthTokenSet?> future = _refreshSession(session);

    _refreshInFlight = future;

    unawaited(
      future.then<void>(
        (_) {
          if (identical(_refreshInFlight, future)) {
            _refreshInFlight = null;
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (identical(_refreshInFlight, future)) {
            _refreshInFlight = null;
          }
        },
      ),
    );

    return future;
  }

  Future<void> logout() async {
    final PersistedAuthSession? session = currentSession;

    try {
      if (session != null) {
        await _repository.logout(session.tokens.refreshToken);
      }
    } finally {
      await clearLocalSession();
    }
  }

  Future<void> clearLocalSession() async {
    _refreshInFlight = null;

    state = const AsyncData<PersistedAuthSession?>(null);

    await _storage.clearSession();
  }

  Future<PersistedAuthSession?> _restorePersistedSession() async {
    final PersistedAuthSession? persisted = await _storage.readSession();

    if (persisted == null) {
      return null;
    }

    if (!persisted.isRestorable()) {
      await _storage.clearSession();
      return null;
    }

    try {
      final AuthTokenSet refreshedTokens = await _repository.refresh(
        persisted.tokens.refreshToken,
      );

      final PersistedAuthSession restored = persisted.copyWith(
        tokens: refreshedTokens,
      );

      await _storage.writeSession(restored);

      return restored;
    } on ApiFailure catch (failure) {
      if (failure.type == ApiFailureType.authenticationRequired) {
        await _storage.clearSession();
        return null;
      }

      rethrow;
    }
  }

  Future<AuthTokenSet?> _refreshSession(PersistedAuthSession session) async {
    try {
      final AuthTokenSet refreshedTokens = await _repository.refresh(
        session.tokens.refreshToken,
      );

      final PersistedAuthSession? latest = currentSession;

      // Logout, another login, or another session replacement
      // may have happened while the refresh request was in flight.
      // Never resurrect or overwrite a newer authentication state.
      if (latest == null ||
          latest.tokens.refreshToken != session.tokens.refreshToken) {
        return null;
      }

      final PersistedAuthSession updated = latest.copyWith(
        tokens: refreshedTokens,
      );

      await _persistAccordingToRememberMe(updated);

      state = AsyncData<PersistedAuthSession?>(updated);

      return refreshedTokens;
    } on ApiFailure catch (failure) {
      if (failure.type == ApiFailureType.authenticationRequired) {
        try {
          await clearLocalSession();
        } catch (_) {
          // In-memory authentication is already invalidated
          // before secure-storage cleanup is attempted.
        }

        return null;
      }

      rethrow;
    }
  }

  Future<void> _persistSessionSnapshotBestEffort(
    PersistedAuthSession snapshot,
  ) async {
    bool persisted = false;

    try {
      await _persistAccordingToRememberMe(snapshot);
      persisted = true;
    } catch (_) {
      // Backend profile mutation has already succeeded.
      // Local persistence failure must not report a false save failure.
    }

    final PersistedAuthSession? latest = currentSession;

    if (persisted && identical(latest, snapshot)) {
      return;
    }

    try {
      if (latest == null) {
        await _storage.clearSession();
      } else {
        await _persistAccordingToRememberMe(latest);
      }
    } catch (_) {
      // Keep the latest in-memory authentication state authoritative
      // for the current application process.
    }
  }

  Future<void> _persistAccordingToRememberMe(PersistedAuthSession session) {
    if (session.rememberMe) {
      return _storage.writeSession(session);
    }

    return _storage.clearSession();
  }
}
