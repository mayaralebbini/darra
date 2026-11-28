import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/core/constants/app_assets.dart';
import 'package:darra_app/core/constants/app_validation.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static String get _generalLoginError => L10n.current.errorLoadInfoConnection;

  static String get _invalidCredentialsError =>
      L10n.current.loginInvalidCredentials;

  static String get _inactiveAccountError => L10n.current.loginInactiveAccount;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _identifierFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  String? _formError;

  bool get _isFormReady =>
      _identifierController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      !_isLoading;

  @override
  void initState() {
    super.initState();

    _identifierController.addListener(_refreshFormState);
    _passwordController.addListener(_refreshFormState);
  }

  void _refreshFormState() {
    if (mounted) {
      setState(() {});
    }
  }

  String? _validateIdentifier(String? value) {
    final String identifier = value?.trim() ?? '';

    if (identifier.isEmpty) {
      return context.l10n.validationEnterEmailOrMobile;
    }

    if (identifier.contains('@')) {
      final RegExp emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

      if (!emailPattern.hasMatch(identifier)) {
        return context.l10n.recoveryInvalidIdentifier;
      }

      return null;
    }

    final String normalizedMobile = identifier.replaceAll(
      RegExp(r'[\s\-\(\)]'),
      '',
    );

    final String mobileDigits = normalizedMobile.startsWith('+')
        ? normalizedMobile.substring(1)
        : normalizedMobile;

    final bool isValidMobile = RegExp(r'^\d{8,15}$').hasMatch(mobileDigits);

    if (!isValidMobile) {
      return context.l10n.recoveryInvalidIdentifier;
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';

    if (password.isEmpty) {
      return context.l10n.validationEnterPassword;
    }

    if (password.length < AppValidation.minimumPasswordLength) {
      return context.l10n.validationPasswordMinLength(
        AppValidation.minimumPasswordLength,
      );
    }

    return null;
  }

  String _normalizedIdentifierForRequest() {
    final String identifier = _identifierController.text.trim();

    if (identifier.contains('@')) {
      return identifier.toLowerCase();
    }

    return identifier.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }

  String _messageForFailure(ApiFailure failure) {
    switch (failure.code) {
      case 'INVALID_CREDENTIALS':
        return _invalidCredentialsError;

      case 'ACCOUNT_INACTIVE':
        return _inactiveAccountError;

      default:
        return _generalLoginError;
    }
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

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _formError = null;
    });

    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid || _isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Wait only for the controller's initial session restoration.
      // A previous failed login leaves the provider in AsyncError, and an
      // explicit retry must still be allowed to start a fresh login request.
      final AsyncValue<PersistedAuthSession?> sessionState = ref.read(
        authSessionProvider,
      );

      if (sessionState.isLoading) {
        await ref.read(authSessionProvider.future);
      }

      final AuthSessionResult result = await ref
          .read(authSessionProvider.notifier)
          .login(
            LoginRequest(
              identifier: _normalizedIdentifierForRequest(),
              password: _passwordController.text,
              rememberMe: _rememberMe,
            ),
          );

      if (!mounted) {
        return;
      }

      if (result.requiresTermsAcceptance) {
        context.go(_termsRoute());
        return;
      }

      context.go(AppRoutes.modules);
    } on ApiFailure catch (failure) {
      if (!mounted) {
        return;
      }

      if (failure.code == 'INVALID_CREDENTIALS') {
        _passwordController.clear();
      }

      setState(() {
        _formError = _messageForFailure(failure);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _formError = _generalLoginError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _identifierController
      ..removeListener(_refreshFormState)
      ..dispose();

    _passwordController
      ..removeListener(_refreshFormState)
      ..dispose();

    _identifierFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            const Positioned(
              left: -90,
              bottom: -100,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0x0D000666),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(width: 260, height: 260),
                ),
              ),
            ),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 48,
                    ),
                    child: IntrinsicHeight(
                      child: AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const SizedBox(height: 8),
                              Center(
                                child: Semantics(
                                  label: context.l10n.darraLogo,
                                  image: true,
                                  child: Image.asset(
                                    AppAssets.iconLogo,
                                    width: 92,
                                    height: 92,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),
                              Text(
                                context.l10n.loginWelcomeBack,
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium?.copyWith(
                                  color: const Color(0xFF191C1E),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 42),
                              _FieldLabel(
                                label: context.l10n.emailOrMobileLabel,
                                isFocused: _identifierFocusNode.hasFocus,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                textDirection: TextDirection.ltr,
                                controller: _identifierController,
                                focusNode: _identifierFocusNode,
                                autofillHints: const <String>[
                                  AutofillHints.username,
                                ],
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                enableSuggestions: false,
                                validator: _validateIdentifier,
                                onFieldSubmitted: (_) {
                                  _passwordFocusNode.requestFocus();
                                },
                                onTapOutside: (_) {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                },
                                onChanged: (_) {
                                  if (_formError != null) {
                                    setState(() {
                                      _formError = null;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: context.l10n.loginIdentifierHint,
                                ),
                              ),
                              const SizedBox(height: 24),
                              _FieldLabel(
                                label: context.l10n.passwordLabel,
                                isFocused: _passwordFocusNode.hasFocus,
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                textDirection: TextDirection.ltr,
                                controller: _passwordController,
                                focusNode: _passwordFocusNode,
                                autofillHints: const <String>[
                                  AutofillHints.password,
                                ],
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autocorrect: false,
                                enableSuggestions: false,
                                validator: _validatePassword,
                                onFieldSubmitted: (_) {
                                  if (_isFormReady) {
                                    _submit();
                                  }
                                },
                                onTapOutside: (_) {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                },
                                onChanged: (_) {
                                  if (_formError != null) {
                                    setState(() {
                                      _formError = null;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  hintText: context.l10n.passwordHint,
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword
                                        ? context.l10n.showPassword
                                        : context.l10n.hidePassword,
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: const Color(0xFF454652),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: <Widget>[
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: _isLoading
                                        ? null
                                        : (bool? value) {
                                            setState(() {
                                              _rememberMe = value ?? false;
                                            });
                                          },
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: _isLoading
                                          ? null
                                          : () {
                                              setState(() {
                                                _rememberMe = !_rememberMe;
                                              });
                                            },
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 10,
                                        ),
                                        child: Text(context.l10n.rememberMe),
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            context.push(
                                              AppRoutes.forgotPassword,
                                            );
                                          },
                                    child: Text(
                                      context.l10n.forgotPasswordQuestion,
                                    ),
                                  ),
                                ],
                              ),
                              if (_formError != null) ...<Widget>[
                                const SizedBox(height: 8),
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _formError!,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.error,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 22),
                              SizedBox(
                                height: 56,
                                child: FilledButton(
                                  key: const Key('login_submit_button'),
                                  onPressed: _isFormReady ? _submit : null,
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.4,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(context.l10n.login),
                                ),
                              ),
                              const SizedBox(height: 32),
                              const Divider(),
                              const Spacer(),
                              const SizedBox(height: 26),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  Text(
                                    context.l10n.noAccountQuestion,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: const Color(0xFF454652),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isLoading
                                        ? null
                                        : () {
                                            context.push(AppRoutes.register);
                                          },
                                    child: Text(context.l10n.createAccount),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                context.l10n.loginTrainingNotice,
                                textAlign: TextAlign.center,
                                style: textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF767683),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, required this.isFocused});

  final String label;
  final bool isFocused;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 180),
      style: Theme.of(context).textTheme.labelLarge!.copyWith(
        color: isFocused
            ? Theme.of(context).colorScheme.primary
            : const Color(0xFF454652),
        fontWeight: FontWeight.w600,
        letterSpacing: L10n.tracking(0.4),
      ),
      child: Text(label.toUpperCase()),
    );
  }
}
