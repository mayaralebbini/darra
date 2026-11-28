import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/password_recovery_models.dart';
import '../providers/password_recovery_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifierController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _identifierController.addListener(_handleIdentifierChanged);
  }

  @override
  void dispose() {
    _identifierController
      ..removeListener(_handleIdentifierChanged)
      ..dispose();
    super.dispose();
  }

  void _handleIdentifierChanged() {
    ref.read(forgotPasswordProvider.notifier).clearFailure();

    if (mounted) {
      setState(() {});
    }
  }

  String? _validateIdentifier(String? value) {
    final ForgotPasswordRequest request = ForgotPasswordRequest(
      identifier: value ?? '',
    );

    if (!request.isValid) {
      return context.l10n.recoveryInvalidIdentifier;
    }

    return null;
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final bool valid = _formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    final bool started = await ref
        .read(forgotPasswordProvider.notifier)
        .startRecovery(
          ForgotPasswordRequest(identifier: _identifierController.text),
        );

    if (!mounted || !started) {
      return;
    }

    context.go(AppRoutes.resetPassword);
  }

  void _goToLogin() {
    ref.read(forgotPasswordProvider.notifier).reset();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final AsyncValue<ForgotPasswordResult?> recoveryState = ref.watch(
      forgotPasswordProvider,
    );

    final bool isSubmitting = recoveryState.isLoading;
    final PasswordRecoveryFailure? failure = recoveryState.hasError
        ? recoveryState.error is PasswordRecoveryFailure
              ? recoveryState.error! as PasswordRecoveryFailure
              : PasswordRecoveryFailure.unknown()
        : null;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: ListView(
          key: const Key('forgot-password-content'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                key: const Key('forgot-password-back-button'),
                tooltip: context.l10n.backToLogin,
                onPressed: isSubmitting ? null : _goToLogin,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.forgotPasswordTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.forgotPasswordIntro,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            _RecoveryIllustration(colors: colors),
            const SizedBox(height: 30),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    textDirection: TextDirection.ltr,
                    key: const Key('forgot-password-identifier-field'),
                    controller: _identifierController,
                    enabled: !isSubmitting,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const <String>[
                      AutofillHints.email,
                      AutofillHints.telephoneNumber,
                    ],
                    validator: _validateIdentifier,
                    onFieldSubmitted: (_) {
                      if (!isSubmitting) {
                        _submit();
                      }
                    },
                    decoration: InputDecoration(
                      labelText: context.l10n.emailOrMobileLabel,
                      hintText: context.l10n.emailOrMobileHint,
                      helperText: context.l10n.forgotPasswordIdentifierHelper,
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                  ),
                  if (failure != null) ...<Widget>[
                    const SizedBox(height: 16),
                    _RecoveryFailureBanner(failure: failure),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      key: const Key('forgot-password-continue-button'),
                      onPressed: isSubmitting ? null : _submit,
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        isSubmitting
                            ? context.l10n.continuing
                            : context.l10n.continueAction,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.42),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.shield_outlined,
                      size: 20,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.l10n.forgotPasswordPrivacyNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  context.l10n.rememberedIt,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  key: const Key('forgot-password-login-button'),
                  onPressed: isSubmitting ? null : _goToLogin,
                  child: Text(context.l10n.backToLogin),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.forgotPasswordTrainingNotice,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryIllustration extends StatelessWidget {
  const _RecoveryIllustration({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 188,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.32),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.primaryContainer.withValues(alpha: 0.14),
              ),
              child: Icon(
                Icons.lock_reset_rounded,
                size: 42,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _Dot(color: colors.primary.withValues(alpha: 0.20)),
                const SizedBox(width: 6),
                _Dot(color: colors.primary.withValues(alpha: 0.48)),
                const SizedBox(width: 6),
                _Dot(color: colors.primary.withValues(alpha: 0.20)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _RecoveryFailureBanner extends StatelessWidget {
  const _RecoveryFailureBanner({required this.failure});

  final PasswordRecoveryFailure failure;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('forgot-password-failure'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.error.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.error_outline_rounded, color: colors.error, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              failure.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
