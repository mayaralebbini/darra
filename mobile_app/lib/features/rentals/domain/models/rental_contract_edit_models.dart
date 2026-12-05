import 'package:darra_app/features/rentals/domain/models/rental_contract_attachment_models.dart';
import 'package:darra_app/core/localization/l10n.dart';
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
    this.pricing,
  });

  final String contractName;
  final DateTime startDate;
  final DateTime endDate;

  /// Price per pricing unit (the monthly rent for MONTH pricing).
  final double monthlyRent;

  /// MONTH billing frequency; null for DAY / WEEK pricing.
  final RentalPaymentFrequency? paymentFrequency;

  /// Generic pricing (absent in responses from pre-category backends).
  final RentalPricingInfo? pricing;

  RentalPricingUnit get pricingUnit =>
      pricing?.pricingUnit ?? RentalPricingUnit.month;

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

    final RentalPricingInfo pricing = RentalPricingInfo.fromJson(json);
    final bool monthly = pricing.isMonthly;

    return RentalContractEditContractData(
      contractName: _readRequiredString(json, 'contractName', path: 'contract'),
      startDate: _readRequiredDate(json, 'startDate', path: 'contract'),
      endDate: _readRequiredDate(json, 'endDate', path: 'contract'),
      monthlyRent: monthly
          ? _readRequiredDouble(json, 'monthlyRent', path: 'contract')
          : _readRequiredDouble(json, 'unitPrice', path: 'contract'),
      paymentFrequency: monthly
          ? _parsePaymentFrequency(
              _readRequiredInt(
                json,
                'paymentFrequencyMonths',
                path: 'contract',
              ),
            )
          : null,
      pricing: pricing,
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
    this.asset = const RentalAssetInfo.residential(),
  });

  final String name;

  /// Legacy residential type; null for non-residential categories.
  final RentalPropertyType? type;

  final RentalAssetInfo asset;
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
  final String description;

  factory RentalContractEditPropertyData.fromJson(Map<String, dynamic> json) {
    final RentalAssetInfo asset = RentalAssetInfo.fromJson(
      json,
      property: json,
    );

    return RentalContractEditPropertyData(
      name: _readRequiredString(json, 'name', path: 'property'),
      asset: asset,
      type: json['type'] == null
          ? null
          : _parsePropertyType(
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
      rooms: json['rooms'] == null
          ? null
          : _readRequiredInt(json, 'rooms', path: 'property'),
      bathrooms: json['bathrooms'] == null
          ? null
          : _readRequiredInt(json, 'bathrooms', path: 'property'),
      approximateAreaSqM: json['approximateAreaSqM'] == null
          ? null
          : _readRequiredDouble(json, 'approximateAreaSqM', path: 'property'),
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
    this.attachments = const <RentalContractAttachment>[],
    this.stagedAttachments = const <RentalContractAttachment>[],
  });

  /// Pages of the returned revision.
  final List<RentalContractAttachment> attachments;

  /// Landlord-only pages already staged for the next revision.
  final List<RentalContractAttachment> stagedAttachments;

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
      attachments: RentalContractAttachment.listFromJson(json['attachments']),
      stagedAttachments: RentalContractAttachment.listFromJson(
        json['stagedAttachments'],
      ),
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
      errors.add(L10n.current.editContractIdMissing);
    }

    if (displayId.trim().isEmpty) {
      errors.add(L10n.current.editContractDisplayIdMissing);
    }

    if (status != RentalContractStatus.returnedWithNotes) {
      errors.add(L10n.current.editNotReturnedWithNotes);
    }

    if (revisionNumber <= 0) {
      errors.add(L10n.current.editRevisionPositive);
    }

    if (!permissions.canEdit) {
      errors.add(L10n.current.editPermissionNotGranted);
    }

    if (latestTenantReturn.revisionNumber <= 0) {
      errors.add(L10n.current.editTenantReturnRevisionPositive);
    }

    if (latestTenantReturn.revisionNumber != revisionNumber) {
      errors.add(L10n.current.editTenantReturnRevisionMismatch);
    }

    if (!latestTenantReturn.hasNotes) {
      errors.add(L10n.current.editMustIncludeTenantNotes);
    }

    if (!serverPreview.isValid) {
      errors.add(L10n.current.editPaymentPreviewInvalid);
    }

    if (contract.contractName.trim().isEmpty) {
      errors.add(L10n.current.editContractNameMissing);
    }

    final bool sameDayAllowed = contract.pricingUnit == RentalPricingUnit.day;

    if (contract.endDate.isBefore(contract.startDate) ||
        (!sameDayAllowed && !contract.endDate.isAfter(contract.startDate))) {
      errors.add(L10n.current.editEndDateAfterStart);
    }

    if (contract.monthlyRent <= 0) {
      errors.add(L10n.current.monthlyRentPositive);
    }

    if (contract.upfrontReceived &&
        (contract.upfrontAmount == null || contract.upfrontAmount! <= 0)) {
      errors.add(L10n.current.editUpfrontPositive);
    }

    if (property.name.trim().isEmpty) {
      errors.add(L10n.current.editPropertyNameMissing);
    }

    if (property.governorate.trim().isEmpty) {
      errors.add(L10n.current.editGovernorateMissing);
    }

    if (property.cityArea.trim().isEmpty) {
      errors.add(L10n.current.editCityMissing);
    }

    if (property.detailedAddress.trim().isEmpty) {
      errors.add(L10n.current.editAddressMissing);
    }

    final RentalCategory category = property.asset.category;

    if (RentalCategoryRegistry.usesResidentialLayout(category) &&
        !RentalCategoryRegistry.roomsOptional(property.asset.subtype)) {
      if ((property.rooms ?? 0) <= 0) {
        errors.add(L10n.current.editRoomsPositive);
      }

      if ((property.bathrooms ?? 0) <= 0) {
        errors.add(L10n.current.editBathroomsPositive);
      }
    }

    if (RentalCategoryRegistry.usesArea(category) &&
        (property.approximateAreaSqM ?? 0) <= 0) {
      errors.add(L10n.current.propertyAreaPositive);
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
      category: property.asset.category,
      subtype: property.asset.subtype,
      pricingUnit: contract.pricingUnit,
      billingEveryUnits: contract.pricingUnit == RentalPricingUnit.month
          ? null
          : contract.pricing?.billingEveryUnits,
      securityDepositAmount: (contract.pricing?.securityDepositAmount ?? 0) > 0
          ? contract.pricing!.securityDepositAmount
          : null,
      attributes: Map<String, Object>.of(property.asset.attributes),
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
