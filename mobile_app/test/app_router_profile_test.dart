import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/domain/models/home_summary.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/profile/domain/models/profile_models.dart';
import 'package:darra_app/features/profile/domain/models/settings_models.dart';
import 'package:darra_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:darra_app/features/profile/presentation/providers/settings_provider.dart';
import 'package:darra_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:darra_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:darra_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('real app router opens MOB-14 and MOB-15 profile routes', (
    WidgetTester tester,
  ) async {
    appRouter.go(AppRoutes.profile);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeSummaryProvider.overrideWith((ref) async {
            return const HomeSummary(
              displayName: 'Demo User',
              activeJam3eteCycles: 2,
              rentalPaymentsDueSoon: 1,
              unreadNotifications: 2,
            );
          }),
          profileLoaderProvider.overrideWithValue(() async {
            return const DarraProfileSummary(
              userId: 'user-001',
              fullName: 'Rana Khalil',
              username: 'ranakh',
              jam3eteCount: 3,
              rentalContractsCount: 1,
              walletBalance: 1200,
              currencyCode: 'JOD',
              permissions: DarraProfilePermissions(
                canEditProfile: true,
                canManageMockCard: true,
                canOpenSettings: true,
              ),
            );
          }),
          settingsLoaderProvider.overrideWithValue(
            () async => const DarraUserSettings(
              languageCode: 'en',
              inAppNotificationsEnabled: true,
              permissions: DarraSettingsPermissions(
                canUpdateNotificationPreference: true,
              ),
            ),
          ),
        ],
        child: MaterialApp.router(routerConfig: appRouter),
      ),
    );

    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(DarraAppShell), findsOneWidget);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Rana Khalil'), findsOneWidget);

    appRouter.go(AppRoutes.profileEdit);
    await tester.pumpAndSettle();

    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.text('Edit Profile'), findsWidgets);
    expect(
      find.text('The Edit Profile screen is pending implementation.'),
      findsNothing,
    );
    expect(find.byKey(const Key('edit-profile-content')), findsOneWidget);
    expect(find.text('Page Not Found'), findsNothing);

    appRouter.go(AppRoutes.profileSettings);
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('In-app Notifications'), findsOneWidget);
    expect(
      find.text('The Settings screen is pending implementation.'),
      findsNothing,
    );
    expect(find.text('Page Not Found'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
