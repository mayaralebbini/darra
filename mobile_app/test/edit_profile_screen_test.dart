import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/profile/domain/models/edit_profile_models.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/presentation/providers/edit_profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  group('MOB-15 Edit Profile screen', () {
    testWidgets('renders only approved editable identity fields', (
      WidgetTester tester,
    ) async {
      await _pumpEditProfile(tester);

      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Rana Khalil'), findsWidgets);
      expect(find.text('@ranakh'), findsOneWidget);
      expect(find.text('RK'), findsOneWidget);

      expect(find.text('Email'), findsNothing);
      expect(find.text('Mobile Number'), findsNothing);
      expect(find.text('Address'), findsNothing);
      expect(find.text('Date of Birth'), findsNothing);
      expect(find.text('Profile Photo'), findsNothing);

      expect(
        find.textContaining('Email and mobile number are sign-in identifiers'),
        findsOneWidget,
      );
    });

    testWidgets('save remains disabled until identity changes', (
      WidgetTester tester,
    ) async {
      await _pumpEditProfile(tester);

      FilledButton saveButton = tester.widget<FilledButton>(
        find.byKey(const Key('edit-profile-save-button')),
      );

      expect(saveButton.onPressed, isNull);

      await tester.enterText(
        find.byKey(const Key('edit-profile-full-name-field')),
        'Rana Ahmad Khalil',
      );
      await tester.pump();

      saveButton = tester.widget<FilledButton>(
        find.byKey(const Key('edit-profile-save-button')),
      );

      expect(saveButton.onPressed, isNotNull);
    });

    testWidgets('valid save updates profile and returns to Profile', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpEditProfile(tester);

      await tester.enterText(
        find.byKey(const Key('edit-profile-full-name-field')),
        'Rana Ahmad Khalil',
      );
      await tester.enterText(
        find.byKey(const Key('edit-profile-username-field')),
        'rana.updated',
      );

      await _tapSave(tester);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profile);
      expect(find.text('Profile Destination'), findsOneWidget);
    });

    testWidgets('invalid username shows validation and does not save', (
      WidgetTester tester,
    ) async {
      int updaterCalls = 0;

      await _pumpEditProfile(
        tester,
        updater: (currentProfile, request) async {
          updaterCalls++;
          return currentProfile;
        },
      );

      await tester.enterText(
        find.byKey(const Key('edit-profile-username-field')),
        'bad username!',
      );

      await _tapSave(tester);
      await tester.pumpAndSettle();

      expect(
        find.text('Use letters, numbers, periods, or underscores only.'),
        findsOneWidget,
      );
      expect(updaterCalls, 0);
    });

    testWidgets('username conflict stays on screen with exact message', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpEditProfile(
        tester,
        updater: (currentProfile, request) async {
          throw EditProfileFailure.usernameTaken();
        },
      );

      await tester.enterText(
        find.byKey(const Key('edit-profile-username-field')),
        'existing.user',
      );

      await _tapSave(tester);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileEdit);
      expect(find.text('That username is already in use.'), findsOneWidget);
    });

    testWidgets('permission denied hides edit form', (
      WidgetTester tester,
    ) async {
      await _pumpEditProfile(
        tester,
        profile: _profile(
          permissions: const DarraProfilePermissions(
            canEditProfile: false,
            canManageMockCard: true,
            canOpenSettings: true,
          ),
        ),
      );

      expect(find.text('Profile Editing Unavailable'), findsOneWidget);
      expect(find.byKey(const Key('edit-profile-content')), findsNothing);
      expect(
        find.byKey(const Key('edit-profile-full-name-field')),
        findsNothing,
      );
    });

    testWidgets('authentication failure hides protected profile data', (
      WidgetTester tester,
    ) async {
      await _pumpEditProfile(
        tester,
        loadFailure: DarraProfileFailure.authenticationRequired(),
      );

      expect(find.text('Session Required'), findsOneWidget);
      expect(find.text('Rana Khalil'), findsNothing);
      expect(find.byKey(const Key('edit-profile-content')), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('dirty cancel requires explicit discard confirmation', (
      WidgetTester tester,
    ) async {
      int updaterCalls = 0;

      final GoRouter router = await _pumpEditProfile(
        tester,
        updater: (currentProfile, request) async {
          updaterCalls++;
          return currentProfile;
        },
      );

      await tester.enterText(
        find.byKey(const Key('edit-profile-full-name-field')),
        'Changed Name',
      );

      final Finder cancelButton = find.byKey(
        const Key('edit-profile-cancel-button'),
      );
      await tester.ensureVisible(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
      expect(router.state.uri.path, AppRoutes.profileEdit);

      await tester.tap(find.widgetWithText(TextButton, 'Keep Editing'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileEdit);

      await tester.tap(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profile);
      expect(updaterCalls, 0);
    });

    testWidgets('save authentication failure hides protected edit data', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpEditProfile(
        tester,
        updater: (currentProfile, request) async {
          throw EditProfileFailure.authenticationRequired();
        },
      );

      await tester.enterText(
        find.byKey(const Key('edit-profile-username-field')),
        'rana.updated',
      );

      await _tapSave(tester);
      await tester.pump();
      await tester.pumpAndSettle();

      expect(router.state.uri.path, AppRoutes.profileEdit);
      expect(find.text('Session Required'), findsOneWidget);
      expect(find.byKey(const Key('edit-profile-content')), findsNothing);
      expect(find.text('Rana Khalil'), findsNothing);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('unchanged cancel returns directly without discard dialog', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await _pumpEditProfile(tester);

      final Finder cancelButton = find.byKey(
        const Key('edit-profile-cancel-button'),
      );
      await tester.ensureVisible(cancelButton);
      await tester.pumpAndSettle();
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsNothing);
      expect(router.state.uri.path, AppRoutes.profile);
    });
  });
}

Future<void> _tapSave(WidgetTester tester) async {
  final Finder saveButton = find.byKey(const Key('edit-profile-save-button'));

  await tester.ensureVisible(saveButton);
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
}

Future<GoRouter> _pumpEditProfile(
  WidgetTester tester, {
  DarraProfileSummary? profile,
  DarraProfileFailure? loadFailure,
  ProfileUpdater? updater,
}) async {
  final GoRouter router = GoRouter(
    initialLocation: AppRoutes.profileEdit,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.profileEdit,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: EditProfileScreen());
        },
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (BuildContext context, GoRouterState state) {
          return const Scaffold(body: Text('Profile Destination'));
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
        profileLoaderProvider.overrideWithValue(() async {
          if (loadFailure != null) {
            throw loadFailure;
          }

          return profile ?? _profile();
        }),
        profileUpdaterProvider.overrideWithValue(
          updater ??
              (
                DarraProfileSummary currentProfile,
                EditProfileRequest request,
              ) async {
                return currentProfile.copyWith(
                  fullName: request.normalizedFullName,
                  username: request.normalizedUsername,
                );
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
