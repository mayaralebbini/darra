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
  void startNewCreateDraft() {
    _initializeCreate();
  }

  void _initializeCreate() {
    final draft = RentalContractDraft.create();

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
    _update((draft) => draft.copyWith(propertyType: value));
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
      left.effectiveUpfrontAmount == right.effectiveUpfrontAmount;
}

bool _sameDate(DateTime? left, DateTime? right) {
  if (left == null || right == null) {
    return left == right;
  }

  return left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
}
