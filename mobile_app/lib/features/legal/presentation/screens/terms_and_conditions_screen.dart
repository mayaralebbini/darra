import 'package:darra_app/core/constants/app_assets.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/legal/data/legal_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TermsAndConditionsScreen extends ConsumerStatefulWidget {
  const TermsAndConditionsScreen({
    required this.source,
    this.initialSection = 'terms',
    super.key,
  });

  final String source;
  final String initialSection;

  @override
  ConsumerState<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState
    extends ConsumerState<TermsAndConditionsScreen> {
  final GlobalKey _privacySectionKey = GlobalKey();

  bool _isSaving = false;
  String? _errorMessage;

  bool get _isSettingsMode {
    return widget.source == 'settings';
  }

  bool get _isRegistrationMode {
    return widget.source == 'register';
  }

  bool get _isAuthenticatedOnboardingMode {
    return !_isSettingsMode && !_isRegistrationMode;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToRequestedSection();
    });
  }

  void _scrollToRequestedSection() {
    if (widget.initialSection != 'privacy') {
      return;
    }

    final BuildContext? privacyContext = _privacySectionKey.currentContext;

    if (privacyContext == null) {
      return;
    }

    Scrollable.ensureVisible(
      privacyContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

  Future<void> _goBack() async {
    if (_isAuthenticatedOnboardingMode) {
      await _logoutAndReturnToLogin();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(_isRegistrationMode ? false : null);
      return;
    }

    if (_isRegistrationMode) {
      context.go(AppRoutes.register);
      return;
    }

    context.go(AppRoutes.profileSettings);
  }

  Future<void> _accept() async {
    if (_isSaving) {
      return;
    }

    if (_isRegistrationMode) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }

      return;
    }

    if (_isSettingsMode) {
      await _goBack();
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    String? destination;

    try {
      await ref
          .read(authSessionProvider.notifier)
          .acceptTerms(LegalContent.termsVersion);

      destination = AppRoutes.modules;
    } on ApiFailure catch (failure) {
      if (failure.type == ApiFailureType.authenticationRequired) {
        destination = AppRoutes.login;
      } else {
        setState(() {
          _errorMessage = _messageForFailure(failure);
        });
      }
    } catch (_) {
      setState(() {
        _errorMessage =
            'We could not save your acceptance. '
            'Check your connection and try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }

    if (!mounted || destination == null) {
      return;
    }

    if (destination == AppRoutes.modules) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terms and Conditions accepted.')),
      );
    }

    context.go(destination);
  }

  String _messageForFailure(ApiFailure failure) {
    switch (failure.code) {
      case 'TERMS_VERSION_MISMATCH':
        return 'The current Terms and Conditions '
            'could not be verified. Please try again later.';

      default:
        return 'We could not save your acceptance. '
            'Check your connection and try again.';
    }
  }

  Future<void> _decline() async {
    if (_isSaving) {
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Decline Terms and Conditions?'),
          content: Text(
            _isRegistrationMode
                ? 'You cannot create an account '
                      'without accepting the '
                      'Terms and Conditions.'
                : 'You cannot continue without '
                      'accepting the Terms and Conditions.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Reading'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Decline'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    if (_isRegistrationMode) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(false);
      }

      return;
    }

    await _logoutAndReturnToLogin();
  }

  Future<void> _logoutAndReturnToLogin() async {
    if (_isSaving) {
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authSessionProvider.notifier).logout();
    } catch (_) {
      // AuthSessionController performs local cleanup in finally.
      // A backend logout failure must not trap the user on Terms.
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: _isSaving ? null : _goBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(
              AppAssets.iconLogo,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              'DARRA',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _LegalFooter(
        isSaving: _isSaving,
        isSettingsMode: _isSettingsMode,
        errorMessage: _errorMessage,
        onAccept: _accept,
        onDecline: _decline,
      ),
      body: SelectionArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _TrainingBanner(),
              const SizedBox(height: 28),
              Text(
                'Terms and Conditions',
                style: textTheme.headlineMedium?.copyWith(
                  color: const Color(0xFF191C1E),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version ${LegalContent.termsVersion} '
                '• Effective '
                '${LegalContent.effectiveDateLabel}',
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF676875),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'These are training-scope conditions '
                'and are not a substitute for '
                'production legal review.',
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF676875),
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 30),
              ...LegalContent.sections.map((LegalSectionContent section) {
                return _LegalSection(
                  key: section.id == 'privacy' ? _privacySectionKey : null,
                  content: section,
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingBanner extends StatelessWidget {
  const _TrainingBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x33FEB300)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.info, color: Color(0xFF7E5700)),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'TRAINING ENVIRONMENT',
                  style: TextStyle(
                    color: Color(0xFF6A4800),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'All data and financial activity '
                  'are simulated. '
                  'No real money is processed.',
                  style: TextStyle(color: Color(0xFF6A4800), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalSection extends StatelessWidget {
  const _LegalSection({required this.content, super.key});

  final LegalSectionContent content;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            content.title,
            style: textTheme.titleLarge?.copyWith(
              color: const Color(0xFF191C1E),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...content.paragraphs.map(
            (String paragraph) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                paragraph,
                style: textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF454652),
                  height: 1.55,
                ),
              ),
            ),
          ),
          ...content.bullets.map(
            (String bullet) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 19,
                      color: Color(0xFF000666),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bullet,
                      style: textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF454652),
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegalFooter extends StatelessWidget {
  const _LegalFooter({
    required this.isSaving,
    required this.isSettingsMode,
    required this.errorMessage,
    required this.onAccept,
    required this.onDecline,
  });

  final bool isSaving;
  final bool isSettingsMode;
  final String? errorMessage;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: const BoxDecoration(
          color: Color(0xFFF8F9FB),
          border: Border(top: BorderSide(color: Color(0xFFE1E2E4))),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 14,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (errorMessage != null) ...<Widget>[
              Semantics(
                liveRegion: true,
                child: Text(
                  errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              const SizedBox(height: 10),
            ],
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: isSaving ? null : onAccept,
                child: isSaving
                    ? const SizedBox(
                        width: 23,
                        height: 23,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.3,
                          color: Colors.white,
                        ),
                      )
                    : Text(isSettingsMode ? 'Done' : 'I Accept and Continue'),
              ),
            ),
            if (!isSettingsMode) ...<Widget>[
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: TextButton(
                  onPressed: isSaving ? null : onDecline,
                  child: const Text('Decline'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
