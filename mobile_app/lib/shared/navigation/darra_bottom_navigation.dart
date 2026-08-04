import 'package:flutter/material.dart';

class DarraBottomNavigation extends StatelessWidget {
  const DarraBottomNavigation({
    required this.selectedIndex,
    required this.unreadNotifications,
    required this.onDestinationSelected,
    super.key,
  });

  final int selectedIndex;
  final int unreadNotifications;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 72,
      selectedIndex: selectedIndex,
      labelBehavior:
          NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: onDestinationSelected,
      destinations: <NavigationDestination>[
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        const NavigationDestination(
          icon: Icon(
            Icons.account_balance_wallet_outlined,
          ),
          selectedIcon: Icon(
            Icons.account_balance_wallet_rounded,
          ),
          label: 'Wallet',
        ),
        NavigationDestination(
          icon: Badge.count(
            count: unreadNotifications,
            isLabelVisible: unreadNotifications > 0,
            child: const Icon(
              Icons.notifications_outlined,
            ),
          ),
          selectedIcon: Badge.count(
            count: unreadNotifications,
            isLabelVisible: unreadNotifications > 0,
            child: const Icon(
              Icons.notifications_rounded,
            ),
          ),
          label: 'Alerts',
        ),
        const NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}