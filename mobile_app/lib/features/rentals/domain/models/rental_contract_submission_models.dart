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
  });

  factory RentalContractCreateRequest.fromDraft(RentalContractDraft draft) {
    _validateDraftForSubmission(
      draft,
      expectedMode: RentalContractSubmissionMode.create,
    );

    return RentalContractCreateRequest(
      contractName: draft.contractName.trim(),
      startDate: draft.startDate!,
      endDate: draft.endDate!,
      monthlyRent: draft.monthlyRent!,
      paymentFrequencyMonths: _paymentFrequencyMonths(draft.paymentFrequency!),
      description: draft.description.trim(),
      terms: draft.terms.trim(),
      notes: draft.notes.trim(),
      upfront: RentalContractSubmissionUpfront.fromDraft(draft),
      property: RentalContractSubmissionProperty.fromDraft(draft),
    );
  }

  final String contractName;
  final DateTime startDate;
  final DateTime endDate;
  final double monthlyRent;
  final int paymentFrequencyMonths;
  final String description;
  final String terms;
  final String notes;
  final RentalContractSubmissionUpfront upfront;
  final RentalContractSubmissionProperty property;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'contractName': contractName,
      'startDate': _dateOnly(startDate),
      'endDate': _dateOnly(endDate),
      'monthlyRent': monthlyRent,
      'paymentFrequencyMonths': paymentFrequencyMonths,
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
  });

  factory RentalContractResubmitRequest.fromDraft(RentalContractDraft draft) {
    _validateDraftForSubmission(
      draft,
      expectedMode: RentalContractSubmissionMode.resubmit,
    );

    return RentalContractResubmitRequest(
      contractId: draft.contractId!.trim(),
      expectedRevisionNumber: draft.revisionNumber!,
      contractName: draft.contractName.trim(),
      startDate: draft.startDate!,
      endDate: draft.endDate!,
      monthlyRent: draft.monthlyRent!,
      paymentFrequencyMonths: _paymentFrequencyMonths(draft.paymentFrequency!),
      description: draft.description.trim(),
      terms: draft.terms.trim(),
      notes: draft.notes.trim(),
      upfront: RentalContractSubmissionUpfront.fromDraft(draft),
      property: RentalContractSubmissionProperty.fromDraft(draft),
    );
  }

  final String contractId;
  final int expectedRevisionNumber;
  final String contractName;
  final DateTime startDate;
  final DateTime endDate;
  final double monthlyRent;
  final int paymentFrequencyMonths;
  final String description;
  final String terms;
  final String notes;
  final RentalContractSubmissionUpfront upfront;
  final RentalContractSubmissionProperty property;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'expectedRevisionNumber': expectedRevisionNumber,
      'contractName': contractName,
      'startDate': _dateOnly(startDate),
      'endDate': _dateOnly(endDate),
      'monthlyRent': monthlyRent,
      'paymentFrequencyMonths': paymentFrequencyMonths,
      'description': description,
      'terms': terms,
      'notes': notes,
      'upfront': upfront.toJson(),
      'property': property.toJson(),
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
  });

  factory RentalContractSubmissionProperty.fromDraft(
    RentalContractDraft draft,
  ) {
    return RentalContractSubmissionProperty(
      name: draft.propertyName.trim(),
      type: _propertyTypeValue(draft.propertyType!),
      governorate: draft.governorate.trim(),
      cityArea: draft.cityArea.trim(),
      detailedAddress: draft.detailedAddress.trim(),
      buildingNumber: draft.buildingNumber.trim(),
      floorNumber: draft.floorNumber.trim(),
      unitNumber: draft.unitNumber.trim(),
      rooms: draft.rooms!,
      bathrooms: draft.bathrooms!,
      approximateAreaSqM: draft.approximateAreaSqM!,
      furnished: draft.furnished,
      description: draft.propertyDescription.trim(),
    );
  }

  final String name;
  final String type;
  final String governorate;
  final String cityArea;
  final String detailedAddress;
  final String buildingNumber;
  final String floorNumber;
  final String unitNumber;
  final int rooms;
  final int bathrooms;
  final double approximateAreaSqM;
  final bool furnished;
  final String description;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'type': type,
      'governorate': governorate,
      'cityArea': cityArea,
      'detailedAddress': detailedAddress,
      'buildingNumber': buildingNumber,
      'floorNumber': floorNumber,
      'unitNumber': unitNumber,
      'rooms': rooms,
      'bathrooms': bathrooms,
      'approximateAreaSqM': approximateAreaSqM,
      'furnished': furnished,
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
      throw _invalidResponse(
        'Authoritative upfront amount cannot be negative.',
      );
    }

    if (fullMonthsCovered < 0) {
      throw _invalidResponse(
        'Authoritative full-month coverage cannot be negative.',
      );
    }

    if (remainderAmount < 0) {
      throw _invalidResponse(
        'Authoritative upfront remainder cannot be negative.',
      );
    }

    if (!received && amount > 0.000001) {
      throw _invalidResponse(
        'Backend returned an upfront amount while received is false.',
      );
    }

    if (received && amount <= 0) {
      throw _invalidResponse(
        'Backend returned an invalid received upfront amount.',
      );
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
      throw _invalidResponse('Schedule sequence must be greater than zero.');
    }

    if (amount <= 0) {
      throw _invalidResponse('Schedule amount must be greater than zero.');
    }

    if (periodEnd.isBefore(periodStart)) {
      throw _invalidResponse(
        'Schedule period end cannot be before period start.',
      );
    }

    if (status.trim().isEmpty) {
      throw _invalidResponse('Schedule status is required.');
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
      throw _invalidResponse('Backend share link is missing.');
    }

    if (codeAvailable && contractCode.trim().isEmpty) {
      throw _invalidResponse(
        'Backend marked the Contract Code as available but returned no code.',
      );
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
      monthlyRent: _readDouble(data, 'monthlyRent'),
      paymentFrequencyMonths: _readInt(data, 'paymentFrequencyMonths'),
      scheduledPaymentAmount: _readDouble(data, 'scheduledPaymentAmount'),
      startDate: _readDate(data, 'startDate'),
      endDate: _readDate(data, 'endDate'),
      upfront: upfront,
      schedule: List<RentalAuthoritativeScheduleItem>.unmodifiable(schedule),
      share: share,
      createdAt: _readDateTime(data, 'createdAt'),
    );

    result.validate();

    return result;
  }

  final String contractId;
  final String displayId;
  final String contractName;
  final RentalContractStatus status;
  final int revisionNumber;
  final double monthlyRent;
  final int paymentFrequencyMonths;
  final double scheduledPaymentAmount;
  final DateTime startDate;
  final DateTime endDate;
  final RentalAuthoritativeUpfrontResult upfront;
  final List<RentalAuthoritativeScheduleItem> schedule;
  final RentalContractShareResult share;
  final DateTime createdAt;

  void validate() {
    if (contractId.trim().isEmpty) {
      throw _invalidResponse('Created contract ID is missing.');
    }

    if (displayId.trim().isEmpty) {
      throw _invalidResponse('Created contract display ID is missing.');
    }

    if (contractName.trim().isEmpty) {
      throw _invalidResponse('Created contract name is missing.');
    }

    if (status != RentalContractStatus.draft) {
      throw _invalidResponse('Created contract must return DRAFT status.');
    }

    if (revisionNumber <= 0) {
      throw _invalidResponse(
        'Created contract revision must be greater than zero.',
      );
    }

    if (monthlyRent <= 0) {
      throw _invalidResponse(
        'Created contract monthly rent must be greater than zero.',
      );
    }

    if (!_supportedFrequency(paymentFrequencyMonths)) {
      throw _invalidResponse(
        'Created contract returned an unsupported payment frequency.',
      );
    }

    if (scheduledPaymentAmount <= 0) {
      throw _invalidResponse(
        'Created contract scheduled payment amount must be greater than zero.',
      );
    }

    if (!endDate.isAfter(startDate)) {
      throw _invalidResponse(
        'Created contract end date must be after the start date.',
      );
    }

    upfront.validate();
    share.validate();

    int previousSequence = 0;

    for (final RentalAuthoritativeScheduleItem item in schedule) {
      item.validate();

      if (item.sequence <= previousSequence) {
        throw _invalidResponse('Authoritative schedule sequence is invalid.');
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
      throw _invalidResponse('Resubmitted contract ID is missing.');
    }

    if (status != RentalContractStatus.waitingForTenantReview) {
      throw _invalidResponse(
        'Resubmitted contract must return WAITING_FOR_TENANT_REVIEW status.',
      );
    }

    if (revisionNumber <= 0) {
      throw _invalidResponse(
        'Resubmitted contract revision must be greater than zero.',
      );
    }

    if (scheduledPaymentAmount <= 0) {
      throw _invalidResponse(
        'Resubmitted scheduled payment amount must be greater than zero.',
      );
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
          'Review the contract details before continuing.',
    );
  }

  switch (expectedMode) {
    case RentalContractSubmissionMode.create:
      if (!draft.isCreateMode) {
        throw const RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message: 'A Create submission requires a Create-mode contract draft.',
        );
      }

    case RentalContractSubmissionMode.resubmit:
      if (!draft.isEditMode) {
        throw const RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message:
              'A Resubmit submission requires an Edit-mode contract draft.',
        );
      }

      final String contractId = draft.contractId?.trim() ?? '';

      if (contractId.isEmpty) {
        throw const RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidContractId,
          message: 'A valid contract ID is required for resubmission.',
        );
      }

      if (draft.sourceStatus != RentalContractStatus.returnedWithNotes) {
        throw const RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.stateConflict,
          message:
              'Only a contract returned with notes can be resubmitted from this flow.',
        );
      }

      final int? revisionNumber = draft.revisionNumber;

      if (revisionNumber == null || revisionNumber <= 0) {
        throw const RentalContractSubmissionFailure(
          type: RentalContractSubmissionFailureType.invalidDraft,
          message: 'A valid backend revision is required for resubmission.',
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
    throw _invalidResponse('A successful API response was expected.');
  }

  final String code = _readRequiredString(response, 'code');

  if (code != expectedCode) {
    throw _invalidResponse('Unexpected API response code: $code.');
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
    _ => throw _invalidResponse('Unsupported rental contract status: $value.'),
  };
}

int _paymentFrequencyMonths(RentalPaymentFrequency frequency) {
  return switch (frequency) {
    RentalPaymentFrequency.monthly => 1,
    RentalPaymentFrequency.everyThreeMonths => 3,
    RentalPaymentFrequency.everySixMonths => 6,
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
  return months == 1 || months == 3 || months == 6;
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

  throw _invalidResponse('Expected "$key" to be an object.');
}

List<Map<String, dynamic>> _readMapList(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is! List) {
    throw _invalidResponse('Expected "$key" to be a list.');
  }

  return value
      .map((dynamic item) {
        if (item is Map<String, dynamic>) {
          return item;
        }

        if (item is Map) {
          return Map<String, dynamic>.from(item);
        }

        throw _invalidResponse('Expected "$key" items to be objects.');
      })
      .toList(growable: false);
}

String _readRequiredString(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is String && value.trim().isNotEmpty) {
    return value.trim();
  }

  throw _invalidResponse('Expected "$key" to contain a value.');
}

bool _readBool(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is bool) {
    return value;
  }

  throw _invalidResponse('Expected "$key" to be a boolean.');
}

int _readInt(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is int) {
    return value;
  }

  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }

  throw _invalidResponse('Expected "$key" to be an integer.');
}

double _readDouble(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw _invalidResponse('Expected "$key" to be a number.');
}

DateTime _readDate(Map<String, dynamic> json, String key) {
  final String value = _readRequiredString(json, key);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw _invalidResponse('Expected "$key" to be a valid date.');
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime? _readNullableDate(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value == null) {
    return null;
  }

  if (value is! String || value.trim().isEmpty) {
    throw _invalidResponse('Expected "$key" to be null or a valid date.');
  }

  final DateTime? parsed = DateTime.tryParse(value.trim());

  if (parsed == null) {
    throw _invalidResponse('Expected "$key" to be a valid date.');
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime _readDateTime(Map<String, dynamic> json, String key) {
  final String value = _readRequiredString(json, key);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw _invalidResponse('Expected "$key" to be a valid timestamp.');
  }

  return parsed;
}

RentalContractSubmissionFailure _invalidResponse(String message) {
  return RentalContractSubmissionFailure(
    type: RentalContractSubmissionFailureType.inconsistentResponse,
    message: message,
  );
}
