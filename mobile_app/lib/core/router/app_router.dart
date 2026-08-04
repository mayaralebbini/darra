import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_home_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/register_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:darra_app/features/home/presentation/screens/main_module_selection_screen.dart';
import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';
import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:darra_app/shared/widgets/feature_placeholder_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) =>
          const FeaturePlaceholderScreen(
        title: 'Forgot Password',
        message:
            'The password-recovery design is pending implementation.',
      ),
    ),
    GoRoute(
      path: AppRoutes.terms,
      builder: (context, state) {
        final String section =
            state.uri.queryParameters['section'] ?? 'terms';

        final String source =
            state.uri.queryParameters['source'] ?? 'login';

        return TermsAndConditionsScreen(
          source: source,
          initialSection: section,
        );
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (
        BuildContext context,
        GoRouterState state,
        StatefulNavigationShell navigationShell,
      ) {
        return DarraAppShell(
          navigationShell: navigationShell,
        );
      },
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.modules,
              builder: (context, state) =>
                  const MainModuleSelectionScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: 'rentals',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.real_estate_agent_outlined,
                    title: 'Rentals',
                    message:
                        'The Rentals Home screen will be implemented '
                        'with its approved design.',
                  ),
                ),
              ],
            ),
            GoRoute(
              path: AppRoutes.associations,
              builder: (context, state) =>
                  const Jam3eteHomeScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: 'public',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.explore_outlined,
                    title: 'Browse Public',
                    message:
                        'The Public Jam3ete screen is pending implementation.',
                  ),
                ),
                GoRoute(
                  path: 'join-code',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.key_outlined,
                    title: 'Join by Code',
                    message:
                        'The Join by Code screen is pending implementation.',
                  ),
                ),
                GoRoute(
                  path: 'create',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.add_circle_outline,
                    title: 'Create Jam3ete',
                    message:
                        'The Create Jam3ete screen is pending implementation.',
                  ),
                ),
                GoRoute(
                  path: 'invitations',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.mail_outline,
                    title: 'Invitations',
                    message:
                        'The Jam3ete Invitations screen is pending implementation.',
                  ),
                ),
                GoRoute(
                  path: 'join-requests/:requestId',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.person_add_alt_1_outlined,
                    title: 'Review Join Request',
                    message:
                        'The Join Request review screen is pending implementation.',
                  ),
                ),
                GoRoute(
                  path: ':associationId',
                  builder: (context, state) =>
                      const _ShellPlaceholderScreen(
                    icon: Icons.groups_2_outlined,
                    title: 'Jam3ete Details',
                    message:
                        'The Jam3ete Details screen is pending implementation.',
                  ),
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'manage',
                      builder: (context, state) =>
                          const _ShellPlaceholderScreen(
                        icon: Icons.settings_outlined,
                        title: 'Manage Jam3ete',
                        message:
                            'The Jam3ete management screen is pending implementation.',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.wallet,
              builder: (context, state) =>
                  const _ShellPlaceholderScreen(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Wallet',
                message:
                    'The Unified Wallet screen is pending implementation.',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.alerts,
              builder: (context, state) =>
                  const _ShellPlaceholderScreen(
                icon: Icons.notifications_outlined,
                title: 'Alerts',
                message:
                    'The Notifications screen is pending implementation.',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) =>
                  const _ShellPlaceholderScreen(
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                message:
                    'The Profile screen is pending implementation.',
              ),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (
    BuildContext context,
    GoRouterState state,
  ) {
    return const FeaturePlaceholderScreen(
      title: 'Page Not Found',
      message: 'The requested page could not be found.',
    );
  },
);

class _ShellPlaceholderScreen extends StatelessWidget {
  const _ShellPlaceholderScreen({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: 60,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 18),
              Text(
                'Training mode — all activity is simulated.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}