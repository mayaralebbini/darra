import 'package:darra_app/core/localization/l10n.dart';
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
      return _ShellPageConfiguration(title: L10n.current.home);
    }

    // -----------------------------------------------------------------
    // Jam3ete
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.associations) {
      return _ShellPageConfiguration(
        title: L10n.current.moduleJam3ete,
        backFallbackRoute: AppRoutes.modules,
      );
    }

    if (currentPath == AppRoutes.associationsPublic) {
      return _ShellPageConfiguration(
        title: L10n.current.publicJam3ete,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsJoinCode) {
      return _ShellPageConfiguration(
        title: L10n.current.joinByCode,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsCreate) {
      return _ShellPageConfiguration(
        title: L10n.current.createJam3ete,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath == AppRoutes.associationsInvitations) {
      return _ShellPageConfiguration(
        title: L10n.current.invitations,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/join-requests/')) {
      return _ShellPageConfiguration(
        title: L10n.current.reviewJoinRequest,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/') &&
        currentPath.endsWith('/manage')) {
      return _ShellPageConfiguration(
        title: L10n.current.manageJam3ete,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    if (currentPath.startsWith('${AppRoutes.associations}/')) {
      return _ShellPageConfiguration(
        title: L10n.current.jam3eteDetails,
        backFallbackRoute: AppRoutes.associations,
      );
    }

    // -----------------------------------------------------------------
    // Rentals
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.rentals) {
      return _ShellPageConfiguration(
        title: L10n.current.moduleRentals,
        backFallbackRoute: AppRoutes.modules,
      );
    }

    if (currentPath == AppRoutes.rentalsCreate) {
      return _ShellPageConfiguration(
        title: L10n.current.createContract,
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath == AppRoutes.rentalsCreateReview) {
      return _ShellPageConfiguration(
        title: L10n.current.reviewContract,
        backFallbackRoute: AppRoutes.rentalsCreate,
      );
    }

    if (currentPath == AppRoutes.rentalsCreateSuccess) {
      return _ShellPageConfiguration(
        title: L10n.current.contractSaved,
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/verification-requests/')) {
      return _ShellPageConfiguration(
        title: L10n.current.tenantVerification,
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/') &&
        currentPath.endsWith('/tenant-review')) {
      return _ShellPageConfiguration(
        title: L10n.current.reviewContract,
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/') &&
        currentPath.endsWith('/termination/request')) {
      final String? contractId = _extractRentalContractId(currentPath);

      return _ShellPageConfiguration(
        title: L10n.current.requestTermination,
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
        title: L10n.current.reviewTermination,
        backFallbackRoute: contractId == null
            ? AppRoutes.rentals
            : AppRoutes.rentalDetails(contractId),
      );
    }

    if (currentPath.startsWith('${AppRoutes.rentals}/')) {
      return _ShellPageConfiguration(
        title: L10n.current.contractDetails,
        backFallbackRoute: AppRoutes.rentals,
      );
    }

    // -----------------------------------------------------------------
    // Wallet
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.wallet) {
      return _ShellPageConfiguration(title: L10n.current.unifiedWallet);
    }

    if (currentPath == AppRoutes.walletTransactions) {
      return _ShellPageConfiguration(
        title: L10n.current.allTransactions,
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    if (currentPath.startsWith('${AppRoutes.walletTransactions}/')) {
      return _ShellPageConfiguration(
        title: L10n.current.transactionDetails,
        backFallbackRoute: AppRoutes.walletTransactions,
      );
    }

    if (currentPath.startsWith('${AppRoutes.wallet}/payments/')) {
      return _ShellPageConfiguration(
        title: L10n.current.paymentDetails,
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    if (currentPath == AppRoutes.walletCard) {
      return _ShellPageConfiguration(
        title: L10n.current.mockPaymentCard,
        backFallbackRoute: AppRoutes.wallet,
      );
    }

    // -----------------------------------------------------------------
    // Notifications
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.notifications) {
      return _ShellPageConfiguration(title: L10n.current.notifications);
    }

    // -----------------------------------------------------------------
    // Profile
    // -----------------------------------------------------------------

    if (currentPath == AppRoutes.profile) {
      return _ShellPageConfiguration(title: L10n.current.profile);
    }

    if (currentPath == AppRoutes.profileEdit) {
      return _ShellPageConfiguration(
        title: L10n.current.editProfile,
        backFallbackRoute: AppRoutes.profile,
      );
    }

    if (currentPath == AppRoutes.profileSettings) {
      return _ShellPageConfiguration(
        title: L10n.current.settings,
        backFallbackRoute: AppRoutes.profile,
      );
    }

    // -----------------------------------------------------------------
    // Main shell destinations
    // -----------------------------------------------------------------

    return switch (selectedIndex) {
      0 => _ShellPageConfiguration(title: L10n.current.home),
      1 => _ShellPageConfiguration(title: L10n.current.unifiedWallet),
      2 => _ShellPageConfiguration(title: L10n.current.notifications),
      3 => _ShellPageConfiguration(title: L10n.current.profile),
      _ => _ShellPageConfiguration(title: L10n.current.home),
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
