import 'rental_home_models.dart';

enum RentalContractDraftMode { create, edit }

enum RentalPropertyType { apartment, studio, house, villa, other }

extension RentalPropertyTypeX on RentalPropertyType {
  String get apiValue {
    switch (this) {
      case RentalPropertyType.apartment:
        return 'APARTMENT';
      case RentalPropertyType.studio:
        return 'STUDIO';
      case RentalPropertyType.house:
        return 'HOUSE';
      case RentalPropertyType.villa:
        return 'VILLA';
      case RentalPropertyType.other:
        return 'OTHER';
    }
  }

  String get label {
    switch (this) {
      case RentalPropertyType.apartment:
        return 'Apartment';
      case RentalPropertyType.studio:
        return 'Studio';
      case RentalPropertyType.house:
        return 'House';
      case RentalPropertyType.villa:
        return 'Villa';
      case RentalPropertyType.other:
        return 'Other';
    }
  }
}

enum RentalPaymentFrequency {
  monthly(1),
  everyThreeMonths(3),
  everySixMonths(6);

  const RentalPaymentFrequency(this.months);

  final int months;

  String get apiValue => months.toString();

  String get label {
    switch (this) {
      case RentalPaymentFrequency.monthly:
        return 'Every month';
      case RentalPaymentFrequency.everyThreeMonths:
        return 'Every 3 months';
      case RentalPaymentFrequency.everySixMonths:
        return 'Every 6 months';
    }
  }

  String get shortLabel {
    switch (this) {
      case RentalPaymentFrequency.monthly:
        return '1 Month';
      case RentalPaymentFrequency.everyThreeMonths:
        return '3 Months';
      case RentalPaymentFrequency.everySixMonths:
        return '6 Months';
    }
  }

  static RentalPaymentFrequency? fromMonths(int? months) {
    if (months == null) {
      return null;
    }

    for (final frequency in RentalPaymentFrequency.values) {
      if (frequency.months == months) {
        return frequency;
      }
    }

    return null;
  }
}

class RentalTenantReturnContext {
  const RentalTenantReturnContext({
    required this.revisionNumber,
    required this.notes,
    required this.returnedAt,
  });

  final int revisionNumber;
  final String notes;
  final DateTime returnedAt;

  bool get hasNotes => notes.trim().isNotEmpty;
}

class RentalPaymentPreview {
  const RentalPaymentPreview({
    required this.scheduledPaymentAmount,
    required this.upfrontAmount,
    required this.fullMonthsCovered,
    required this.remainderAmount,
  });

  final double scheduledPaymentAmount;
  final double upfrontAmount;
  final int fullMonthsCovered;
  final double remainderAmount;

  bool get hasUpfrontPayment => upfrontAmount > 0;

  bool get hasRemainder => remainderAmount.abs() > 0.000001;

  bool get hasExactWholeMonthCoverage => hasUpfrontPayment && !hasRemainder;

  bool get hasValidCalculation =>
      scheduledPaymentAmount >= 0 &&
      upfrontAmount >= 0 &&
      fullMonthsCovered >= 0 &&
      remainderAmount >= 0;
}

enum RentalContractDraftField {
  contractName,
  startDate,
  endDate,
  monthlyRent,
  paymentFrequency,
  propertyName,
  propertyType,
  governorate,
  cityArea,
  detailedAddress,
  rooms,
  bathrooms,
  approximateAreaSqM,
  upfrontAmount,
  editRevision,
}

class RentalContractDraftValidation {
  RentalContractDraftValidation({
    required Map<RentalContractDraftField, String> fieldErrors,
  }) : fieldErrors = Map.unmodifiable(fieldErrors);

  final Map<RentalContractDraftField, String> fieldErrors;

  bool get isValid => fieldErrors.isEmpty;

  bool get hasErrors => fieldErrors.isNotEmpty;

  String? errorFor(RentalContractDraftField field) {
    return fieldErrors[field];
  }

  String? get firstError {
    if (fieldErrors.isEmpty) {
      return null;
    }

    return fieldErrors.values.first;
  }
}

class RentalContractDraft {
  const RentalContractDraft({
    required this.mode,
    required this.contractName,
    required this.startDate,
    required this.endDate,
    required this.monthlyRent,
    required this.paymentFrequency,
    required this.description,
    required this.terms,
    required this.notes,
    required this.propertyName,
    required this.propertyType,
    required this.governorate,
    required this.cityArea,
    required this.detailedAddress,
    required this.buildingNumber,
    required this.floorNumber,
    required this.unitNumber,
    required this.rooms,
    required this.bathrooms,
    required this.approximateAreaSqM,
    required this.furnished,
    required this.propertyDescription,
    required this.upfrontReceived,
    required this.upfrontAmount,
    this.contractId,
    this.displayId,
    this.sourceStatus,
    this.revisionNumber,
    this.latestTenantReturn,
  });

  factory RentalContractDraft.create() {
    return const RentalContractDraft(
      mode: RentalContractDraftMode.create,
      contractName: '',
      startDate: null,
      endDate: null,
      monthlyRent: null,
      paymentFrequency: RentalPaymentFrequency.monthly,
      description: '',
      terms: '',
      notes: '',
      propertyName: '',
      propertyType: null,
      governorate: '',
      cityArea: '',
      detailedAddress: '',
      buildingNumber: '',
      floorNumber: '',
      unitNumber: '',
      rooms: null,
      bathrooms: null,
      approximateAreaSqM: null,
      furnished: false,
      propertyDescription: '',
      upfrontReceived: false,
      upfrontAmount: null,
    );
  }

  factory RentalContractDraft.edit({
    required String contractId,
    required String displayId,
    required RentalContractStatus sourceStatus,
    required int revisionNumber,
    required String contractName,
    required DateTime startDate,
    required DateTime endDate,
    required double monthlyRent,
    required RentalPaymentFrequency paymentFrequency,
    required String description,
    required String terms,
    required String notes,
    required String propertyName,
    required RentalPropertyType propertyType,
    required String governorate,
    required String cityArea,
    required String detailedAddress,
    required String buildingNumber,
    required String floorNumber,
    required String unitNumber,
    required int rooms,
    required int bathrooms,
    required double approximateAreaSqM,
    required bool furnished,
    required String propertyDescription,
    required bool upfrontReceived,
    required double? upfrontAmount,
    required RentalTenantReturnContext latestTenantReturn,
  }) {
    return RentalContractDraft(
      mode: RentalContractDraftMode.edit,
      contractId: contractId,
      displayId: displayId,
      sourceStatus: sourceStatus,
      revisionNumber: revisionNumber,
      latestTenantReturn: latestTenantReturn,
      contractName: contractName,
      startDate: startDate,
      endDate: endDate,
      monthlyRent: monthlyRent,
      paymentFrequency: paymentFrequency,
      description: description,
      terms: terms,
      notes: notes,
      propertyName: propertyName,
      propertyType: propertyType,
      governorate: governorate,
      cityArea: cityArea,
      detailedAddress: detailedAddress,
      buildingNumber: buildingNumber,
      floorNumber: floorNumber,
      unitNumber: unitNumber,
      rooms: rooms,
      bathrooms: bathrooms,
      approximateAreaSqM: approximateAreaSqM,
      furnished: furnished,
      propertyDescription: propertyDescription,
      upfrontReceived: upfrontReceived,
      upfrontAmount: upfrontReceived ? upfrontAmount : null,
    );
  }

  final RentalContractDraftMode mode;

  final String? contractId;
  final String? displayId;
  final RentalContractStatus? sourceStatus;
  final int? revisionNumber;
  final RentalTenantReturnContext? latestTenantReturn;

  final String contractName;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? monthlyRent;
  final RentalPaymentFrequency? paymentFrequency;

  final String description;
  final String terms;
  final String notes;

  final String propertyName;
  final RentalPropertyType? propertyType;
  final String governorate;
  final String cityArea;
  final String detailedAddress;
  final String buildingNumber;
  final String floorNumber;
  final String unitNumber;

  final int? rooms;
  final int? bathrooms;
  final double? approximateAreaSqM;
  final bool furnished;
  final String propertyDescription;

  final bool upfrontReceived;
  final double? upfrontAmount;

  bool get isCreateMode => mode == RentalContractDraftMode.create;

  bool get isEditMode => mode == RentalContractDraftMode.edit;

  bool get hasTenantReturnNotes => latestTenantReturn?.hasNotes ?? false;

  double get effectiveUpfrontAmount {
    if (!upfrontReceived) {
      return 0;
    }

    final amount = upfrontAmount;

    if (amount == null || amount <= 0) {
      return 0;
    }

    return amount;
  }

  double get scheduledPaymentAmount {
    final rent = monthlyRent;
    final frequency = paymentFrequency;

    if (rent == null || rent <= 0 || frequency == null) {
      return 0;
    }

    return rent * frequency.months;
  }

  int get fullMonthsCovered {
    final rent = monthlyRent;
    final upfront = effectiveUpfrontAmount;

    if (rent == null || rent <= 0 || upfront <= 0) {
      return 0;
    }

    return (upfront / rent).floor();
  }

  double get upfrontRemainderAmount {
    final rent = monthlyRent;
    final upfront = effectiveUpfrontAmount;

    if (rent == null || rent <= 0 || upfront <= 0) {
      return 0;
    }

    final coveredAmount = fullMonthsCovered * rent;
    final remainder = upfront - coveredAmount;

    if (remainder.abs() <= 0.000001) {
      return 0;
    }

    return remainder;
  }

  bool get hasUpfrontRemainder {
    return upfrontRemainderAmount.abs() > 0.000001;
  }

  RentalPaymentPreview get paymentPreview {
    return RentalPaymentPreview(
      scheduledPaymentAmount: scheduledPaymentAmount,
      upfrontAmount: effectiveUpfrontAmount,
      fullMonthsCovered: fullMonthsCovered,
      remainderAmount: upfrontRemainderAmount,
    );
  }

  RentalContractDraftValidation validateForReview() {
    final errors = <RentalContractDraftField, String>{};

    if (contractName.trim().isEmpty) {
      errors[RentalContractDraftField.contractName] =
          'Contract name is required.';
    }

    if (startDate == null) {
      errors[RentalContractDraftField.startDate] = 'Start date is required.';
    }

    if (endDate == null) {
      errors[RentalContractDraftField.endDate] = 'End date is required.';
    }

    if (startDate != null && endDate != null && !endDate!.isAfter(startDate!)) {
      errors[RentalContractDraftField.endDate] =
          'End date must be after the start date.';
    }

    if (monthlyRent == null || monthlyRent! <= 0) {
      errors[RentalContractDraftField.monthlyRent] =
          'Monthly rent must be greater than zero.';
    }

    if (paymentFrequency == null) {
      errors[RentalContractDraftField.paymentFrequency] =
          'Payment frequency is required.';
    }

    if (propertyName.trim().isEmpty) {
      errors[RentalContractDraftField.propertyName] =
          'Property name is required.';
    }

    if (propertyType == null) {
      errors[RentalContractDraftField.propertyType] =
          'Property type is required.';
    }

    if (governorate.trim().isEmpty) {
      errors[RentalContractDraftField.governorate] = 'Governorate is required.';
    }

    if (cityArea.trim().isEmpty) {
      errors[RentalContractDraftField.cityArea] = 'City or area is required.';
    }

    if (detailedAddress.trim().isEmpty) {
      errors[RentalContractDraftField.detailedAddress] =
          'Detailed address is required.';
    }

    if (rooms == null || rooms! <= 0) {
      errors[RentalContractDraftField.rooms] =
          'Rooms must be greater than zero.';
    }

    if (bathrooms == null || bathrooms! <= 0) {
      errors[RentalContractDraftField.bathrooms] =
          'Bathrooms must be greater than zero.';
    }

    if (approximateAreaSqM == null || approximateAreaSqM! <= 0) {
      errors[RentalContractDraftField.approximateAreaSqM] =
          'Property area must be greater than zero.';
    }

    if (upfrontReceived && (upfrontAmount == null || upfrontAmount! <= 0)) {
      errors[RentalContractDraftField.upfrontAmount] =
          'Enter the upfront amount received.';
    }

    if (isEditMode) {
      if (contractId == null ||
          contractId!.trim().isEmpty ||
          revisionNumber == null ||
          revisionNumber! <= 0) {
        errors[RentalContractDraftField.editRevision] =
            'The latest contract revision must be loaded before review.';
      }

      if (sourceStatus != RentalContractStatus.returnedWithNotes) {
        errors[RentalContractDraftField.editRevision] =
            'This contract is no longer available for landlord editing.';
      }
    }

    return RentalContractDraftValidation(fieldErrors: errors);
  }

  bool get canProceedToReview => validateForReview().isValid;

  RentalContractDraft normalized() {
    return copyWith(
      contractName: contractName.trim(),
      description: description.trim(),
      terms: terms.trim(),
      notes: notes.trim(),
      propertyName: propertyName.trim(),
      governorate: governorate.trim(),
      cityArea: cityArea.trim(),
      detailedAddress: detailedAddress.trim(),
      buildingNumber: buildingNumber.trim(),
      floorNumber: floorNumber.trim(),
      unitNumber: unitNumber.trim(),
      propertyDescription: propertyDescription.trim(),
      upfrontAmount: upfrontReceived ? upfrontAmount : null,
    );
  }

  RentalContractDraft copyWith({
    RentalContractDraftMode? mode,
    Object? contractId = _unset,
    Object? displayId = _unset,
    Object? sourceStatus = _unset,
    Object? revisionNumber = _unset,
    Object? latestTenantReturn = _unset,
    String? contractName,
    Object? startDate = _unset,
    Object? endDate = _unset,
    Object? monthlyRent = _unset,
    Object? paymentFrequency = _unset,
    String? description,
    String? terms,
    String? notes,
    String? propertyName,
    Object? propertyType = _unset,
    String? governorate,
    String? cityArea,
    String? detailedAddress,
    String? buildingNumber,
    String? floorNumber,
    String? unitNumber,
    Object? rooms = _unset,
    Object? bathrooms = _unset,
    Object? approximateAreaSqM = _unset,
    bool? furnished,
    String? propertyDescription,
    bool? upfrontReceived,
    Object? upfrontAmount = _unset,
  }) {
    final nextUpfrontReceived = upfrontReceived ?? this.upfrontReceived;

    return RentalContractDraft(
      mode: mode ?? this.mode,
      contractId: identical(contractId, _unset)
          ? this.contractId
          : contractId as String?,
      displayId: identical(displayId, _unset)
          ? this.displayId
          : displayId as String?,
      sourceStatus: identical(sourceStatus, _unset)
          ? this.sourceStatus
          : sourceStatus as RentalContractStatus?,
      revisionNumber: identical(revisionNumber, _unset)
          ? this.revisionNumber
          : revisionNumber as int?,
      latestTenantReturn: identical(latestTenantReturn, _unset)
          ? this.latestTenantReturn
          : latestTenantReturn as RentalTenantReturnContext?,
      contractName: contractName ?? this.contractName,
      startDate: identical(startDate, _unset)
          ? this.startDate
          : startDate as DateTime?,
      endDate: identical(endDate, _unset) ? this.endDate : endDate as DateTime?,
      monthlyRent: identical(monthlyRent, _unset)
          ? this.monthlyRent
          : monthlyRent as double?,
      paymentFrequency: identical(paymentFrequency, _unset)
          ? this.paymentFrequency
          : paymentFrequency as RentalPaymentFrequency?,
      description: description ?? this.description,
      terms: terms ?? this.terms,
      notes: notes ?? this.notes,
      propertyName: propertyName ?? this.propertyName,
      propertyType: identical(propertyType, _unset)
          ? this.propertyType
          : propertyType as RentalPropertyType?,
      governorate: governorate ?? this.governorate,
      cityArea: cityArea ?? this.cityArea,
      detailedAddress: detailedAddress ?? this.detailedAddress,
      buildingNumber: buildingNumber ?? this.buildingNumber,
      floorNumber: floorNumber ?? this.floorNumber,
      unitNumber: unitNumber ?? this.unitNumber,
      rooms: identical(rooms, _unset) ? this.rooms : rooms as int?,
      bathrooms: identical(bathrooms, _unset)
          ? this.bathrooms
          : bathrooms as int?,
      approximateAreaSqM: identical(approximateAreaSqM, _unset)
          ? this.approximateAreaSqM
          : approximateAreaSqM as double?,
      furnished: furnished ?? this.furnished,
      propertyDescription: propertyDescription ?? this.propertyDescription,
      upfrontReceived: nextUpfrontReceived,
      upfrontAmount: nextUpfrontReceived
          ? identical(upfrontAmount, _unset)
                ? this.upfrontAmount
                : upfrontAmount as double?
          : null,
    );
  }
}

const Object _unset = Object();
