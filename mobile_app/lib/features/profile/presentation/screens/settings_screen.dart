import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/profile/presentation/widgets/darra_logout_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/settings_models.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DarraSettingsViewState> settingsAsync = ref.watch(
      settingsProvider,
    );

    return settingsAsync.when(
      loading: () => const _SettingsLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final DarraSettingsFailure failure = error is DarraSettingsFailure
            ? error
            : DarraSettingsFailure.unknown();

        return _SettingsFailureView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.read(settingsProvider.notifier).refresh();
                }
              : null,
        );
      },
      data: (DarraSettingsViewState viewState) {
        return RefreshIndicator(
          onRefresh: () {
            return ref.read(settingsProvider.notifier).refresh();
          },
          child: ListView(
            key: const Key('settings-content'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 36),
            children: <Widget>[
              if (viewState.actionFailure != null) ...<Widget>[
                _ActionFailureBanner(
                  failure: viewState.actionFailure!,
                  onDismiss: () {
                    ref.read(settingsProvider.notifier).clearActionFailure();
                  },
                ),
                const SizedBox(height: 18),
              ],
              _SectionLabel(label: 'Preferences'),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: <Widget>[
                  _NotificationPreferenceTile(
                    enabled: viewState.settings.inAppNotificationsEnabled,
                    canUpdate: viewState
                        .settings
                        .permissions
                        .canUpdateNotificationPreference,
                    isSaving: viewState.isSavingNotificationPreference,
                    onChanged: (bool value) {
                      _updateNotificationPreference(context, ref, value);
                    },
                  ),
                  const _SettingsDivider(),
                  _ReadOnlySettingTile(
                    icon: Icons.language_rounded,
                    title: 'Language',
                    value: viewState.settings.languageDisplayName,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionLabel(label: 'Legal'),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: <Widget>[
                  _NavigationSettingTile(
                    key: const Key('settings-terms-button'),
                    icon: Icons.description_outlined,
                    title: 'Terms and Conditions',
                    subtitle: 'Review DARRA training terms',
                    onTap: () {
                      final Uri termsUri = Uri(
                        path: AppRoutes.terms,
                        queryParameters: const <String, String>{
                          'source': 'settings',
                          'section': 'terms',
                        },
                      );

                      context.push(termsUri.toString());
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionLabel(label: 'Account'),
              const SizedBox(height: 8),
              const DarraLogoutButton(key: Key('settings-logout-button')),
              const SizedBox(height: 24),
              const _TrainingNotice(),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateNotificationPreference(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final bool updated = await ref
        .read(settingsProvider.notifier)
        .updateInAppNotifications(enabled);

    if (!context.mounted || !updated) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification preference updated.')),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _NotificationPreferenceTile extends StatelessWidget {
  const _NotificationPreferenceTile({
    required this.enabled,
    required this.canUpdate,
    required this.isSaving,
    required this.onChanged,
  });

  final bool enabled;
  final bool canUpdate;
  final bool isSaving;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool interactive = canUpdate && !isSaving;

    return ListTile(
      key: const Key('settings-notifications-tile'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _SettingIcon(
        icon: Icons.notifications_active_outlined,
        backgroundColor: colors.secondaryContainer.withValues(alpha: 0.20),
        foregroundColor: colors.secondary,
      ),
      title: const Text('In-app Notifications'),
      subtitle: Text(
        canUpdate
            ? 'Control future in-app notifications from DARRA.'
            : 'This preference is managed by your account permissions.',
      ),
      trailing: isSaving
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : Switch(
              key: const Key('settings-notifications-switch'),
              value: enabled,
              onChanged: interactive ? onChanged : null,
            ),
    );
  }
}

class _ReadOnlySettingTile extends StatelessWidget {
  const _ReadOnlySettingTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _SettingIcon(
        icon: icon,
        backgroundColor: colors.primaryContainer.withValues(alpha: 0.12),
        foregroundColor: colors.primary,
      ),
      title: Text(title),
      subtitle: Text(value),
      trailing: Icon(
        Icons.lock_outline_rounded,
        size: 19,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}

class _NavigationSettingTile extends StatelessWidget {
  const _NavigationSettingTile({
    required super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _SettingIcon(
        icon: icon,
        backgroundColor: colors.surfaceContainer,
        foregroundColor: colors.onSurfaceVariant,
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox(
        width: 42,
        height: 42,
        child: Icon(icon, color: foregroundColor),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 16,
      endIndent: 16,
      color: Theme.of(
        context,
      ).colorScheme.outlineVariant.withValues(alpha: 0.35),
    );
  }
}

class _TrainingNotice extends StatelessWidget {
  const _TrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.school_outlined,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'DARRA Training Version — simulated data only. '
                'Notification settings affect the training experience only.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionFailureBanner extends StatelessWidget {
  const _ActionFailureBanner({required this.failure, required this.onDismiss});

  final DarraSettingsFailure failure;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.errorContainer.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(
          children: <Widget>[
            Icon(Icons.error_outline_rounded, color: colors.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                failure.message,
                style: TextStyle(color: colors.onErrorContainer),
              ),
            ),
            IconButton(
              tooltip: 'Dismiss',
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsLoadingView extends StatelessWidget {
  const _SettingsLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('settings-loading'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
      children: <Widget>[
        for (int index = 0; index < 3; index++) ...<Widget>[
          Container(
            height: index == 0 ? 138 : 76,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          const SizedBox(height: 22),
        ],
      ],
    );
  }
}

class _SettingsFailureView extends StatelessWidget {
  const _SettingsFailureView({required this.failure, required this.onRetry});

  final DarraSettingsFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool authenticationRequired =
        failure.type == DarraSettingsFailureType.authenticationRequired;

    return Center(
      child: SingleChildScrollView(
        key: const Key('settings-error'),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              authenticationRequired
                  ? Icons.lock_clock_outlined
                  : Icons.settings_outlined,
              size: 54,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              authenticationRequired
                  ? 'Session Required'
                  : 'Settings Unavailable',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              failure.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            if (authenticationRequired)
              FilledButton(
                onPressed: () {
                  context.go(AppRoutes.login);
                },
                child: const Text('Sign In'),
              )
            else if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              )
            else
              OutlinedButton(
                onPressed: () {
                  _leaveSettings(context);
                },
                child: const Text('Back'),
              ),
          ],
        ),
      ),
    );
  }
}

void _leaveSettings(BuildContext context) {
  if (context.canPop()) {
    context.pop();
    return;
  }

  context.go(AppRoutes.profile);
}
