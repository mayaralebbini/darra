import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/models/password_recovery_models.dart';
import '../providers/password_recovery_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _newPasswordController.addListener(_handlePasswordChanged);
    _confirmPasswordController.addListener(_handlePasswordChanged);
  }

  @override
  void dispose() {
    _newPasswordController
      ..removeListener(_handlePasswordChanged)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_handlePasswordChanged)
      ..dispose();
    super.dispose();
  }

  void _handlePasswordChanged() {
    ref.read(resetPasswordProvider.notifier).clearFailure();

    if (mounted) {
      setState(() {});
    }
  }

  void _returnToLogin() {
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    ref.read(resetPasswordProvider.notifier).clearFlow();
    context.go(AppRoutes.login);
  }

  String? _validateNewPassword(String? value) {
    final String password = value ?? '';
    final TrainingPasswordPolicy policy = ref.read(
      trainingPasswordPolicyProvider,
    );

    if (!policy.isValid(password)) {
      return context.l10n.recoveryInvalidPassword;
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return context.l10n.validationConfirmNewPassword;
    }

    if (value != _newPasswordController.text) {
      return context.l10n.recoveryPasswordsMismatch;
    }

    return null;
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final PasswordRecoveryContext? recoveryContext = ref.read(
      passwordRecoveryContextProvider,
    );

    if (recoveryContext == null || !recoveryContext.isConsistent) {
      ref.read(resetPasswordProvider.notifier).clearFlow();

      if (mounted) {
        setState(() {});
      }
      return;
    }

    final bool valid = _formKey.currentState?.validate() ?? false;

    if (!valid) {
      return;
    }

    final bool updated = await ref
        .read(resetPasswordProvider.notifier)
        .updatePassword(
          newPassword: _newPasswordController.text,
          confirmPassword: _confirmPasswordController.text,
        );

    if (!mounted || !updated) {
      return;
    }

    _newPasswordController.clear();
    _confirmPasswordController.clear();

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(ResetPasswordResult.successMessage)),
      );

    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final PasswordRecoveryContext? recoveryContext = ref.watch(
      passwordRecoveryContextProvider,
    );
    final AsyncValue<ResetPasswordResult?> resetState = ref.watch(
      resetPasswordProvider,
    );
    final TrainingPasswordPolicy policy = ref.watch(
      trainingPasswordPolicyProvider,
    );

    final PasswordRecoveryFailure? failure = resetState.hasError
        ? resetState.error is PasswordRecoveryFailure
              ? resetState.error! as PasswordRecoveryFailure
              : PasswordRecoveryFailure.unknown()
        : null;

    final bool hasValidContext =
        recoveryContext != null && recoveryContext.isConsistent;
    final bool contextRejected =
        failure?.type == PasswordRecoveryFailureType.expired;
    final bool isSubmitting = resetState.isLoading;

    if (!hasValidContext || contextRejected) {
      return _InvalidRecoveryContextView(
        message: failure?.type == PasswordRecoveryFailureType.expired
            ? failure!.message
            : PasswordRecoveryFailure.expired().message,
        onReturnToLogin: _returnToLogin,
      );
    }

    final PasswordPolicyStatus passwordStatus = policy.evaluate(
      _newPasswordController.text,
    );

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: ListView(
          key: const Key('reset-password-content'),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                key: const Key('reset-password-back-button'),
                tooltip: context.l10n.backToLogin,
                onPressed: isSubmitting ? null : _returnToLogin,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            const SizedBox(height: 10),
            _ResetPasswordIllustration(colors: colors),
            const SizedBox(height: 24),
            Text(
              context.l10n.resetPasswordTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.l10n.resetPasswordIntro,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  TextFormField(
                    textDirection: TextDirection.ltr,
                    key: const Key('reset-password-new-field'),
                    controller: _newPasswordController,
                    enabled: !isSubmitting,
                    obscureText: _obscureNewPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    validator: _validateNewPassword,
                    decoration: InputDecoration(
                      labelText: context.l10n.newPasswordLabel,
                      hintText: context.l10n.newPasswordHint,
                      suffixIcon: IconButton(
                        key: const Key('reset-password-new-visibility'),
                        tooltip: _obscureNewPassword
                            ? context.l10n.showPassword
                            : context.l10n.hidePassword,
                        onPressed:
                            isSubmitting || _newPasswordController.text.isEmpty
                            ? null
                            : () {
                                setState(() {
                                  _obscureNewPassword = !_obscureNewPassword;
                                });
                              },
                        icon: Icon(
                          _obscureNewPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _PasswordChecklist(policy: policy, status: passwordStatus),
                  const SizedBox(height: 22),
                  TextFormField(
                    textDirection: TextDirection.ltr,
                    key: const Key('reset-password-confirm-field'),
                    controller: _confirmPasswordController,
                    enabled: !isSubmitting,
                    obscureText: _obscureConfirmPassword,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.newPassword],
                    validator: _validateConfirmPassword,
                    onFieldSubmitted: (_) {
                      if (!isSubmitting) {
                        _submit();
                      }
                    },
                    decoration: InputDecoration(
                      labelText: context.l10n.confirmNewPasswordLabel,
                      hintText: context.l10n.confirmNewPasswordHint,
                      suffixIcon: IconButton(
                        key: const Key('reset-password-confirm-visibility'),
                        tooltip: _obscureConfirmPassword
                            ? context.l10n.showPassword
                            : context.l10n.hidePassword,
                        onPressed:
                            isSubmitting ||
                                _confirmPasswordController.text.isEmpty
                            ? null
                            : () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (failure != null &&
                      failure.type != PasswordRecoveryFailureType.expired) ...[
                    const SizedBox(height: 16),
                    _ResetFailureBanner(
                      failure: failure,
                      onRetry: failure.canRetry && !isSubmitting
                          ? _submit
                          : null,
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      key: const Key('reset-password-submit-button'),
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
                          : const Icon(Icons.lock_reset_rounded),
                      label: Text(
                        isSubmitting
                            ? context.l10n.updating
                            : context.l10n.updatePassword,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    key: const Key('reset-password-login-button'),
                    onPressed: isSubmitting ? null : _returnToLogin,
                    child: Text(context.l10n.backToLogin),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  Icons.science_outlined,
                  size: 17,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    context.l10n.resetPasswordTrainingNotice,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResetPasswordIllustration extends StatelessWidget {
  const _ResetPasswordIllustration({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.primaryContainer.withValues(alpha: 0.14),
        ),
        child: Icon(Icons.lock_reset_rounded, size: 48, color: colors.primary),
      ),
    );
  }
}

class _PasswordChecklist extends StatelessWidget {
  const _PasswordChecklist({required this.policy, required this.status});

  final TrainingPasswordPolicy policy;
  final PasswordPolicyStatus status;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final List<({String label, bool met})> rules = <({String label, bool met})>[
      (
        label: context.l10n.passwordRuleMinLength(policy.minimumLength),
        met: status.minimumLengthMet,
      ),
      (label: context.l10n.passwordRuleLetter, met: status.letterMet),
      (label: context.l10n.passwordRuleNumber, met: status.numberMet),
    ];

    return Container(
      key: const Key('reset-password-checklist'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.36),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.l10n.passwordRequirements,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          for (final ({String label, bool met}) rule in rules) ...<Widget>[
            _PasswordRuleRow(label: rule.label, met: rule.met),
            if (rule != rules.last) const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }
}

class _PasswordRuleRow extends StatelessWidget {
  const _PasswordRuleRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: <Widget>[
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 18,
          color: met ? colors.primary : colors.outline,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ResetFailureBanner extends StatelessWidget {
  const _ResetFailureBanner({required this.failure, required this.onRetry});

  final PasswordRecoveryFailure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('reset-password-failure'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.error.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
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
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 8),
            TextButton(
              key: const Key('reset-password-retry-button'),
              onPressed: onRetry,
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ],
      ),
    );
  }
}

class _InvalidRecoveryContextView extends StatelessWidget {
  const _InvalidRecoveryContextView({
    required this.message,
    required this.onReturnToLogin,
  });

  final String message;
  final VoidCallback onReturnToLogin;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.errorContainer.withValues(alpha: 0.55),
                  ),
                  child: Icon(
                    Icons.lock_clock_outlined,
                    size: 42,
                    color: colors.error,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  context.l10n.resetPassword,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  key: const Key('reset-password-invalid-context-message'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    key: const Key('reset-password-return-login-button'),
                    onPressed: onReturnToLogin,
                    child: Text(context.l10n.returnToLogin),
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
