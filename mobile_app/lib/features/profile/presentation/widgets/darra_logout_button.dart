import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DarraLogoutButton extends StatelessWidget {
  const DarraLogoutButton({super.key, this.label = 'Log Out'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        foregroundColor: colors.error,
        backgroundColor: colors.errorContainer.withValues(alpha: 0.35),
        minimumSize: const Size.fromHeight(54),
      ),
      onPressed: () {
        _confirmLogout(context);
      },
      icon: const Icon(Icons.logout_rounded),
      label: Text(label),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Log out of DARRA?'),
          content: const Text(
            'You will return to the Log In screen. '
            'No real account or financial data is affected in this training build.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    // Temporary training behavior.
    // Real access/refresh-token cleanup belongs to the future Auth/session layer.
    context.go(AppRoutes.login);
  }
}
