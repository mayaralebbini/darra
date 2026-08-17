import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/home/presentation/providers/home_summary_provider.dart';
import 'package:darra_app/features/notifications/presentation/providers/notification_unread_count_provider.dart';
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

    ref.listen(homeSummaryProvider, (previous, next) {
      next.whenData((summary) {
        ref
            .read(notificationUnreadCountProvider.notifier)
            .synchronize(summary.unreadNotifications);
      });
    });

    final int unreadNotifications = ref.watch(notificationUnreadCountProvider);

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

    // -----------------------------------------------------------------
    // Jam3ete
    // -----------------------------------------------------------------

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

    // -----------------------------------------------------------------
    // Rentals
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.rentals) {
      return const _ShellPageConfiguration(
        title: 'Rentals',
        backFallbackRoute: AppRoutes.modules,
      );
    }

    if (currentPath == AppRoutes.rentalsCreate) {
      return const _ShellPageConfiguration(
        title: 'Create Contract',
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath == AppRoutes.rentalsCreateReview) {
      return const _ShellPageConfiguration(
        title: 'Review Contract',
        backFallbackRoute: AppRoutes.rentalsCreate,
      );
    }

    if (currentPath == AppRoutes.rentalsCreateSuccess) {
      return const _ShellPageConfiguration(
        title: 'Contract Saved',
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/verification-requests/')) {
      return const _ShellPageConfiguration(
        title: 'Tenant Verification',
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/') &&
        currentPath.endsWith('/tenant-review')) {
      return const _ShellPageConfiguration(
        title: 'Review Contract',
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/') &&
        currentPath.endsWith('/termination/request')) {
      final String? contractId = _extractRentalContractId(currentPath);

      return _ShellPageConfiguration(
        title: 'Request Termination',
        backFallbackRoute: contractId == null
            ? AppRoutes.rentals
            : AppRoutes.rentalDetails(contractId),
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/') &&
        currentPath.contains('/termination/') &&
        currentPath.endsWith('/review')) {
      final String? contractId = _extractRentalContractId(currentPath);

      return _ShellPageConfiguration(
        title: 'Review Termination',
        backFallbackRoute: contractId == null
            ? AppRoutes.rentals
            : AppRoutes.rentalDetails(contractId),
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/')) {
      return const _ShellPageConfiguration(
        title: 'Contract Details',
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    // -----------------------------------------------------------------
    // Wallet
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.wallet) {
      return const _ShellPageConfiguration(title: 'Unified Wallet');
    }

    if (currentPath == AppRoutes.walletTransactions) {
      return const _ShellPageConfiguration(
        title: 'All Transactions',
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    if (currentPath.startsWith('${AppRoutes.walletTransactions}/')) {
      return const _ShellPageConfiguration(
        title: 'Transaction Details',
        backFallbackRoute: AppRoutes.walletTransactions,
      );
    }

    if (currentPath.startsWith('${AppRoutes.wallet}/payments/')) {
      return const _ShellPageConfiguration(
        title: 'Payment Details',
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    if (currentPath == AppRoutes.walletCard) {
      return const _ShellPageConfiguration(
        title: 'Mock Payment Card',
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    // -----------------------------------------------------------------
    // Notifications
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.notifications) {
      return const _ShellPageConfiguration(title: 'Notifications');
    }

    // -----------------------------------------------------------------
    // Profile
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.profile) {
      return const _ShellPageConfiguration(title: 'Profile');
    }

    if (currentPath == AppRoutes.profileEdit) {
      return const _ShellPageConfiguration(
        title: 'Edit Profile',
        backFallbackRoute: AppRoutes.profile,
      );
    }

    if (currentPath == AppRoutes.profileSettings) {
      return const _ShellPageConfiguration(
        title: 'Settings',
        backFallbackRoute: AppRoutes.profile,
      );
    }

    // -----------------------------------------------------------------
    // Main shell destinations
    // -----------------------------------------------------------------

    return switch (selectedIndex) {
      0 => const _ShellPageConfiguration(title: 'Home'),
      1 => const _ShellPageConfiguration(title: 'Unified Wallet'),
      2 => const _ShellPageConfiguration(title: 'Notifications'),
      3 => const _ShellPageConfiguration(title: 'Profile'),
      _ => const _ShellPageConfiguration(title: 'Home'),
    };
  }

  String? _extractRentalContractId(String currentPath) {
    final List<String> segments = Uri.parse(currentPath).pathSegments;

    if (segments.length < 2 || segments.first != 'rentals') {
      return null;
    }

    final String contractId = segments[1].trim();

    if (contractId.isEmpty ||
        contractId == 'create' ||
        contractId == 'verification-requests') {
      return null;
    }

    return contractId;
  }
}

class _ShellPageConfiguration {
  const _ShellPageConfiguration({required this.title, this.backFallbackRoute});

  final String title;
  final String? backFallbackRoute;
}
