import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/profile_models.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DarraProfileSummary> profileAsync = ref.watch(
      profileProvider,
    );

    return profileAsync.when(
      loading: () => const _ProfileLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        final DarraProfileFailure failure = error is DarraProfileFailure
            ? error
            : DarraProfileFailure.unknown();

        return _ProfileFailureView(
          failure: failure,
          onRetry: failure.canRetry
              ? () {
                  ref.read(profileProvider.notifier).refresh();
                }
              : null,
        );
      },
      data: (DarraProfileSummary profile) {
        return RefreshIndicator(
          onRefresh: () {
            return ref.read(profileProvider.notifier).refresh();
          },
          child: ListView(
            key: const Key('profile-content'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            children: <Widget>[
              _ProfileIdentity(profile: profile),
              const SizedBox(height: 22),
              _ProfileSummaryCard(profile: profile),
              const SizedBox(height: 22),
              _ProfileActions(profile: profile),
              const SizedBox(height: 22),
              _LogoutButton(profile: profile),
              const SizedBox(height: 18),
              Text(
                'Training mode — profile, wallet, and activity data are simulated.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({required this.profile});

  final DarraProfileSummary profile;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Semantics(
              label: '${profile.normalizedFullName} profile avatar',
              child: Container(
                key: const Key('profile-avatar'),
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primaryContainer.withValues(alpha: 0.14),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.18),
                    width: 3,
                  ),
                ),
                child: Text(
                  profile.initials,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (profile.permissions.canEditProfile)
              Positioned(
                right: -2,
                bottom: -2,
                child: IconButton.filled(
                  key: const Key('profile-edit-avatar-button'),
                  tooltip: 'Edit Profile',
                  onPressed: () {
                    context.go(AppRoutes.profileEdit);
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          profile.normalizedFullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.displayUsername,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  const _ProfileSummaryCard({required this.profile});

  final DarraProfileSummary profile;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: <Widget>[
            Expanded(
              child: _SummaryItem(
                value: '${profile.jam3eteCount}',
                label: 'Jam3ete',
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            Expanded(
              child: _SummaryItem(
                value: '${profile.rentalContractsCount}',
                label: 'Contracts',
              ),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            Expanded(
              child: InkWell(
                key: const Key('profile-wallet-summary-button'),
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  context.go(AppRoutes.wallet);
                },
                child: _SummaryItem(
                  value:
                      '${_formatAmount(profile.walletBalance)} ${profile.normalizedCurrencyCode}',
                  label: 'Wallet',
                  showChevron: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.value,
    required this.label,
    this.showChevron = false,
  });

  final String value;
  final String label;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (showChevron) ...<Widget>[
                const SizedBox(width: 2),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileActions extends StatelessWidget {
  const _ProfileActions({required this.profile});

  final DarraProfileSummary profile;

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
      child: Column(
        children: <Widget>[
          _ProfileActionTile(
            key: const Key('profile-edit-button'),
            icon: Icons.person_outline_rounded,
            label: 'Edit Profile',
            enabled: profile.permissions.canEditProfile,
            onTap: () {
              context.go(AppRoutes.profileEdit);
            },
          ),
          const _ActionDivider(),
          _ProfileActionTile(
            key: const Key('profile-mock-card-button'),
            icon: Icons.credit_card_outlined,
            label: 'Manage Mock Payment Card',
            enabled: profile.permissions.canManageMockCard,
            onTap: () {
              context.push(AppRoutes.walletCard);
            },
          ),
          const _ActionDivider(),
          _ProfileActionTile(
            key: const Key('profile-settings-button'),
            icon: Icons.settings_outlined,
            label: 'Settings',
            enabled: profile.permissions.canOpenSettings,
            onTap: () {
              context.go(AppRoutes.profileSettings);
            },
          ),
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Opacity(
      opacity: enabled ? 1 : 0.46,
      child: ListTile(
        enabled: enabled,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: colors.primary),
          ),
        ),
        title: Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: enabled ? onTap : null,
      ),
    );
  }
}

class _ActionDivider extends StatelessWidget {
  const _ActionDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 72,
      endIndent: 16,
      color: Theme.of(
        context,
      ).colorScheme.outlineVariant.withValues(alpha: 0.35),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.profile});

  final DarraProfileSummary profile;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return FilledButton.tonalIcon(
      key: const Key('profile-logout-button'),
      style: FilledButton.styleFrom(
        foregroundColor: colors.error,
        backgroundColor: colors.errorContainer.withValues(alpha: 0.35),
        minimumSize: const Size.fromHeight(54),
      ),
      onPressed: () {
        _confirmLogout(context);
      },
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Log Out'),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Log out of DARRA?'),
          content: Text(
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

class _ProfileLoadingView extends StatelessWidget {
  const _ProfileLoadingView();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return ListView(
      key: const Key('profile-loading'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: <Widget>[
        Center(
          child: Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 150,
            height: 22,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 95,
            height: 16,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Container(
          height: 108,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          height: 210,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ],
    );
  }
}

class _ProfileFailureView extends StatelessWidget {
  const _ProfileFailureView({required this.failure, required this.onRetry});

  final DarraProfileFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isAuthenticationFailure =
        failure.type == DarraProfileFailureType.authenticationRequired;

    final String title = switch (failure.type) {
      DarraProfileFailureType.authenticationRequired => 'Session Required',
      DarraProfileFailureType.forbidden => 'Profile Unavailable',
      _ => 'Could Not Load Profile',
    };

    return Center(
      child: SingleChildScrollView(
        key: const Key('profile-error'),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              isAuthenticationFailure
                  ? Icons.lock_clock_outlined
                  : Icons.person_off_outlined,
              size: 54,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 18),
            Text(
              title,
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
            if (isAuthenticationFailure)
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
                  context.go(AppRoutes.modules);
                },
                child: const Text('Back to Home'),
              ),
          ],
        ),
      ),
    );
  }
}

String _formatAmount(double value) {
  final bool isNegative = value < 0;
  final String fixed = value.abs().toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final String whole = parts.first;

  final StringBuffer formattedWhole = StringBuffer();

  for (int index = 0; index < whole.length; index++) {
    if (index > 0 && (whole.length - index) % 3 == 0) {
      formattedWhole.write(',');
    }

    formattedWhole.write(whole[index]);
  }

  return '${isNegative ? '-' : ''}$formattedWhole.${parts.last}';
}
