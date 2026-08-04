import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/presentation/screens/login_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/register_screen.dart';
import 'package:darra_app/features/auth/presentation/screens/splash_screen.dart';
import 'package:darra_app/features/legal/presentation/screens/terms_and_conditions_screen.dart';
import 'package:darra_app/shared/widgets/feature_placeholder_screen.dart';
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
      builder: (context, state) => const FeaturePlaceholderScreen(
        title: 'Forgot Password',
        message:
            'The approved password-recovery design will be implemented later.',
      ),
    ),
    GoRoute(
      path: AppRoutes.terms,
      builder: (context, state) {
        final String section = state.uri.queryParameters['section'] ?? 'terms';

        final String source = state.uri.queryParameters['source'] ?? 'login';

        return TermsAndConditionsScreen(
          source: source,
          initialSection: section,
        );
      },
    ),
    GoRoute(
      path: AppRoutes.modules,
      builder: (context, state) => const FeaturePlaceholderScreen(
        title: 'DARRA',
        message: 'The Main Module Selection design is pending implementation.',
      ),
    ),
  ],
);
