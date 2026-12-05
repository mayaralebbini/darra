import 'package:darra_app/features/rentals/presentation/widgets/rental_contract_attachments_widgets.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:darra_app/core/localization/l10n.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_draft.dart';
import 'package:darra_app/features/rentals/domain/models/rental_contract_edit_models.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_draft_provider.dart';
import 'package:darra_app/features/rentals/presentation/providers/rental_contract_edit_provider.dart';
import 'package:darra_app/features/rentals/presentation/widgets/rental_category_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:darra_app/core/router/app_routes.dart';

class RentalContractFormScreen extends ConsumerStatefulWidget {
  const RentalContractFormScreen({this.contractId, super.key});

  /// Null = RNT-02 Create Mode.
  ///
  /// Non-null = RNT-02 Edit Mode and the latest editable revision
  /// must first be loaded from the backend.
  final String? contractId;

  bool get isEditMode => contractId != null && contractId!.trim().isNotEmpty;

  @override
  ConsumerState<RentalContractFormScreen> createState() =>
      _RentalContractFormScreenState();
}

class _RentalContractFormScreenState
    extends ConsumerState<RentalContractFormScreen> {
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _contractNameController = TextEditingController();
  final TextEditingController _monthlyRentController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _termsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final TextEditingController _propertyNameController = TextEditingController();
  final TextEditingController _cityAreaController = TextEditingController();
  final TextEditingController _detailedAddressController =
      TextEditingController();
  final TextEditingController _buildingNumberController =
      TextEditingController();
  final TextEditingController _floorNumberController = TextEditingController();
  final TextEditingController _unitNumberController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _propertyDescriptionController =
      TextEditingController();

  final TextEditingController _upfrontAmountController =
      TextEditingController();

  final TextEditingController _securityDepositController =
      TextEditingController();

  /// Text controllers of category attribute fields, created on demand.
  final Map<String, TextEditingController> _attributeControllers =
      <String, TextEditingController>{};

  String? _controllerFlowKey;
  bool _allowPop = false;

  static const List<String> _baseGovernorates = <String>[
    'Amman',
    'Balqa',
    'Zarqa',
    'Madaba',
    'Irbid',
    'Mafraq',
    'Jerash',
    'Ajloun',
    'Karak',
    'Tafilah',
    'Ma\'an',
    'Aqaba',
  ];

  @override
  void initState() {
    super.initState();

    if (!widget.isEditMode) {
      _scheduleCreateDraftInitialization();
    }
  }

  @override
  void didUpdateWidget(covariant RentalContractFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.contractId == widget.contractId) {
      return;
    }

    _controllerFlowKey = null;
    _allowPop = false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final RentalContractDraftNotifier notifier = ref.read(
        rentalContractDraftProvider.notifier,
      );

      if (widget.isEditMode) {
        notifier.clear();
        _clearControllers();
        return;
      }

      notifier.ensureCreateDraft();
    });
  }

  void _scheduleCreateDraftInitialization() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.isEditMode) {
        return;
      }

      ref.read(rentalContractDraftProvider.notifier).ensureCreateDraft();
      ref
          .read(rentalContractAttachmentsDraftProvider.notifier)
          .ensureCreateSession();
    });
  }

  void _ensureEditAttachments(RentalContractEditData data) {
    ref
        .read(rentalContractAttachmentsDraftProvider.notifier)
        .ensureEditSession(
          data.contractId,
          revisionPages: data.attachments,
          stagedPages: data.stagedAttachments,
        );
  }

  @override
  void dispose() {
    _scrollController.dispose();

    _contractNameController.dispose();
    _monthlyRentController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _notesController.dispose();

    _propertyNameController.dispose();
    _cityAreaController.dispose();
    _detailedAddressController.dispose();
    _buildingNumberController.dispose();
    _floorNumberController.dispose();
    _unitNumberController.dispose();
    _areaController.dispose();
    _propertyDescriptionController.dispose();

    _upfrontAmountController.dispose();
    _securityDepositController.dispose();
    _disposeAttributeControllers();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isEditMode) {
      return _buildEditMode(context);
    }

    return _buildCreateMode(context);
  }

  Widget _buildCreateMode(BuildContext context) {
    final RentalContractDraftState draftState = ref.watch(
      rentalContractDraftProvider,
    );

    final RentalContractDraft? draft = draftState.draft;

    if (draft == null || !draft.isCreateMode) {
      return const Center(
        key: Key('rental_contract_create_initializing'),
        child: CircularProgressIndicator(),
      );
    }

    _ensureControllersForDraft(draft);

    return _buildFormFlow(context, draftState: draftState, draft: draft);
  }

  Widget _buildEditMode(BuildContext context) {
    final String contractId = widget.contractId!.trim();

    final AsyncValue<RentalContractEditData> editState = ref.watch(
      rentalContractEditProvider(contractId),
    );

    return editState.when(
      loading: () => const _RentalEditLoadingView(),
      error: (Object error, StackTrace stackTrace) {
        return _RentalEditErrorView(
          error: error,
          onRetry: () {
            ref.invalidate(rentalContractEditProvider(contractId));
          },
          onBack: _leaveWithoutDraft,
        );
      },
      data: (RentalContractEditData data) {
        final RentalContractDraftState draftState = ref.watch(
          rentalContractDraftProvider,
        );

        final RentalContractDraft? draft = draftState.draft;

        final bool correctDraft =
            draft != null &&
            draft.isEditMode &&
            draft.contractId == data.contractId &&
            draft.revisionNumber == data.revisionNumber;

        if (!correctDraft) {
          _initializeEditDraft(data);

          return const _RentalEditLoadingView();
        }

        _ensureControllersForDraft(draft);

        return _buildFormFlow(context, draftState: draftState, draft: draft);
      },
    );
  }

  void _initializeEditDraft(RentalContractEditData data) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      final RentalContractDraftState currentState = ref.read(
        rentalContractDraftProvider,
      );

      final RentalContractDraft? current = currentState.draft;

      final bool sameAuthoritativeRevision =
          current != null &&
          current.isEditMode &&
          current.contractId == data.contractId &&
          current.revisionNumber == data.revisionNumber;

      if (sameAuthoritativeRevision) {
        _ensureControllersForDraft(current);
        _ensureEditAttachments(data);
        return;
      }

      final RentalContractDraft draft = data.toDraft();

      ref.read(rentalContractDraftProvider.notifier).loadEditDraft(draft);
      _ensureEditAttachments(data);

      _populateControllers(draft, flowKey: _flowKeyForDraft(draft));
    });
  }

  Widget _buildFormFlow(
    BuildContext context, {
    required RentalContractDraftState draftState,
    required RentalContractDraft draft,
  }) {
    final bool canPop = _allowPop || !draftState.hasUnsavedChanges;

    final RentalContractDraftValidation? visibleValidation =
        draftState.validationRequested ? draftState.validation : null;

    return PopScope<Object?>(
      canPop: canPop,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop || _allowPop) {
          return;
        }

        await _handleBackWithUnsavedChanges();
      },
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              key: const Key('rental_contract_form_scroll'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _RentalContractFormHero(
                    isEditMode: draft.isEditMode,
                    displayId: draft.displayId,
                  ),
                  if (draft.isEditMode &&
                      draft.latestTenantReturn != null) ...<Widget>[
                    const SizedBox(height: 20),
                    _TenantReturnNotesCard(context: draft.latestTenantReturn!),
                  ],
                  if (draftState.validationRequested &&
                      (draftState.validation?.hasErrors ?? false)) ...<Widget>[
                    const SizedBox(height: 20),
                    const _ValidationSummaryCard(),
                  ],
                  const SizedBox(height: 26),
                  _CategoryRow(
                    category: draft.category,
                    onChange: draft.isCreateMode
                        ? () => _changeCategory(draft)
                        : null,
                  ),
                  const SizedBox(height: 26),
                  _buildContractInformation(context, draft, visibleValidation),
                  const SizedBox(height: 28),
                  _buildPropertyInformation(context, draft, visibleValidation),
                  const SizedBox(height: 28),
                  _buildPropertyDetails(context, draft, visibleValidation),
                  if (draft.category == RentalCategory.vehicle ||
                      draft.category == RentalCategory.machinery) ...<Widget>[
                    const SizedBox(height: 28),
                    _buildRentalTerms(context, draft, visibleValidation),
                  ],
                  const SizedBox(height: 28),
                  _buildPaymentConfiguration(context, draft, visibleValidation),
                  const SizedBox(height: 28),
                  _PaymentPreviewCard(
                    preview: draft.paymentPreview,
                    hasRemainder: draft.hasUpfrontRemainder,
                  ),
                  const SizedBox(height: 28),
                  _FormSection(
                    icon: Icons.photo_library_outlined,
                    title: context.l10n.contractAttachmentsTitle,
                    child: RentalContractAttachmentsEditor(
                      contractId: draft.isEditMode ? draft.contractId : null,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const _RentalTrainingNotice(),
                ],
              ),
            ),
          ),
          _ReviewContractFooter(
            isEditMode: draft.isEditMode,
            onPressed: _reviewContract,
          ),
        ],
      ),
    );
  }

  Widget _buildContractInformation(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
  ) {
    return _FormSection(
      icon: Icons.description_outlined,
      title: context.l10n.contractInformation,
      child: Column(
        children: <Widget>[
          TextFormField(
            key: const Key('rental_contract_name_input'),
            controller: _contractNameController,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.contractNameLabel,
              hint: context.l10n.contractNameHint,
              errorText: validation?.errorFor(
                RentalContractDraftField.contractName,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateContractName(value);
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _RentalDateField(
                  key: const Key('rental_start_date_input'),
                  label: context.l10n.startDate,
                  value: draft.startDate,
                  errorText: validation?.errorFor(
                    RentalContractDraftField.startDate,
                  ),
                  onTap: () => _pickStartDate(draft),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RentalDateField(
                  key: const Key('rental_end_date_input'),
                  label: context.l10n.endDate,
                  value: draft.endDate,
                  errorText: validation?.errorFor(
                    RentalContractDraftField.endDate,
                  ),
                  onTap: () => _pickEndDate(draft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (draft.allowsPricingUnitChoice) ...<Widget>[
            _FieldLabel(label: context.l10n.pricingUnitLabel),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<RentalPricingUnit>(
                key: const Key('rental_pricing_unit_selector'),
                showSelectedIcon: false,
                segments: draft.allowedPricingUnits
                    .map(
                      (RentalPricingUnit unit) =>
                          ButtonSegment<RentalPricingUnit>(
                            value: unit,
                            label: Text(
                              unit.label,
                              key: Key('rental_pricing_unit_${unit.apiValue}'),
                            ),
                          ),
                    )
                    .toList(growable: false),
                selected: <RentalPricingUnit>{draft.pricingUnit},
                onSelectionChanged: (Set<RentalPricingUnit> selection) {
                  ref
                      .read(rentalContractDraftProvider.notifier)
                      .updatePricingUnit(selection.first);
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            key: const Key('rental_monthly_rent_input'),
            controller: _monthlyRentController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: draft.pricingUnit.priceLabel,
              hint: '0.00',
              suffixText: L10n.current.currencyJod,
              errorText: validation?.errorFor(
                RentalContractDraftField.monthlyRent,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateMonthlyRent(_parsePositiveDouble(value));
            },
          ),
          const SizedBox(height: 18),
          _FieldLabel(
            label: context.l10n.paymentFrequency,
            errorText: validation?.errorFor(
              RentalContractDraftField.paymentFrequency,
            ),
          ),
          const SizedBox(height: 8),
          if (draft.isMonthly)
            _PaymentFrequencySelector(
              options: draft.allowedPaymentFrequencies
                  .map(
                    (RentalPaymentFrequency frequency) => _BillingOption(
                      key: Key('rental_payment_frequency_${frequency.months}'),
                      value: frequency.months,
                      unitLabel: frequency.months == 1
                          ? context.l10n.selectorUnitMonth
                          : context.l10n.selectorUnitMonths,
                    ),
                  )
                  .toList(growable: false),
              value: draft.paymentFrequency?.months,
              onChanged: (int months) {
                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updatePaymentFrequency(
                      RentalPaymentFrequency.fromMonths(months),
                    );
              },
            )
          else if (draft.requiresShortTermBilling)
            _PaymentFrequencySelector(
              options:
                  RentalPricingRules.billingOptions(
                        draft.category,
                        draft.pricingUnit,
                      )
                      .map(
                        (int units) => _BillingOption(
                          key: Key(
                            'rental_billing_${draft.pricingUnit.apiValue}_$units',
                          ),
                          value: units,
                          unitLabel: draft.pricingUnit == RentalPricingUnit.day
                              ? context.l10n.selectorUnitDays
                              : units == 1
                              ? context.l10n.selectorUnitWeek
                              : context.l10n.selectorUnitWeeks,
                        ),
                      )
                      .toList(growable: false),
              value: draft.billingEveryUnits,
              onChanged: (int units) {
                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateBillingEveryUnits(units);
              },
            )
          else
            Text(
              context.l10n.singlePaymentNotice,
              key: const Key('rental_single_payment_notice'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_security_deposit_input'),
            controller: _securityDepositController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.securityDeposit,
              hint: '0.00',
              suffixText: L10n.current.currencyJod,
              helperText: context.l10n.securityDepositHint,
              errorText: validation?.errorFor(
                RentalContractDraftField.securityDepositAmount,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateSecurityDepositAmount(_parsePositiveDouble(value));
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_contract_description_input'),
            controller: _descriptionController,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.contractDescription,
              hint: context.l10n.contractDescriptionHint,
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateDescription(value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_contract_terms_input'),
            controller: _termsController,
            minLines: 3,
            maxLines: 5,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.terms,
              hint: context.l10n.termsHint,
            ),
            onChanged: (String value) {
              ref.read(rentalContractDraftProvider.notifier).updateTerms(value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_contract_notes_input'),
            controller: _notesController,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.landlordNotes,
              hint: context.l10n.landlordNotesHint,
            ),
            onChanged: (String value) {
              ref.read(rentalContractDraftProvider.notifier).updateNotes(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyInformation(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
  ) {
    final List<String> governorates = _governorateOptions(draft.governorate);

    final RentalCategory category = draft.category;

    return _FormSection(
      icon: Icons.location_on_outlined,
      title: rentalAssetInformationTitle(category),
      child: Column(
        children: <Widget>[
          TextFormField(
            key: const Key('rental_property_name_input'),
            controller: _propertyNameController,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: switch (category) {
                RentalCategory.vehicle => context.l10n.vehicleName,
                RentalCategory.machinery => context.l10n.equipmentName,
                _ => context.l10n.propertyName,
              },
              hint: switch (category) {
                RentalCategory.vehicle => context.l10n.vehicleNameHint,
                RentalCategory.machinery => context.l10n.equipmentNameHint,
                _ => context.l10n.propertyNameHint,
              },
              errorText: validation?.errorFor(
                RentalContractDraftField.propertyName,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updatePropertyName(value);
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<RentalAssetSubtype>(
            key: ValueKey<String>(
              'rental_property_type_input_${category.name}',
            ),
            initialValue:
                RentalCategoryRegistry.subtypes(
                  category,
                ).contains(draft.subtype)
                ? draft.subtype
                : null,
            isExpanded: true,
            decoration: _fieldDecoration(
              context,
              label: category == RentalCategory.residential
                  ? context.l10n.propertyType
                  : context.l10n.assetType,
              errorText: validation?.errorFor(
                RentalContractDraftField.propertyType,
              ),
            ),
            items: RentalCategoryRegistry.subtypes(category)
                .map(
                  (RentalAssetSubtype subtype) =>
                      DropdownMenuItem<RentalAssetSubtype>(
                        value: subtype,
                        child: Text(subtype.label),
                      ),
                )
                .toList(),
            onChanged: (RentalAssetSubtype? value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateSubtype(value);
              _syncAttributeControllers();
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            key: const Key('rental_governorate_input'),
            initialValue: draft.governorate.trim().isEmpty
                ? null
                : draft.governorate,
            isExpanded: true,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.governorate,
              errorText: validation?.errorFor(
                RentalContractDraftField.governorate,
              ),
            ),
            items: governorates
                .map(
                  (String governorate) => DropdownMenuItem<String>(
                    value: governorate,
                    child: Text(localizedGovernorate(governorate)),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateGovernorate(value ?? '');
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_city_area_input'),
            controller: _cityAreaController,
            textInputAction: TextInputAction.next,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.cityArea,
              hint: context.l10n.cityAreaHint,
              errorText: validation?.errorFor(
                RentalContractDraftField.cityArea,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateCityArea(value);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('rental_detailed_address_input'),
            controller: _detailedAddressController,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context,
              label: rentalAddressLabel(category),
              hint: context.l10n.detailedAddressHint,
              errorText: validation?.errorFor(
                RentalContractDraftField.detailedAddress,
              ),
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateDetailedAddress(value);
            },
          ),
          if (RentalCategoryRegistry.usesBuildingAddress(category)) ...<Widget>[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    key: const Key('rental_building_number_input'),
                    controller: _buildingNumberController,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      context,
                      label: context.l10n.building,
                      hint: context.l10n.numberHint,
                    ),
                    onChanged: (String value) {
                      ref
                          .read(rentalContractDraftProvider.notifier)
                          .updateBuildingNumber(value);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const Key('rental_floor_number_input'),
                    controller: _floorNumberController,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      context,
                      label: context.l10n.floor,
                      hint: context.l10n.floor,
                    ),
                    onChanged: (String value) {
                      ref
                          .read(rentalContractDraftProvider.notifier)
                          .updateFloorNumber(value);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    key: const Key('rental_unit_number_input'),
                    controller: _unitNumberController,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                      context,
                      label: context.l10n.unit,
                      hint: context.l10n.unit,
                    ),
                    onChanged: (String value) {
                      ref
                          .read(rentalContractDraftProvider.notifier)
                          .updateUnitNumber(value);
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPropertyDetails(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
  ) {
    final RentalCategory category = draft.category;
    final bool layout = RentalCategoryRegistry.usesResidentialLayout(category);

    return _FormSection(
      icon: rentalCategoryIcon(category),
      title: rentalAssetDetailsTitle(category),
      child: Column(
        children: <Widget>[
          if (layout) ...<Widget>[
            _CounterField(
              key: const Key('rental_rooms_counter'),
              title: context.l10n.rooms,
              subtitle: context.l10n.totalRoomCount,
              value: draft.rooms,
              errorText: validation?.errorFor(RentalContractDraftField.rooms),
              onDecrease: () {
                final int current = draft.rooms ?? 0;

                if (current <= 1) {
                  return;
                }

                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateRooms(current - 1);
              },
              onIncrease: () {
                final int current = draft.rooms ?? 0;

                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateRooms(current + 1);
              },
            ),
            const Divider(height: 28),
            _CounterField(
              key: const Key('rental_bathrooms_counter'),
              title: context.l10n.bathrooms,
              subtitle: context.l10n.totalBathroomCount,
              value: draft.bathrooms,
              errorText: validation?.errorFor(
                RentalContractDraftField.bathrooms,
              ),
              onDecrease: () {
                final int current = draft.bathrooms ?? 0;

                if (current <= 1) {
                  return;
                }

                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateBathrooms(current - 1);
              },
              onIncrease: () {
                final int current = draft.bathrooms ?? 0;

                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateBathrooms(current + 1);
              },
            ),
            const Divider(height: 28),
            _BooleanSettingRow(
              key: const Key('rental_furnished_toggle'),
              title: context.l10n.furnished,
              subtitle: draft.furnished
                  ? context.l10n.propertyFurnished
                  : context.l10n.propertyUnfurnished,
              value: draft.furnished,
              onChanged: (bool value) {
                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateFurnished(value);
              },
            ),
            const SizedBox(height: 18),
          ],
          if (RentalCategoryRegistry.usesArea(category)) ...<Widget>[
            TextFormField(
              key: const Key('rental_property_area_input'),
              controller: _areaController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              decoration: _fieldDecoration(
                context,
                label: context.l10n.approximateArea,
                hint: '120',
                suffixText: context.l10n.squareMeterUnit,
                errorText: validation?.errorFor(
                  RentalContractDraftField.approximateAreaSqM,
                ),
              ),
              onChanged: (String value) {
                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateApproximateAreaSqM(_parsePositiveDouble(value));
              },
            ),
            const SizedBox(height: 16),
          ],
          ..._buildAttributeFields(
            context,
            draft,
            validation,
            RentalAttributeSection.details,
          ),
          TextFormField(
            key: const Key('rental_property_description_input'),
            controller: _propertyDescriptionController,
            minLines: 2,
            maxLines: 4,
            decoration: _fieldDecoration(
              context,
              label: context.l10n.propertyDescription,
              hint: context.l10n.propertyDescriptionHint,
            ),
            onChanged: (String value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updatePropertyDescription(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRentalTerms(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
  ) {
    final List<Widget> fields = _buildAttributeFields(
      context,
      draft,
      validation,
      RentalAttributeSection.terms,
    );

    return _FormSection(
      icon: Icons.rule_outlined,
      title: context.l10n.rentalTerms,
      child: Column(
        key: const Key('rental_terms_section'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: fields.isEmpty
            ? <Widget>[const SizedBox.shrink()]
            : fields.sublist(0, fields.length - 1),
      ),
    );
  }

  /// Category attribute fields of [section], built from the same counters,
  /// switches, text fields and dropdowns used elsewhere on RNT-02. Each
  /// field is followed by a 16px spacer.
  List<Widget> _buildAttributeFields(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
    RentalAttributeSection section,
  ) {
    final List<RentalAttributeField> fields =
        RentalCategoryRegistry.visibleFields(
          draft.category,
          draft.subtype,
          section,
          draft.attributes,
        );

    final List<Widget> widgets = <Widget>[];

    for (final RentalAttributeField field in fields) {
      widgets
        ..add(_buildAttributeField(context, draft, validation, field))
        ..add(const SizedBox(height: 16));
    }

    return widgets;
  }

  Widget _buildAttributeField(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
    RentalAttributeField field,
  ) {
    final String label = rentalAttributeLabel(field.key);
    final String? errorText = validation?.attributeErrorFor(field.key);
    final Object? value = draft.attributes[field.key];
    final RentalContractDraftNotifier notifier = ref.read(
      rentalContractDraftProvider.notifier,
    );

    void update(Object? next) {
      notifier.updateAttribute(field.key, next);
      _syncAttributeControllers(exceptKey: field.key);
    }

    switch (field.type) {
      case RentalAttributeType.boolean:
        final bool checked = value == true;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _BooleanSettingRow(
              key: Key('rental_attribute_${field.key}'),
              title: label,
              subtitle: checked ? context.l10n.yes : context.l10n.no,
              value: checked,
              onChanged: update,
            ),
            if (errorText != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                errorText,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
          ],
        );

      case RentalAttributeType.choice:
        return DropdownButtonFormField<String>(
          key: Key('rental_attribute_${field.key}'),
          initialValue: field.options.contains(value) ? value as String : null,
          isExpanded: true,
          decoration: _fieldDecoration(
            context,
            label: label,
            hint: context.l10n.selectOption,
            errorText: errorText,
          ),
          items: field.options
              .map(
                (String option) => DropdownMenuItem<String>(
                  value: option,
                  child: Text(rentalAttributeOptionLabel(option)),
                ),
              )
              .toList(),
          onChanged: update,
        );

      case RentalAttributeType.integer:
      case RentalAttributeType.decimal:
      case RentalAttributeType.text:
        final bool numeric = field.type != RentalAttributeType.text;

        return TextFormField(
          key: Key('rental_attribute_${field.key}'),
          controller: _attributeController(field.key, draft),
          keyboardType: !numeric
              ? TextInputType.text
              : TextInputType.numberWithOptions(
                  decimal: field.type == RentalAttributeType.decimal,
                ),
          maxLines: field.maxLength != null && field.maxLength! > 100 ? 3 : 1,
          minLines: 1,
          textInputAction: TextInputAction.next,
          decoration: _fieldDecoration(
            context,
            label: label,
            hint: field.required ? null : context.l10n.optionalField,
            suffixText: field.isMoney ? L10n.current.currencyJod : null,
            errorText: errorText,
          ),
          onChanged: (String text) {
            final String trimmed = text.trim();

            if (trimmed.isEmpty) {
              update(null);
              return;
            }

            update(switch (field.type) {
              RentalAttributeType.integer => int.tryParse(trimmed),
              RentalAttributeType.decimal => double.tryParse(trimmed),
              _ => text,
            });
          },
        );
    }
  }

  Widget _buildPaymentConfiguration(
    BuildContext context,
    RentalContractDraft draft,
    RentalContractDraftValidation? validation,
  ) {
    return _FormSection(
      icon: Icons.payments_outlined,
      title: context.l10n.paymentConfiguration,
      child: Column(
        children: <Widget>[
          _BooleanSettingRow(
            key: const Key('rental_upfront_toggle'),
            title: context.l10n.upfrontPayment,
            subtitle: context.l10n.upfrontReceivedQuestion,
            value: draft.upfrontReceived,
            onChanged: (bool value) {
              ref
                  .read(rentalContractDraftProvider.notifier)
                  .updateUpfrontReceived(value);

              if (!value) {
                _upfrontAmountController.clear();
              }
            },
          ),
          if (draft.upfrontReceived) ...<Widget>[
            const SizedBox(height: 18),
            TextFormField(
              key: const Key('rental_upfront_amount_input'),
              controller: _upfrontAmountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _fieldDecoration(
                context,
                label: context.l10n.upfrontAmount,
                hint: '0.00',
                suffixText: L10n.current.currencyJod,
                errorText: validation?.errorFor(
                  RentalContractDraftField.upfrontAmount,
                ),
              ),
              onChanged: (String value) {
                ref
                    .read(rentalContractDraftProvider.notifier)
                    .updateUpfrontAmount(_parsePositiveDouble(value));
              },
            ),
            const SizedBox(height: 12),
            _UpfrontCoverageMessage(draft: draft),
          ],
        ],
      ),
    );
  }

  Future<void> _pickStartDate(RentalContractDraft draft) async {
    final DateTime now = DateTime.now();

    final DateTime? result = await showDatePicker(
      context: context,
      initialDate: draft.startDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (result == null || !mounted) {
      return;
    }

    ref.read(rentalContractDraftProvider.notifier).updateStartDate(result);
  }

  Future<void> _pickEndDate(RentalContractDraft draft) async {
    final DateTime now = DateTime.now();

    final DateTime initialDate =
        draft.endDate ??
        draft.startDate?.add(const Duration(days: 365)) ??
        now.add(const Duration(days: 365));

    final DateTime? result = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (result == null || !mounted) {
      return;
    }

    ref.read(rentalContractDraftProvider.notifier).updateEndDate(result);
  }

  Future<void> _reviewContract() async {
    FocusScope.of(context).unfocus();

    final RentalContractDraftNotifier notifier = ref.read(
      rentalContractDraftProvider.notifier,
    );

    final RentalContractDraftValidation validation = notifier
        .requestReviewValidation();

    if (!validation.isValid) {
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.reviewHighlightedFields)),
        );

      return;
    }

    final RentalContractDraft? draft = ref
        .read(rentalContractDraftProvider)
        .draft;

    if (draft == null) {
      return;
    }

    final String reviewRoute;

    if (draft.isCreateMode) {
      reviewRoute = AppRoutes.rentalsCreateReview;
    } else {
      reviewRoute = AppRoutes.rentalEditReview(draft.contractId!);
    }

    await context.push(reviewRoute);
  }

  Future<void> _handleBackWithUnsavedChanges() async {
    final bool discard =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text(context.l10n.discardChangesQuestion),
              content: Text(context.l10n.discardContractChangesMessage),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: Text(context.l10n.keepEditing),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(context.l10n.discard),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!discard || !mounted) {
      return;
    }

    ref.read(rentalContractDraftProvider.notifier).discardUnsavedChanges();

    setState(() {
      _allowPop = true;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _leaveWithoutDraft();
    });
  }

  void _leaveWithoutDraft() {
    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go('/rentals');
  }

  void _ensureControllersForDraft(RentalContractDraft draft) {
    final String flowKey = _flowKeyForDraft(draft);

    if (_controllerFlowKey == flowKey) {
      return;
    }

    _populateControllers(draft, flowKey: flowKey);
  }

  String _flowKeyForDraft(RentalContractDraft draft) {
    if (draft.isCreateMode) {
      return 'create';
    }

    return 'edit:${draft.contractId}:${draft.revisionNumber}';
  }

  void _populateControllers(
    RentalContractDraft draft, {
    required String flowKey,
  }) {
    _contractNameController.text = draft.contractName;
    _monthlyRentController.text = _formatEditableNumber(draft.monthlyRent);
    _descriptionController.text = draft.description;
    _termsController.text = draft.terms;
    _notesController.text = draft.notes;

    _propertyNameController.text = draft.propertyName;
    _cityAreaController.text = draft.cityArea;
    _detailedAddressController.text = draft.detailedAddress;
    _buildingNumberController.text = draft.buildingNumber;
    _floorNumberController.text = draft.floorNumber;
    _unitNumberController.text = draft.unitNumber;
    _areaController.text = _formatEditableNumber(draft.approximateAreaSqM);
    _propertyDescriptionController.text = draft.propertyDescription;

    _upfrontAmountController.text = draft.upfrontReceived
        ? _formatEditableNumber(draft.upfrontAmount)
        : '';

    _securityDepositController.text = _formatEditableNumber(
      draft.securityDepositAmount,
    );

    _disposeAttributeControllers();

    _controllerFlowKey = flowKey;
  }

  void _clearControllers() {
    _contractNameController.clear();
    _monthlyRentController.clear();
    _descriptionController.clear();
    _termsController.clear();
    _notesController.clear();

    _propertyNameController.clear();
    _cityAreaController.clear();
    _detailedAddressController.clear();
    _buildingNumberController.clear();
    _floorNumberController.clear();
    _unitNumberController.clear();
    _areaController.clear();
    _propertyDescriptionController.clear();

    _upfrontAmountController.clear();
    _securityDepositController.clear();
    _disposeAttributeControllers();
  }

  void _disposeAttributeControllers() {
    for (final TextEditingController controller
        in _attributeControllers.values) {
      controller.dispose();
    }

    _attributeControllers.clear();
  }

  TextEditingController _attributeController(
    String key,
    RentalContractDraft draft,
  ) {
    return _attributeControllers.putIfAbsent(key, () {
      final Object? value = draft.attributes[key];

      return TextEditingController(
        text: value == null
            ? ''
            : value is num
            ? _formatEditableNumber(value.toDouble())
            : value.toString(),
      );
    });
  }

  /// Clears text fields whose attribute was dropped (subtype, category or
  /// condition change), except the field currently being edited.
  void _syncAttributeControllers({String? exceptKey}) {
    final RentalContractDraft? draft = ref
        .read(rentalContractDraftProvider)
        .draft;

    if (draft == null) {
      return;
    }

    for (final MapEntry<String, TextEditingController> entry
        in _attributeControllers.entries) {
      if (entry.key != exceptKey &&
          !draft.attributes.containsKey(entry.key) &&
          entry.value.text.isNotEmpty) {
        entry.value.clear();
      }
    }
  }

  Future<void> _changeCategory(RentalContractDraft draft) async {
    final RentalCategory? category = await showRentalCategoryPicker(
      context,
      selected: draft.category,
    );

    if (category == null || category == draft.category || !mounted) {
      return;
    }

    ref.read(rentalContractDraftProvider.notifier).updateCategory(category);

    _areaController.clear();
    _buildingNumberController.clear();
    _floorNumberController.clear();
    _unitNumberController.clear();
    _disposeAttributeControllers();
    setState(() {});
  }

  List<String> _governorateOptions(String currentValue) {
    final List<String> values = List<String>.from(_baseGovernorates);

    final String normalized = currentValue.trim();

    if (normalized.isNotEmpty && !values.contains(normalized)) {
      values.add(normalized);
    }

    return values;
  }
}

class _RentalContractFormHero extends StatelessWidget {
  const _RentalContractFormHero({
    required this.isEditMode,
    required this.displayId,
  });

  final bool isEditMode;
  final String? displayId;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_contract_form_hero'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            isEditMode ? Icons.edit_document : Icons.real_estate_agent_outlined,
            color: colors.onPrimaryContainer,
            size: 30,
          ),
          const SizedBox(height: 14),
          Text(
            isEditMode
                ? context.l10n.updateRentalContract
                : context.l10n.createRentalContract,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            isEditMode
                ? context.l10n.updateReturnedContractIntro
                : context.l10n.createContractIntro,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onPrimaryContainer,
              height: 1.45,
            ),
          ),
          if (isEditMode &&
              displayId != null &&
              displayId!.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                displayId!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.person_outline,
                size: 18,
                color: colors.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.landlordFromAccountNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TenantReturnNotesCard extends StatelessWidget {
  const _TenantReturnNotesCard({required this.context});

  final RentalTenantReturnContext context;

  @override
  Widget build(BuildContext buildContext) {
    final ThemeData theme = Theme.of(buildContext);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_tenant_return_notes'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.rate_review_outlined, color: colors.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  L10n.current.tenantReturnNotes,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.notes,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  L10n.current.readOnlyRevision(context.revisionNumber),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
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

class _ValidationSummaryCard extends StatelessWidget {
  const _ValidationSummaryCard();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_contract_validation_summary'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.error_outline, color: colors.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.reviewHighlightedFields,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 22, color: colors.primary),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label, this.errorText});

  final String label;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

class _BillingOption {
  const _BillingOption({
    required this.key,
    required this.value,
    required this.unitLabel,
  });

  final Key key;
  final int value;
  final String unitLabel;
}

/// Billing frequency tiles (months for MONTH, days / weeks for DAY / WEEK),
/// in the original RNT-02 tile style.
class _PaymentFrequencySelector extends StatelessWidget {
  const _PaymentFrequencySelector({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<_BillingOption> options;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Row(
      children: options.map((_BillingOption option) {
        final bool selected = value == option.value;

        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              end: option == options.last ? 0 : 8,
            ),
            child: InkWell(
              key: option.key,
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(option.value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 6,
                ),
                decoration: BoxDecoration(
                  color: selected ? colors.primary : colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? colors.primary : colors.outlineVariant,
                  ),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      '${option.value}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: selected ? colors.onPrimary : colors.onSurface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.unitLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? colors.onPrimary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Read-only rental category row at the top of RNT-02, with a Change link
/// while creating (the category is locked after the first revision).
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.onChange});

  final RentalCategory category;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_category_row'),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(rentalCategoryIcon(category), size: 22, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.rentalCategoryLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  category.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (onChange != null)
            TextButton(
              key: const Key('rental_category_change'),
              onPressed: onChange,
              child: Text(context.l10n.changeRentalCategory),
            ),
        ],
      ),
    );
  }
}

class _RentalDateField extends StatelessWidget {
  const _RentalDateField({
    required this.label,
    required this.value,
    required this.onTap,
    this.errorText,
    super.key,
  });

  final String label;
  final DateTime? value;
  final String? errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: _fieldDecoration(
          context,
          label: label,
          errorText: errorText,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
        ),
        child: Text(
          value == null ? context.l10n.selectDate : _formatDate(value!),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: value == null
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _CounterField extends StatelessWidget {
  const _CounterField({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
    this.errorText,
    super.key,
  });

  final String title;
  final String subtitle;
  final int? value;
  final String? errorText;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final int current = value ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: <Widget>[
                  IconButton(
                    key: Key('${key.toString()}_decrease'),
                    tooltip: context.l10n.decreaseItem(title),
                    onPressed: current <= 1 ? null : onDecrease,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '$current',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    key: Key('${key.toString()}_increase'),
                    tooltip: context.l10n.increaseItem(title),
                    onPressed: onIncrease,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (errorText != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
          ),
        ],
      ],
    );
  }
}

class _BooleanSettingRow extends StatelessWidget {
  const _BooleanSettingRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch.adaptive(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _UpfrontCoverageMessage extends StatelessWidget {
  const _UpfrontCoverageMessage({required this.draft});

  final RentalContractDraft draft;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    if (!draft.isMonthly) {
      final RentalPaymentPreview preview = draft.paymentPreview;
      final int? covered = preview.installmentsCovered;

      if (draft.effectiveUpfrontAmount <= 0 || preview.totalAmount == null) {
        return Text(
          context.l10n.enterPriceToPreview,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
            height: 1.4,
          ),
        );
      }

      if (covered == null) {
        return Text(
          context.l10n.upfrontWholePaymentsOnly,
          key: const Key('rental_upfront_remainder_warning'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.error,
            height: 1.4,
          ),
        );
      }

      return Row(
        key: const Key('rental_upfront_exact_coverage'),
        children: <Widget>[
          Icon(Icons.check_circle_outline, size: 19, color: colors.primary),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              context.l10n.upfrontCoversPayments(covered),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    if (draft.effectiveUpfrontAmount <= 0 ||
        draft.monthlyRent == null ||
        draft.monthlyRent! <= 0) {
      return Text(
        context.l10n.enterRentToPreview,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
          height: 1.4,
        ),
      );
    }

    if (draft.hasUpfrontRemainder) {
      return Container(
        key: const Key('rental_upfront_remainder_warning'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.info_outline,
              size: 20,
              color: colors.onSecondaryContainer,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                context.l10n.upfrontCoverageRemainder(
                  draft.fullMonthsCovered,
                  _formatMoney(draft.upfrontRemainderAmount),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      key: const Key('rental_upfront_exact_coverage'),
      children: <Widget>[
        Icon(Icons.check_circle_outline, size: 19, color: colors.primary),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            context.l10n.upfrontCoverageExact(draft.fullMonthsCovered),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentPreviewCard extends StatelessWidget {
  const _PaymentPreviewCard({
    required this.preview,
    required this.hasRemainder,
  });

  final RentalPaymentPreview preview;
  final bool hasRemainder;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_payment_preview'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.calculate_outlined, color: colors.primary),
              const SizedBox(width: 9),
              Text(
                context.l10n.paymentPreview,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (preview.isShortTerm) ...<Widget>[
            _PreviewRow(
              label: context.l10n.totalContractValue,
              value: preview.totalAmount == null
                  ? '—'
                  : L10n.current.amountJod(_formatMoney(preview.totalAmount!)),
            ),
            const SizedBox(height: 10),
            _PreviewRow(
              label: context.l10n.numberOfPayments,
              value: preview.installmentCount == null
                  ? '—'
                  : '${preview.installmentCount}',
            ),
            const SizedBox(height: 10),
          ],
          _PreviewRow(
            label: preview.isShortTerm
                ? context.l10n.regularPayment
                : context.l10n.scheduledPaymentLower,
            value: L10n.current.amountJod(
              _formatMoney(preview.scheduledPaymentAmount),
            ),
          ),
          const SizedBox(height: 10),
          _PreviewRow(
            label: context.l10n.upfrontReceivedLower,
            value: L10n.current.amountJod(_formatMoney(preview.upfrontAmount)),
          ),
          const SizedBox(height: 10),
          if (preview.isShortTerm)
            _PreviewRow(
              label: context.l10n.paymentsCoveredByUpfront,
              value: '${preview.installmentsCovered ?? 0}',
            )
          else
            _PreviewRow(
              label: context.l10n.fullMonthsCoveredLower,
              value: '${preview.fullMonthsCovered}',
            ),
          if (preview.remainderAmount > 0) ...<Widget>[
            const SizedBox(height: 10),
            _PreviewRow(
              label: context.l10n.unresolvedRemainder,
              value: L10n.current.amountJod(
                _formatMoney(preview.remainderAmount),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            hasRemainder
                ? context.l10n.previewRemainderPolicyNote
                : context.l10n.mobilePreviewNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _RentalTrainingNotice extends StatelessWidget {
  const _RentalTrainingNotice();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      key: const Key('rental_contract_training_notice'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.science_outlined, size: 21, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.rentalFormTrainingNotice,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewContractFooter extends StatelessWidget {
  const _ReviewContractFooter({
    required this.isEditMode,
    required this.onPressed,
  });

  final bool isEditMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.55),
            ),
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton.icon(
            key: const Key('rental_review_contract_button'),
            onPressed: onPressed,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              isEditMode
                  ? context.l10n.reviewChanges
                  : context.l10n.reviewContract,
            ),
          ),
        ),
      ),
    );
  }
}

class _RentalEditLoadingView extends StatelessWidget {
  const _RentalEditLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      key: Key('rental_contract_edit_loading'),
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _RentalEditErrorView extends StatelessWidget {
  const _RentalEditErrorView({
    required this.error,
    required this.onRetry,
    required this.onBack,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final RentalContractEditFailure? failure =
        error is RentalContractEditFailure
        ? error as RentalContractEditFailure
        : null;

    final String message =
        failure?.message ?? context.l10n.contractCouldNotLoadForEditing;

    final bool retryable = failure?.isRetryable ?? true;

    return Center(
      key: const Key('rental_contract_edit_error'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: colors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.edit_off_outlined,
                size: 34,
                color: colors.onErrorContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.unableToEditContract,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            if (retryable)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('rental_contract_edit_retry_button'),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.retry),
                ),
              ),
            if (retryable) const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                key: const Key('rental_contract_edit_back_button'),
                onPressed: onBack,
                child: Text(context.l10n.backToRentals),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  required String label,
  String? hint,
  String? errorText,
  String? suffixText,
  Widget? suffixIcon,
  String? helperText,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    helperText: helperText,
    helperMaxLines: 2,
    errorText: errorText,
    suffixText: suffixText,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.primary,
        width: 1.6,
      ),
    ),
  );
}

double? _parsePositiveDouble(String value) {
  final String normalized = value.trim();

  if (normalized.isEmpty) {
    return null;
  }

  return double.tryParse(normalized);
}

String _formatEditableNumber(double? value) {
  if (value == null) {
    return '';
  }

  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }

  return value.toStringAsFixed(2);
}

String _formatMoney(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }

  return value.toStringAsFixed(2);
}

String _formatDate(DateTime value) {
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');

  return '${value.year}-$month-$day';
}
