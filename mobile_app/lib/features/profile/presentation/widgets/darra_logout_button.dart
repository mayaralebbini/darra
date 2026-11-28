import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DarraLogoutButton extends ConsumerStatefulWidget {
  const DarraLogoutButton({super.key, this.label});

  /// Optional custom label. Defaults to the localized "Log Out" label.
  final String? label;

  @override
  ConsumerState<DarraLogoutButton> createState() => _DarraLogoutButtonState();
}

class _DarraLogoutButtonState extends ConsumerState<DarraLogoutButton> {
  bool _isLoggingOut = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        foregroundColor: colors.error,
        backgroundColor: colors.errorContainer.withValues(alpha: 0.35),
        minimumSize: const Size.fromHeight(54),
      ),
      onPressed: _isLoggingOut ? null : _confirmLogout,
      icon: _isLoggingOut
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.error,
              ),
            )
          : const Icon(Icons.logout_rounded),
      label: Text(
        _isLoggingOut
            ? context.l10n.loggingOut
            : (widget.label ?? context.l10n.logout),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    if (_isLoggingOut) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.logoutConfirmTitle),
          content: Text(context.l10n.logoutConfirmMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(context.l10n.logout),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
      context,
    );

    messenger
      ?..clearSnackBars()
      ..hideCurrentMaterialBanner();

    setState(() {
      _isLoggingOut = true;
    });

    try {
      final AsyncValue<Object?> sessionState = ref.read(authSessionProvider);

      if (sessionState.isLoading) {
        try {
          await ref.read(authSessionProvider.future);
        } catch (_) {
          // Logout must still continue with local cleanup.
        }
      }

      try {
        await ref.read(authSessionProvider.notifier).logout();
      } catch (_) {
        // AuthSessionController clears the local session
        // in its finally block.
        // A backend logout failure must never trap
        // the user inside the app.
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });

        final ScaffoldMessengerState? currentMessenger =
            ScaffoldMessenger.maybeOf(context);

        currentMessenger
          ?..clearSnackBars()
          ..hideCurrentMaterialBanner();

        context.go(AppRoutes.login);
      }
    }
  }
}
