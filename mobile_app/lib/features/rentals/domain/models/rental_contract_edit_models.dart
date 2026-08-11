import 'rental_contract_draft.dart';
import 'rental_home_models.dart';

class RentalContractEditPermissions {
  const RentalContractEditPermissions({required this.canEdit});

  final bool canEdit;

  factory RentalContractEditPermissions.fromJson(Map<String, dynamic> json) {
    return RentalContractEditPermissions(
      canEdit: _readRequiredBool(json, 'canEdit', path: 'permissions'),
    );
  }
}

class RentalContractEditServerPreview {
  const RentalContractEditServerPreview({
    required this.scheduledPaymentAmount,
    required this.fullMonthsCovered,
    required this.remainderAmount,
  });

  final double scheduledPaymentAmount;
  final int fullMonthsCovered;
  final double remainderAmount;

  factory RentalContractEditServerPreview.fromJson(Map<String, dynamic> json) {
    return RentalContractEditServerPreview(
      scheduledPaymentAmount: _readRequiredDouble(
        json,
        'scheduledPaymentAmount',
        path: 'calculatedPreview',
      ),
      fullMonthsCovered: _readRequiredInt(
        json,
        'fullMonthsCovered',
        path: 'calculatedPreview',
      ),
      remainderAmount: _readRequiredDouble(
        json,
        'remainderAmount',
        path: 'calculatedPreview',
      ),
    );
  }

  bool get isValid =>
      scheduledPaymentAmount >= 0 &&
      fullMonthsCovered >= 0 &&
      remainderAmount >= 0;
}

class RentalContractEditContractData {
  const RentalContractEditContractData({
    required this.contractName,
    required this.startDate,
    required this.endDate,
    required this.monthlyRent,
    required this.paymentFrequency,
    required this.description,
    required this.terms,
    required this.notes,
    required this.upfrontReceived,
    required this.upfrontAmount,
  });

  final String contractName;
  final DateTime startDate;
  final DateTime endDate;
  final double monthlyRent;
  final RentalPaymentFrequency paymentFrequency;

  final String description;
  final String terms;
  final String notes;

  final bool upfrontReceived;
  final double? upfrontAmount;

  factory RentalContractEditContractData.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> upfrontJson = _readRequiredMap(
      json,
      'upfront',
      path: 'contract',
    );

    final bool upfrontReceived = _readRequiredBool(
      upfrontJson,
      'received',
      path: 'contract.upfront',
    );

    final double? upfrontAmount = _readOptionalDouble(
      upfrontJson,
      'amount',
      path: 'contract.upfront',
    );

    return RentalContractEditContractData(
      contractName: _readRequiredString(json, 'contractName', path: 'contract'),
      startDate: _readRequiredDate(json, 'startDate', path: 'contract'),
      endDate: _readRequiredDate(json, 'endDate', path: 'contract'),
      monthlyRent: _readRequiredDouble(json, 'monthlyRent', path: 'contract'),
      paymentFrequency: _parsePaymentFrequency(
        _readRequiredInt(json, 'paymentFrequencyMonths', path: 'contract'),
      ),
      description: _readOptionalString(json, 'description'),
      terms: _readOptionalString(json, 'terms'),
      notes: _readOptionalString(json, 'notes'),
      upfrontReceived: upfrontReceived,
      upfrontAmount: upfrontReceived ? upfrontAmount : null,
    );
  }
}

class RentalContractEditPropertyData {
  const RentalContractEditPropertyData({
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

  final String name;
  final RentalPropertyType type;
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

  factory RentalContractEditPropertyData.fromJson(Map<String, dynamic> json) {
    return RentalContractEditPropertyData(
      name: _readRequiredString(json, 'name', path: 'property'),
      type: _parsePropertyType(
        _readRequiredString(json, 'type', path: 'property'),
      ),
      governorate: _readRequiredString(json, 'governorate', path: 'property'),
      cityArea: _readRequiredString(json, 'cityArea', path: 'property'),
      detailedAddress: _readRequiredString(
        json,
        'detailedAddress',
        path: 'property',
      ),
      buildingNumber: _readOptionalString(json, 'buildingNumber'),
      floorNumber: _readOptionalString(json, 'floorNumber'),
      unitNumber: _readOptionalString(json, 'unitNumber'),
      rooms: _readRequiredInt(json, 'rooms', path: 'property'),
      bathrooms: _readRequiredInt(json, 'bathrooms', path: 'property'),
      approximateAreaSqM: _readRequiredDouble(
        json,
        'approximateAreaSqM',
        path: 'property',
      ),
      furnished: _readRequiredBool(json, 'furnished', path: 'property'),
      description: _readOptionalString(json, 'description'),
    );
  }
}

class RentalContractEditData {
  const RentalContractEditData({
    required this.contractId,
    required this.displayId,
    required this.status,
    required this.revisionNumber,
    required this.contract,
    required this.property,
    required this.serverPreview,
    required this.latestTenantReturn,
    required this.permissions,
  });

  final String contractId;
  final String displayId;
  final RentalContractStatus status;
  final int revisionNumber;

  final RentalContractEditContractData contract;
  final RentalContractEditPropertyData property;

  /// Preview returned by the backend at load time.
  ///
  /// Flutter may calculate an equivalent preview while the user edits,
  /// but this value represents the last backend-confirmed revision only.
  final RentalContractEditServerPreview serverPreview;

  final RentalTenantReturnContext latestTenantReturn;
  final RentalContractEditPermissions permissions;

  factory RentalContractEditData.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> contractJson = _readRequiredMap(
      json,
      'contract',
      path: 'data',
    );

    final Map<String, dynamic> propertyJson = _readRequiredMap(
      json,
      'property',
      path: 'data',
    );

    final Map<String, dynamic> previewJson = _readRequiredMap(
      json,
      'calculatedPreview',
      path: 'data',
    );

    final Map<String, dynamic> tenantReturnJson = _readRequiredMap(
      json,
      'latestTenantReturn',
      path: 'data',
    );

    final Map<String, dynamic> permissionsJson = _readRequiredMap(
      json,
      'permissions',
      path: 'data',
    );

    return RentalContractEditData(
      contractId: _readRequiredString(json, 'contractId', path: 'data'),
      displayId: _readRequiredString(json, 'displayId', path: 'data'),
      status: _parseContractStatus(
        _readRequiredString(json, 'status', path: 'data'),
      ),
      revisionNumber: _readRequiredInt(json, 'revisionNumber', path: 'data'),
      contract: RentalContractEditContractData.fromJson(contractJson),
      property: RentalContractEditPropertyData.fromJson(propertyJson),
      serverPreview: RentalContractEditServerPreview.fromJson(previewJson),
      latestTenantReturn: RentalTenantReturnContext(
        revisionNumber: _readRequiredInt(
          tenantReturnJson,
          'revisionNumber',
          path: 'latestTenantReturn',
        ),
        notes: _readRequiredString(
          tenantReturnJson,
          'notes',
          path: 'latestTenantReturn',
        ),
        returnedAt: _readRequiredDateTime(
          tenantReturnJson,
          'returnedAt',
          path: 'latestTenantReturn',
        ),
      ),
      permissions: RentalContractEditPermissions.fromJson(permissionsJson),
    );
  }

  /// Accepts the complete API envelope documented in
  /// GET /api/rentals/contracts/:contractId/edit.
  factory RentalContractEditData.fromApiResponse(Map<String, dynamic> json) {
    final dynamic success = json['success'];

    if (success is! bool || !success) {
      throw const RentalContractEditDataException(
        'The edit API response was not successful.',
      );
    }

    final Map<String, dynamic> data = _readRequiredMap(
      json,
      'data',
      path: 'response',
    );

    return RentalContractEditData.fromJson(data);
  }

  List<String> validate() {
    final List<String> errors = <String>[];

    if (contractId.trim().isEmpty) {
      errors.add('Contract ID is missing.');
    }

    if (displayId.trim().isEmpty) {
      errors.add('Contract display ID is missing.');
    }

    if (status != RentalContractStatus.returnedWithNotes) {
      errors.add('The contract is not in RETURNED_WITH_NOTES state.');
    }

    if (revisionNumber <= 0) {
      errors.add('Revision number must be greater than zero.');
    }

    if (!permissions.canEdit) {
      errors.add('The backend did not grant landlord edit permission.');
    }

    if (latestTenantReturn.revisionNumber <= 0) {
      errors.add('Tenant return revision number must be greater than zero.');
    }

    if (latestTenantReturn.revisionNumber != revisionNumber) {
      errors.add(
        'Tenant return revision does not match the editable revision.',
      );
    }

    if (!latestTenantReturn.hasNotes) {
      errors.add('Returned contract must include the latest tenant notes.');
    }

    if (!serverPreview.isValid) {
      errors.add('Backend payment preview is invalid.');
    }

    if (contract.contractName.trim().isEmpty) {
      errors.add('Contract name is missing.');
    }

    if (!contract.endDate.isAfter(contract.startDate)) {
      errors.add('Contract end date must be after the start date.');
    }

    if (contract.monthlyRent <= 0) {
      errors.add('Monthly rent must be greater than zero.');
    }

    if (contract.upfrontReceived &&
        (contract.upfrontAmount == null || contract.upfrontAmount! <= 0)) {
      errors.add(
        'Upfront amount must be greater than zero when marked as received.',
      );
    }

    if (property.name.trim().isEmpty) {
      errors.add('Property name is missing.');
    }

    if (property.governorate.trim().isEmpty) {
      errors.add('Property governorate is missing.');
    }

    if (property.cityArea.trim().isEmpty) {
      errors.add('Property city or area is missing.');
    }

    if (property.detailedAddress.trim().isEmpty) {
      errors.add('Detailed property address is missing.');
    }

    if (property.rooms <= 0) {
      errors.add('Property rooms must be greater than zero.');
    }

    if (property.bathrooms <= 0) {
      errors.add('Property bathrooms must be greater than zero.');
    }

    if (property.approximateAreaSqM <= 0) {
      errors.add('Property area must be greater than zero.');
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  RentalContractDraft toDraft() {
    final List<String> errors = validate();

    if (errors.isNotEmpty) {
      throw RentalContractEditDataException(errors.join(' '));
    }

    return RentalContractDraft.edit(
      contractId: contractId,
      displayId: displayId,
      sourceStatus: status,
      revisionNumber: revisionNumber,
      contractName: contract.contractName,
      startDate: contract.startDate,
      endDate: contract.endDate,
      monthlyRent: contract.monthlyRent,
      paymentFrequency: contract.paymentFrequency,
      description: contract.description,
      terms: contract.terms,
      notes: contract.notes,
      propertyName: property.name,
      propertyType: property.type,
      governorate: property.governorate,
      cityArea: property.cityArea,
      detailedAddress: property.detailedAddress,
      buildingNumber: property.buildingNumber,
      floorNumber: property.floorNumber,
      unitNumber: property.unitNumber,
      rooms: property.rooms,
      bathrooms: property.bathrooms,
      approximateAreaSqM: property.approximateAreaSqM,
      furnished: property.furnished,
      propertyDescription: property.description,
      upfrontReceived: contract.upfrontReceived,
      upfrontAmount: contract.upfrontAmount,
      latestTenantReturn: latestTenantReturn,
    );
  }
}

class RentalContractEditDataException implements Exception {
  const RentalContractEditDataException(this.message);

  final String message;

  @override
  String toString() {
    return 'RentalContractEditDataException: $message';
  }
}

RentalPaymentFrequency _parsePaymentFrequency(int months) {
  final RentalPaymentFrequency? frequency = RentalPaymentFrequency.fromMonths(
    months,
  );

  if (frequency == null) {
    throw RentalContractEditDataException(
      'Unsupported payment frequency: $months.',
    );
  }

  return frequency;
}

RentalPropertyType _parsePropertyType(String value) {
  switch (value.trim().toUpperCase()) {
    case 'APARTMENT':
      return RentalPropertyType.apartment;

    case 'STUDIO':
      return RentalPropertyType.studio;

    case 'HOUSE':
      return RentalPropertyType.house;

    case 'VILLA':
      return RentalPropertyType.villa;

    case 'OTHER':
      return RentalPropertyType.other;

    default:
      throw RentalContractEditDataException(
        'Unsupported property type: $value.',
      );
  }
}

RentalContractStatus _parseContractStatus(String value) {
  switch (value.trim().toUpperCase()) {
    case 'DRAFT':
      return RentalContractStatus.draft;

    case 'WAITING_FOR_TENANT_VERIFICATION':
      return RentalContractStatus.waitingForTenantVerification;

    case 'TENANT_VERIFICATION_REJECTED':
      return RentalContractStatus.tenantVerificationRejected;

    case 'WAITING_FOR_TENANT_REVIEW':
      return RentalContractStatus.waitingForTenantReview;

    case 'RETURNED_WITH_NOTES':
      return RentalContractStatus.returnedWithNotes;

    case 'APPROVED':
      return RentalContractStatus.approved;

    case 'READY_TO_START':
      return RentalContractStatus.readyToStart;

    case 'ACTIVE':
      return RentalContractStatus.active;

    case 'EXPIRED':
      return RentalContractStatus.expired;

    case 'TERMINATION_REQUESTED':
      return RentalContractStatus.terminationRequested;

    case 'TERMINATION_REJECTED':
      return RentalContractStatus.terminationRejected;

    case 'TERMINATED':
      return RentalContractStatus.terminated;

    case 'CANCELLED':
      return RentalContractStatus.cancelled;

    default:
      throw RentalContractEditDataException(
        'Unsupported rental contract status: $value.',
      );
  }
}

Map<String, dynamic> _readRequiredMap(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }

  throw RentalContractEditDataException('Expected $path.$key to be an object.');
}

String _readRequiredString(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value is String && value.trim().isNotEmpty) {
    return value;
  }

  throw RentalContractEditDataException(
    'Expected $path.$key to be a non-empty string.',
  );
}

String _readOptionalString(Map<String, dynamic> json, String key) {
  final dynamic value = json[key];

  if (value == null) {
    return '';
  }

  if (value is String) {
    return value;
  }

  throw RentalContractEditDataException('Expected $key to be a string.');
}

bool _readRequiredBool(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value is bool) {
    return value;
  }

  throw RentalContractEditDataException('Expected $path.$key to be a boolean.');
}

int _readRequiredInt(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value is int) {
    return value;
  }

  if (value is num && value.isFinite) {
    final int converted = value.toInt();

    if (converted.toDouble() == value.toDouble()) {
      return converted;
    }
  }

  throw RentalContractEditDataException(
    'Expected $path.$key to be an integer.',
  );
}

double _readRequiredDouble(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw RentalContractEditDataException(
    'Expected $path.$key to be a finite number.',
  );
}

double? _readOptionalDouble(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final dynamic value = json[key];

  if (value == null) {
    return null;
  }

  if (value is num && value.isFinite) {
    return value.toDouble();
  }

  throw RentalContractEditDataException(
    'Expected $path.$key to be a finite number or null.',
  );
}

DateTime _readRequiredDate(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final String value = _readRequiredString(json, key, path: path);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw RentalContractEditDataException(
      'Expected $path.$key to be a valid ISO date.',
    );
  }

  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime _readRequiredDateTime(
  Map<String, dynamic> json,
  String key, {
  required String path,
}) {
  final String value = _readRequiredString(json, key, path: path);

  final DateTime? parsed = DateTime.tryParse(value);

  if (parsed == null) {
    throw RentalContractEditDataException(
      'Expected $path.$key to be a valid ISO date-time.',
    );
  }

  return parsed;
}
