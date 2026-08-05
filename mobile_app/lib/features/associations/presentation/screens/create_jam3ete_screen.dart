import 'package:darra_app/features/associations/domain/models/jam3ete_creation_models.dart';
import 'package:darra_app/features/associations/presentation/providers/jam3ete_creation_draft_provider.dart';
import 'package:darra_app/features/associations/presentation/widgets/contribution_summary_card.dart';
import 'package:darra_app/features/associations/presentation/widgets/jam3ete_type_selector.dart';
import 'package:darra_app/features/associations/presentation/widgets/share_count_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CreateJam3eteScreen extends ConsumerStatefulWidget {
  const CreateJam3eteScreen({super.key});

  @override
  ConsumerState<CreateJam3eteScreen> createState() =>
      _CreateJam3eteScreenState();
}

class _CreateJam3eteScreenState extends ConsumerState<CreateJam3eteScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _conditionsController;

  bool _showValidationErrors = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();

    final Jam3eteCreationDraft draft = ref.read(jam3eteCreationDraftProvider);

    _nameController = TextEditingController(text: draft.name);

    _amountController = TextEditingController(
      text: _amountText(draft.monthlyReceivingAmount),
    );

    _descriptionController = TextEditingController(text: draft.description);

    _conditionsController = TextEditingController(text: draft.conditions);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _conditionsController.dispose();
    super.dispose();
  }

  Future<void> _selectStartDate(Jam3eteCreationDraft draft) async {
    final DateTime now = DateTime.now();

    final DateTime firstDate = DateTime(now.year, now.month, now.day + 1);

    final DateTime initialDate =
        draft.startDate ?? DateTime(now.year, now.month + 1, now.day);

    final DateTime lastDate = DateTime(now.year + 5, 12, 31);

    final DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Select Jam3ete start date',
    );

    if (selectedDate == null || !mounted) {
      return;
    }

    ref.read(jam3eteCreationDraftProvider.notifier).setStartDate(selectedDate);

    setState(() {});
  }

  Future<bool> _confirmDiscardDraft() async {
    final bool? shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Discard creation draft?'),
          content: const Text('Your entered Jam3ete information will be lost.'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              key: const Key('confirm_discard_draft_button'),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Discard Draft'),
            ),
          ],
        );
      },
    );

    return shouldDiscard ?? false;
  }

  Future<void> _handleBackAttempt(bool didPop, Object? result) async {
    if (didPop) {
      return;
    }

    final Jam3eteCreationDraft draft = ref.read(jam3eteCreationDraftProvider);

    if (!draft.hasUserInput) {
      setState(() {
        _allowPop = true;
      });

      if (mounted) {
        context.pop();
      }

      return;
    }

    final bool shouldDiscard = await _confirmDiscardDraft();

    if (!shouldDiscard || !mounted) {
      return;
    }

    ref.read(jam3eteCreationDraftProvider.notifier).resetDraft();

    setState(() {
      _allowPop = true;
    });

    context.pop();
  }

  void _reviewJam3ete() {
    setState(() {
      _showValidationErrors = true;
    });

    final bool formIsValid = _formKey.currentState?.validate() ?? false;

    final Jam3eteCreationDraft draft = ref.read(jam3eteCreationDraftProvider);

    final bool draftIsValid = draft.isValid(currentDate: DateTime.now());

    if (!formIsValid || !draftIsValid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Review the highlighted fields before continuing.'),
          ),
        );

      return;
    }

    context.push('/associations/create/review');
  }

  @override
  Widget build(BuildContext context) {
    final Jam3eteCreationDraft draft = ref.watch(jam3eteCreationDraftProvider);

    final Jam3eteCreationDraftNotifier draftNotifier = ref.read(
      jam3eteCreationDraftProvider.notifier,
    );

    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return PopScope(
      canPop: _allowPop || !draft.hasUserInput,
      onPopInvokedWithResult: _handleBackAttempt,
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          autovalidateMode: _showValidationErrors
              ? AutovalidateMode.always
              : AutovalidateMode.onUserInteraction,
          child: ListView(
            key: const Key('create_jam3ete_scroll_view'),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
            children: <Widget>[
              const _CreateJam3eteHero(),
              const SizedBox(height: 26),

              _FormSection(
                title: 'Basic Information',
                description:
                    'Choose a clear name and decide how members can discover this Jam3ete.',
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      key: const Key('jam3ete_name_input'),
                      controller: _nameController,
                      maxLength: Jam3eteCreationDraft.maximumNameLength,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Jam3ete Name',
                        hintText: 'Example: Future Builders',
                        prefixIcon: Icon(Icons.groups_2_outlined),
                      ),
                      validator: (String? value) {
                        return draft.copyWith(name: value ?? '').nameError;
                      },
                      onChanged: draftNotifier.setName,
                    ),
                    const SizedBox(height: 18),
                    Jam3eteTypeSelector(
                      selectedType: draft.type,
                      onChanged: draftNotifier.setType,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _FormSection(
                title: 'Financial Configuration',
                description:
                    'Set the amount received each month and the total number of shares.',
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      key: const Key('monthly_receiving_amount_input'),
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: const <TextInputFormatter>[
                        _MoneyInputFormatter(),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Monthly Receiving Amount',
                        hintText: 'Enter amount',
                        prefixIcon: Icon(Icons.payments_outlined),
                        suffixText: 'JOD',
                      ),
                      validator: (String? value) {
                        final double? amount = _parseAmount(value ?? '');

                        return draft
                            .copyWith(monthlyReceivingAmount: amount)
                            .monthlyReceivingAmountError;
                      },
                      onChanged:
                          draftNotifier.setMonthlyReceivingAmountFromText,
                    ),
                    const SizedBox(height: 18),
                    ShareCountSelector(
                      totalShares: draft.totalShares,
                      onIncrement: draftNotifier.incrementShares,
                      onDecrement: draftNotifier.decrementShares,
                    ),
                    const SizedBox(height: 20),
                    ContributionSummaryCard(
                      monthlyReceivingAmount: draft.monthlyReceivingAmount,
                      totalShares: draft.totalShares,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _FormSection(
                title: 'Schedule Configuration',
                description:
                    'Choose the planned start date and the owner receiving turn.',
                child: Column(
                  children: <Widget>[
                    FormField<DateTime>(
                      key: ValueKey<String>('start-date-${draft.startDate}'),
                      initialValue: draft.startDate,
                      validator: (_) {
                        return draft.startDateError(
                          currentDate: DateTime.now(),
                        );
                      },
                      builder: (FormFieldState<DateTime> field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            InkWell(
                              key: const Key('select_start_date_button'),
                              onTap: () async {
                                await _selectStartDate(draft);

                                final DateTime? selected = ref
                                    .read(jam3eteCreationDraftProvider)
                                    .startDate;

                                field.didChange(selected);
                              },
                              borderRadius: BorderRadius.circular(13),
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Start Date',
                                  prefixIcon: const Icon(
                                    Icons.calendar_month_outlined,
                                  ),
                                  suffixIcon: draft.startDate == null
                                      ? const Icon(
                                          Icons.arrow_drop_down_rounded,
                                        )
                                      : IconButton(
                                          key: const Key(
                                            'clear_start_date_button',
                                          ),
                                          tooltip: 'Clear start date',
                                          onPressed: () {
                                            draftNotifier.clearStartDate();

                                            field.didChange(null);
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        ),
                                  errorText: _showValidationErrors
                                      ? field.errorText
                                      : null,
                                ),
                                child: Text(
                                  draft.startDate == null
                                      ? 'Select a future date'
                                      : _formatDate(draft.startDate!),
                                  key: const Key('selected_start_date_value'),
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: draft.startDate == null
                                        ? colors.onSurfaceVariant
                                        : colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<int>(
                      key: ValueKey<String>(
                        'owner-turn-${draft.totalShares}-${draft.ownerReceivingTurn}',
                      ),
                      initialValue: draft.ownerReceivingTurn,
                      decoration: const InputDecoration(
                        labelText: 'Owner Receiving Turn',
                        prefixIcon: Icon(Icons.event_repeat_outlined),
                      ),
                      items: List<DropdownMenuItem<int>>.generate(
                        draft.totalShares,
                        (int index) {
                          final int turn = index + 1;

                          return DropdownMenuItem<int>(
                            value: turn,
                            child: Text('Turn $turn'),
                          );
                        },
                      ),
                      validator: (int? value) {
                        if (value == null ||
                            value < 1 ||
                            value > draft.totalShares) {
                          return 'Select an available owner receiving turn.';
                        }

                        return null;
                      },
                      onChanged: (int? value) {
                        if (value != null) {
                          draftNotifier.setOwnerReceivingTurn(value);
                        }
                      },
                    ),
                    const SizedBox(height: 9),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.info_outline_rounded,
                          size: 17,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'This turn belongs to the owner. '
                            'Other members do not select their receiving turns.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _FormSection(
                title: 'Description and Conditions',
                description:
                    'Explain the purpose separately from the membership rules.',
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      key: const Key('jam3ete_description_input'),
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: Jam3eteCreationDraft.maximumDescriptionLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the purpose of this Jam3ete.',
                        alignLabelWithHint: true,
                      ),
                      validator: (String? value) {
                        return draft
                            .copyWith(description: value ?? '')
                            .descriptionError;
                      },
                      onChanged: draftNotifier.setDescription,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('jam3ete_conditions_input'),
                      controller: _conditionsController,
                      minLines: 4,
                      maxLines: 7,
                      maxLength: Jam3eteCreationDraft.maximumConditionsLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Conditions',
                        hintText: 'Enter the membership and commitment rules.',
                        alignLabelWithHint: true,
                      ),
                      validator: (String? value) {
                        return draft
                            .copyWith(conditions: value ?? '')
                            .conditionsError;
                      },
                      onChanged: draftNotifier.setConditions,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.science_outlined,
                      size: 21,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Training mode: all financial activity '
                        'and future deductions are simulated.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  key: const Key('review_jam3ete_button'),
                  onPressed: _reviewJam3ete,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Review Jam3ete'),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                'Nothing will be created until you confirm '
                'the information on the review screen.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _amountText(double? amount) {
    if (amount == null) {
      return '';
    }

    if (amount == amount.roundToDouble()) {
      return amount.toStringAsFixed(0);
    }

    return amount.toStringAsFixed(2);
  }

  static double? _parseAmount(String value) {
    final String normalized = value.trim().replaceAll(',', '');

    if (normalized.isEmpty) {
      return null;
    }

    return double.tryParse(normalized);
  }

  static String _formatDate(DateTime date) {
    const List<String> months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _CreateJam3eteHero extends StatelessWidget {
  const _CreateJam3eteHero();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 21),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.primary.withValues(alpha: 0.11),
            colors.primaryContainer.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.group_add_outlined,
              size: 29,
              color: colors.primary,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'NEW JAM3ETE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Build your Jam3ete',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Configure the group now and review everything '
                  'before creation.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _MoneyInputFormatter extends TextInputFormatter {
  const _MoneyInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text;

    if (text.isEmpty) {
      return newValue;
    }

    final bool isValid = RegExp(r'^\d{0,7}([.]\d{0,2})?$').hasMatch(text);

    if (!isValid) {
      return oldValue;
    }

    return newValue;
  }
}
