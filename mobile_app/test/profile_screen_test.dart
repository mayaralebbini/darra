import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/data/auth_session_storage.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_storage_provider.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-14 Profile screen', () {
    testWidgets('renders approved profile summary and actions', (
      WidgetTester tester,
    ) async {
      await _pumpProfile(tester, profile: _profile());

      expect(find.text('Rana Khalil'), findsOneWidget);
      expect(find.text('@ranakh'), findsOneWidget);
      expect(find.text('RK'), findsOneWidget);

      expect(find.text('Jam3ete'), findsOneWidget);
      expect(find.text('Contracts'), findsOneWidget);
      expect(find.text('1,200.00 JOD'), findsOneWidget);

      expect(find.text('Edit Profile'), findsWidgets);
      expect(find.text('Manage Mock Payment Card'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Log Out'), findsOneWidget);

      expect(find.text('Favorites'), findsNothing);
      expect(find.text('Support Center'), findsNothing);
      expect(find.textContaining("Jam'iya"), findsNothing);
    });

    testWidgets('permission-disabled profile actions are not tappable', (
      WidgetTester tester,
    ) async {
      await _pumpProfile(
        tester,
        profile: _profile(
          permissions: const DarraProfilePermissions(
            canEditProfile: false,
            canManageMockCard: false,
            canOpenSettings: false,
          ),
        ),
      );

      final ListTile editTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Edit Profile'),
          matching: find.byType(ListTile),
        ),
      );

      final ListTile cardTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Manage Mock Payment Card'),
          matching: find.byType(ListTile),
        ),
      );

      final ListTile settingsTile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Settings'),
          matching: find.byType(ListTile),
        ),
      );

      expect(editTile.enabled, isFalse);
      expect(cardTile.enabled, isFalse);
      expect(settingsTile.enabled, isFalse);
      expect(find.byKey(const Key('profile-edit-avatar-button')), findsNothing);
    });

    testWidgets('wallet summary opens Unified Wallet', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpProfile(tester, profile: _profile());

      await tester.tap(find.byKey(const Key('profile-wallet-summary-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.wallet);
      expect(find.text('Wallet Destination'), findsOneWidget);
    });

    testWidgets('account actions use approved destinations', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpProfile(tester, profile: _profile());

      await tester.tap(find.byKey(const Key('profile-edit-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileEdit);
      expect(find.text('Edit Profile Destination'), findsOneWidget);

      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile-settings-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileSettings);
      expect(find.text('Settings Destination'), findsOneWidget);

      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('profile-mock-card-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.walletCard);
      expect(find.text('Mock Card Destination'), findsOneWidget);
    });

    testWidgets('mock card navigation preserves Profile in the back stack', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpProfile(tester, profile: _profile());

      await tester.tap(find.byKey(const Key('profile-mock-card-button')));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.walletCard);
      expect(router.canPop(), isTrue);

      router.pop();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profile);
    });

    testWidgets('logout requires confirmation before returning to Login', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpProfile(tester, profile: _profile());

      await tester.scrollUntilVisible(
        find.byKey(const Key('profile-logout-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.byKey(const Key('profile-logout-button')));
      await tester.pumpAndSettle();

      expect(find.text('Log out of DARRA?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profile);

      await tester.tap(find.byKey(const Key('profile-logout-button')));
      await tester.pumpAndSettle();

      final Finder logOutButtons = find.widgetWithText(FilledButton, 'Log Out');

      expect(logOutButtons, findsWidgets);

      await tester.tap(logOutButtons.last);

      // Logout now resolves through AuthSessionController.
      // The test uses deterministic empty session storage,
      // so bounded pumps are sufficient and avoid waiting on
      // unrelated provider/plugin lifecycle work.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(router.state.uri.path, AppRoutes.login);

      expect(find.text('Login Destination'), findsOneWidget);
    });

    testWidgets('authentication failure hides protected profile data', (
      WidgetTester tester,
    ) async {
      await _pumpProfile(
        tester,
        loadFailure: DarraProfileFailure.authenticationRequired(),
      );

      expect(find.text('Session Required'), findsOneWidget);

      expect(
        find.text('Your session has expired. Please sign in again.'),
        findsOneWidget,
      );

      expect(find.byKey(const Key('profile-content')), findsNothing);

      expect(find.text('Rana Khalil'), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('retryable failure exposes Try Again and can recover', (
      WidgetTester tester,
    ) async {
      int calls = 0;

      await _pumpProfile(
        tester,
        profileLoader: () async {
          calls++;

          if (calls == 1) {
            throw DarraProfileFailure.network();
          }

          return _profile();
        },
      );

      expect(find.text('Could Not Load Profile'), findsOneWidget);

      expect(find.text('Try Again'), findsOneWidget);

      await tester.tap(find.text('Try Again'));

      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Rana Khalil'), findsOneWidget);

      expect(calls, 2);
    });
  });
}

Future<GoRouter> _pumpProfile(
  WidgetTester tester, {
  DarraProfileSummary? profile,
  DarraProfileFailure? loadFailure,
  ProfileLoader? profileLoader,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.profile,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.profile,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: ProfileScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Edit Profile Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.profileSettings,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Settings Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Wallet Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.walletCard,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Mock Card Destination'));
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Login Destination'));
        },
      ),
    ],
  );

  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authSessionStorageProvider.overrideWithValue(_TestAuthSessionStorage()),
        profileLoaderProvider.overrideWithValue(
          profileLoader ??
              () async {
                if (loadFailure != null) {
                  throw loadFailure;
                }

                return profile ?? _profile();
              },
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );

  await tester.pump();
  await tester.pumpAndSettle();

  return router;
}

DarraProfileSummary _profile({
  DarraProfilePermissions permissions = const DarraProfilePermissions(
    canEditProfile: true,
    canManageMockCard: true,
    canOpenSettings: true,
  ),
}) {
  return DarraProfileSummary(
    userId: 'user-001',
    fullName: 'Rana Khalil',
    username: 'ranakh',
    jam3eteCount: 3,
    rentalContractsCount: 1,
    walletBalance: 1200,
    currencyCode: 'JOD',
    permissions: permissions,
  );
}

class _TestAuthSessionStorage implements AuthSessionStorage {
  @override
  Future<PersistedAuthSession?> readSession() async {
    return null;
  }

  @override
  Future<void> writeSession(PersistedAuthSession session) async {}

  @override
  Future<void> clearSession() async {}
}
