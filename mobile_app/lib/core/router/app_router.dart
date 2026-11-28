import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/auth/presentation/providers/user_scoped_state_reset.dart';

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
import 'package:darra_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';

import 'package:darra_app/features/notifications/presentation/screens/notifications_screen.dart';

import 'package:darra_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:darra_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:darra_app/features/profile/presentation/screens/settings_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_form_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_review_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_saved_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rentals_home_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_verification_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_tenant_contract_review_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_details_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_request_screen.dart';
import 'package:darra_app/features/rentals/presentation/screens/rental_contract_termination_review_screen.dart';

import 'package:darra_app/features/wallet/presentation/screens/mock_payment_card_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/unified_wallet_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transactions_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_transaction_details_screen.dart';
import 'package:darra_app/features/wallet/presentation/screens/wallet_payment_details_screen.dart';

import 'package:darra_app/shared/navigation/darra_app_shell.dart';
import 'package:darra_app/shared/widgets/feature_placeholder_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

typedef AuthSessionStateReader = AsyncValue<PersistedAuthSession?> Function();

final GoRouter appRouter = createAppRouter();

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final ValueNotifier<AsyncValue<PersistedAuthSession?>> authStateNotifier =
      ValueNotifier<AsyncValue<PersistedAuthSession?>>(
        ref.read(authSessionProvider),
      );

  ref.listen(authSessionProvider, (_, AsyncValue<PersistedAuthSession?> next) {
    // Login/Register and token refresh may temporarily use AsyncLoading.
    // Compare identities only between stable session snapshots.
    if (!next.isLoading) {
      final String? previousUserId = _authenticatedUserId(
        authStateNotifier.value,
      );

      final String? nextUserId = _authenticatedUserId(next);

      if (previousUserId != nextUserId) {
        resetUserScopedState(ref);
      }

      authStateNotifier.value = next;
    }
  });

  final GoRouter router = createAppRouter(
    enableAuthGuard: true,
    authStateReader: () => authStateNotifier.value,
    refreshListenable: authStateNotifier,
  );

  ref.onDispose(() {
    router.dispose();
    authStateNotifier.dispose();
  });

  return router;
});

String? _authenticatedUserId(AsyncValue<PersistedAuthSession?> state) {
  return switch (state) {
    AsyncData<PersistedAuthSession?>(:final value) => value?.user.id,
    _ => null,
  };
}

GoRouter createAppRouter({
  String initialLocation = AppRoutes.splash,
  bool enableAuthGuard = false,
  AuthSessionStateReader? authStateReader,
  Listenable? refreshListenable,
}) {
  assert(
    !enableAuthGuard || authStateReader != null,
    'authStateReader is required when auth guards are enabled.',
  );

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: (BuildContext context, GoRouterState state) {
      if (!enableAuthGuard) {
        return null;
      }

      return resolveAuthRedirect(authStateReader!(), state.uri);
    },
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
          return const ForgotPasswordScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (BuildContext context, GoRouterState state) {
          return const ResetPasswordScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (BuildContext context, GoRouterState state) {
          final String section =
              state.uri.queryParameters['section'] ?? 'terms';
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
                            builder:
                                (BuildContext context, GoRouterState state) {
                                  final String associationId =
                                      state.pathParameters['associationId']!;

                                  return MembersAndSharesScreen(
                                    associationId: associationId,
                                  );
                                },
                          ),
                          GoRoute(
                            path: 'schedule',
                            builder:
                                (BuildContext context, GoRouterState state) {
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
                            builder:
                                (BuildContext context, GoRouterState state) {
                                  final String associationId =
                                      state.pathParameters['associationId']!;

                                  return JoinRequestsScreen(
                                    associationId: associationId,
                                  );
                                },
                          ),
                          GoRoute(
                            path: 'invite',
                            builder:
                                (BuildContext context, GoRouterState state) {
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

                      return RentalTenantVerificationScreen(
                        requestId: requestId,
                      );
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

                      return RentalContractDetailsScreen(
                        contractId: contractId,
                      );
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

                          return RentalContractFormScreen(
                            contractId: contractId,
                          );
                        },
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'review',
                            builder:
                                (BuildContext context, GoRouterState state) {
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
                          return _ShellPlaceholderScreen(
                            icon: Icons.info_outline_rounded,
                            title: context.l10n.contractTerminationTitle,
                            message:
                                context.l10n.contractTerminationChooseAction,
                          );
                        },
                        routes: <RouteBase>[
                          // ------------------------------------------------
                          // RNT-08 - Request Contract Termination
                          // ------------------------------------------------
                          GoRoute(
                            path: 'request',
                            builder:
                                (BuildContext context, GoRouterState state) {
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
                            builder:
                                (BuildContext context, GoRouterState state) {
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
                  return const MockPaymentCardScreen();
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
                      return const EditProfileScreen();
                    },
                  ),

                  // MOB-17
                  GoRoute(
                    path: 'settings',
                    builder: (BuildContext context, GoRouterState state) {
                      return const SettingsScreen();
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
      return FeaturePlaceholderScreen(
        title: context.l10n.pageNotFoundTitle,
        message: context.l10n.pageNotFoundMessage,
      );
    },
  );
}

String? resolveAuthRedirect(
  AsyncValue<PersistedAuthSession?> authState,
  Uri location,
) {
  final String path = location.path;

  if (path == AppRoutes.splash) {
    return null;
  }

  if (authState.isLoading) {
    if (_isPublicPath(path)) {
      return null;
    }

    return AppRoutes.splash;
  }

  if (authState.hasError) {
    if (_isPublicPath(path)) {
      return null;
    }

    return AppRoutes.login;
  }

  final PersistedAuthSession? session = switch (authState) {
    AsyncData<PersistedAuthSession?>(:final value) => value,
    _ => null,
  };

  if (session == null) {
    if (_isPublicPath(path)) {
      return null;
    }

    return AppRoutes.login;
  }

  if (session.requiresTermsAcceptance) {
    if (path == AppRoutes.terms) {
      return null;
    }

    return _requiredTermsLocation();
  }

  if (_isAuthenticationEntryPath(path)) {
    return AppRoutes.modules;
  }

  return null;
}

bool _isPublicPath(String path) {
  return path == AppRoutes.splash ||
      path == AppRoutes.login ||
      path == AppRoutes.register ||
      path == AppRoutes.forgotPassword ||
      path == AppRoutes.resetPassword ||
      path == AppRoutes.terms;
}

bool _isAuthenticationEntryPath(String path) {
  return path == AppRoutes.login ||
      path == AppRoutes.register ||
      path == AppRoutes.forgotPassword ||
      path == AppRoutes.resetPassword;
}

String _requiredTermsLocation() {
  return Uri(
    path: AppRoutes.terms,
    queryParameters: const <String, String>{
      'source': 'login',
      'section': 'terms',
    },
  ).toString();
}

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
                context.l10n.trainingModeNotice,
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
