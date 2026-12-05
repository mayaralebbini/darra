import 'package:darra_app/core/localization/l10n.dart';
import 'rental_contract_types.dart';
import 'rental_home_models.dart';

export 'rental_contract_types.dart';

enum RentalContractDraftMode { create, edit }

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
    this.pricingUnit = RentalPricingUnit.month,
    this.totalAmount,
    this.installmentCount,
    this.installmentsCovered,
    this.singlePayment = false,
  });

  final double scheduledPaymentAmount;
  final double upfrontAmount;
  final int fullMonthsCovered;
  final double remainderAmount;

  /// DAY / WEEK only (null for MONTH, whose preview is unchanged).
  final RentalPricingUnit pricingUnit;
  final double? totalAmount;
  final int? installmentCount;

  /// Leading installments paid by the upfront amount; null when the upfront
  /// amount does not match whole installments.
  final int? installmentsCovered;
  final bool singlePayment;

  bool get isShortTerm => pricingUnit != RentalPricingUnit.month;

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
  securityDepositAmount,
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
    Map<String, String> attributeErrors = const <String, String>{},
  }) : fieldErrors = Map.unmodifiable(fieldErrors),
       attributeErrors = Map.unmodifiable(attributeErrors);

  final Map<RentalContractDraftField, String> fieldErrors;

  /// Category attribute errors keyed by attribute key.
  final Map<String, String> attributeErrors;

  bool get isValid => fieldErrors.isEmpty && attributeErrors.isEmpty;

  bool get hasErrors => !isValid;

  String? errorFor(RentalContractDraftField field) {
    return fieldErrors[field];
  }

  String? attributeErrorFor(String key) {
    return attributeErrors[key];
  }

  String? get firstError {
    if (fieldErrors.isNotEmpty) {
      return fieldErrors.values.first;
    }

    if (attributeErrors.isNotEmpty) {
      return attributeErrors.values.first;
    }

    return null;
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
    this.category = RentalCategory.residential,
    RentalAssetSubtype? subtype,
    this.pricingUnit = RentalPricingUnit.month,
    this.billingEveryUnits,
    this.securityDepositAmount,
    this.attributes = const <String, Object>{},
    this.contractId,
    this.displayId,
    this.sourceStatus,
    this.revisionNumber,
    this.latestTenantReturn,
  }) // Named parameters cannot be private, so `this._subtype` is not usable.
    // ignore: prefer_initializing_formals
    : _subtype = subtype;

  factory RentalContractDraft.create({
    RentalCategory category = RentalCategory.residential,
  }) {
    return RentalContractDraft(
      category: category,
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

    /// Price per pricing unit (the monthly rent for MONTH pricing).
    required double monthlyRent,

    /// MONTH billing frequency; null for DAY / WEEK pricing.
    required RentalPaymentFrequency? paymentFrequency,
    required String description,
    required String terms,
    required String notes,
    required String propertyName,
    required RentalPropertyType? propertyType,
    required String governorate,
    required String cityArea,
    required String detailedAddress,
    required String buildingNumber,
    required String floorNumber,
    required String unitNumber,
    required int? rooms,
    required int? bathrooms,
    required double? approximateAreaSqM,
    required bool furnished,
    required String propertyDescription,
    required bool upfrontReceived,
    required double? upfrontAmount,
    required RentalTenantReturnContext latestTenantReturn,
    RentalCategory category = RentalCategory.residential,
    RentalAssetSubtype? subtype,
    RentalPricingUnit pricingUnit = RentalPricingUnit.month,
    int? billingEveryUnits,
    double? securityDepositAmount,
    Map<String, Object> attributes = const <String, Object>{},
  }) {
    return RentalContractDraft(
      mode: RentalContractDraftMode.edit,
      category: category,
      subtype: subtype ?? _subtypeForPropertyType(propertyType),
      pricingUnit: pricingUnit,
      billingEveryUnits: billingEveryUnits,
      securityDepositAmount: securityDepositAmount,
      attributes: attributes,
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

  /// Price per pricing unit: the monthly rent for MONTH pricing, the daily
  /// or weekly price for DAY / WEEK pricing.
  final double? monthlyRent;

  /// MONTH billing frequency (ignored for DAY / WEEK pricing).
  final RentalPaymentFrequency? paymentFrequency;

  final RentalCategory category;

  final RentalAssetSubtype? _subtype;

  /// Canonical asset subtype. For residential drafts without an explicit
  /// subtype it is derived from the legacy [propertyType].
  RentalAssetSubtype? get subtype {
    if (_subtype != null) {
      return _subtype;
    }

    return category == RentalCategory.residential
        ? _subtypeForPropertyType(propertyType)
        : null;
  }

  final RentalPricingUnit pricingUnit;

  /// DAY (7 / 30 days) or WEEK (1 / 2 weeks) billing option; only used for
  /// multi-payment short-term contracts.
  final int? billingEveryUnits;

  /// Informational refundable deposit (never charged).
  final double? securityDepositAmount;

  /// Category-specific attributes (validated by the backend registry).
  final Map<String, Object> attributes;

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

  bool get isMonthly => pricingUnit == RentalPricingUnit.month;

  /// Price per pricing unit (alias of [monthlyRent] for readability).
  double? get unitPrice => monthlyRent;

  /// The pricing unit selector is only shown when more than one unit is
  /// allowed for the chosen category / subtype.
  bool get allowsPricingUnitChoice =>
      RentalCategoryRegistry.hasMultipleUnits(category, subtype);

  List<RentalPricingUnit> get allowedPricingUnits =>
      RentalCategoryRegistry.pricingUnits(category, subtype);

  /// MONTH billing options for the category (12 months: commercial only).
  List<RentalPaymentFrequency> get allowedPaymentFrequencies {
    final List<int> months = RentalPricingRules.billingOptions(
      category,
      RentalPricingUnit.month,
    );

    return RentalPaymentFrequency.values
        .where(
          (RentalPaymentFrequency frequency) =>
              months.contains(frequency.months),
        )
        .toList(growable: false);
  }

  /// Inclusive contract length in days, when both dates are set.
  int? get contractDays {
    final DateTime? start = startDate;
    final DateTime? end = endDate;

    if (start == null || end == null) {
      return null;
    }

    return RentalShortTermPreview.inclusiveDays(start, end);
  }

  /// DAY / WEEK contracts longer than the single-payment limit need a
  /// billing option.
  bool get requiresShortTermBilling {
    final int? limit = RentalPricingRules.singlePaymentMaxDays(pricingUnit);
    final int? days = contractDays;

    return limit != null && days != null && days > limit;
  }

  RentalShortTermPreview? get shortTermPreview {
    return RentalShortTermPreview.calculate(
      unit: pricingUnit,
      startDate: startDate,
      endDate: endDate,
      unitPrice: monthlyRent,
      billingEveryUnits: billingEveryUnits,
    );
  }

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

  double get effectiveSecurityDepositAmount {
    final double? amount = securityDepositAmount;

    return amount == null || amount <= 0 ? 0 : amount;
  }

  double get scheduledPaymentAmount {
    if (!isMonthly) {
      return shortTermPreview?.regularAmount ?? 0;
    }

    final rent = monthlyRent;
    final frequency = paymentFrequency;

    if (rent == null || rent <= 0 || frequency == null) {
      return 0;
    }

    return rent * frequency.months;
  }

  int get fullMonthsCovered {
    if (!isMonthly) {
      return 0;
    }

    final rent = monthlyRent;
    final upfront = effectiveUpfrontAmount;

    if (rent == null || rent <= 0 || upfront <= 0) {
      return 0;
    }

    return (upfront / rent).floor();
  }

  double get upfrontRemainderAmount {
    if (!isMonthly) {
      return 0;
    }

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
    if (!isMonthly) {
      final RentalShortTermPreview? preview = shortTermPreview;
      final int upfrontCents = (effectiveUpfrontAmount * 100).round();

      return RentalPaymentPreview(
        scheduledPaymentAmount: preview?.regularAmount ?? 0,
        upfrontAmount: effectiveUpfrontAmount,
        fullMonthsCovered: 0,
        remainderAmount: 0,
        pricingUnit: pricingUnit,
        totalAmount: preview?.totalAmount,
        installmentCount: preview?.installmentCount,
        installmentsCovered: preview?.installmentsCoveredBy(upfrontCents),
        singlePayment: preview?.singlePayment ?? false,
      );
    }

    return RentalPaymentPreview(
      scheduledPaymentAmount: scheduledPaymentAmount,
      upfrontAmount: effectiveUpfrontAmount,
      fullMonthsCovered: fullMonthsCovered,
      remainderAmount: upfrontRemainderAmount,
    );
  }

  RentalContractDraftValidation validateForReview({DateTime? now}) {
    final AppLocalizations l10n = L10n.current;
    final errors = <RentalContractDraftField, String>{};

    if (contractName.trim().isEmpty) {
      errors[RentalContractDraftField.contractName] = l10n.contractNameRequired;
    }

    if (startDate == null) {
      errors[RentalContractDraftField.startDate] = l10n.startDateRequired;
    }

    if (endDate == null) {
      errors[RentalContractDraftField.endDate] = l10n.endDateRequired;
    }

    final int? days = contractDays;

    if (startDate != null && endDate != null) {
      // Only a one-day DAY contract may start and end on the same date.
      final bool endValid = pricingUnit == RentalPricingUnit.day
          ? !endDate!.isBefore(startDate!)
          : endDate!.isAfter(startDate!);

      if (!endValid) {
        errors[RentalContractDraftField.endDate] = l10n.endDateAfterStart;
      } else if (!isMonthly && days != null) {
        final int min = RentalPricingRules.minDays(pricingUnit);
        final int max = RentalPricingRules.maxDays(pricingUnit)!;

        if (days < min || days > max) {
          errors[RentalContractDraftField.endDate] =
              pricingUnit == RentalPricingUnit.day
              ? l10n.dailyLengthRange(min, max)
              : l10n.weeklyLengthRange(min, max);
        }
      }
    }

    if (monthlyRent == null || monthlyRent! <= 0) {
      errors[RentalContractDraftField.monthlyRent] = isMonthly
          ? l10n.monthlyRentPositive
          : l10n.unitPricePositive;
    }

    if (!allowedPricingUnits.contains(pricingUnit)) {
      errors[RentalContractDraftField.paymentFrequency] =
          l10n.pricingUnitNotAvailable;
    } else if (isMonthly) {
      if (paymentFrequency == null ||
          !allowedPaymentFrequencies.contains(paymentFrequency)) {
        errors[RentalContractDraftField.paymentFrequency] =
            l10n.paymentFrequencyRequired;
      }
    } else if (requiresShortTermBilling &&
        (billingEveryUnits == null ||
            !RentalPricingRules.billingOptions(
              category,
              pricingUnit,
            ).contains(billingEveryUnits))) {
      errors[RentalContractDraftField.paymentFrequency] =
          l10n.paymentFrequencyRequired;
    }

    final double? deposit = securityDepositAmount;

    if (deposit != null && deposit < 0) {
      errors[RentalContractDraftField.securityDepositAmount] =
          l10n.securityDepositInvalid;
    }

    if (propertyName.trim().isEmpty) {
      errors[RentalContractDraftField.propertyName] = l10n.propertyNameRequired;
    }

    if (subtype == null ||
        !RentalCategoryRegistry.subtypes(category).contains(subtype)) {
      errors[RentalContractDraftField.propertyType] =
          category == RentalCategory.residential
          ? l10n.propertyTypeRequired
          : l10n.assetTypeRequired;
    }

    if (governorate.trim().isEmpty) {
      errors[RentalContractDraftField.governorate] = l10n.governorateRequired;
    }

    if (cityArea.trim().isEmpty) {
      errors[RentalContractDraftField.cityArea] = l10n.cityAreaRequired;
    }

    if (detailedAddress.trim().isEmpty) {
      errors[RentalContractDraftField.detailedAddress] =
          l10n.detailedAddressRequired;
    }

    if (RentalCategoryRegistry.usesResidentialLayout(category) &&
        !RentalCategoryRegistry.roomsOptional(subtype)) {
      if (rooms == null || rooms! <= 0) {
        errors[RentalContractDraftField.rooms] = l10n.roomsPositive;
      }

      if (bathrooms == null || bathrooms! <= 0) {
        errors[RentalContractDraftField.bathrooms] = l10n.bathroomsPositive;
      }
    }

    if (RentalCategoryRegistry.usesArea(category) &&
        (approximateAreaSqM == null || approximateAreaSqM! <= 0)) {
      errors[RentalContractDraftField.approximateAreaSqM] =
          l10n.propertyAreaPositive;
    }

    if (upfrontReceived && (upfrontAmount == null || upfrontAmount! <= 0)) {
      errors[RentalContractDraftField.upfrontAmount] =
          l10n.enterUpfrontAmountReceived;
    } else if (upfrontReceived && !isMonthly) {
      final RentalShortTermPreview? preview = shortTermPreview;

      if (preview != null &&
          preview.installmentsCoveredBy(
                (effectiveUpfrontAmount * 100).round(),
              ) ==
              null) {
        errors[RentalContractDraftField.upfrontAmount] =
            l10n.upfrontWholePaymentsOnly;
      }
    }

    if (isEditMode) {
      if (contractId == null ||
          contractId!.trim().isEmpty ||
          revisionNumber == null ||
          revisionNumber! <= 0) {
        errors[RentalContractDraftField.editRevision] =
            l10n.latestRevisionMustLoad;
      }

      if (sourceStatus != RentalContractStatus.returnedWithNotes) {
        errors[RentalContractDraftField.editRevision] =
            l10n.contractNoLongerEditable;
      }
    }

    return RentalContractDraftValidation(
      fieldErrors: errors,
      attributeErrors: RentalCategoryRegistry.validate(
        category,
        subtype,
        attributes,
        now: now,
      ),
    );
  }

  bool get canProceedToReview => validateForReview().isValid;

  RentalContractDraft normalized() {
    final Map<String, Object> normalizedAttributes = <String, Object>{};

    attributes.forEach((String key, Object value) {
      if (value is String) {
        final String trimmed = value.trim();

        if (trimmed.isNotEmpty) {
          normalizedAttributes[key] = trimmed;
        }

        return;
      }

      normalizedAttributes[key] = value;
    });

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
      attributes: RentalCategoryRegistry.prune(
        category,
        subtype,
        normalizedAttributes,
      ),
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
    RentalCategory? category,
    Object? subtype = _unset,
    RentalPricingUnit? pricingUnit,
    Object? billingEveryUnits = _unset,
    Object? securityDepositAmount = _unset,
    Map<String, Object>? attributes,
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
      category: category ?? this.category,
      subtype: identical(subtype, _unset)
          ? _subtype
          : subtype as RentalAssetSubtype?,
      pricingUnit: pricingUnit ?? this.pricingUnit,
      billingEveryUnits: identical(billingEveryUnits, _unset)
          ? this.billingEveryUnits
          : billingEveryUnits as int?,
      securityDepositAmount: identical(securityDepositAmount, _unset)
          ? this.securityDepositAmount
          : securityDepositAmount as double?,
      attributes: attributes ?? this.attributes,
    );
  }
}

const Object _unset = Object();

/// Legacy residential property type stored for a residential subtype
/// (chalets / farms use OTHER, as on the backend).
RentalPropertyType? legacyPropertyTypeForSubtype(
  RentalCategory category,
  RentalAssetSubtype? subtype,
) {
  if (category != RentalCategory.residential || subtype == null) {
    return null;
  }

  return switch (subtype) {
    RentalAssetSubtype.apartment => RentalPropertyType.apartment,
    RentalAssetSubtype.studio => RentalPropertyType.studio,
    RentalAssetSubtype.house => RentalPropertyType.house,
    RentalAssetSubtype.villa => RentalPropertyType.villa,
    _ => RentalPropertyType.other,
  };
}

RentalAssetSubtype? _subtypeForPropertyType(RentalPropertyType? type) {
  return switch (type) {
    RentalPropertyType.apartment => RentalAssetSubtype.apartment,
    RentalPropertyType.studio => RentalAssetSubtype.studio,
    RentalPropertyType.house => RentalAssetSubtype.house,
    RentalPropertyType.villa => RentalAssetSubtype.villa,
    RentalPropertyType.other => RentalAssetSubtype.other,
    null => null,
  };
}
