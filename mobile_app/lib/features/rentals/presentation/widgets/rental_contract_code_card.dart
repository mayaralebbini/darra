import 'package:darra_app/features/rentals/domain/models/rental_contract_code_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RentalContractCodeCard extends StatefulWidget {
  const RentalContractCodeCard({
    required this.canSubmitContractCode,
    required this.submissionState,
    required this.onSubmit,
    required this.onInputChanged,
    super.key,
  });

  final bool canSubmitContractCode;
  final RentalContractCodeSubmissionState submissionState;
  final Future<void> Function(String code) onSubmit;
  final VoidCallback onInputChanged;

  @override
  State<RentalContractCodeCard> createState() => _RentalContractCodeCardState();
}

class _RentalContractCodeCardState extends State<RentalContractCodeCard> {
  final TextEditingController _codeController = TextEditingController();

  bool get _hasCode {
    return RentalContractCodeRules.isSubmittable(_codeController.text);
  }

  bool get _canSubmit {
    return widget.canSubmitContractCode &&
        _hasCode &&
        !widget.submissionState.isSubmitting;
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _handleChanged(String value) {
    setState(() {});

    if (!widget.submissionState.isIdle) {
      widget.onInputChanged();
    }
  }

  Future<void> _handleSubmit() async {
    if (!_canSubmit) {
      return;
    }

    FocusScope.of(context).unfocus();

    await widget.onSubmit(_codeController.text);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.key_outlined,
                  color: colors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'HAVE A CONTRACT CODE?',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Request access to a rental shared with you.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _codeController,
            enabled:
                widget.canSubmitContractCode &&
                !widget.submissionState.isSubmitting,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            inputFormatters: const <TextInputFormatter>[
              _UpperCaseTextFormatter(),
            ],
            onChanged: _handleChanged,
            onSubmitted: (_) {
              _handleSubmit();
            },
            decoration: InputDecoration(
              hintText: 'Enter Contract Code',
              prefixIcon: const Icon(Icons.confirmation_number_outlined),
              suffixIcon: _codeController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear code',
                      onPressed: widget.submissionState.isSubmitting
                          ? null
                          : () {
                              _codeController.clear();
                              _handleChanged('');
                            },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: colors.surfaceContainerLowest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Contract details stay private until the landlord verifies your account.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          if (!widget.canSubmitContractCode) ...<Widget>[
            const SizedBox(height: 12),
            _InlineMessage(
              icon: Icons.info_outline_rounded,
              message:
                  'Contract Code requests are currently unavailable for your account.',
              backgroundColor: colors.surfaceContainerHighest,
              foregroundColor: colors.onSurfaceVariant,
            ),
          ],
          if (widget.submissionState.hasSucceeded) ...<Widget>[
            const SizedBox(height: 12),
            _InlineMessage(
              icon: Icons.check_circle_outline_rounded,
              message:
                  widget.submissionState.feedbackMessage ??
                  'Your request was sent successfully.',
              backgroundColor: colors.primaryContainer.withValues(alpha: 0.16),
              foregroundColor: colors.primary,
            ),
          ],
          if (widget.submissionState.hasFailure) ...<Widget>[
            const SizedBox(height: 12),
            _InlineMessage(
              icon: Icons.error_outline_rounded,
              message:
                  widget.submissionState.feedbackMessage ??
                  'We could not send your request.',
              backgroundColor: colors.errorContainer,
              foregroundColor: colors.onErrorContainer,
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _canSubmit ? _handleSubmit : null,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: widget.submissionState.isSubmitting
                  ? const SizedBox(
                      width: 21,
                      height: 21,
                      child: CircularProgressIndicator(strokeWidth: 2.3),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'CONTINUE',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.arrow_forward_rounded, size: 19),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineMessage extends StatelessWidget {
  const _InlineMessage({
    required this.icon,
    required this.message,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String message;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: foregroundColor),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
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
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}
