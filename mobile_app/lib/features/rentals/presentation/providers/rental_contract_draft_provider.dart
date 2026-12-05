import 'package:darra_app/features/rentals/presentation/providers/rental_contract_attachments_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/rental_contract_draft.dart';

class RentalContractDraftState {
  const RentalContractDraftState({
    required this.draft,
    required this.baselineDraft,
    required this.validationRequested,
  });

  const RentalContractDraftState.empty()
    : draft = null,
      baselineDraft = null,
      validationRequested = false;

  final RentalContractDraft? draft;

  /// Snapshot captured when the flow starts.
  ///
  /// Create mode:
  /// An empty contract draft.
  ///
  /// Edit mode:
  /// The latest backend-confirmed editable revision.
  final RentalContractDraft? baselineDraft;

  /// Controls when RNT-02 should surface validation errors to the user.
  final bool validationRequested;

  bool get isInitialized => draft != null;

  bool get isCreateMode => draft?.isCreateMode ?? false;

  bool get isEditMode => draft?.isEditMode ?? false;

  RentalContractDraftValidation? get validation {
    return draft?.validateForReview();
  }

  RentalPaymentPreview? get paymentPreview {
    return draft?.paymentPreview;
  }

  bool get canProceedToReview {
    return draft?.canProceedToReview ?? false;
  }

  bool get hasUnsavedChanges {
    final current = draft;
    final baseline = baselineDraft;

    if (current == null || baseline == null) {
      return false;
    }

    return !_sameEditableDraftContent(current, baseline);
  }

  RentalContractDraftState copyWith({
    RentalContractDraft? draft,
    RentalContractDraft? baselineDraft,
    bool? validationRequested,
  }) {
    return RentalContractDraftState(
      draft: draft ?? this.draft,
      baselineDraft: baselineDraft ?? this.baselineDraft,
      validationRequested: validationRequested ?? this.validationRequested,
    );
  }
}

class RentalContractDraftNotifier extends Notifier<RentalContractDraftState> {
  @override
  RentalContractDraftState build() {
    return const RentalContractDraftState.empty();
  }

  /// Initializes a new contract flow.
  ///
  /// Existing create-mode state is preserved so navigating
  /// RNT-02 -> RNT-03 -> RNT-02 does not erase entered data.
  void ensureCreateDraft() {
    final current = state.draft;

    if (current != null && current.isCreateMode) {
      return;
    }

    _initializeCreate();
  }

  /// Starts a completely fresh create flow.
  ///
  /// Use this when the user explicitly starts "Add New Contract"
  /// from RNT-01.
  void startNewCreateDraft({
    RentalCategory category = RentalCategory.residential,
  }) {
    _initializeCreate(category: category);
  }

  void _initializeCreate({
    RentalCategory category = RentalCategory.residential,
  }) {
    final RentalContractDraft created = RentalContractDraft.create(
      category: category,
    );
    final draft = created.copyWith(
      attributes: RentalCategoryRegistry.withDefaults(
        category,
        null,
        const <String, Object>{},
      ),
    );

    // A fresh contract starts without contract images.
    ref.read(rentalContractAttachmentsDraftProvider.notifier).clear();

    state = RentalContractDraftState(
      draft: draft,
      baselineDraft: draft,
      validationRequested: false,
    );
  }

  /// Initializes edit mode from backend-authoritative data.
  ///
  /// The caller must build [RentalContractDraft.edit] from:
  /// GET /api/rentals/contracts/:contractId/edit
  void loadEditDraft(RentalContractDraft draft) {
    if (!draft.isEditMode) {
      throw ArgumentError(
        'loadEditDraft requires an edit-mode contract draft.',
      );
    }

    if (draft.contractId == null || draft.contractId!.trim().isEmpty) {
      throw ArgumentError('Edit mode requires a contractId.');
    }

    if (draft.revisionNumber == null || draft.revisionNumber! <= 0) {
      throw ArgumentError(
        'Edit mode requires a valid backend revision number.',
      );
    }

    state = RentalContractDraftState(
      draft: draft,
      baselineDraft: draft,
      validationRequested: false,
    );
  }

  void updateContractName(String value) {
    _update((draft) => draft.copyWith(contractName: value));
  }

  void updateStartDate(DateTime? value) {
    _update((draft) => draft.copyWith(startDate: _dateOnly(value)));
  }

  void updateEndDate(DateTime? value) {
    _update((draft) => draft.copyWith(endDate: _dateOnly(value)));
  }

  void updateMonthlyRent(double? value) {
    _update((draft) => draft.copyWith(monthlyRent: value));
  }

  void updatePaymentFrequency(RentalPaymentFrequency? value) {
    _update((draft) => draft.copyWith(paymentFrequency: value));
  }

  void updateDescription(String value) {
    _update((draft) => draft.copyWith(description: value));
  }

  void updateTerms(String value) {
    _update((draft) => draft.copyWith(terms: value));
  }

  void updateNotes(String value) {
    _update((draft) => draft.copyWith(notes: value));
  }

  void updatePropertyName(String value) {
    _update((draft) => draft.copyWith(propertyName: value));
  }

  void updatePropertyType(RentalPropertyType? value) {
    _update(
      (draft) => draft.copyWith(
        propertyType: value,
        subtype: switch (value) {
          RentalPropertyType.apartment => RentalAssetSubtype.apartment,
          RentalPropertyType.studio => RentalAssetSubtype.studio,
          RentalPropertyType.house => RentalAssetSubtype.house,
          RentalPropertyType.villa => RentalAssetSubtype.villa,
          RentalPropertyType.other => RentalAssetSubtype.other,
          null => null,
        },
      ),
    );
  }

  /// Changes the rental category of a new contract. The category is locked
  /// once the first revision exists (edit mode), as on the backend.
  void updateCategory(RentalCategory category) {
    _update((draft) {
      if (!draft.isCreateMode || draft.category == category) {
        return draft;
      }

      return draft.copyWith(
        category: category,
        subtype: null,
        propertyType: null,
        pricingUnit: RentalPricingUnit.month,
        billingEveryUnits: null,
        attributes: RentalCategoryRegistry.withDefaults(
          category,
          null,
          const <String, Object>{},
        ),
        rooms: null,
        bathrooms: null,
        approximateAreaSqM: null,
        furnished: false,
        buildingNumber: '',
        floorNumber: '',
        unitNumber: '',
        paymentFrequency: RentalPaymentFrequency.monthly,
      );
    });
  }

  void updateSubtype(RentalAssetSubtype? value) {
    _update((draft) {
      final List<RentalPricingUnit> units = RentalCategoryRegistry.pricingUnits(
        draft.category,
        value,
      );

      final RentalPricingUnit unit = units.contains(draft.pricingUnit)
          ? draft.pricingUnit
          : units.first;

      return draft.copyWith(
        subtype: value,
        propertyType: legacyPropertyTypeForSubtype(draft.category, value),
        pricingUnit: unit,
        billingEveryUnits: unit == draft.pricingUnit
            ? draft.billingEveryUnits
            : null,
        attributes: RentalCategoryRegistry.withDefaults(
          draft.category,
          value,
          draft.attributes,
        ),
      );
    });
  }

  void updatePricingUnit(RentalPricingUnit value) {
    _update((draft) {
      if (draft.pricingUnit == value) {
        return draft;
      }

      return draft.copyWith(
        pricingUnit: value,
        billingEveryUnits: null,
        paymentFrequency:
            value == RentalPricingUnit.month && draft.paymentFrequency == null
            ? RentalPaymentFrequency.monthly
            : draft.paymentFrequency,
      );
    });
  }

  void updateBillingEveryUnits(int? value) {
    _update((draft) => draft.copyWith(billingEveryUnits: value));
  }

  void updateSecurityDepositAmount(double? value) {
    _update((draft) => draft.copyWith(securityDepositAmount: value));
  }

  /// Sets (or clears, with null) one category attribute and drops values
  /// whose condition no longer holds.
  void updateAttribute(String key, Object? value) {
    _update((draft) {
      final Map<String, Object> next = Map<String, Object>.of(draft.attributes);

      if (value == null || (value is String && value.isEmpty)) {
        next.remove(key);
      } else {
        next[key] = value;
      }

      return draft.copyWith(
        attributes: RentalCategoryRegistry.withDefaults(
          draft.category,
          draft.subtype,
          next,
        ),
      );
    });
  }

  void updateGovernorate(String value) {
    _update((draft) => draft.copyWith(governorate: value));
  }

  void updateCityArea(String value) {
    _update((draft) => draft.copyWith(cityArea: value));
  }

  void updateDetailedAddress(String value) {
    _update((draft) => draft.copyWith(detailedAddress: value));
  }

  void updateBuildingNumber(String value) {
    _update((draft) => draft.copyWith(buildingNumber: value));
  }

  void updateFloorNumber(String value) {
    _update((draft) => draft.copyWith(floorNumber: value));
  }

  void updateUnitNumber(String value) {
    _update((draft) => draft.copyWith(unitNumber: value));
  }

  void updateRooms(int? value) {
    _update((draft) => draft.copyWith(rooms: value));
  }

  void updateBathrooms(int? value) {
    _update((draft) => draft.copyWith(bathrooms: value));
  }

  void updateApproximateAreaSqM(double? value) {
    _update((draft) => draft.copyWith(approximateAreaSqM: value));
  }

  void updateFurnished(bool value) {
    _update((draft) => draft.copyWith(furnished: value));
  }

  void updatePropertyDescription(String value) {
    _update((draft) => draft.copyWith(propertyDescription: value));
  }

  void updateUpfrontReceived(bool value) {
    _update(
      (draft) => draft.copyWith(
        upfrontReceived: value,
        upfrontAmount: value ? draft.upfrontAmount : null,
      ),
    );
  }

  void updateUpfrontAmount(double? value) {
    _update((draft) => draft.copyWith(upfrontAmount: value));
  }

  /// Normalizes the current form and enables validation display.
  ///
  /// RNT-02 should call this when the user presses
  /// "Review Contract".
  RentalContractDraftValidation requestReviewValidation() {
    final current = _requireDraft();
    final normalized = current.normalized();
    final validation = normalized.validateForReview();

    state = state.copyWith(draft: normalized, validationRequested: true);

    return validation;
  }

  void clearValidationRequest() {
    if (!state.validationRequested) {
      return;
    }

    state = state.copyWith(validationRequested: false);
  }

  /// Restores the draft to the state captured when the
  /// current create/edit flow was initialized.
  void discardUnsavedChanges() {
    final baseline = state.baselineDraft;

    if (baseline == null) {
      return;
    }

    state = RentalContractDraftState(
      draft: baseline,
      baselineDraft: baseline,
      validationRequested: false,
    );
  }

  /// Replaces the baseline with the current normalized draft.
  ///
  /// This is intentionally separate from normal field updates.
  /// It can be used after a future authoritative backend save.
  void markCurrentAsBaseline() {
    final current = state.draft;

    if (current == null) {
      return;
    }

    final normalized = current.normalized();

    state = RentalContractDraftState(
      draft: normalized,
      baselineDraft: normalized,
      validationRequested: false,
    );
  }

  /// Clears the flow entirely.
  ///
  /// Use after successful RNT-03 submission/resubmission,
  /// cancellation, or when starting an unrelated contract flow.
  void clear() {
    state = const RentalContractDraftState.empty();
    ref.read(rentalContractAttachmentsDraftProvider.notifier).clear();
  }

  void _update(RentalContractDraft Function(RentalContractDraft draft) update) {
    final current = _requireDraft();

    state = state.copyWith(draft: update(current));
  }

  RentalContractDraft _requireDraft() {
    final current = state.draft;

    if (current == null) {
      throw StateError('Rental contract draft has not been initialized.');
    }

    return current;
  }
}

final rentalContractDraftProvider =
    NotifierProvider<RentalContractDraftNotifier, RentalContractDraftState>(
      RentalContractDraftNotifier.new,
    );

DateTime? _dateOnly(DateTime? value) {
  if (value == null) {
    return null;
  }

  return DateTime(value.year, value.month, value.day);
}

bool _sameEditableDraftContent(
  RentalContractDraft left,
  RentalContractDraft right,
) {
  return left.mode == right.mode &&
      left.contractName == right.contractName &&
      _sameDate(left.startDate, right.startDate) &&
      _sameDate(left.endDate, right.endDate) &&
      left.monthlyRent == right.monthlyRent &&
      left.paymentFrequency == right.paymentFrequency &&
      left.description == right.description &&
      left.terms == right.terms &&
      left.notes == right.notes &&
      left.propertyName == right.propertyName &&
      left.propertyType == right.propertyType &&
      left.governorate == right.governorate &&
      left.cityArea == right.cityArea &&
      left.detailedAddress == right.detailedAddress &&
      left.buildingNumber == right.buildingNumber &&
      left.floorNumber == right.floorNumber &&
      left.unitNumber == right.unitNumber &&
      left.rooms == right.rooms &&
      left.bathrooms == right.bathrooms &&
      left.approximateAreaSqM == right.approximateAreaSqM &&
      left.furnished == right.furnished &&
      left.propertyDescription == right.propertyDescription &&
      left.upfrontReceived == right.upfrontReceived &&
      left.effectiveUpfrontAmount == right.effectiveUpfrontAmount &&
      left.category == right.category &&
      left.subtype == right.subtype &&
      left.pricingUnit == right.pricingUnit &&
      left.billingEveryUnits == right.billingEveryUnits &&
      left.effectiveSecurityDepositAmount ==
          right.effectiveSecurityDepositAmount &&
      _sameAttributes(left.attributes, right.attributes);
}

bool _sameAttributes(Map<String, Object> left, Map<String, Object> right) {
  if (left.length != right.length) {
    return false;
  }

  for (final MapEntry<String, Object> entry in left.entries) {
    if (right[entry.key] != entry.value) {
      return false;
    }
  }

  return true;
}

bool _sameDate(DateTime? left, DateTime? right) {
  if (left == null || right == null) {
    return left == right;
  }

  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
