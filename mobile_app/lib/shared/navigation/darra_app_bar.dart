import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/constants/app_assets.dart';
import 'package:flutter/material.dart';

class DarraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DarraAppBar({
    required this.title,
    required this.unreadNotifications,
    required this.onNotificationsPressed,
    required this.onProfilePressed,
    this.showBackButton = false,
    this.onBackPressed,
    super.key,
  });

  final String title;
  final int unreadNotifications;
  final VoidCallback onNotificationsPressed;
  final VoidCallback onProfilePressed;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colors.surface.withValues(alpha: 0.96),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 1,
      leading: showBackButton
          ? IconButton(
              tooltip: context.l10n.back,
              onPressed: onBackPressed,
              icon: const Icon(Icons.arrow_back_rounded),
            )
          : null,
      titleSpacing: showBackButton ? 0 : 20,
      title: Row(
        children: <Widget>[
          Semantics(
            image: true,
            label: context.l10n.darraLogo,
            child: Image.asset(
              AppAssets.iconLogo,
              width: 31,
              height: 31,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 9),
          Text(
            'DARRA',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: L10n.tracking(1),
            ),
          ),
          const SizedBox(width: 12),
          Container(width: 1, height: 22, color: colors.outlineVariant),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        Badge.count(
          count: unreadNotifications,
          isLabelVisible: unreadNotifications > 0,
          child: IconButton(
            tooltip: context.l10n.notifications,
            onPressed: onNotificationsPressed,
            icon: const Icon(Icons.notifications_outlined),
          ),
        ),
        const SizedBox(width: 5),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 14),
          child: Semantics(
            button: true,
            label: context.l10n.openProfile,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onProfilePressed,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: colors.primary,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: colors.onPrimary,
                  size: 21,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
