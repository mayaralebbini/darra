import 'package:darra_app/core/router/app_routes.dart';

import 'package:darra_app/features/associations/presentation/screens/association_invitations_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/create_jam3ete_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/invite_members_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_created_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_details_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_home_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/jam3ete_management_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/join_by_code_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/join_requests_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/members_and_shares_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/public_jam3ete_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/receiving_schedule_screen.dart';
import 'package:darra_app/features/associations/presentation/screens/review_jam3ete_screen.dart';

import 'package:darra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/register_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/splash_screen.dart';

import 'package:darra_app/features/home/presentation/screens/main_module_selection_screen.dart';

import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';

import 'package:darra_app/features/notifications/presentation/screens/notifications_screen.dart';

import 'package:darra_app/features/profile/presentation/screens/profile_screen.dart';

import 'package:darra_app/features/rentals/presentation/screens/rental_contract_form_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_review_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_saved_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rentals_home_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_verification_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_contract_review_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_details_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_request_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_review_screen.dart';

import 'package:darra_app/features/wallet/presentation/screens/unified_wallet_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transactions_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transaction_details_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_payment_details_screen.dart';

import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:darra_app/shared/widgets/feature_placeholder_screen.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.splash,
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (BuildContext context, GoRouterState state) {
        return const LoginScreen();
      },
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (BuildContext context, GoRouterState state) {
        return const RegisterScreen();
      },
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (BuildContext context, GoRouterState state) {
        return const FeaturePlaceholderScreen(
          title: 'Forgot Password',
          message: 'The password-recovery design is pending implementation.',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.terms,
      builder: (BuildContext context, GoRouterState state) {
        final String section = state.uri.queryParameters['section'] ?? 'terms';
        final String source = state.uri.queryParameters['source'] ?? 'login';

        return TermsAndConditionsScreen(
          source: source,
          initialSection: section,
        );
      },
    ),
    StatefulShellRoute.indexedStack(
      builder:
          (
            BuildContext context,
            GoRouterState state,
            StatefulNavigationShell navigationShell,
          ) {
            return DarraAppShell(navigationShell: navigationShell);
          },
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.modules,
              builder: (BuildContext context, GoRouterState state) {
                return const MainModuleSelectionScreen();
              },
            ),
            GoRoute(
              path: AppRoutes.associations,
              builder: (BuildContext context, GoRouterState state) {
                return const Jam3eteHomeScreen();
              },
              routes: <RouteBase>[
                GoRoute(
                  path: 'public',
                  builder: (BuildContext context, GoRouterState state) {
                    return const PublicJam3eteScreen();
                  },
                ),
                GoRoute(
                  path: 'join-code',
                  builder: (BuildContext context, GoRouterState state) {
                    return const JoinByCodeScreen();
                  },
                ),
                GoRoute(
                  path: 'create',
                  builder: (BuildContext context, GoRouterState state) {
                    return const CreateJam3eteScreen();
                  },
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'review',
                      builder: (BuildContext context, GoRouterState state) {
                        return const ReviewJam3eteScreen();
                      },
                    ),
                    GoRoute(
                      path: 'success',
                      builder: (BuildContext context, GoRouterState state) {
                        return const Jam3eteCreatedScreen();
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'invitations',
                  builder: (BuildContext context, GoRouterState state) {
                    return const AssociationInvitationsScreen();
                  },
                ),
                GoRoute(
                  path: 'join-requests/:requestId',
                  builder: (BuildContext context, GoRouterState state) {
                    return const _ShellPlaceholderScreen(
                      icon: Icons.person_add_alt_1_outlined,
                      title: 'Review Join Request',
                      message:
                          'The Join Request review screen is '
                          'pending implementation.',
                    );
                  },
                ),
                GoRoute(
                  path: ':associationId',
                  builder: (BuildContext context, GoRouterState state) {
                    final String associationId =
                        state.pathParameters['associationId']!;

                    return Jam3eteDetailsScreen(associationId: associationId);
                  },
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'manage',
                      builder: (BuildContext context, GoRouterState state) {
                        final String associationId =
                            state.pathParameters['associationId']!;

                        return Jam3eteManagementScreen(
                          associationId: associationId,
                        );
                      },
                      routes: <RouteBase>[
                        GoRoute(
                          path: 'members',
                          builder: (BuildContext context, GoRouterState state) {
                            final String associationId =
                                state.pathParameters['associationId']!;

                            return MembersAndSharesScreen(
                              associationId: associationId,
                            );
                          },
                        ),
                        GoRoute(
                          path: 'schedule',
                          builder: (BuildContext context, GoRouterState state) {
                            final String associationId =
                                state.pathParameters['associationId']!;

                            final String? memberId =
                                state.uri.queryParameters['memberId'];

                            return ReceivingScheduleScreen(
                              associationId: associationId,
                              memberId: memberId,
                            );
                          },
                        ),
                        GoRoute(
                          path: 'join-requests',
                          builder: (BuildContext context, GoRouterState state) {
                            final String associationId =
                                state.pathParameters['associationId']!;

                            return JoinRequestsScreen(
                              associationId: associationId,
                            );
                          },
                        ),
                        GoRoute(
                          path: 'invite',
                          builder: (BuildContext context, GoRouterState state) {
                            final String associationId =
                                state.pathParameters['associationId']!;

                            return InviteMembersScreen(
                              associationId: associationId,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),

            // ------------------------------------------------------------
            // Rentals
            // ------------------------------------------------------------
            GoRoute(
              path: AppRoutes.rentals,
              builder: (BuildContext context, GoRouterState state) {
                return const RentalsHomeScreen();
              },
              routes: <RouteBase>[
                // --------------------------------------------------------
                // RNT-02 - Create Contract
                // --------------------------------------------------------
                GoRoute(
                  path: 'create',
                  builder: (BuildContext context, GoRouterState state) {
                    return const RentalContractFormScreen();
                  },
                  routes: <RouteBase>[
                    // ----------------------------------------------------
                    // RNT-03 - Review Contract
                    // /rentals/create/review
                    // ----------------------------------------------------
                    GoRoute(
                      path: 'review',
                      builder: (BuildContext context, GoRouterState state) {
                        return const RentalContractReviewScreen();
                      },
                    ),

                    // ----------------------------------------------------
                    // RNT-04 - Contract Saved and Share
                    // ----------------------------------------------------
                    GoRoute(
                      path: 'success',
                      builder: (BuildContext context, GoRouterState state) {
                        return const RentalContractSavedScreen();
                      },
                    ),
                  ],
                ),

                // --------------------------------------------------------
                // RNT-05 - Tenant Verification Request
                // --------------------------------------------------------
                GoRoute(
                  path: 'verification-requests/:requestId',
                  builder: (BuildContext context, GoRouterState state) {
                    final String requestId =
                        state.pathParameters['requestId'] ?? '';

                    return RentalTenantVerificationScreen(requestId: requestId);
                  },
                ),

                // --------------------------------------------------------
                // RNT-07 and contract-specific child flows
                // --------------------------------------------------------
                GoRoute(
                  path: ':contractId',
                  builder: (BuildContext context, GoRouterState state) {
                    final String contractId =
                        state.pathParameters['contractId'] ?? '';

                    return RentalContractDetailsScreen(contractId: contractId);
                  },
                  routes: <RouteBase>[
                    // ----------------------------------------------------
                    // RNT-02 Edit
                    // /rentals/:contractId/edit
                    //
                    // RNT-03 Edit Review
                    // /rentals/:contractId/edit/review
                    // ----------------------------------------------------
                    GoRoute(
                      path: 'edit',
                      builder: (BuildContext context, GoRouterState state) {
                        final String contractId =
                            state.pathParameters['contractId'] ?? '';

                        return RentalContractFormScreen(contractId: contractId);
                      },
                      routes: <RouteBase>[
                        GoRoute(
                          path: 'review',
                          builder: (BuildContext context, GoRouterState state) {
                            final String contractId =
                                state.pathParameters['contractId'] ?? '';

                            return RentalContractReviewScreen(
                              contractId: contractId,
                            );
                          },
                        ),
                      ],
                    ),

                    // ----------------------------------------------------
                    // RNT-06 - Tenant Contract Review
                    // /rentals/:contractId/tenant-review
                    // ----------------------------------------------------
                    GoRoute(
                      path: 'tenant-review',
                      builder: (BuildContext context, GoRouterState state) {
                        final String contractId =
                            state.pathParameters['contractId'] ?? '';

                        return RentalTenantContractReviewScreen(
                          contractId: contractId,
                        );
                      },
                    ),

                    // ----------------------------------------------------
                    // Contract Termination Flow
                    // ----------------------------------------------------
                    GoRoute(
                      path: 'termination',
                      builder: (BuildContext context, GoRouterState state) {
                        return const _ShellPlaceholderScreen(
                          icon: Icons.info_outline_rounded,
                          title: 'Contract Termination',
                          message:
                              'Choose a supported contract termination '
                              'action from Contract Details.',
                        );
                      },
                      routes: <RouteBase>[
                        // ------------------------------------------------
                        // RNT-08 - Request Contract Termination
                        // ------------------------------------------------
                        GoRoute(
                          path: 'request',
                          builder: (BuildContext context, GoRouterState state) {
                            final String contractId =
                                state.pathParameters['contractId'] ?? '';

                            return RentalContractTerminationRequestScreen(
                              contractId: contractId,
                            );
                          },
                        ),
                        // ------------------------------------------------
                        // RNT-09 - Review Contract Termination
                        // ------------------------------------------------
                        GoRoute(
                          path: ':requestId/review',
                          builder: (BuildContext context, GoRouterState state) {
                            final String contractId =
                                state.pathParameters['contractId'] ?? '';

                            final String requestId =
                                state.pathParameters['requestId'] ?? '';

                            return RentalContractTerminationReviewScreen(
                              contractId: contractId,
                              requestId: requestId,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        // --------------------------------------------------------------
        // Wallet
        // --------------------------------------------------------------
        StatefulShellBranch(
          routes: <RouteBase>[
            // MOB-08
            GoRoute(
              path: AppRoutes.wallet,
              builder: (BuildContext context, GoRouterState state) {
                return const UnifiedWalletScreen();
              },
            ),

            // MOB-09
            GoRoute(
              path: AppRoutes.walletTransactions,
              builder: (BuildContext context, GoRouterState state) {
                return const WalletTransactionsScreen();
              },
            ),

            // MOB-10
            GoRoute(
              path: AppRoutes.walletTransactionDetailsPattern,
              builder: (BuildContext context, GoRouterState state) {
                final String transactionId =
                    state.pathParameters['transactionId'] ?? '';

                return WalletTransactionDetailsScreen(
                  transactionId: transactionId,
                );
              },
            ),

            // MOB-11
            GoRoute(
              path: AppRoutes.walletPaymentDetailsPattern,
              builder: (BuildContext context, GoRouterState state) {
                final String paymentId =
                    state.pathParameters['paymentId'] ?? '';

                return WalletPaymentDetailsScreen(paymentId: paymentId);
              },
            ),

            // MOB-16
            GoRoute(
              path: AppRoutes.walletCard,
              builder: (BuildContext context, GoRouterState state) {
                return const _ShellPlaceholderScreen(
                  icon: Icons.credit_card_outlined,
                  title: 'Mock Payment Card',
                  message:
                      'The Mock Payment Card screen is pending implementation.',
                );
              },
            ),
          ],
        ),

        // --------------------------------------------------------------
        // Notifications
        // --------------------------------------------------------------
        StatefulShellBranch(
          routes: <RouteBase>[
            // MOB-12
            GoRoute(
              path: AppRoutes.notifications,
              builder: (BuildContext context, GoRouterState state) {
                return const NotificationsScreen();
              },
            ),
          ],
        ),

        // --------------------------------------------------------------
        // Profile
        // --------------------------------------------------------------
        StatefulShellBranch(
          routes: <RouteBase>[
            // MOB-14
            GoRoute(
              path: AppRoutes.profile,
              builder: (BuildContext context, GoRouterState state) {
                return const ProfileScreen();
              },
              routes: <RouteBase>[
                // MOB-15
                GoRoute(
                  path: 'edit',
                  builder: (BuildContext context, GoRouterState state) {
                    return const _ShellPlaceholderScreen(
                      icon: Icons.manage_accounts_outlined,
                      title: 'Edit Profile',
                      message:
                          'The Edit Profile screen is pending implementation.',
                    );
                  },
                ),

                // MOB-17
                GoRoute(
                  path: 'settings',
                  builder: (BuildContext context, GoRouterState state) {
                    return const _ShellPlaceholderScreen(
                      icon: Icons.settings_outlined,
                      title: 'Settings',
                      message: 'The Settings screen is pending implementation.',
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) {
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
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 60, color: theme.colorScheme.primary),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Training mode — all activity is simulated.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
