import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'protected routes resolve to Splash while initial session is loading',
    () {
      final AsyncValue<PersistedAuthSession?> state =
          const AsyncLoading<PersistedAuthSession?>();

      for (final String path in <String>[
        AppRoutes.modules,
        AppRoutes.wallet,
        AppRoutes.profile,
        AppRoutes.notifications,
        AppRoutes.associations,
        AppRoutes.rentals,
      ]) {
        expect(
          resolveAuthRedirect(state, Uri.parse(path)),
          AppRoutes.splash,
          reason: '$path must remain protected during startup.',
        );
      }
    },
  );

  test('unauthenticated users cannot open protected application routes', () {
    final AsyncValue<PersistedAuthSession?> state =
        const AsyncData<PersistedAuthSession?>(null);

    for (final String path in <String>[
      AppRoutes.modules,
      AppRoutes.wallet,
      AppRoutes.walletTransactions,
      AppRoutes.profile,
      AppRoutes.notifications,
      AppRoutes.associations,
      AppRoutes.associationsCreate,
      AppRoutes.rentals,
      AppRoutes.rentalsCreate,
    ]) {
      expect(
        resolveAuthRedirect(state, Uri.parse(path)),
        AppRoutes.login,
        reason: '$path must require authentication.',
      );
    }
  });

  test(
    'unauthenticated users can open public authentication and legal routes',
    () {
      final AsyncValue<PersistedAuthSession?> state =
          const AsyncData<PersistedAuthSession?>(null);

      for (final String path in <String>[
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
        AppRoutes.terms,
      ]) {
        expect(
          resolveAuthRedirect(state, Uri.parse(path)),
          isNull,
          reason: '$path must remain public.',
        );
      }
    },
  );

  test('authenticated user can open protected routes', () {
    final AsyncValue<PersistedAuthSession?> state =
        AsyncData<PersistedAuthSession?>(_buildSession());

    for (final String path in <String>[
      AppRoutes.modules,
      AppRoutes.wallet,
      AppRoutes.profile,
      AppRoutes.notifications,
      AppRoutes.associations,
      AppRoutes.rentals,
    ]) {
      expect(
        resolveAuthRedirect(state, Uri.parse(path)),
        isNull,
        reason: '$path must be available to an authenticated user.',
      );
    }
  });

  test(
    'authenticated user is redirected away from authentication entry routes',
    () {
      final AsyncValue<PersistedAuthSession?> state =
          AsyncData<PersistedAuthSession?>(_buildSession());

      for (final String path in <String>[
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
      ]) {
        expect(resolveAuthRedirect(state, Uri.parse(path)), AppRoutes.modules);
      }
    },
  );

  test('session requiring Terms cannot enter protected application routes', () {
    final AsyncValue<PersistedAuthSession?> state =
        AsyncData<PersistedAuthSession?>(
          _buildSession(requiresTermsAcceptance: true),
        );

    final String expectedTermsRoute = Uri(
      path: AppRoutes.terms,
      queryParameters: const <String, String>{
        'source': 'login',
        'section': 'terms',
      },
    ).toString();

    expect(
      resolveAuthRedirect(state, Uri.parse(AppRoutes.wallet)),
      expectedTermsRoute,
    );

    expect(
      resolveAuthRedirect(state, Uri.parse(AppRoutes.modules)),
      expectedTermsRoute,
    );
  });

  test('session requiring Terms may stay on Terms screen', () {
    final AsyncValue<PersistedAuthSession?> state =
        AsyncData<PersistedAuthSession?>(
          _buildSession(requiresTermsAcceptance: true),
        );

    expect(
      resolveAuthRedirect(
        state,
        Uri.parse('${AppRoutes.terms}?source=login&section=terms'),
      ),
      isNull,
    );
  });
}

PersistedAuthSession _buildSession({bool requiresTermsAcceptance = false}) {
  return PersistedAuthSession(
    user: const AuthUser(
      id: 'router-user-001',
      fullName: 'DARRA Router User',
      username: 'router_user',
      mobileNumber: '+962791234567',
      email: 'router@darra.test',
      role: AuthUserRole.user,
      status: AuthUserStatus.active,
    ),
    tokens: AuthTokenSet(
      accessToken: 'router-access-token',
      refreshToken: 'router-refresh-token',
      tokenType: 'Bearer',
      accessTokenExpiresIn: 900,
      refreshTokenExpiresAt: DateTime.utc(2035, 1, 1),
    ),
    requiresTermsAcceptance: requiresTermsAcceptance,
    rememberMe: true,
    termsVersion: '1.0',
  );
}
