import 'package:darra_app/core/localization/app_locale_provider.dart';
import 'package:darra_app/core/localization/l10n.dart';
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
              _SectionLabel(label: context.l10n.settingsPreferences),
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
                  const _LanguageSettingTile(),
                ],
              ),
              const SizedBox(height: 24),
              _SectionLabel(label: context.l10n.settingsLegal),
              const SizedBox(height: 8),
              _SettingsGroup(
                children: <Widget>[
                  _NavigationSettingTile(
                    key: const Key('settings-terms-button'),
                    icon: Icons.description_outlined,
                    title: context.l10n.termsAndConditions,
                    subtitle: context.l10n.settingsReviewTerms,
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
              _SectionLabel(label: context.l10n.settingsAccount),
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
      SnackBar(content: Text(context.l10n.notificationPreferenceUpdated)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: L10n.tracking(1.1),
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
      title: Text(context.l10n.inAppNotifications),
      subtitle: Text(
        canUpdate
            ? context.l10n.inAppNotificationsControl
            : context.l10n.inAppNotificationsManaged,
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

class _LanguageSettingTile extends ConsumerWidget {
  const _LanguageSettingTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = context.l10n;
    final Locale activeLocale = Localizations.localeOf(context);

    return ListTile(
      key: const Key('settings-language-tile'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: _SettingIcon(
        icon: Icons.language_rounded,
        backgroundColor: colors.primaryContainer.withValues(alpha: 0.12),
        foregroundColor: colors.primary,
      ),
      title: Text(l10n.settingsLanguage),
      subtitle: Text(_languageName(l10n, activeLocale)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        _showLanguagePicker(context, ref, activeLocale);
      },
    );
  }

  Future<void> _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    Locale activeLocale,
  ) async {
    final Locale? selected = await showModalBottomSheet<Locale>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        final AppLocalizations l10n = sheetContext.l10n;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(
              key: const Key('settings-language-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                  child: Text(
                    l10n.settingsLanguageSheetTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                for (final Locale locale in L10n.supportedLocales.reversed)
                  ListTile(
                    key: Key('settings-language-option-${locale.languageCode}'),
                    title: Text(
                      _languageName(l10n, locale),
                      textDirection: locale.languageCode == 'ar'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                    ),
                    trailing: locale.languageCode == activeLocale.languageCode
                        ? Icon(
                            Icons.check_rounded,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          )
                        : null,
                    selected: locale.languageCode == activeLocale.languageCode,
                    onTap: () {
                      Navigator.of(sheetContext).pop(locale);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null ||
        selected.languageCode == activeLocale.languageCode) {
      return;
    }

    await ref.read(appLocaleProvider.notifier).setLocale(selected);
  }

  static String _languageName(AppLocalizations l10n, Locale locale) {
    return locale.languageCode == 'ar'
        ? l10n.settingsLanguageArabic
        : l10n.settingsLanguageEnglish;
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
                context.l10n.settingsTrainingNotice,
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
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 6, 10),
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
              tooltip: context.l10n.dismiss,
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
                  ? context.l10n.sessionRequired
                  : context.l10n.settingsUnavailable,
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
                child: Text(context.l10n.signIn),
              )
            else if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(context.l10n.tryAgain),
              )
            else
              OutlinedButton(
                onPressed: () {
                  _leaveSettings(context);
                },
                child: Text(context.l10n.back),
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
