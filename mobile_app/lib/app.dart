import 'package:darra_app/core/router/app_router.dart';
import 'package:darra_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class DarraApp extends StatelessWidget {
  const DarraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DARRA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
