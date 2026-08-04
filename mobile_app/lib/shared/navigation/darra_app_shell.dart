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

    final _ShellPageConfiguration pageConfiguration = _resolvePageConfiguration(
      currentPath: currentPath,
      selectedIndex: navigationShell.currentIndex,
    );

    final int unreadNotifications = ref
        .watch(homeSummaryProvider)
        .when(
          data: (summary) => summary.unreadNotifications,
          loading: () => 0,
          error: (_, _) => 0,
        );

    return Scaffold(
      appBar: DarraAppBar(
        title: pageConfiguration.title,
        unreadNotifications: unreadNotifications,
        showBackButton: pageConfiguration.backFallbackRoute != null,
        onBackPressed: pageConfiguration.backFallbackRoute == null
            ? null
            : () {
                _handleBack(
                  context,
                  fallbackRoute: pageConfiguration.backFallbackRoute!,
                );
              },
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

  void _handleBack(BuildContext context, {required String fallbackRoute}) {
    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go(fallbackRoute);
  }

  _ShellPageConfiguration _resolvePageConfiguration({
    required String currentPath,
    required int selectedIndex,
  }) {
    if (currentPath == AppRoutes.modules) {
      return const _ShellPageConfiguration(title: 'Home');
    }

    if (currentPath == AppRoutes.associations) {
      return const _ShellPageConfiguration(
        title: 'Jam3ete',
        backFallbackRoute: AppRoutes.modules,
      );
    }

    if (currentPath == AppRoutes.associationsPublic) {
      return const _ShellPageConfiguration(
        title: 'Public Jam3ete',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsJoinCode) {
      return const _ShellPageConfiguration(
        title: 'Join by Code',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsCreate) {
      return const _ShellPageConfiguration(
        title: 'Create Jam3ete',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsInvitations) {
      return const _ShellPageConfiguration(
        title: 'Invitations',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/join-requests/')) {
      return const _ShellPageConfiguration(
        title: 'Review Join Request',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/') &&
        currentPath.endsWith('/manage')) {
      return const _ShellPageConfiguration(
        title: 'Manage Jam3ete',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/')) {
      return const _ShellPageConfiguration(
        title: 'Jam3ete Details',
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.rentals) {
      return const _ShellPageConfiguration(
        title: 'Rentals',
        backFallbackRoute: AppRoutes.modules,
      );
    }

    return switch (selectedIndex) {
      0 => const _ShellPageConfiguration(title: 'Home'),
      1 => const _ShellPageConfiguration(title: 'Wallet'),
      2 => const _ShellPageConfiguration(title: 'Alerts'),
      3 => const _ShellPageConfiguration(title: 'Profile'),
      _ => const _ShellPageConfiguration(title: 'Home'),
    };
  }
}

class _ShellPageConfiguration {
  const _ShellPageConfiguration({required this.title, this.backFallbackRoute});

  final String title;
  final String? backFallbackRoute;
}
