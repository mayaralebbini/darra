import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/constants/app_assets.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _exitController;

  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<Offset> _logoSlide;

  late final Animation<double> _contentOpacity;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _logoOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.0, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    _contentOpacity = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
    );

    _contentSlide =
        Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _entranceController.forward();
    _pulseController.repeat();

    _resolveSession();
  }

  String _termsRoute() {
    return Uri(
      path: AppRoutes.terms,
      queryParameters: const <String, String>{
        'source': 'login',
        'section': 'terms',
      },
    ).toString();
  }

  Future<void> _resolveSession() async {
    PersistedAuthSession? session;

    try {
      session = await ref.read(authSessionProvider.future);
    } catch (_) {
      // A startup transport failure must not expose protected routes.
      // The user can retry authentication from Login.
      session = null;
    }

    if (!mounted) {
      return;
    }

    await _exitController.forward();

    if (!mounted) {
      return;
    }

    if (session == null) {
      context.go(AppRoutes.login);
      return;
    }

    if (session.requiresTermsAcceptance) {
      context.go(_termsRoute());
      return;
    }

    context.go(AppRoutes.modules);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _exitController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _exitController,
        builder: (BuildContext context, Widget? child) {
          final double opacity = 1 - _exitController.value;

          return Opacity(opacity: opacity, child: child);
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                colorScheme.surface,
                colorScheme.primary.withValues(alpha: 0.055),
                colorScheme.surface,
              ],
              stops: const <double>[0, 0.52, 1],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                _BackgroundGlow(color: colorScheme.primary),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          width: 190,
                          height: 190,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              _AnimatedPulseRing(
                                animation: _pulseController,
                                color: colorScheme.primary,
                              ),
                              SlideTransition(
                                position: _logoSlide,
                                child: ScaleTransition(
                                  scale: _logoScale,
                                  child: FadeTransition(
                                    opacity: _logoOpacity,
                                    child: Semantics(
                                      label: context.l10n.darraLogo,
                                      image: true,
                                      child: Container(
                                        width: 122,
                                        height: 122,
                                        padding: const EdgeInsets.all(22),
                                        decoration: BoxDecoration(
                                          color: colorScheme.surface,
                                          shape: BoxShape.circle,
                                          boxShadow: <BoxShadow>[
                                            BoxShadow(
                                              color: colorScheme.primary
                                                  .withValues(alpha: 0.14),
                                              blurRadius: 34,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: Image.asset(
                                          AppAssets.iconLogo,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        FadeTransition(
                          opacity: _contentOpacity,
                          child: SlideTransition(
                            position: _contentSlide,
                            child: Image.asset(
                              AppAssets.horizontalLogo,
                              width: 175,
                              fit: BoxFit.contain,
                              semanticLabel: 'DARRA',
                            ),
                          ),
                        ),
                        const SizedBox(height: 34),
                        FadeTransition(
                          opacity: _contentOpacity,
                          child: _LoadingIndicator(
                            animation: _pulseController,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedPulseRing extends StatelessWidget {
  const _AnimatedPulseRing({required this.animation, required this.color});

  final Animation<double> animation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double progress = Curves.easeOut.transform(animation.value);

        final double scale = 0.8 + (progress * 0.42);
        final double opacity = (1 - progress) * 0.22;

        return Transform.scale(
          scale: scale,
          child: Container(
            width: 158,
            height: 158,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: opacity),
                width: 2,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator({required this.animation, required this.color});

  final Animation<double> animation;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 18,
      child: AnimatedBuilder(
        animation: animation,
        builder: (BuildContext context, Widget? child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List<Widget>.generate(3, (int index) {
              final double phase = (animation.value + (index * 0.18)) % 1.0;

              final double distanceFromMiddle = (phase - 0.5).abs() * 2;

              final double strength = (1 - distanceFromMiddle).clamp(0.0, 1.0);

              final double size = 6 + (strength * 3);
              final double opacity = 0.28 + (strength * 0.72);

              return Container(
                width: 24,
                alignment: Alignment.center,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: opacity),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -120,
            right: -110,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.035),
              ),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -130,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.028),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
