import 'package:darra_app/core/router/app_routes.dart';
import 'package:darra_app/features/associations/domain/models/join_by_code_models.dart';
import 'package:darra_app/features/associations/presentation/providers/join_by_code_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/join_code_preview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class JoinByCodeScreen extends ConsumerStatefulWidget {
  const JoinByCodeScreen({super.key});

  @override
  ConsumerState<JoinByCodeScreen> createState() => _JoinByCodeScreenState();
}

class _JoinByCodeScreenState extends ConsumerState<JoinByCodeScreen> {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();

  JoinCodeValidationResult? _validationResult;
  String? _validationError;
  bool _isValidating = false;

  String get _normalizedCode {
    return JoinCodeRules.normalize(_codeController.text);
  }

  bool get _canValidate {
    return JoinCodeRules.isValidFormat(_normalizedCode) && !_isValidating;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  void _handleCodeChanged(String value) {
    if (_validationResult == null && _validationError == null) {
      setState(() {});
      return;
    }

    setState(() {
      _validationResult = null;
      _validationError = null;
    });
  }

  Future<void> _validateCode() async {
    if (!_canValidate) {
      _showIncompleteCodeMessage();
      return;
    }

    FocusScope.of(context).unfocus();

    final String code = _normalizedCode;

    setState(() {
      _isValidating = true;
      _validationResult = null;
      _validationError = null;
    });

    try {
      final JoinCodeValidationResult result = await ref.read(
        joinByCodeValidationProvider(code).future,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _validationResult = result;
        _isValidating = false;
      });
    } on JoinCodeValidationException catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _validationError = error.message;
        _isValidating = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _validationError =
            'Unable to validate the code right now. Please try again.';
        _isValidating = false;
      });
    }
  }

  void _showIncompleteCodeMessage() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Enter a valid 6-character Jam3ete code.'),
        ),
      );

    _codeFocusNode.requestFocus();
  }

  void _openJam3eteDetails(JoinCodePreview preview) {
    final Uri destination = Uri(
      path: AppRoutes.associationDetails(preview.associationId),
      queryParameters: <String, String>{'joinCode': _normalizedCode},
    );

    context.push(destination.toString());
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final JoinCodeValidationResult? result = _validationResult;
    final JoinCodePreview? validPreview = result?.isValid == true
        ? result?.preview
        : null;

    return SafeArea(
      top: false,
      child: ListView(
        key: const Key('join_by_code_scroll_view'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: <Widget>[
          const _JoinCodeHero(),
          const SizedBox(height: 26),
          Text(
            'Private Jam3ete Code',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Enter the 6-character code shared with you by '
            'the Jam3ete owner.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('join_code_input'),
            controller: _codeController,
            focusNode: _codeFocusNode,
            enabled: !_isValidating,
            maxLength: JoinCodeRules.requiredLength,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.oneTimeCode],
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(JoinCodeRules.requiredLength),
              const _UpperCaseTextFormatter(),
            ],
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
              letterSpacing: 10,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '••••••',
              hintStyle: theme.textTheme.headlineMedium?.copyWith(
                color: colors.outlineVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 10,
              ),
              filled: true,
              fillColor: colors.surfaceContainerLowest,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 22,
              ),
              prefixIcon: Icon(Icons.key_rounded, color: colors.primary),
              suffixIcon: _codeController.text.isNotEmpty && !_isValidating
                  ? IconButton(
                      key: const Key('clear_join_code_button'),
                      tooltip: 'Clear code',
                      onPressed: () {
                        _codeController.clear();
                        _codeFocusNode.requestFocus();
                        _handleCodeChanged('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(17),
                borderSide: BorderSide(color: colors.primary, width: 2),
              ),
            ),
            onChanged: _handleCodeChanged,
            onSubmitted: (_) {
              if (_canValidate) {
                _validateCode();
              }
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 54,
            child: FilledButton(
              key: const Key('validate_join_code_button'),
              onPressed: _canValidate ? _validateCode : null,
              child: _isValidating
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: colors.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 11),
                        const Text('Validating Code...'),
                      ],
                    )
                  : const Text('Validate Code'),
            ),
          ),
          const SizedBox(height: 12),
          const _CodeRulesNotice(),
          if (_validationError != null) ...<Widget>[
            const SizedBox(height: 22),
            _ValidationFeedbackCard(
              key: const Key('join_code_api_error'),
              icon: Icons.cloud_off_outlined,
              title: 'Validation Unavailable',
              message: _validationError!,
              isError: true,
              actionLabel: 'Try Again',
              onAction: _validateCode,
            ),
          ],
          if (result != null && !result.isValid) ...<Widget>[
            const SizedBox(height: 22),
            _ValidationFeedbackCard(
              key: const Key('join_code_validation_feedback'),
              icon: _iconForStatus(result.status),
              title: result.status.label,
              message: result.message,
              isError: true,
              actionLabel: 'Edit Code',
              onAction: () {
                _codeFocusNode.requestFocus();
              },
            ),
          ],
          if (validPreview != null) ...<Widget>[
            const SizedBox(height: 26),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Jam3ete Preview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.verified_rounded,
                      size: 18,
                      color: Color(0xFF17652A),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Code verified',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF17652A),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            JoinCodePreviewCard(
              preview: validPreview,
              onViewDetails: () {
                _openJam3eteDetails(validPreview);
              },
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconForStatus(JoinCodeValidationStatus status) {
    return switch (status) {
      JoinCodeValidationStatus.valid => Icons.verified_outlined,
      JoinCodeValidationStatus.invalid => Icons.key_off_outlined,
      JoinCodeValidationStatus.expired => Icons.timer_off_outlined,
      JoinCodeValidationStatus.alreadyUsed => Icons.block_outlined,
      JoinCodeValidationStatus.unavailable => Icons.block_outlined,
    };
  }
}

class _JoinCodeHero extends StatelessWidget {
  const _JoinCodeHero();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.primary.withValues(alpha: 0.10),
            colors.primaryContainer.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.vpn_key_outlined,
              size: 33,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Join a Private Jam3ete',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Validate your code, review the group, and '
            'continue to the full Jam3ete details.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeRulesNotice extends StatelessWidget {
  const _CodeRulesNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          Icons.info_outline_rounded,
          size: 18,
          color: colors.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Codes contain 6 uppercase letters or numbers '
            'and are single-use.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _ValidationFeedbackCard extends StatelessWidget {
  const _ValidationFeedbackCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.isError,
    required this.actionLabel,
    required this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool isError;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final Color foreground = isError ? colors.error : colors.primary;

    final Color background = isError
        ? colors.errorContainer.withValues(alpha: 0.45)
        : colors.primary.withValues(alpha: 0.08);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: foreground.withValues(alpha: 0.20)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: foreground),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 40),
                  ),
                  child: Text(actionLabel),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  const _UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String upperCaseText = newValue.text.toUpperCase();

    return newValue.copyWith(
      text: upperCaseText,
      selection: TextSelection.collapsed(offset: upperCaseText.length),
      composing: TextRange.empty,
    );
  }
}
