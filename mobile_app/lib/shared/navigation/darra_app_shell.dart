import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/shared/navigation/darra_app_bar.dart';
import 'package:darra_app/shared/navigation/darra_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DarraAppShell extends ConsumerWidget {
  const DarraAppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String currentPath = GoRouterState.of(context).uri.path;

    final int unreadNotifications = ref
        .watch(homeSummaryProvider)
        .when(
          data: (summary) => summary.unreadNotifications,
          loading: () => 0,
          error: (_, _)=> 0,
        );

    final bool isModuleHome =
        currentPath.startsWith(AppRoutes.jam3ete) ||
        currentPath.startsWith(AppRoutes.rentals);

    return Scaffold(
      appBar: DarraAppBar(
        title: _resolveTitle(
          currentPath: currentPath,
          selectedIndex: navigationShell.currentIndex,
        ),
        unreadNotifications: unreadNotifications,
        showBackButton: isModuleHome,
        onBackPressed: isModuleHome
            ? () {
                context.go(AppRoutes.modules);
              }
            : null,
        onNotificationsPressed: () {
          navigationShell.goBranch(2);
        },
        onProfilePressed: () {
          navigationShell.goBranch(3);
        },
      ),
      body: navigationShell,
      bottomNavigationBar: DarraBottomNavigation(
        selectedIndex: navigationShell.currentIndex,
        unreadNotifications: unreadNotifications,
        onDestinationSelected: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }

  String _resolveTitle({
    required String currentPath,
    required int selectedIndex,
  }) {
    if (currentPath.startsWith(AppRoutes.jam3ete)) {
      return 'Jam3ete';
    }

    if (currentPath.startsWith(AppRoutes.rentals)) {
      return 'Rentals';
    }

    return switch (selectedIndex) {
      0 => 'Home',
      1 => 'Wallet',
      2 => 'Alerts',
      3 => 'Profile',
      _ => 'Home',
    };
  }
}
