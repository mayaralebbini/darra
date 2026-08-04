import 'package:darra_app/core/constants/app_assets.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _resolveSession();
  }

  Future<void> _resolveSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    if (!mounted) {
      return;
    }

    // Temporary behavior until secure session handling is connected.
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Semantics(
              label: 'DARRA logo',
              image: true,
              child: Image.asset(
                AppAssets.primaryLogo,
                width: 260,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
