import 'package:darra_app/core/constants/app_assets.dart';
import 'package:darra_app/core/constants/app_validation.dart';
import 'package:darra_app/core/network/api_failure.dart';
import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/auth/domain/models/auth_request_models.dart';
import 'package:darra_app/features/auth/domain/models/auth_session_models.dart';
import 'package:darra_app/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:darra_app/features/legal/data/legal_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const int _maximumPasswordLength = 72;

  static const String _generalRegistrationError =
      'We could not create your account. '
      'Check your connection and try again.';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  final List<String> _supportedDialCodes = const <String>[
    '+962',
    '+966',
    '+971',
  ];

  String _dialCode = '+962';

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  bool _allowPop = false;
  String? _formError;

  List<TextEditingController> get _controllers => <TextEditingController>[
    _fullNameController,
    _usernameController,
    _mobileController,
    _emailController,
    _passwordController,
    _confirmPasswordController,
  ];

  bool get _hasUnsavedData =>
      _controllers.any(
        (TextEditingController controller) => controller.text.trim().isNotEmpty,
      ) ||
      _acceptedTerms;

  bool get _isFullNameValid {
    final String value = _fullNameController.text.trim();

    return value.length >= 2 && value.length <= 100;
  }

  bool get _isUsernameValid {
    final String value = _usernameController.text.trim();

    return RegExp(r'^[A-Za-z0-9._]{3,30}$').hasMatch(value);
  }

  bool get _isMobileValid {
    final String value = _mobileController.text.trim();

    return RegExp(r'^\d{8,10}$').hasMatch(value);
  }

  bool get _isEmailValid {
    final String value = _emailController.text.trim();

    return value.length <= 254 &&
        RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  bool get _isPasswordValid {
    final String password = _passwordController.text;

    return password.length >= AppValidation.minimumPasswordLength &&
        password.length <= _maximumPasswordLength &&
        RegExp(r'[A-Za-z]').hasMatch(password) &&
        RegExp(r'[0-9]').hasMatch(password);
  }

  bool get _doPasswordsMatch =>
      _confirmPasswordController.text.isNotEmpty &&
      _confirmPasswordController.text == _passwordController.text;

  bool get _isFormReady =>
      _isFullNameValid &&
      _isUsernameValid &&
      _isMobileValid &&
      _isEmailValid &&
      _isPasswordValid &&
      _doPasswordsMatch &&
      _acceptedTerms &&
      !_isLoading;

  String get _mockCardholderName {
    final String fullName = _fullNameController.text.trim();

    if (fullName.isEmpty) {
      return 'CARD HOLDER';
    }

    return fullName.toUpperCase();
  }

  String get _normalizedMobileNumber =>
      '$_dialCode${_mobileController.text.trim()}';

  @override
  void initState() {
    super.initState();

    for (final TextEditingController controller in _controllers) {
      controller.addListener(_refreshForm);
    }
  }

  void _refreshForm() {
    if (!mounted) {
      return;
    }

    setState(() {
      _formError = null;
    });
  }

  String? _validateFullName(String? value) {
    final String fullName = value?.trim() ?? '';

    if (fullName.isEmpty) {
      return 'Enter your full name.';
    }

    if (fullName.length < 2 || fullName.length > 100) {
      return 'Full name must be between 2 and 100 characters.';
    }

    return null;
  }

  String? _validateUsername(String? value) {
    final String username = value?.trim() ?? '';

    if (username.isEmpty) {
      return 'Choose a username.';
    }

    if (!RegExp(r'^[A-Za-z0-9._]{3,30}$').hasMatch(username)) {
      return 'Use 3-30 letters, numbers, dots, or underscores.';
    }

    return null;
  }

  String? _validateMobile(String? value) {
    final String mobile = value?.trim() ?? '';

    if (mobile.isEmpty) {
      return 'Enter your mobile number.';
    }

    if (!RegExp(r'^\d{8,10}$').hasMatch(mobile)) {
      return 'Enter a valid mobile number.';
    }

    return null;
  }

  String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Enter your email address.';
    }

    if (email.length > 254 ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final String password = value ?? '';

    if (password.isEmpty) {
      return 'Enter your password.';
    }

    if (password.length < AppValidation.minimumPasswordLength) {
      return 'Password must be at least '
          '${AppValidation.minimumPasswordLength} characters.';
    }

    if (password.length > _maximumPasswordLength) {
      return 'Password must not exceed $_maximumPasswordLength characters.';
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password must contain at least one letter and one number.';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final String confirmation = value ?? '';

    if (confirmation.isEmpty) {
      return 'Confirm your password.';
    }

    if (confirmation != _passwordController.text) {
      return 'Passwords must match.';
    }

    return null;
  }

  String _messageForFailure(ApiFailure failure) {
    switch (failure.code) {
      case 'USERNAME_ALREADY_EXISTS':
        return 'This username is already in use.';

      case 'EMAIL_ALREADY_EXISTS':
        return 'This email address is already in use.';

      case 'MOBILE_NUMBER_ALREADY_EXISTS':
        return 'This mobile number is already in use.';

      case 'ACCOUNT_ALREADY_EXISTS':
        return 'An account already exists with one of the provided identifiers.';

      case 'TERMS_VERSION_MISMATCH':
        return 'The current Terms and Conditions must be accepted.';

      case 'PASSWORD_CONFIRMATION_MISMATCH':
        return 'The passwords do not match.';

      default:
        return _generalRegistrationError;
    }
  }

  Future<void> _openLegalScreen({required String section}) async {
    final bool? accepted = await context.push<bool>(
      '${AppRoutes.terms}?section=$section&source=register',
    );

    if (!mounted) {
      return;
    }

    if (accepted == true) {
      setState(() {
        _acceptedTerms = true;
        _formError = null;
      });
    }
  }

  Future<bool> _confirmDiscard() async {
    if (!_hasUnsavedData) {
      return true;
    }

    final bool? shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Discard registration?'),
          content: const Text('Discard the information you entered?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    return shouldDiscard ?? false;
  }

  Future<void> _returnToLogin() async {
    final bool shouldLeave = await _confirmDiscard();

    if (!shouldLeave || !mounted) {
      return;
    }

    context.go(AppRoutes.login);
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _formError = null;
    });

    final bool isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid || !_acceptedTerms || _isLoading) {
      if (!_acceptedTerms) {
        setState(() {
          _formError = 'You must accept the Terms and Conditions.';
        });
      }

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final AsyncValue<PersistedAuthSession?> sessionState = ref.read(
        authSessionProvider,
      );

      if (sessionState.isLoading) {
        await ref.read(authSessionProvider.future);
      }

      await ref
          .read(authSessionProvider.notifier)
          .register(
            RegisterRequest(
              fullName: _fullNameController.text.trim(),
              username: _usernameController.text.trim().toLowerCase(),
              mobileNumber: _normalizedMobileNumber,
              email: _emailController.text.trim().toLowerCase(),
              password: _passwordController.text,
              confirmPassword: _confirmPasswordController.text,
              termsAccepted: _acceptedTerms,
              termsVersion: LegalContent.termsVersion,
            ),
          );

      if (!mounted) {
        return;
      }

      context.go(AppRoutes.modules);
    } on ApiFailure catch (failure) {
      if (!mounted) {
        return;
      }

      setState(() {
        _formError = _messageForFailure(failure);
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _formError = _generalRegistrationError;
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
    for (final TextEditingController controller in _controllers) {
      controller
        ..removeListener(_refreshForm)
        ..dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colors = theme.colorScheme;

    return PopScope<Object?>(
      canPop: _allowPop || !_hasUnsavedData,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }

        final bool shouldLeave = await _confirmDiscard();

        if (!shouldLeave || !mounted) {
          return;
        }

        setState(() {
          _allowPop = true;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.pop();
          }
        });
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FB),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: Semantics(
                        label: 'DARRA logo',
                        image: true,
                        child: Image.asset(
                          AppAssets.iconLogo,
                          width: 76,
                          height: 76,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Create Account',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Join the DARRA community today',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF454652),
                      ),
                    ),
                    const SizedBox(height: 32),

                    const _FieldLabel(label: 'Full Name'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('register_full_name'),
                      controller: _fullNameController,
                      autofillHints: const <String>[AutofillHints.name],
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      maxLength: 100,
                      validator: _validateFullName,
                      decoration: const InputDecoration(
                        hintText: 'e.g. Ahmad Al-Zoubi',
                        counterText: '',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel(label: 'Username'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('register_username'),
                      controller: _usernameController,
                      autofillHints: const <String>[AutofillHints.newUsername],
                      textInputAction: TextInputAction.next,
                      maxLength: 30,
                      autocorrect: false,
                      enableSuggestions: false,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[A-Za-z0-9._]'),
                        ),
                      ],
                      validator: _validateUsername,
                      decoration: const InputDecoration(
                        hintText: 'ahmad_darra',
                        counterText: '',
                        prefixIcon: Icon(Icons.alternate_email),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel(label: 'Mobile Number'),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SizedBox(
                          width: 118,
                          child: DropdownButtonFormField<String>(
                            initialValue: _dialCode,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 17,
                              ),
                            ),
                            items: _supportedDialCodes
                                .map(
                                  (String dialCode) => DropdownMenuItem<String>(
                                    value: dialCode,
                                    child: Text(dialCode),
                                  ),
                                )
                                .toList(),
                            onChanged: _isLoading
                                ? null
                                : (String? value) {
                                    if (value == null) {
                                      return;
                                    }

                                    setState(() {
                                      _dialCode = value;
                                      _formError = null;
                                    });
                                  },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            key: const Key('register_mobile'),
                            controller: _mobileController,
                            autofillHints: const <String>[
                              AutofillHints.telephoneNumber,
                            ],
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            maxLength: 10,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: _validateMobile,
                            decoration: const InputDecoration(
                              hintText: '7X XXX XXXX',
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel(label: 'Email Address'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('register_email'),
                      controller: _emailController,
                      autofillHints: const <String>[AutofillHints.email],
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      maxLength: 254,
                      validator: _validateEmail,
                      decoration: const InputDecoration(
                        hintText: 'name@example.com',
                        counterText: '',
                        prefixIcon: Icon(Icons.mail_outline),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel(label: 'Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('register_password'),
                      controller: _passwordController,
                      autofillHints: const <String>[AutofillHints.newPassword],
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      enableSuggestions: false,
                      maxLength: _maximumPasswordLength,
                      validator: _validatePassword,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        counterText: '',
                        helperText:
                            'Use 8-72 characters with at least one letter and one number.',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    const _FieldLabel(label: 'Confirm Password'),
                    const SizedBox(height: 8),
                    TextFormField(
                      key: const Key('register_confirm_password'),
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      maxLength: _maximumPasswordLength,
                      validator: _validateConfirmPassword,
                      decoration: InputDecoration(
                        hintText: 'Confirm your password',
                        counterText: '',
                        prefixIcon: const Icon(Icons.verified_user_outlined),
                        suffixIcon: IconButton(
                          tooltip: _obscureConfirmPassword
                              ? 'Show password'
                              : 'Hide password',
                          onPressed: () {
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
                    const SizedBox(height: 32),

                    _MockPaymentCard(cardholderName: _mockCardholderName),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4DA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(Icons.info_outline, color: Color(0xFF7E5700)),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'A synthetic mock card is generated '
                              'automatically after account creation. '
                              'No real card data is collected here.',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Checkbox(
                          key: const Key('register_terms_checkbox'),
                          value: _acceptedTerms,
                          onChanged: _isLoading
                              ? null
                              : (bool? value) {
                                  setState(() {
                                    _acceptedTerms = value ?? false;
                                    _formError = null;
                                  });
                                },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                const Text('I agree to the '),
                                _InlineLink(
                                  label: 'Terms and Conditions',
                                  onTap: () {
                                    _openLegalScreen(section: 'terms');
                                  },
                                ),
                                const Text(' and '),
                                _InlineLink(
                                  label: 'Privacy Policy',
                                  onTap: () {
                                    _openLegalScreen(section: 'privacy');
                                  },
                                ),
                                const Text('.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (_formError != null) ...<Widget>[
                      const SizedBox(height: 10),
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
                        key: const Key('register_create_button'),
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
                            : const Text('Create Account'),
                      ),
                    ),
                    const SizedBox(height: 22),

                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          'Already have an account?',
                          style: textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF454652),
                          ),
                        ),
                        TextButton(
                          onPressed: _isLoading ? null : _returnToLogin,
                          child: const Text('Log In'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: const Color(0xFF454652),
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MockPaymentCard extends StatelessWidget {
  const _MockPaymentCard({required this.cardholderName});

  final String cardholderName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(16),
        border: const Border(
          top: BorderSide(color: Color(0xFFFEB300), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'DEMO / MOCK PAYMENT DATA',
                  style: TextStyle(
                    color: Color(0xFF7E5700),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.info_outline, color: Color(0xFF7E5700)),
            ],
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1.6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: <Widget>[
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[Color(0xFF000666), Color(0xFF2A2A72)],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -30,
                    top: -40,
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: const BoxDecoration(
                        color: Color(0x33FFFFFF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'DARRA',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                            Icon(
                              Icons.credit_card,
                              color: Colors.white,
                              size: 32,
                            ),
                          ],
                        ),
                        const Spacer(),
                        const FittedBox(
                          alignment: Alignment.centerLeft,
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '****  ****  ****  ----',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const Text(
                                    'CARD HOLDER',
                                    style: TextStyle(
                                      color: Color(0xB3FFFFFF),
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    cardholderName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                Text(
                                  'EXPIRES',
                                  style: TextStyle(
                                    color: Color(0xB3FFFFFF),
                                    fontSize: 10,
                                  ),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  '--/--',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _ReadOnlyMockValue(
            label: 'Card Number',
            value: '**** **** **** ----',
          ),
          const SizedBox(height: 12),
          const _ReadOnlyMockValue(label: 'Expiry', value: '--/--'),
        ],
      ),
    );
  }
}

class _ReadOnlyMockValue extends StatelessWidget {
  const _ReadOnlyMockValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(color: const Color(0xFF454652)),
        ),
        const SizedBox(height: 6),
        Container(
          height: 50,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFE1E2E4),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC6C5D4)),
          ),
          child: Text(
            value,
            style: const TextStyle(color: Color(0xFF767683), letterSpacing: 1),
          ),
        ),
      ],
    );
  }
}
