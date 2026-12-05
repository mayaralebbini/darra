import 'package:darra_app/core/localization/l10n.dart';

/// Rental categories, asset subtypes, pricing units and category attribute
/// rules.
///
/// The NestJS backend (`src/rentals/rental-category.registry.ts`, exposed at
/// `GET /api/rentals/categories`) is authoritative. This file only mirrors
/// the same machine-readable codes and rules so RNT-02 can give instant
/// inline feedback; every rule is re-validated by the backend.

enum RentalCategory { residential, commercial, vehicle, machinery }

extension RentalCategoryX on RentalCategory {
  String get apiValue {
    return switch (this) {
      RentalCategory.residential => 'RESIDENTIAL',
      RentalCategory.commercial => 'COMMERCIAL',
      RentalCategory.vehicle => 'VEHICLE',
      RentalCategory.machinery => 'MACHINERY',
    };
  }

  String get label {
    final AppLocalizations l10n = L10n.current;

    return switch (this) {
      RentalCategory.residential => l10n.rentalCategoryResidential,
      RentalCategory.commercial => l10n.rentalCategoryCommercial,
      RentalCategory.vehicle => l10n.rentalCategoryVehicle,
      RentalCategory.machinery => l10n.rentalCategoryMachinery,
    };
  }

  String get pickerDescription {
    final AppLocalizations l10n = L10n.current;

    return switch (this) {
      RentalCategory.residential => l10n.rentalCategoryResidentialHint,
      RentalCategory.commercial => l10n.rentalCategoryCommercialHint,
      RentalCategory.vehicle => l10n.rentalCategoryVehicleHint,
      RentalCategory.machinery => l10n.rentalCategoryMachineryHint,
    };
  }

  static RentalCategory? fromApiValue(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'RESIDENTIAL' => RentalCategory.residential,
      'COMMERCIAL' => RentalCategory.commercial,
      'VEHICLE' => RentalCategory.vehicle,
      'MACHINERY' => RentalCategory.machinery,
      _ => null,
    };
  }
}

enum RentalAssetSubtype {
  apartment,
  studio,
  house,
  villa,
  chaletFarm,
  shop,
  office,
  warehouse,
  showroom,
  car,
  pickupVan,
  excavator,
  loader,
  bulldozer,
  crane,
  forklift,
  generator,
  concreteMixer,
  other,
}

extension RentalAssetSubtypeX on RentalAssetSubtype {
  String get apiValue {
    return switch (this) {
      RentalAssetSubtype.apartment => 'APARTMENT',
      RentalAssetSubtype.studio => 'STUDIO',
      RentalAssetSubtype.house => 'HOUSE',
      RentalAssetSubtype.villa => 'VILLA',
      RentalAssetSubtype.chaletFarm => 'CHALET_FARM',
      RentalAssetSubtype.shop => 'SHOP',
      RentalAssetSubtype.office => 'OFFICE',
      RentalAssetSubtype.warehouse => 'WAREHOUSE',
      RentalAssetSubtype.showroom => 'SHOWROOM',
      RentalAssetSubtype.car => 'CAR',
      RentalAssetSubtype.pickupVan => 'PICKUP_VAN',
      RentalAssetSubtype.excavator => 'EXCAVATOR',
      RentalAssetSubtype.loader => 'LOADER',
      RentalAssetSubtype.bulldozer => 'BULLDOZER',
      RentalAssetSubtype.crane => 'CRANE',
      RentalAssetSubtype.forklift => 'FORKLIFT',
      RentalAssetSubtype.generator => 'GENERATOR',
      RentalAssetSubtype.concreteMixer => 'CONCRETE_MIXER',
      RentalAssetSubtype.other => 'OTHER',
    };
  }

  String get label {
    final AppLocalizations l10n = L10n.current;

    return switch (this) {
      RentalAssetSubtype.apartment => l10n.propertyApartment,
      RentalAssetSubtype.studio => l10n.propertyStudio,
      RentalAssetSubtype.house => l10n.propertyHouse,
      RentalAssetSubtype.villa => l10n.propertyVilla,
      RentalAssetSubtype.chaletFarm => l10n.subtypeChaletFarm,
      RentalAssetSubtype.shop => l10n.subtypeShop,
      RentalAssetSubtype.office => l10n.subtypeOffice,
      RentalAssetSubtype.warehouse => l10n.subtypeWarehouse,
      RentalAssetSubtype.showroom => l10n.subtypeShowroom,
      RentalAssetSubtype.car => l10n.subtypeCar,
      RentalAssetSubtype.pickupVan => l10n.subtypePickupVan,
      RentalAssetSubtype.excavator => l10n.subtypeExcavator,
      RentalAssetSubtype.loader => l10n.subtypeLoader,
      RentalAssetSubtype.bulldozer => l10n.subtypeBulldozer,
      RentalAssetSubtype.crane => l10n.subtypeCrane,
      RentalAssetSubtype.forklift => l10n.subtypeForklift,
      RentalAssetSubtype.generator => l10n.subtypeGenerator,
      RentalAssetSubtype.concreteMixer => l10n.subtypeConcreteMixer,
      RentalAssetSubtype.other => l10n.propertyOther,
    };
  }

  static RentalAssetSubtype? fromApiValue(String? value) {
    final String normalized = value?.trim().toUpperCase() ?? '';

    for (final RentalAssetSubtype subtype in RentalAssetSubtype.values) {
      if (subtype.apiValue == normalized) {
        return subtype;
      }
    }

    return null;
  }
}

enum RentalPricingUnit { day, week, month }

extension RentalPricingUnitX on RentalPricingUnit {
  String get apiValue {
    return switch (this) {
      RentalPricingUnit.day => 'DAY',
      RentalPricingUnit.week => 'WEEK',
      RentalPricingUnit.month => 'MONTH',
    };
  }

  /// Segmented selector label (Daily / Weekly / Monthly).
  String get label {
    final AppLocalizations l10n = L10n.current;

    return switch (this) {
      RentalPricingUnit.day => l10n.pricingUnitDay,
      RentalPricingUnit.week => l10n.pricingUnitWeek,
      RentalPricingUnit.month => l10n.pricingUnitMonth,
    };
  }

  /// Price label (Daily price / Weekly price / Monthly rent).
  String get priceLabel {
    final AppLocalizations l10n = L10n.current;

    return switch (this) {
      RentalPricingUnit.day => l10n.dailyPrice,
      RentalPricingUnit.week => l10n.weeklyPrice,
      RentalPricingUnit.month => l10n.monthlyRentTitle,
    };
  }

  static RentalPricingUnit? fromApiValue(String? value) {
    return switch (value?.trim().toUpperCase()) {
      'DAY' => RentalPricingUnit.day,
      'WEEK' => RentalPricingUnit.week,
      'MONTH' => RentalPricingUnit.month,
      _ => null,
    };
  }
}

/// Contract length and billing rules (mirrors the backend registry).
abstract final class RentalPricingRules {
  static const int dayMinDays = 1;
  static const int dayMaxDays = 90;
  static const int daySinglePaymentMaxDays = 30;
  static const List<int> dayBilling = <int>[7, 30];

  static const int weekMinDays = 7;
  static const int weekMaxDays = 366;
  static const int weekSinglePaymentMaxDays = 28;
  static const List<int> weekBilling = <int>[1, 2];

  static const List<int> monthBilling = <int>[1, 3, 6];
  static const List<int> commercialMonthBilling = <int>[1, 3, 6, 12];

  static int minDays(RentalPricingUnit unit) {
    return switch (unit) {
      RentalPricingUnit.day => dayMinDays,
      RentalPricingUnit.week => weekMinDays,
      RentalPricingUnit.month => 1,
    };
  }

  static int? maxDays(RentalPricingUnit unit) {
    return switch (unit) {
      RentalPricingUnit.day => dayMaxDays,
      RentalPricingUnit.week => weekMaxDays,
      RentalPricingUnit.month => null,
    };
  }

  /// Contracts up to this length are one payment on the start date.
  static int? singlePaymentMaxDays(RentalPricingUnit unit) {
    return switch (unit) {
      RentalPricingUnit.day => daySinglePaymentMaxDays,
      RentalPricingUnit.week => weekSinglePaymentMaxDays,
      RentalPricingUnit.month => null,
    };
  }

  static List<int> billingOptions(
    RentalCategory category,
    RentalPricingUnit unit,
  ) {
    return switch (unit) {
      RentalPricingUnit.day => dayBilling,
      RentalPricingUnit.week => weekBilling,
      RentalPricingUnit.month =>
        category == RentalCategory.commercial
            ? commercialMonthBilling
            : monthBilling,
    };
  }
}

enum RentalAttributeType { boolean, integer, decimal, text, choice }

enum RentalAttributeSection { details, terms }

/// One category-specific field stored in the snapshot `attributes` object.
class RentalAttributeField {
  const RentalAttributeField({
    required this.key,
    required this.type,
    required this.section,
    this.required = false,
    this.min,
    this.max,
    this.maxIsNextYear = false,
    this.minLength = 1,
    this.maxLength,
    this.options = const <String>[],
    this.subtypes,
    this.whenKey,
    this.whenEquals,
    this.whenPresent = false,
    this.isMoney = false,
  });

  final String key;
  final RentalAttributeType type;
  final RentalAttributeSection section;
  final bool required;
  final num? min;
  final num? max;
  final bool maxIsNextYear;
  final int minLength;
  final int? maxLength;
  final List<String> options;

  /// Allowed only for these subtypes (all subtypes when null).
  final List<RentalAssetSubtype>? subtypes;

  /// Allowed only while attribute [whenKey] equals [whenEquals], or is
  /// present when [whenPresent] is true.
  final String? whenKey;
  final bool? whenEquals;
  final bool whenPresent;

  /// Displayed with the JOD currency suffix.
  final bool isMoney;

  num? resolvedMax(DateTime now) {
    return maxIsNextYear ? now.year + 1 : max;
  }

  bool appliesTo(RentalAssetSubtype? subtype) {
    return subtypes == null || (subtype != null && subtypes!.contains(subtype));
  }

  bool conditionHolds(Map<String, Object> values) {
    final String? dependency = whenKey;

    if (dependency == null) {
      return true;
    }

    if (whenPresent) {
      return values[dependency] != null;
    }

    return values[dependency] == whenEquals;
  }
}

const List<String> _responsibleParty = <String>['RENTER', 'OWNER'];

/// Category registry mirror (codes and rules only; labels are l10n).
abstract final class RentalCategoryRegistry {
  static List<RentalAssetSubtype> subtypes(RentalCategory category) {
    return switch (category) {
      RentalCategory.residential => const <RentalAssetSubtype>[
        RentalAssetSubtype.apartment,
        RentalAssetSubtype.studio,
        RentalAssetSubtype.house,
        RentalAssetSubtype.villa,
        RentalAssetSubtype.chaletFarm,
        RentalAssetSubtype.other,
      ],
      RentalCategory.commercial => const <RentalAssetSubtype>[
        RentalAssetSubtype.shop,
        RentalAssetSubtype.office,
        RentalAssetSubtype.warehouse,
        RentalAssetSubtype.showroom,
        RentalAssetSubtype.other,
      ],
      RentalCategory.vehicle => const <RentalAssetSubtype>[
        RentalAssetSubtype.car,
        RentalAssetSubtype.pickupVan,
        RentalAssetSubtype.other,
      ],
      RentalCategory.machinery => const <RentalAssetSubtype>[
        RentalAssetSubtype.excavator,
        RentalAssetSubtype.loader,
        RentalAssetSubtype.bulldozer,
        RentalAssetSubtype.crane,
        RentalAssetSubtype.forklift,
        RentalAssetSubtype.generator,
        RentalAssetSubtype.concreteMixer,
        RentalAssetSubtype.other,
      ],
    };
  }

  static List<RentalPricingUnit> pricingUnits(
    RentalCategory category,
    RentalAssetSubtype? subtype,
  ) {
    return switch (category) {
      RentalCategory.residential =>
        subtype == RentalAssetSubtype.chaletFarm
            ? RentalPricingUnit.values
            : const <RentalPricingUnit>[RentalPricingUnit.month],
      RentalCategory.commercial => const <RentalPricingUnit>[
        RentalPricingUnit.month,
      ],
      RentalCategory.vehicle => RentalPricingUnit.values,
      RentalCategory.machinery => RentalPricingUnit.values,
    };
  }

  /// Whether the category may offer more than one pricing unit (shows the
  /// pricing unit selector in RNT-02).
  static bool hasMultipleUnits(
    RentalCategory category,
    RentalAssetSubtype? subtype,
  ) {
    return pricingUnits(category, subtype).length > 1;
  }

  /// Rooms / bathrooms / furnished.
  static bool usesResidentialLayout(RentalCategory category) {
    return category == RentalCategory.residential;
  }

  /// Approximate area column.
  static bool usesArea(RentalCategory category) {
    return category == RentalCategory.residential ||
        category == RentalCategory.commercial;
  }

  /// Building / floor / unit number columns.
  static bool usesBuildingAddress(RentalCategory category) {
    return category == RentalCategory.residential ||
        category == RentalCategory.commercial;
  }

  static bool roomsOptional(RentalAssetSubtype? subtype) {
    return subtype == RentalAssetSubtype.chaletFarm;
  }

  static List<RentalAttributeField> fields(RentalCategory category) {
    return switch (category) {
      RentalCategory.residential => _residential,
      RentalCategory.commercial => _commercial,
      RentalCategory.vehicle => _vehicle,
      RentalCategory.machinery => _machinery,
    };
  }

  static RentalAttributeField? field(RentalCategory category, String key) {
    for (final RentalAttributeField item in fields(category)) {
      if (item.key == key) {
        return item;
      }
    }

    return null;
  }

  /// Fields of [section] that apply to [subtype] and whose condition holds.
  static List<RentalAttributeField> visibleFields(
    RentalCategory category,
    RentalAssetSubtype? subtype,
    RentalAttributeSection section,
    Map<String, Object> values,
  ) {
    return fields(category)
        .where(
          (RentalAttributeField item) =>
              item.section == section &&
              item.appliesTo(subtype) &&
              item.conditionHolds(values),
        )
        .toList(growable: false);
  }

  /// Drops values that no longer apply (subtype change, condition change,
  /// unknown keys) so the payload always matches the backend rules.
  static Map<String, Object> prune(
    RentalCategory category,
    RentalAssetSubtype? subtype,
    Map<String, Object> values,
  ) {
    final Map<String, Object> result = <String, Object>{};

    for (final RentalAttributeField item in fields(category)) {
      final Object? value = values[item.key];

      if (value == null || !item.appliesTo(subtype)) {
        continue;
      }

      if (!item.conditionHolds(result)) {
        continue;
      }

      result[item.key] = value;
    }

    return result;
  }

  /// Required yes/no fields always carry an explicit value so the switch
  /// shown in RNT-02 matches what is sent (operator cost defaults to
  /// "included", every other required switch to "no").
  static Map<String, Object> withDefaults(
    RentalCategory category,
    RentalAssetSubtype? subtype,
    Map<String, Object> values,
  ) {
    final Map<String, Object> result = Map<String, Object>.of(values);

    for (final RentalAttributeField item in fields(category)) {
      if (item.type != RentalAttributeType.boolean ||
          !item.required ||
          result[item.key] != null ||
          !item.appliesTo(subtype) ||
          !item.conditionHolds(result)) {
        continue;
      }

      result[item.key] = item.key == 'operatorCostIncluded';
    }

    return prune(category, subtype, result);
  }

  /// Returns field errors keyed by attribute key.
  static Map<String, String> validate(
    RentalCategory category,
    RentalAssetSubtype? subtype,
    Map<String, Object> values, {
    DateTime? now,
  }) {
    final DateTime clock = now ?? DateTime.now();
    final AppLocalizations l10n = L10n.current;
    final Map<String, String> errors = <String, String>{};
    final Map<String, Object> accepted = <String, Object>{};

    for (final RentalAttributeField item in fields(category)) {
      if (!item.appliesTo(subtype) || !item.conditionHolds(accepted)) {
        continue;
      }

      final Object? value = values[item.key];

      if (value == null) {
        if (item.required) {
          errors[item.key] = l10n.attributeRequired;
        }

        continue;
      }

      final bool valid = switch (item.type) {
        RentalAttributeType.boolean => value is bool,
        RentalAttributeType.choice =>
          value is String && item.options.contains(value),
        RentalAttributeType.text =>
          value is String &&
              value.trim().length >= item.minLength &&
              (item.maxLength == null ||
                  value.trim().length <= item.maxLength!),
        RentalAttributeType.integer =>
          value is int &&
              (item.min == null || value >= item.min!) &&
              (item.resolvedMax(clock) == null ||
                  value <= item.resolvedMax(clock)!),
        RentalAttributeType.decimal =>
          value is num &&
              value.isFinite &&
              (item.min == null || value >= item.min!) &&
              (item.max == null || value <= item.max!) &&
              _hasAtMostTwoDecimals(value),
      };

      if (!valid) {
        errors[item.key] = _rangeMessage(item, clock);
        continue;
      }

      accepted[item.key] = value;
    }

    return errors;
  }

  static String _rangeMessage(RentalAttributeField item, DateTime now) {
    final AppLocalizations l10n = L10n.current;
    final num? max = item.resolvedMax(now);

    if ((item.type == RentalAttributeType.integer ||
            item.type == RentalAttributeType.decimal) &&
        item.min != null &&
        max != null) {
      return l10n.attributeRange(_plain(item.min!), _plain(max));
    }

    if (item.type == RentalAttributeType.text && item.maxLength != null) {
      return l10n.attributeMaxLength(item.maxLength!);
    }

    return l10n.attributeInvalid;
  }

  static String _plain(num value) {
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  static bool _hasAtMostTwoDecimals(num value) {
    final double scaled = value * 100;

    return (scaled - scaled.roundToDouble()).abs() < 0.000001;
  }

  static const List<RentalAttributeField> _residential = <RentalAttributeField>[
    RentalAttributeField(
      key: 'maxGuests',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      min: 1,
      max: 500,
      subtypes: <RentalAssetSubtype>[RentalAssetSubtype.chaletFarm],
    ),
    RentalAttributeField(
      key: 'hasPool',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.details,
      subtypes: <RentalAssetSubtype>[RentalAssetSubtype.chaletFarm],
    ),
  ];

  static const List<RentalAttributeField> _commercial = <RentalAttributeField>[
    RentalAttributeField(
      key: 'floorLevel',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.details,
      options: <String>['GROUND', 'MEZZANINE', 'BASEMENT', 'UPPER'],
    ),
    RentalAttributeField(
      key: 'frontageWidthM',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.details,
      min: 0.01,
      max: 1000,
      subtypes: <RentalAssetSubtype>[
        RentalAssetSubtype.shop,
        RentalAssetSubtype.showroom,
      ],
    ),
    RentalAttributeField(
      key: 'streetFacing',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.details,
    ),
    RentalAttributeField(
      key: 'permittedActivity',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      minLength: 2,
      maxLength: 200,
    ),
    RentalAttributeField(
      key: 'keyMoneyAmount',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.details,
      min: 0,
      max: 9999999999.99,
      isMoney: true,
    ),
    RentalAttributeField(
      key: 'annualIncreasePercent',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.details,
      min: 0,
      max: 100,
    ),
    RentalAttributeField(
      key: 'separateMeters',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.details,
    ),
    RentalAttributeField(
      key: 'signageAllowed',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.details,
    ),
    RentalAttributeField(
      key: 'businessLicenseBy',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.details,
      options: <String>['TENANT', 'OWNER'],
    ),
  ];

  static const List<RentalAttributeField> _vehicle = <RentalAttributeField>[
    RentalAttributeField(
      key: 'make',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      maxLength: 60,
    ),
    RentalAttributeField(
      key: 'model',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      maxLength: 60,
    ),
    RentalAttributeField(
      key: 'year',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      required: true,
      min: 1980,
      maxIsNextYear: true,
    ),
    RentalAttributeField(
      key: 'plateNumber',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      maxLength: 20,
    ),
    RentalAttributeField(
      key: 'color',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      maxLength: 30,
    ),
    RentalAttributeField(
      key: 'transmission',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.details,
      options: <String>['AUTOMATIC', 'MANUAL'],
    ),
    RentalAttributeField(
      key: 'fuelType',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.details,
      options: <String>['PETROL', 'DIESEL', 'HYBRID', 'ELECTRIC'],
    ),
    RentalAttributeField(
      key: 'seats',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      min: 1,
      max: 60,
    ),
    RentalAttributeField(
      key: 'odometerKm',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      required: true,
      min: 0,
      max: 2000000,
    ),
    RentalAttributeField(
      key: 'includedKmPerDay',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.terms,
      min: 1,
      max: 5000,
    ),
    RentalAttributeField(
      key: 'extraKmFee',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.terms,
      min: 0,
      max: 1000,
      whenKey: 'includedKmPerDay',
      whenPresent: true,
      isMoney: true,
    ),
    RentalAttributeField(
      key: 'fuelPolicy',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.terms,
      options: <String>['SAME_LEVEL', 'FULL_TO_FULL'],
    ),
    RentalAttributeField(
      key: 'insuranceType',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.terms,
      options: <String>['THIRD_PARTY', 'COMPREHENSIVE'],
    ),
    RentalAttributeField(
      key: 'trafficFinesPaidBy',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.terms,
      options: _responsibleParty,
    ),
    RentalAttributeField(
      key: 'minimumDriverAge',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.terms,
      min: 16,
      max: 99,
    ),
    RentalAttributeField(
      key: 'deliveryIncluded',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.terms,
    ),
  ];

  static const List<RentalAttributeField> _machinery = <RentalAttributeField>[
    RentalAttributeField(
      key: 'make',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      maxLength: 60,
    ),
    RentalAttributeField(
      key: 'model',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      required: true,
      maxLength: 60,
    ),
    RentalAttributeField(
      key: 'year',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      min: 1960,
      maxIsNextYear: true,
    ),
    RentalAttributeField(
      key: 'serialNumber',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.details,
      maxLength: 60,
    ),
    RentalAttributeField(
      key: 'capacityValue',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.details,
      min: 0.01,
      max: 100000,
    ),
    RentalAttributeField(
      key: 'capacityUnit',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.details,
      required: true,
      options: <String>['TONS', 'CUBIC_METERS', 'KVA', 'METERS_REACH'],
      whenKey: 'capacityValue',
      whenPresent: true,
    ),
    RentalAttributeField(
      key: 'hourMeterAtHandover',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.details,
      min: 0,
      max: 1000000,
    ),
    RentalAttributeField(
      key: 'operatorIncluded',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.terms,
      required: true,
    ),
    RentalAttributeField(
      key: 'operatorCostIncluded',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.terms,
      required: true,
      whenKey: 'operatorIncluded',
      whenEquals: true,
    ),
    RentalAttributeField(
      key: 'operatorDailyCost',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.terms,
      required: true,
      min: 0.01,
      max: 100000,
      whenKey: 'operatorCostIncluded',
      whenEquals: false,
      isMoney: true,
    ),
    RentalAttributeField(
      key: 'maxHoursPerDay',
      type: RentalAttributeType.integer,
      section: RentalAttributeSection.terms,
      min: 1,
      max: 24,
    ),
    RentalAttributeField(
      key: 'overtimeRatePerHour',
      type: RentalAttributeType.decimal,
      section: RentalAttributeSection.terms,
      min: 0,
      max: 100000,
      whenKey: 'maxHoursPerDay',
      whenPresent: true,
      isMoney: true,
    ),
    RentalAttributeField(
      key: 'fuelPaidBy',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.terms,
      options: _responsibleParty,
    ),
    RentalAttributeField(
      key: 'transportIncluded',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.terms,
    ),
    RentalAttributeField(
      key: 'maintenanceBy',
      type: RentalAttributeType.choice,
      section: RentalAttributeSection.terms,
      options: <String>['OWNER', 'RENTER'],
    ),
    RentalAttributeField(
      key: 'damageResponsibilityNote',
      type: RentalAttributeType.text,
      section: RentalAttributeSection.terms,
      maxLength: 500,
    ),
    RentalAttributeField(
      key: 'insured',
      type: RentalAttributeType.boolean,
      section: RentalAttributeSection.terms,
    ),
  ];
}

/// Localized label of a category attribute.
String rentalAttributeLabel(String key) {
  final AppLocalizations l10n = L10n.current;

  return switch (key) {
    'maxGuests' => l10n.attrMaxGuests,
    'hasPool' => l10n.attrHasPool,
    'floorLevel' => l10n.attrFloorLevel,
    'frontageWidthM' => l10n.attrFrontageWidth,
    'streetFacing' => l10n.attrStreetFacing,
    'permittedActivity' => l10n.attrPermittedActivity,
    'keyMoneyAmount' => l10n.attrKeyMoney,
    'annualIncreasePercent' => l10n.attrAnnualIncrease,
    'separateMeters' => l10n.attrSeparateMeters,
    'signageAllowed' => l10n.attrSignageAllowed,
    'businessLicenseBy' => l10n.attrBusinessLicenseBy,
    'make' => l10n.attrMake,
    'model' => l10n.attrModel,
    'year' => l10n.attrYear,
    'plateNumber' => l10n.attrPlateNumber,
    'color' => l10n.attrColor,
    'transmission' => l10n.attrTransmission,
    'fuelType' => l10n.attrFuelType,
    'seats' => l10n.attrSeats,
    'odometerKm' => l10n.attrOdometer,
    'includedKmPerDay' => l10n.attrIncludedKmPerDay,
    'extraKmFee' => l10n.attrExtraKmFee,
    'fuelPolicy' => l10n.attrFuelPolicy,
    'insuranceType' => l10n.attrInsuranceType,
    'trafficFinesPaidBy' => l10n.attrTrafficFinesPaidBy,
    'minimumDriverAge' => l10n.attrMinimumDriverAge,
    'deliveryIncluded' => l10n.attrDeliveryIncluded,
    'serialNumber' => l10n.attrSerialNumber,
    'capacityValue' => l10n.attrCapacity,
    'capacityUnit' => l10n.attrCapacityUnit,
    'hourMeterAtHandover' => l10n.attrHourMeter,
    'operatorIncluded' => l10n.attrOperatorIncluded,
    'operatorCostIncluded' => l10n.attrOperatorCostIncluded,
    'operatorDailyCost' => l10n.attrOperatorDailyCost,
    'maxHoursPerDay' => l10n.attrMaxHoursPerDay,
    'overtimeRatePerHour' => l10n.attrOvertimeRate,
    'fuelPaidBy' => l10n.attrFuelPaidBy,
    'transportIncluded' => l10n.attrTransportIncluded,
    'maintenanceBy' => l10n.attrMaintenanceBy,
    'damageResponsibilityNote' => l10n.attrDamageResponsibility,
    'insured' => l10n.attrInsured,
    _ => key,
  };
}

/// Localized label of a choice option code.
String rentalAttributeOptionLabel(String option) {
  final AppLocalizations l10n = L10n.current;

  return switch (option) {
    'GROUND' => l10n.optFloorGround,
    'MEZZANINE' => l10n.optFloorMezzanine,
    'BASEMENT' => l10n.optFloorBasement,
    'UPPER' => l10n.optFloorUpper,
    'TENANT' || 'RENTER' => l10n.optPartyRenter,
    'OWNER' => l10n.optPartyOwner,
    'AUTOMATIC' => l10n.optTransmissionAutomatic,
    'MANUAL' => l10n.optTransmissionManual,
    'PETROL' => l10n.optFuelPetrol,
    'DIESEL' => l10n.optFuelDiesel,
    'HYBRID' => l10n.optFuelHybrid,
    'ELECTRIC' => l10n.optFuelElectric,
    'SAME_LEVEL' => l10n.optFuelPolicySameLevel,
    'FULL_TO_FULL' => l10n.optFuelPolicyFullToFull,
    'THIRD_PARTY' => l10n.optInsuranceThirdParty,
    'COMPREHENSIVE' => l10n.optInsuranceComprehensive,
    'TONS' => l10n.optCapacityTons,
    'CUBIC_METERS' => l10n.optCapacityCubicMeters,
    'KVA' => l10n.optCapacityKva,
    'METERS_REACH' => l10n.optCapacityMetersReach,
    _ => option,
  };
}

/// Display value of an attribute (labels, units and currency applied).
String rentalAttributeDisplayValue(RentalAttributeField? field, Object value) {
  final AppLocalizations l10n = L10n.current;

  if (value is bool) {
    return value ? l10n.yes : l10n.no;
  }

  if (field?.type == RentalAttributeType.choice && value is String) {
    return rentalAttributeOptionLabel(value);
  }

  if (value is num) {
    final String plain = value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toStringAsFixed(2);

    if (field?.isMoney ?? false) {
      return l10n.amountJod(plain);
    }

    return switch (field?.key) {
      'frontageWidthM' => l10n.valueMeters(plain),
      'annualIncreasePercent' => l10n.valuePercent(plain),
      'odometerKm' || 'includedKmPerDay' => l10n.valueKm(plain),
      'maxHoursPerDay' || 'hourMeterAtHandover' => l10n.valueHours(plain),
      _ => plain,
    };
  }

  return value.toString();
}

/// Category / subtype / attributes of a persisted contract revision, parsed
/// leniently: responses from builds without rental categories default to a
/// residential asset derived from the legacy property type.
class RentalAssetInfo {
  const RentalAssetInfo({
    required this.category,
    required this.subtype,
    this.attributes = const <String, Object>{},
  });

  const RentalAssetInfo.residential()
    : category = RentalCategory.residential,
      subtype = null,
      attributes = const <String, Object>{};

  final RentalCategory category;
  final RentalAssetSubtype? subtype;
  final Map<String, Object> attributes;

  factory RentalAssetInfo.fromJson(
    Map<String, dynamic> container, {
    Map<String, dynamic>? property,
  }) {
    final Object? rawCategory = property?['category'] ?? container['category'];
    final Object? rawSubtype =
        property?['subtype'] ??
        container['subtype'] ??
        property?['type'] ??
        container['propertyType'];

    return RentalAssetInfo(
      category:
          RentalCategoryX.fromApiValue(rawCategory?.toString()) ??
          RentalCategory.residential,
      subtype: RentalAssetSubtypeX.fromApiValue(rawSubtype?.toString()),
      attributes: parseRentalAttributes(property?['attributes']),
    );
  }

  /// Ordered (label, display value) pairs of the attributes in [section].
  List<MapEntry<String, String>> displayRows(RentalAttributeSection section) {
    final List<MapEntry<String, String>> rows = <MapEntry<String, String>>[];

    for (final RentalAttributeField field in RentalCategoryRegistry.fields(
      category,
    )) {
      final Object? value = attributes[field.key];

      if (field.section != section || value == null) {
        continue;
      }

      rows.add(
        MapEntry<String, String>(
          rentalAttributeLabel(field.key),
          rentalAttributeDisplayValue(field, value),
        ),
      );
    }

    return rows;
  }
}

Map<String, Object> parseRentalAttributes(Object? value) {
  if (value is! Map) {
    return const <String, Object>{};
  }

  final Map<String, Object> result = <String, Object>{};

  value.forEach((Object? key, Object? item) {
    if (key is String && (item is String || item is num || item is bool)) {
      result[key] = item as Object;
    }
  });

  return Map<String, Object>.unmodifiable(result);
}

/// Pricing of a persisted revision, parsed leniently (responses without the
/// generic pricing fields are monthly).
class RentalPricingInfo {
  const RentalPricingInfo({
    required this.pricingUnit,
    required this.unitPrice,
    required this.billingEveryUnits,
    required this.securityDepositAmount,
  });

  final RentalPricingUnit pricingUnit;
  final double unitPrice;

  /// Months / days / weeks per installment; null for a single payment.
  final int? billingEveryUnits;

  /// Informational refundable deposit (never charged).
  final double securityDepositAmount;

  bool get isMonthly => pricingUnit == RentalPricingUnit.month;

  bool get hasDeposit => securityDepositAmount > 0;

  factory RentalPricingInfo.fromJson(Map<String, dynamic> json) {
    final RentalPricingUnit unit =
        RentalPricingUnitX.fromApiValue(json['pricingUnit']?.toString()) ??
        RentalPricingUnit.month;

    final Object? monthlyRent = json['monthlyRent'];
    final Object? unitPrice = json['unitPrice'] ?? monthlyRent;
    final Object? billing =
        json['billingEveryUnits'] ?? json['paymentFrequencyMonths'];
    final Object? deposit = json['securityDepositAmount'];

    return RentalPricingInfo(
      pricingUnit: unit,
      unitPrice: unitPrice is num ? unitPrice.toDouble() : 0,
      billingEveryUnits: billing is num ? billing.toInt() : null,
      securityDepositAmount: deposit is num ? deposit.toDouble() : 0,
    );
  }
}

/// Localized billing description, e.g. "Every 3 months", "Every 7 days",
/// "Every 2 weeks", or "One payment" for single-payment contracts.
String rentalBillingLabel(RentalPricingUnit unit, int? everyUnits) {
  final AppLocalizations l10n = L10n.current;

  if (everyUnits == null) {
    return l10n.billingSinglePayment;
  }

  return switch (unit) {
    RentalPricingUnit.month => switch (everyUnits) {
      1 => l10n.frequencyEveryMonth,
      3 => l10n.frequencyEvery3Months,
      6 => l10n.frequencyEvery6Months,
      12 => l10n.frequencyEveryYear,
      _ => l10n.frequencyEveryNMonths(everyUnits),
    },
    RentalPricingUnit.day => l10n.billingEveryNDays(everyUnits),
    RentalPricingUnit.week => l10n.billingEveryNWeeks(everyUnits),
  };
}

/// Unit-aware schedule period label: "Month 4", "Week 2" or "Day 1–3".
String rentalPeriodLabel({
  required RentalPricingUnit unit,
  required DateTime contractStart,
  required DateTime periodStart,
  required DateTime periodEnd,
  required int sequence,
}) {
  final AppLocalizations l10n = L10n.current;
  final DateTime origin = DateTime.utc(
    contractStart.year,
    contractStart.month,
    contractStart.day,
  );
  final int firstDay =
      DateTime.utc(
        periodStart.year,
        periodStart.month,
        periodStart.day,
      ).difference(origin).inDays +
      1;
  final int lastDay =
      DateTime.utc(
        periodEnd.year,
        periodEnd.month,
        periodEnd.day,
      ).difference(origin).inDays +
      1;

  return switch (unit) {
    RentalPricingUnit.month => l10n.periodMonthN(sequence),
    RentalPricingUnit.week =>
      lastDay - firstDay + 1 == 7 && (firstDay - 1) % 7 == 0
          ? l10n.periodWeekN((firstDay - 1) ~/ 7 + 1)
          : l10n.periodDayRange(firstDay, lastDay),
    RentalPricingUnit.day =>
      firstDay == lastDay
          ? l10n.periodDayN(firstDay)
          : l10n.periodDayRange(firstDay, lastDay),
  };
}

/// Integer-cent mirror of the backend DAY / WEEK schedule calculator used
/// for the live RNT-02 preview. The backend result is authoritative.
class RentalShortTermPreview {
  const RentalShortTermPreview({
    required this.totalDays,
    required this.totalCents,
    required this.regularCents,
    required this.installmentCents,
    required this.installmentDays,
    required this.singlePayment,
  });

  final int totalDays;
  final int totalCents;
  final int regularCents;
  final List<int> installmentCents;

  /// Length in days of each installment period (same order).
  final List<int> installmentDays;
  final bool singlePayment;

  double get totalAmount => totalCents / 100;

  double get regularAmount => regularCents / 100;

  int get installmentCount => installmentCents.length;

  /// Number of leading installments an upfront amount covers exactly, or
  /// null when it does not match whole installments.
  int? installmentsCoveredBy(int upfrontCents) {
    if (upfrontCents <= 0) {
      return 0;
    }

    int covered = 0;
    int sum = 0;

    while (covered < installmentCents.length && sum < upfrontCents) {
      sum += installmentCents[covered];
      covered += 1;
    }

    return sum == upfrontCents ? covered : null;
  }

  /// Returns null when the inputs are incomplete or outside the rules.
  static RentalShortTermPreview? calculate({
    required RentalPricingUnit unit,
    required DateTime? startDate,
    required DateTime? endDate,
    required double? unitPrice,
    required int? billingEveryUnits,
  }) {
    if (unit == RentalPricingUnit.month ||
        startDate == null ||
        endDate == null ||
        unitPrice == null ||
        unitPrice <= 0) {
      return null;
    }

    final int days = inclusiveDays(startDate, endDate);

    if (days < RentalPricingRules.minDays(unit) ||
        days > RentalPricingRules.maxDays(unit)!) {
      return null;
    }

    final int unitCents = (unitPrice * 100).round();
    final int total = _amountCents(unit, unitCents, days);
    final bool single = days <= RentalPricingRules.singlePaymentMaxDays(unit)!;

    int periodDays = days;

    if (!single) {
      final List<int> options = unit == RentalPricingUnit.day
          ? RentalPricingRules.dayBilling
          : RentalPricingRules.weekBilling;

      if (billingEveryUnits == null || !options.contains(billingEveryUnits)) {
        return null;
      }

      periodDays = unit == RentalPricingUnit.day
          ? billingEveryUnits
          : billingEveryUnits * 7;
    }

    final int regular = single
        ? total
        : _amountCents(unit, unitCents, periodDays);
    final List<int> installments = <int>[];
    final List<int> lengths = <int>[];
    int allocated = 0;
    int offset = 0;

    while (offset < days) {
      final int length = periodDays < days - offset
          ? periodDays
          : days - offset;
      final bool last = offset + length >= days;
      final int cents = last ? total - allocated : regular;

      installments.add(cents);
      lengths.add(length);
      allocated += cents;
      offset += length;
    }

    return RentalShortTermPreview(
      totalDays: days,
      totalCents: total,
      regularCents: regular,
      installmentCents: List<int>.unmodifiable(installments),
      installmentDays: List<int>.unmodifiable(lengths),
      singlePayment: single,
    );
  }

  static int inclusiveDays(DateTime start, DateTime end) {
    final DateTime from = DateTime.utc(start.year, start.month, start.day);
    final DateTime to = DateTime.utc(end.year, end.month, end.day);

    return to.difference(from).inDays + 1;
  }

  static int _amountCents(RentalPricingUnit unit, int unitCents, int days) {
    if (unit == RentalPricingUnit.day) {
      return unitCents * days;
    }

    final int wholeWeeks = days ~/ 7;
    final int leftoverNumerator = unitCents * (days % 7);

    // roundHalfUp(leftoverNumerator / 7) in integer arithmetic.
    return unitCents * wholeWeeks + (2 * leftoverNumerator + 7) ~/ 14;
  }
}

/// Category-aware consistency check of the shared property columns
/// (mirrors the backend read-side rules). [minimumRooms] keeps each
/// reader's existing residential rule.
bool rentalPropertyColumnsAreConsistent({
  required RentalAssetInfo asset,
  required int? rooms,
  required int? bathrooms,
  required double? approximateAreaSqM,
  required int minimumRooms,
}) {
  final RentalCategory category = asset.category;

  if (RentalCategoryRegistry.usesArea(category)) {
    if (approximateAreaSqM == null || approximateAreaSqM <= 0) {
      return false;
    }
  }

  if (RentalCategoryRegistry.usesResidentialLayout(category)) {
    final bool optional = RentalCategoryRegistry.roomsOptional(asset.subtype);

    for (final int? value in <int?>[rooms, bathrooms]) {
      if (value == null) {
        if (!optional) {
          return false;
        }

        continue;
      }

      if (value < minimumRooms) {
        return false;
      }
    }
  }

  return true;
}

/// Whether [end] is a valid contract end for [unit] (only one-day DAY
/// contracts may start and end on the same date).
bool rentalEndDateIsValid(
  RentalPricingUnit unit,
  DateTime start,
  DateTime end,
) {
  return unit == RentalPricingUnit.day
      ? !end.isBefore(start)
      : end.isAfter(start);
}

/// Schedule amounts must equal the regular installment, except that the
/// last DAY / WEEK installment may be smaller (leftover days).
bool rentalScheduleAmountsAreConsistent({
  required RentalPricingUnit unit,
  required double regularAmount,
  required List<double> amounts,
}) {
  final int regular = (regularAmount * 100).round();

  for (int index = 0; index < amounts.length; index += 1) {
    final int value = (amounts[index] * 100).round();

    if (value <= 0) {
      return false;
    }

    final bool last = index == amounts.length - 1;

    if (unit == RentalPricingUnit.month || !last) {
      if (value != regular) {
        return false;
      }
    } else if (value > regular) {
      return false;
    }
  }

  return true;
}
