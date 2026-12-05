import 'package:darra_app/core/localization/l10n.dart';
import 'rental_contract_draft.dart';
import 'rental_home_models.dart';

enum RentalContractSubmissionMode { create, resubmit }

enum RentalContractSubmissionFailureType {
  invalidDraft,
  invalidContractId,
  authenticationRequired,
  forbidden,
  notFound,
  revisionConflict,
  stateConflict,
  validationFailed,
  unavailable,
  network,
  server,
  inconsistentResponse,
  unknown,
}

class RentalContractSubmissionFailure implements Exception {
  const RentalContractSubmissionFailure({
    required this.type,
    required this.message,
    this.stableCode,
  });

  final RentalContractSubmissionFailureType type;
  final String message;
  final String? stableCode;

  bool get isRetryable {
    return switch (type) {
      RentalContractSubmissionFailureType.unavailable ||
      RentalContractSubmissionFailureType.network ||
      RentalContractSubmissionFailureType.server ||
      RentalContractSubmissionFailureType.unknown => true,

      RentalContractSubmissionFailureType.invalidDraft ||
      RentalContractSubmissionFailureType.invalidContractId ||
      RentalContractSubmissionFailureType.authenticationRequired ||
      RentalContractSubmissionFailureType.forbidden ||
      RentalContractSubmissionFailureType.notFound ||
      RentalContractSubmissionFailureType.revisionConflict ||
      RentalContractSubmissionFailureType.stateConflict ||
      RentalContractSubmissionFailureType.validationFailed ||
      RentalContractSubmissionFailureType.inconsistentResponse => false,
    };
  }

  bool get requiresAuthoritativeRefresh {
    return type == RentalContractSubmissionFailureType.revisionConflict ||
        type == RentalContractSubmissionFailureType.stateConflict;
  }

  @override
  String toString() {
    return 'RentalContractSubmissionFailure('
        'type: $type, '
        'message: $message, '
        'stableCode: $stableCode'
        ')';
  }
}

class RentalContractCreateRequest {
  const RentalContractCreateRequest({
    required this.contractName,
    required this.startDate,
    required this.endDate,
    required this.monthlyRent,
    required this.paymentFrequencyMonths,
    required this.description,
    required this.terms,
    required this.notes,
    required this.upfront,
    required this.property,
    this.pricing = const RentalContractSubmissionPricing.legacyMonthly(),
  });

  factory RentalContractCreateRequest.fromDraft(RentalContractDraft draft) {
    _validateDraftForSubmission(
      draft,
      expectedMode: RentalContractSubmissionMode.create,
    );

    final RentalContractSubmissionPricing pricing =
        RentalContractSubmissionPricing.fromDraft(draft);

    return RentalContractCreateRequest(
      contractName: draft.contractName.trim(),
      startDate: draft.startDate!,
      endDate: draft.endDate!,
      monthlyRent: pricing.isMonthly ? draft.monthlyRent! : null,
      paymentFrequencyMonths: pricing.isMonthly
          ? _paymentFrequencyMonths(draft.paymentFrequency!)
          : null,
      description: draft.description.trim(),
      terms: draft.terms.trim(),
      notes: draft.notes.trim(),
      upfront: RentalContractSubmissionUpfront.fromDraft(draft),
      property: RentalContractSubmissionProperty.fromDraft(draft),
      pricing: pricing,
    );
  }

  final String contractName;
  final DateTime startDate;
  final DateTime endDate;

  /// Legacy monthly fields: only sent for MONTH pricing.
  final double? monthlyRent;
  final int? paymentFrequencyMonths;

  final String description;
  final String terms;
  final String notes;
  final RentalContractSubmissionUpfront upfront;
  final RentalContractSubmissionProperty property;
  final RentalContractSubmissionPricing pricing;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'contractName': contractName,
      'startDate': _dateOnly(startDate),
      'endDate': _dateOnly(endDate),
      'monthlyRent': ?monthlyRent,
      'paymentFrequencyMonths': ?paymentFrequencyMonths,
      ...pricing.toJson(),
      'description': description,
      'terms': terms,
      'notes': notes,
      'upfront': upfront.toJson(),
      'property': property.toJson(),
    };
  }
}

class RentalContractResubmitRequest {
  const RentalContractResubmitRequest({
    required this.contractId,
    required this.expectedRevisionNumber,
    required this.contractName,
    required this.startDate,
    required this.endDate,
    required this.monthlyRent,
    required this.paymentFrequencyMonths,
    required this.description,
    required this.terms,
    required this.notes,
    required this.upfront,
    required this.property,
    this.attachmentIds,
    this.pricing = const RentalContractSubmissionPricing.legacyMonthly(),
  });

  factory RentalContractResubmitRequest.fromDraft(
    RentalContractDraft draft, {
    List<String>? attachmentIds,
  }) {
    _validateDraftForSubmission(
      draft,
      expectedMode: RentalContractSubmissionMode.resubmit,
    );

    final RentalContractSubmissionPricing pricing =
        RentalContractSubmissionPricing.fromDraft(draft);

    return RentalContractResubmitRequest(
      contractId: draft.contractId!.trim(),
      expectedRevisionNumber: draft.revisionNumber!,
      contractName: draft.contractName.trim(),
      startDate: draft.startDate!,
      endDate: draft.endDate!,
      monthlyRent: pricing.isMonthly ? draft.monthlyRent! : null,
      paymentFrequencyMonths: pricing.isMonthly
          ? _paymentFrequencyMonths(draft.paymentFrequency!)
          : null,
      description: draft.description.trim(),
      terms: draft.terms.trim(),
      notes: draft.notes.trim(),
      upfront: RentalContractSubmissionUpfront.fromDraft(draft),
      property: RentalContractSubmissionProperty.fromDraft(draft),
      pricing: pricing,
      attachmentIds: attachmentIds == null
          ? null
          : List<String>.unmodifiable(attachmentIds),
    );
  }

  /// Exact ordered contract image set of the new revision (null keeps the
  /// returned revision's pages unchanged).
  final List<String>? attachmentIds;

  final String contractId;
  final int expectedRevisionNumber;
  final String contractName;
  final DateTime startDate;
  final DateTime endDate;

  /// Legacy monthly fields: only sent for MONTH pricing.
  final double? monthlyRent;
  final int? paymentFrequencyMonths;

  final String description;
  final String terms;
  final String notes;
  final RentalContractSubmissionUpfront upfront;
  final RentalContractSubmissionProperty property;
  final RentalContractSubmissionPricing pricing;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'expectedRevisionNumber': expectedRevisionNumber,
      'contractName': contractName,
      'startDate': _dateOnly(startDate),
      'endDate': _dateOnly(endDate),
      'monthlyRent': ?monthlyRent,
      'paymentFrequencyMonths': ?paymentFrequencyMonths,
      ...pricing.toJson(),
      'description': description,
      'terms': terms,
      'notes': notes,
      'upfront': upfront.toJson(),
      'property': property.toJson(),
      'attachmentIds': ?attachmentIds,
    };
  }
}

/// Category / pricing fields of a create or resubmit request.
///
/// They are only sent when they differ from the pre-category defaults
/// (RESIDENTIAL + MONTH, no deposit), so a plain residential monthly
/// contract produces exactly the legacy request body.
class RentalContractSubmissionPricing {
  const RentalContractSubmissionPricing({
    required this.category,
    required this.pricingUnit,
    required this.unitPrice,
    required this.billingEveryUnits,
    required this.securityDepositAmount,
  });

  const RentalContractSubmissionPricing.legacyMonthly()
    : category = RentalCategory.residential,
      pricingUnit = RentalPricingUnit.month,
      unitPrice = null,
      billingEveryUnits = null,
      securityDepositAmount = 0;

  factory RentalContractSubmissionPricing.fromDraft(RentalContractDraft draft) {
    final bool monthly = draft.isMonthly;

    return RentalContractSubmissionPricing(
      category: draft.category,
      pricingUnit: draft.pricingUnit,
      unitPrice: monthly ? null : draft.monthlyRent,
      billingEveryUnits: monthly || !draft.requiresShortTermBilling
          ? null
          : draft.billingEveryUnits,
      securityDepositAmount: draft.effectiveSecurityDepositAmount,
    );
  }

  final RentalCategory category;
  final RentalPricingUnit pricingUnit;

  /// DAY / WEEK price (MONTH uses the legacy `monthlyRent` field).
  final double? unitPrice;
  final int? billingEveryUnits;
  final double securityDepositAmount;

  bool get isMonthly => pricingUnit == RentalPricingUnit.month;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (category != RentalCategory.residential) 'category': category.apiValue,
      if (!isMonthly) 'pricingUnit': pricingUnit.apiValue,
      'unitPrice': ?unitPrice,
      'billingEveryUnits': ?billingEveryUnits,
      if (securityDepositAmount > 0)
        'securityDepositAmount': securityDepositAmount,
    };
  }
}

class RentalContractSubmissionUpfront {
  const RentalContractSubmissionUpfront({
    required this.received,
    required this.amount,
  });

  factory RentalContractSubmissionUpfront.fromDraft(RentalContractDraft draft) {
    return RentalContractSubmissionUpfront(
      received: draft.upfrontReceived,
      amount: draft.upfrontReceived ? draft.effectiveUpfrontAmount : 0,
    );
  }

  final bool received;
  final double amount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{'received': received, 'amount': amount};
  }
}

class RentalContractSubmissionProperty {
  const RentalContractSubmissionProperty({
    required this.name,
    required this.type,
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
    required this.description,
    this.category = RentalCategory.residential,
    this.subtype,
    this.attributes = const <String, Object>{},
  });

  factory RentalContractSubmissionProperty.fromDraft(
    RentalContractDraft draft,
  ) {
    final RentalCategory category = draft.category;
    final bool layout = RentalCategoryRegistry.usesResidentialLayout(category);
    final bool address = RentalCategoryRegistry.usesBuildingAddress(category);

    return RentalContractSubmissionProperty(
      name: draft.propertyName.trim(),
      type: legacyPropertyTypeForSubtype(category, draft.subtype) == null
          ? null
          : _propertyTypeValue(
              legacyPropertyTypeForSubtype(category, draft.subtype)!,
            ),
      governorate: draft.governorate.trim(),
      cityArea: draft.cityArea.trim(),
      detailedAddress: draft.detailedAddress.trim(),
      buildingNumber: address ? draft.buildingNumber.trim() : null,
      floorNumber: address ? draft.floorNumber.trim() : null,
      unitNumber: address ? draft.unitNumber.trim() : null,
      rooms: layout ? draft.rooms : null,
      bathrooms: layout ? draft.bathrooms : null,
      approximateAreaSqM: RentalCategoryRegistry.usesArea(category)
          ? draft.approximateAreaSqM
          : null,
      furnished: layout ? draft.furnished : null,
      description: draft.propertyDescription.trim(),
      category: category,
      subtype: draft.subtype,
      attributes: draft.attributes,
    );
  }

  final String name;

  /// Legacy residential type; null (omitted) for other categories.
  final String? type;
  final String governorate;
  final String cityArea;
  final String detailedAddress;
  final String? buildingNumber;
  final String? floorNumber;
  final String? unitNumber;
  final int? rooms;
  final int? bathrooms;
  final double? approximateAreaSqM;
  final bool? furnished;
  final String description;
  final RentalCategory category;
  final RentalAssetSubtype? subtype;
  final Map<String, Object> attributes;

  /// Whether the asset is fully described by the legacy residential fields.
  bool get _isLegacyResidential {
    return category == RentalCategory.residential &&
        subtype != RentalAssetSubtype.chaletFarm &&
        attributes.isEmpty;
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'type': ?type,
      if (!_isLegacyResidential && subtype != null)
        'subtype': subtype!.apiValue,
      if (attributes.isNotEmpty) 'attributes': attributes,
      'governorate': governorate,
      'cityArea': cityArea,
      'detailedAddress': detailedAddress,
      'buildingNumber': ?buildingNumber,
      'floorNumber': ?floorNumber,
      'unitNumber': ?unitNumber,
      'rooms': ?rooms,
      'bathrooms': ?bathrooms,
      'approximateAreaSqM': ?approximateAreaSqM,
      'furnished': ?furnished,
      'description': description,
    };
  }
}

class RentalAuthoritativeUpfrontResult {
  const RentalAuthoritativeUpfrontResult({
    required this.received,
    required this.amount,
    required this.fullMonthsCovered,
    required this.remainderAmount,
    required this.firstDeductionDate,
  });

  factory RentalAuthoritativeUpfrontResult.fromJson(Map<String, dynamic> json) {
    return RentalAuthoritativeUpfrontResult(
      received: _readBool(json, 'received'),
      amount: _readDouble(json, 'amount'),
      fullMonthsCovered: _readInt(json, 'fullMonthsCovered'),
      remainderAmount: _readDouble(json, 'remainderAmount'),
      firstDeductionDate: _readNullableDate(json, 'firstDeductionDate'),
    );
  }

  final bool received;
  final double amount;
  final int fullMonthsCovered;
  final double remainderAmount;
  final DateTime? firstDeductionDate;

  bool get hasRemainder {
    return remainderAmount.abs() > 0.000001;
  }

  bool get hasExactWholeMonthCoverage {
    return received && amount > 0 && !hasRemainder;
  }

  void validate() {
    if (amount < 0) {
      throw _invalidResponse(L10n.current.subUpfrontNegative);
    }

    if (fullMonthsCovered < 0) {
      throw _invalidResponse(L10n.current.subCoverageNegative);
    }

    if (remainderAmount < 0) {
      throw _invalidResponse(L10n.current.subRemainderNegative);
    }

    if (!received && amount > 0.000001) {
      throw _invalidResponse(L10n.current.subUpfrontWhileNotReceived);
    }

    if (received && amount <= 0) {
      throw _invalidResponse(L10n.current.subInvalidUpfront);
    }
  }
}

class RentalAuthoritativeScheduleItem {
  const RentalAuthoritativeScheduleItem({
    required this.sequence,
    required this.periodStart,
    required this.periodEnd,
    required this.scheduledDate,
    required this.amount,
    required this.status,
  });

  factory RentalAuthoritativeScheduleItem.fromJson(Map<String, dynamic> json) {
    return RentalAuthoritativeScheduleItem(
      sequence: _readInt(json, 'sequence'),
      periodStart: _readDate(json, 'periodStart'),
      periodEnd: _readDate(json, 'periodEnd'),
      scheduledDate: _readDate(json, 'scheduledDate'),
      amount: _readDouble(json, 'amount'),
      status: _readRequiredString(json, 'status').toUpperCase(),
    );
  }

  final int sequence;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime scheduledDate;
  final double amount;
  final String status;

  void validate() {
    if (sequence <= 0) {
      throw _invalidResponse(L10n.current.subScheduleSequencePositive);
    }

    if (amount <= 0) {
      throw _invalidResponse(L10n.current.subScheduleAmountPositive);
    }

    if (periodEnd.isBefore(periodStart)) {
      throw _invalidResponse(L10n.current.subSchedulePeriodInvalid);
    }

    if (status.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subScheduleStatusRequired);
    }
  }
}

class RentalContractShareResult {
  const RentalContractShareResult({
    required this.appLink,
    required this.contractCode,
    required this.codeAvailable,
  });

  factory RentalContractShareResult.fromJson(Map<String, dynamic> json) {
    return RentalContractShareResult(
      appLink: _readRequiredString(json, 'appLink'),
      contractCode: _readRequiredString(json, 'contractCode'),
      codeAvailable: _readBool(json, 'codeAvailable'),
    );
  }

  final String appLink;
  final String contractCode;
  final bool codeAvailable;

  void validate() {
    if (appLink.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subShareLinkMissing);
    }

    if (codeAvailable && contractCode.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subCodeMissing);
    }
  }
}

class RentalContractCreateResult {
  const RentalContractCreateResult({
    required this.contractId,
    required this.displayId,
    required this.contractName,
    required this.status,
    required this.revisionNumber,
    required this.monthlyRent,
    required this.paymentFrequencyMonths,
    required this.scheduledPaymentAmount,
    required this.startDate,
    required this.endDate,
    required this.upfront,
    required this.schedule,
    required this.share,
    required this.createdAt,
    this.asset = const RentalAssetInfo.residential(),
    this.pricing,
  });

  factory RentalContractCreateResult.fromApiResponse(
    Map<String, dynamic> response,
  ) {
    _requireSuccessfulEnvelope(
      response,
      expectedCode: 'RENTAL_CONTRACT_CREATED',
    );

    final Map<String, dynamic> data = _readMap(response, 'data');

    final RentalAuthoritativeUpfrontResult upfront =
        RentalAuthoritativeUpfrontResult.fromJson(_readMap(data, 'upfront'));

    final RentalContractShareResult share = RentalContractShareResult.fromJson(
      _readMap(data, 'share'),
    );

    final List<RentalAuthoritativeScheduleItem> schedule = _readMapList(
      data,
      'schedule',
    ).map(RentalAuthoritativeScheduleItem.fromJson).toList(growable: false);

    final RentalContractCreateResult result = RentalContractCreateResult(
      contractId: _readRequiredString(data, 'contractId'),
      displayId: _readRequiredString(data, 'displayId'),
      contractName: _readRequiredString(data, 'contractName'),
      status: _readContractStatus(data, 'status'),
      revisionNumber: _readInt(data, 'revisionNumber'),
      monthlyRent: data['monthlyRent'] == null
          ? null
          : _readDouble(data, 'monthlyRent'),
      paymentFrequencyMonths: data['paymentFrequencyMonths'] == null
          ? null
          : _readInt(data, 'paymentFrequencyMonths'),
      scheduledPaymentAmount: _readDouble(data, 'scheduledPaymentAmount'),
      startDate: _readDate(data, 'startDate'),
      endDate: _readDate(data, 'endDate'),
      upfront: upfront,
      schedule: List<RentalAuthoritativeScheduleItem>.unmodifiable(schedule),
      share: share,
      createdAt: _readDateTime(data, 'createdAt'),
      asset: RentalAssetInfo.fromJson(data),
      pricing: RentalPricingInfo.fromJson(data),
    );

    result.validate();

    return result;
  }

  final String contractId;
  final String displayId;
  final String contractName;
  final RentalContractStatus status;
  final int revisionNumber;

  /// Legacy monthly fields: null for DAY / WEEK contracts.
  final double? monthlyRent;
  final int? paymentFrequencyMonths;
  final double scheduledPaymentAmount;
  final DateTime startDate;
  final DateTime endDate;
  final RentalAssetInfo asset;
  final RentalPricingInfo? pricing;
  final RentalAuthoritativeUpfrontResult upfront;
  final List<RentalAuthoritativeScheduleItem> schedule;
  final RentalContractShareResult share;
  final DateTime createdAt;

  void validate() {
    if (contractId.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subCreatedIdMissing);
    }

    if (displayId.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subCreatedDisplayIdMissing);
    }

    if (contractName.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subCreatedNameMissing);
    }

    if (status != RentalContractStatus.draft) {
      throw _invalidResponse(L10n.current.subCreatedMustBeDraft);
    }

    if (revisionNumber <= 0) {
      throw _invalidResponse(L10n.current.subCreatedRevisionPositive);
    }

    final bool monthly = pricing?.isMonthly ?? true;

    if (monthly) {
      if (monthlyRent == null || monthlyRent! <= 0) {
        throw _invalidResponse(L10n.current.subCreatedRentPositive);
      }

      if (paymentFrequencyMonths == null ||
          !_supportedFrequency(paymentFrequencyMonths!)) {
        throw _invalidResponse(L10n.current.subCreatedFrequencyUnsupported);
      }
    } else if ((pricing?.unitPrice ?? 0) <= 0) {
      throw _invalidResponse(L10n.current.subCreatedRentPositive);
    }

    if (scheduledPaymentAmount <= 0) {
      throw _invalidResponse(L10n.current.subCreatedScheduledAmountPositive);
    }

    // A one-day DAY contract starts and ends on the same date.
    if (endDate.isBefore(startDate) ||
        (monthly && !endDate.isAfter(startDate))) {
      throw _invalidResponse(L10n.current.subCreatedEndAfterStart);
    }

    upfront.validate();
    share.validate();

    int previousSequence = 0;

    for (final RentalAuthoritativeScheduleItem item in schedule) {
      item.validate();

      if (item.sequence <= previousSequence) {
        throw _invalidResponse(L10n.current.subScheduleSequenceInvalid);
      }

      previousSequence = item.sequence;
    }
  }
}

class RentalContractResubmitResult {
  const RentalContractResubmitResult({
    required this.contractId,
    required this.status,
    required this.revisionNumber,
    required this.scheduledPaymentAmount,
    required this.updatedAt,
  });

  factory RentalContractResubmitResult.fromApiResponse(
    Map<String, dynamic> response,
  ) {
    _requireSuccessfulEnvelope(
      response,
      expectedCode: 'RENTAL_CONTRACT_RESUBMITTED',
    );

    final Map<String, dynamic> data = _readMap(response, 'data');

    final RentalContractResubmitResult result = RentalContractResubmitResult(
      contractId: _readRequiredString(data, 'contractId'),
      status: _readContractStatus(data, 'status'),
      revisionNumber: _readInt(data, 'revisionNumber'),
      scheduledPaymentAmount: _readDouble(data, 'scheduledPaymentAmount'),
      updatedAt: _readDateTime(data, 'updatedAt'),
    );

    result.validate();

    return result;
  }

  final String contractId;
  final RentalContractStatus status;
  final int revisionNumber;
  final double scheduledPaymentAmount;
  final DateTime updatedAt;

  void validate() {
    if (contractId.trim().isEmpty) {
      throw _invalidResponse(L10n.current.subResubmittedIdMissing);
    }

    if (status != RentalContractStatus.waitingForTenantReview) {
      throw _invalidResponse(L10n.current.subResubmittedMustWait);
    }

    if (revisionNumber <= 0) {
      throw _invalidResponse(L10n.current.subResubmittedRevisionPositive);
    }

    if (scheduledPaymentAmount <= 0) {
      throw _invalidResponse(L10n.current.subResubmittedAmountPositive);
    }
  }
}

void _validateDraftForSubmission(
  RentalContractDraft draft, {
  required RentalContractSubmissionMode expectedMode,
}) {
  final RentalContractDraftValidation validation = draft.validateForReview();

  if (!validation.isValid) {
    throw RentalContractSubmissionFailure(
      type: RentalContractSubmissionFailureType.invalidDraft,
      message:
          validation.firstError ??
          L10n.current.reviewContractDetailsBeforeContinuing,
    );
  }

  switch (expectedMode) {
    case RentalContractSubmissionMode.create:
      if (!draft.isCreateMode) {
        throw RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message: L10n.current.subCreateRequiresCreateDraft,
        );
      }

    case RentalContractSubmissionMode.resubmit:
      if (!draft.isEditMode) {
        throw RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message: L10n.current.subResubmitRequiresEditDraft,
        );
      }

      final String contractId = draft.contractId?.trim() ?? '';

      if (contractId.isEmpty) {
        throw RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidContractId,
          message: L10n.current.subValidContractIdRequired,
        );
      }

      if (draft.sourceStatus != RentalContractStatus.returnedWithNotes) {
        throw RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.stateConflict,
          message: L10n.current.subOnlyReturnedCanResubmit,
        );
      }

      final int? revisionNumber = draft.revisionNumber;

      if (revisionNumber == null || revisionNumber <= 0) {
        throw RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message: L10n.current.subValidRevisionRequired,
        );
      }
  }
}

void _requireSuccessfulEnvelope(
  Map<String, dynamic> response, {
  required String expectedCode,
}) {
  final bool success = _readBool(response, 'success');

  if (!success) {
    throw _invalidResponse(L10n.current.subSuccessExpected);
  }

  final String code = _readRequiredString(response, 'code');

  if (code != expectedCode) {
    throw _invalidResponse(L10n.current.subUnexpectedCode(code));
  }

  _readRequiredString(response, 'message');
}

RentalContractStatus _readContractStatus(
  Map<String, dynamic> json,
  String key,
) {
  final String value = _readRequiredString(json, key).toUpperCase();

  return switch (value) {
    'DRAFT' => RentalContractStatus.draft,
    'WAITING_FOR_TENANT_VERIFICATION' =>
      RentalContractStatus.waitingForTenantVerification,
    'TENANT_VERIFICATION_REJECTED' =>
      RentalContractStatus.tenantVerificationRejected,
    'WAITING_FOR_TENANT_REVIEW' => RentalContractStatus.waitingForTenantReview,
    'RETURNED_WITH_NOTES' => RentalContractStatus.returnedWithNotes,
    'APPROVED' => RentalContractStatus.approved,
    'READY_TO_START' => RentalContractStatus.readyToStart,
    'ACTIVE' => RentalContractStatus.active,
    'EXPIRED' => RentalContractStatus.expired,
    'TERMINATION_REQUESTED' => RentalContractStatus.terminationRequested,
    'TERMINATION_REJECTED' => RentalContractStatus.terminationRejected,
    'TERMINATED' => RentalContractStatus.terminated,
    'CANCELLED' => RentalContractStatus.cancelled,
    _ => throw _invalidResponse(L10n.current.subUnsupportedStatus(value)),
  };
}

int _paymentFrequencyMonths(RentalPaymentFrequency frequency) {
  return switch (frequency) {
    RentalPaymentFrequency.monthly => 1,
    RentalPaymentFrequency.everyThreeMonths => 3,
    RentalPaymentFrequency.everySixMonths => 6,
    RentalPaymentFrequency.annually => 12,
  };
}

String _propertyTypeValue(RentalPropertyType type) {
  return switch (type) {
    RentalPropertyType.apartment => 'APARTMENT',
    RentalPropertyType.studio => 'STUDIO',
    RentalPropertyType.house => 'HOUSE',
    RentalPropertyType.villa => 'VILLA',
    RentalPropertyType.other => 'OTHER',
  };
}

bool _supportedFrequency(int months) {
  return months == 1 || months == 3 || months == 6 || months == 12;
}

String _dateOnly(DateTime value) {
  final String year = value.year.toString().padLeft(4, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}

Map<String, dynamic> _readMap(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  throw _invalidResponse(L10n.current.subExpectedObject(key));
}

List<Map<String, dynamic>> _readMapList(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is! List) {
    throw _invalidResponse(L10n.current.subExpectedList(key));
  }

  return value
      .map((dynamic item) {
        if (item is Map<String, dynamic>) {
          return item;
        }

        if (item is Map) {
          return Map<String, dynamic>.from(item);
        }

        throw _invalidResponse(L10n.current.subExpectedObjectItems(key));
      })
      .toList(growable: false);
}

String _readRequiredString(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }

  throw _invalidResponse(L10n.current.subExpectedValue(key));
}

bool _readBool(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is bool) {
    return value;
  }

  throw _invalidResponse(L10n.current.subExpectedBoolean(key));
}

int _readInt(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is int) {
    return value;
  }

  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }

  throw _invalidResponse(L10n.current.subExpectedInteger(key));
}

double _readDouble(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw _invalidResponse(L10n.current.subExpectedNumber(key));
}

DateTime _readDate(Map<String, dynamic> json, String key) {
  final String value = _readRequiredString(json, key);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw _invalidResponse(L10n.current.subExpectedDate(key));
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime? _readNullableDate(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value == null) {
    return null;
  }

  if (value is! String || value.trim().isEmpty) {
    throw _invalidResponse(L10n.current.subExpectedNullOrDate(key));
  }

  final DateTime? parsed = DateTime.tryParse(value.trim());

  if (parsed == null) {
    throw _invalidResponse(L10n.current.subExpectedDate(key));
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime _readDateTime(Map<String, dynamic> json, String key) {
  final String value = _readRequiredString(json, key);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw _invalidResponse(L10n.current.subExpectedTimestamp(key));
  }

  return parsed;
}

RentalContractSubmissionFailure _invalidResponse(String message) {
  return RentalContractSubmissionFailure(
    type: RentalContractSubmissionFailureType.inconsistentResponse,
    message: message,
  );
}
