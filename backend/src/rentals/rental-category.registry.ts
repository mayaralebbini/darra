/**
 * Backend-authoritative rental category registry.
 *
 * Defines, per category and subtype, the allowed pricing units, billing
 * options, and the category-specific attribute fields stored in
 * `rental_property_snapshots.attributes`. Contract create / resubmit
 * validation, the calculator inputs and GET /rentals/categories all read
 * from this single definition. Labels are owned by the clients (l10n);
 * only machine-readable codes live here.
 */

export const RENTAL_CATEGORIES = [
  'RESIDENTIAL',
  'COMMERCIAL',
  'VEHICLE',
  'MACHINERY',
] as const;

export type RentalCategoryCode = (typeof RENTAL_CATEGORIES)[number];

export const RENTAL_SUBTYPES = [
  'APARTMENT',
  'STUDIO',
  'HOUSE',
  'VILLA',
  'CHALET_FARM',
  'SHOP',
  'OFFICE',
  'WAREHOUSE',
  'SHOWROOM',
  'CAR',
  'PICKUP_VAN',
  'EXCAVATOR',
  'LOADER',
  'BULLDOZER',
  'CRANE',
  'FORKLIFT',
  'GENERATOR',
  'CONCRETE_MIXER',
  'OTHER',
] as const;

export type RentalSubtypeCode = (typeof RENTAL_SUBTYPES)[number];

export const RENTAL_PRICING_UNITS = ['DAY', 'WEEK', 'MONTH'] as const;

export type RentalPricingUnitCode = (typeof RENTAL_PRICING_UNITS)[number];

export type LegacyRentalPropertyType =
  'APARTMENT' | 'STUDIO' | 'HOUSE' | 'VILLA' | 'OTHER';

/** Contract length and billing rules per pricing unit. */
export const RENTAL_PRICING_RULES = {
  DAY: {
    minDays: 1,
    maxDays: 90,
    /** Contracts up to this many days are one payment on the start date. */
    singlePaymentMaxDays: 30,
    billingEveryUnits: [7, 30],
  },
  WEEK: {
    minDays: 7,
    maxDays: 366,
    singlePaymentMaxDays: 28,
    billingEveryUnits: [1, 2],
  },
  MONTH: {
    billingEveryUnits: [1, 3, 6],
  },
} as const;

/** Annual (12-month) billing is allowed for commercial contracts only. */
export const COMMERCIAL_MONTH_BILLING = [1, 3, 6, 12] as const;

export const MAX_ATTRIBUTE_MONEY = 9_999_999_999.99;

export type RentalAttributeSection = 'DETAILS' | 'TERMS';

interface AttributeBase {
  key: string;
  section: RentalAttributeSection;
  required: boolean;
  /** Field is only allowed for these subtypes (all subtypes when absent). */
  subtypes?: readonly RentalSubtypeCode[];
  /**
   * Field is only allowed when another attribute has the given value.
   * When `required` is true it is required only while the condition holds.
   */
  when?: { key: string; equals: boolean | 'PRESENT' };
}

export type RentalAttributeDefinition =
  | (AttributeBase & { type: 'boolean' })
  | (AttributeBase & {
      type: 'integer';
      min: number;
      max: number | 'NEXT_YEAR';
    })
  | (AttributeBase & {
      type: 'decimal';
      min: number;
      max: number;
      /** Decimal places allowed (money and measurements use 2). */
      scale: 2;
    })
  | (AttributeBase & { type: 'string'; minLength: number; maxLength: number })
  | (AttributeBase & { type: 'enum'; options: readonly string[] });

export interface RentalCategoryDefinition {
  code: RentalCategoryCode;
  subtypes: readonly RentalSubtypeCode[];
  /** Allowed pricing units per subtype (falls back to `defaultUnits`). */
  defaultUnits: readonly RentalPricingUnitCode[];
  subtypeUnits?: Partial<
    Record<RentalSubtypeCode, readonly RentalPricingUnitCode[]>
  >;
  monthBillingEveryUnits: readonly number[];
  /**
   * Which shared property columns the category uses:
   * - residentialLayout: rooms / bathrooms / furnished / building-floor-unit
   * - areaSqM: approximate area column
   * - buildingAddress: building / floor / unit number columns
   */
  columns: {
    residentialLayout: boolean;
    areaSqM: boolean;
    buildingAddress: boolean;
  };
  /** Subtypes for which rooms and bathrooms are optional. */
  optionalRoomsSubtypes?: readonly RentalSubtypeCode[];
  attributes: readonly RentalAttributeDefinition[];
}

const RESPONSIBLE_PARTY = ['RENTER', 'OWNER'] as const;

export const RENTAL_CATEGORY_REGISTRY: Record<
  RentalCategoryCode,
  RentalCategoryDefinition
> = {
  RESIDENTIAL: {
    code: 'RESIDENTIAL',
    subtypes: ['APARTMENT', 'STUDIO', 'HOUSE', 'VILLA', 'CHALET_FARM', 'OTHER'],
    defaultUnits: ['MONTH'],
    subtypeUnits: {
      CHALET_FARM: ['DAY', 'WEEK', 'MONTH'],
    },
    monthBillingEveryUnits: RENTAL_PRICING_RULES.MONTH.billingEveryUnits,
    columns: { residentialLayout: true, areaSqM: true, buildingAddress: true },
    optionalRoomsSubtypes: ['CHALET_FARM'],
    attributes: [
      {
        key: 'maxGuests',
        type: 'integer',
        min: 1,
        max: 500,
        required: false,
        section: 'DETAILS',
        subtypes: ['CHALET_FARM'],
      },
      {
        key: 'hasPool',
        type: 'boolean',
        required: false,
        section: 'DETAILS',
        subtypes: ['CHALET_FARM'],
      },
    ],
  },

  COMMERCIAL: {
    code: 'COMMERCIAL',
    subtypes: ['SHOP', 'OFFICE', 'WAREHOUSE', 'SHOWROOM', 'OTHER'],
    defaultUnits: ['MONTH'],
    monthBillingEveryUnits: COMMERCIAL_MONTH_BILLING,
    columns: { residentialLayout: false, areaSqM: true, buildingAddress: true },
    attributes: [
      {
        key: 'floorLevel',
        type: 'enum',
        options: ['GROUND', 'MEZZANINE', 'BASEMENT', 'UPPER'],
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'frontageWidthM',
        type: 'decimal',
        min: 0.01,
        max: 1000,
        scale: 2,
        required: false,
        section: 'DETAILS',
        subtypes: ['SHOP', 'SHOWROOM'],
      },
      {
        key: 'streetFacing',
        type: 'boolean',
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'permittedActivity',
        type: 'string',
        minLength: 2,
        maxLength: 200,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'keyMoneyAmount',
        type: 'decimal',
        min: 0,
        max: MAX_ATTRIBUTE_MONEY,
        scale: 2,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'annualIncreasePercent',
        type: 'decimal',
        min: 0,
        max: 100,
        scale: 2,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'separateMeters',
        type: 'boolean',
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'signageAllowed',
        type: 'boolean',
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'businessLicenseBy',
        type: 'enum',
        options: ['TENANT', 'OWNER'],
        required: false,
        section: 'DETAILS',
      },
    ],
  },

  VEHICLE: {
    code: 'VEHICLE',
    subtypes: ['CAR', 'PICKUP_VAN', 'OTHER'],
    defaultUnits: ['DAY', 'WEEK', 'MONTH'],
    monthBillingEveryUnits: RENTAL_PRICING_RULES.MONTH.billingEveryUnits,
    columns: {
      residentialLayout: false,
      areaSqM: false,
      buildingAddress: false,
    },
    attributes: [
      {
        key: 'make',
        type: 'string',
        minLength: 1,
        maxLength: 60,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'model',
        type: 'string',
        minLength: 1,
        maxLength: 60,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'year',
        type: 'integer',
        min: 1980,
        max: 'NEXT_YEAR',
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'plateNumber',
        type: 'string',
        minLength: 1,
        maxLength: 20,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'color',
        type: 'string',
        minLength: 1,
        maxLength: 30,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'transmission',
        type: 'enum',
        options: ['AUTOMATIC', 'MANUAL'],
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'fuelType',
        type: 'enum',
        options: ['PETROL', 'DIESEL', 'HYBRID', 'ELECTRIC'],
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'seats',
        type: 'integer',
        min: 1,
        max: 60,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'odometerKm',
        type: 'integer',
        min: 0,
        max: 2_000_000,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'includedKmPerDay',
        type: 'integer',
        min: 1,
        max: 5000,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'extraKmFee',
        type: 'decimal',
        min: 0,
        max: 1000,
        scale: 2,
        required: false,
        section: 'TERMS',
        when: { key: 'includedKmPerDay', equals: 'PRESENT' },
      },
      {
        key: 'fuelPolicy',
        type: 'enum',
        options: ['SAME_LEVEL', 'FULL_TO_FULL'],
        required: false,
        section: 'TERMS',
      },
      {
        key: 'insuranceType',
        type: 'enum',
        options: ['THIRD_PARTY', 'COMPREHENSIVE'],
        required: false,
        section: 'TERMS',
      },
      {
        key: 'trafficFinesPaidBy',
        type: 'enum',
        options: RESPONSIBLE_PARTY,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'minimumDriverAge',
        type: 'integer',
        min: 16,
        max: 99,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'deliveryIncluded',
        type: 'boolean',
        required: false,
        section: 'TERMS',
      },
    ],
  },

  MACHINERY: {
    code: 'MACHINERY',
    subtypes: [
      'EXCAVATOR',
      'LOADER',
      'BULLDOZER',
      'CRANE',
      'FORKLIFT',
      'GENERATOR',
      'CONCRETE_MIXER',
      'OTHER',
    ],
    defaultUnits: ['DAY', 'WEEK', 'MONTH'],
    monthBillingEveryUnits: RENTAL_PRICING_RULES.MONTH.billingEveryUnits,
    columns: {
      residentialLayout: false,
      areaSqM: false,
      buildingAddress: false,
    },
    attributes: [
      {
        key: 'make',
        type: 'string',
        minLength: 1,
        maxLength: 60,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'model',
        type: 'string',
        minLength: 1,
        maxLength: 60,
        required: true,
        section: 'DETAILS',
      },
      {
        key: 'year',
        type: 'integer',
        min: 1960,
        max: 'NEXT_YEAR',
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'serialNumber',
        type: 'string',
        minLength: 1,
        maxLength: 60,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'capacityValue',
        type: 'decimal',
        min: 0.01,
        max: 100_000,
        scale: 2,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'capacityUnit',
        type: 'enum',
        options: ['TONS', 'CUBIC_METERS', 'KVA', 'METERS_REACH'],
        required: true,
        section: 'DETAILS',
        when: { key: 'capacityValue', equals: 'PRESENT' },
      },
      {
        key: 'hourMeterAtHandover',
        type: 'integer',
        min: 0,
        max: 1_000_000,
        required: false,
        section: 'DETAILS',
      },
      {
        key: 'operatorIncluded',
        type: 'boolean',
        required: true,
        section: 'TERMS',
      },
      {
        key: 'operatorCostIncluded',
        type: 'boolean',
        required: true,
        section: 'TERMS',
        when: { key: 'operatorIncluded', equals: true },
      },
      {
        key: 'operatorDailyCost',
        type: 'decimal',
        min: 0.01,
        max: 100_000,
        scale: 2,
        required: true,
        section: 'TERMS',
        when: { key: 'operatorCostIncluded', equals: false },
      },
      {
        key: 'maxHoursPerDay',
        type: 'integer',
        min: 1,
        max: 24,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'overtimeRatePerHour',
        type: 'decimal',
        min: 0,
        max: 100_000,
        scale: 2,
        required: false,
        section: 'TERMS',
        when: { key: 'maxHoursPerDay', equals: 'PRESENT' },
      },
      {
        key: 'fuelPaidBy',
        type: 'enum',
        options: RESPONSIBLE_PARTY,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'transportIncluded',
        type: 'boolean',
        required: false,
        section: 'TERMS',
      },
      {
        key: 'maintenanceBy',
        type: 'enum',
        options: ['OWNER', 'RENTER'],
        required: false,
        section: 'TERMS',
      },
      {
        key: 'damageResponsibilityNote',
        type: 'string',
        minLength: 1,
        maxLength: 500,
        required: false,
        section: 'TERMS',
      },
      {
        key: 'insured',
        type: 'boolean',
        required: false,
        section: 'TERMS',
      },
    ],
  },
};

export function isRentalCategory(value: unknown): value is RentalCategoryCode {
  return (
    typeof value === 'string' &&
    (RENTAL_CATEGORIES as readonly string[]).includes(value)
  );
}

export function isRentalSubtype(value: unknown): value is RentalSubtypeCode {
  return (
    typeof value === 'string' &&
    (RENTAL_SUBTYPES as readonly string[]).includes(value)
  );
}

export function isRentalPricingUnit(
  value: unknown,
): value is RentalPricingUnitCode {
  return (
    typeof value === 'string' &&
    (RENTAL_PRICING_UNITS as readonly string[]).includes(value)
  );
}

export function allowedPricingUnits(
  category: RentalCategoryCode,
  subtype: RentalSubtypeCode,
): readonly RentalPricingUnitCode[] {
  const definition = RENTAL_CATEGORY_REGISTRY[category];

  return definition.subtypeUnits?.[subtype] ?? definition.defaultUnits;
}

export function allowedBillingEveryUnits(
  category: RentalCategoryCode,
  unit: RentalPricingUnitCode,
): readonly number[] {
  if (unit === 'MONTH') {
    return RENTAL_CATEGORY_REGISTRY[category].monthBillingEveryUnits;
  }

  return RENTAL_PRICING_RULES[unit].billingEveryUnits;
}

/**
 * Legacy `rental_property_snapshots.type` written for a residential
 * subtype, so the legacy column keeps only its original values.
 * Non-residential snapshots store NULL.
 */
export function legacyPropertyTypeFor(
  category: RentalCategoryCode,
  subtype: RentalSubtypeCode,
): LegacyRentalPropertyType | null {
  if (category !== 'RESIDENTIAL') {
    return null;
  }

  switch (subtype) {
    case 'APARTMENT':
    case 'STUDIO':
    case 'HOUSE':
    case 'VILLA':
    case 'OTHER':
      return subtype;
    default:
      return 'OTHER';
  }
}

/** Effective subtype of a persisted snapshot (pre-category rows use type). */
export function effectiveSubtype(snapshot: {
  subtype: string | null;
  type: string | null;
}): RentalSubtypeCode | null {
  const value = snapshot.subtype ?? snapshot.type;

  return isRentalSubtype(value) ? value : null;
}

export function resolveAttributeMax(
  max: number | 'NEXT_YEAR',
  now: Date = new Date(),
): number {
  return max === 'NEXT_YEAR' ? now.getUTCFullYear() + 1 : max;
}

export type RentalAttributeValue = string | number | boolean;

export type RentalAttributes = Record<string, RentalAttributeValue>;

export class RentalAttributeValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'RentalAttributeValidationError';
  }
}

/**
 * Validates and normalizes a category attribute payload. Unknown keys,
 * wrong types, out-of-range values, fields not allowed for the subtype
 * and unmet conditional requirements are rejected. `null` / `undefined`
 * values are treated as absent. Strings are trimmed; empty strings are
 * treated as absent.
 */
export function validateRentalAttributes(
  category: RentalCategoryCode,
  subtype: RentalSubtypeCode,
  raw: unknown,
  now: Date = new Date(),
): RentalAttributes {
  if (raw === undefined || raw === null) {
    raw = {};
  }

  if (typeof raw !== 'object' || Array.isArray(raw)) {
    throw new RentalAttributeValidationError('Asset attributes are invalid.');
  }

  const input = raw as Record<string, unknown>;
  const definitions = RENTAL_CATEGORY_REGISTRY[category].attributes;
  const byKey = new Map(definitions.map((item) => [item.key, item]));

  for (const key of Object.keys(input)) {
    if (!byKey.has(key)) {
      throw new RentalAttributeValidationError(
        `Asset attribute "${key.slice(0, 40)}" is not supported for this category.`,
      );
    }
  }

  const result: RentalAttributes = {};

  // Definitions are ordered so that every `when` dependency is validated
  // before the attribute that depends on it.
  for (const definition of definitions) {
    const value = normalizeAbsent(input[definition.key]);

    const subtypeAllowed =
      definition.subtypes === undefined ||
      definition.subtypes.includes(subtype);

    const conditionHolds =
      definition.when === undefined
        ? true
        : definition.when.equals === 'PRESENT'
          ? result[definition.when.key] !== undefined
          : result[definition.when.key] === definition.when.equals;

    const allowed = subtypeAllowed && conditionHolds;

    if (value === undefined) {
      if (allowed && definition.required) {
        throw new RentalAttributeValidationError(
          `Asset attribute "${definition.key}" is required.`,
        );
      }

      continue;
    }

    if (!allowed) {
      throw new RentalAttributeValidationError(
        `Asset attribute "${definition.key}" is not allowed here.`,
      );
    }

    result[definition.key] = normalizeAttributeValue(definition, value, now);
  }

  return result;
}

function normalizeAbsent(value: unknown): unknown {
  if (value === null || value === undefined) {
    return undefined;
  }

  if (typeof value === 'string' && value.trim().length === 0) {
    return undefined;
  }

  return value;
}

function normalizeAttributeValue(
  definition: RentalAttributeDefinition,
  value: unknown,
  now: Date,
): RentalAttributeValue {
  const invalid = () =>
    new RentalAttributeValidationError(
      `Asset attribute "${definition.key}" is invalid.`,
    );

  switch (definition.type) {
    case 'boolean':
      if (typeof value !== 'boolean') {
        throw invalid();
      }
      return value;

    case 'integer': {
      if (typeof value !== 'number' || !Number.isInteger(value)) {
        throw invalid();
      }
      if (
        value < definition.min ||
        value > resolveAttributeMax(definition.max, now)
      ) {
        throw invalid();
      }
      return value;
    }

    case 'decimal': {
      if (typeof value !== 'number' || !Number.isFinite(value)) {
        throw invalid();
      }
      if (value < definition.min || value > definition.max) {
        throw invalid();
      }
      const scaled = value * 10 ** definition.scale;
      if (Math.abs(scaled - Math.round(scaled)) > 0.000001) {
        throw invalid();
      }
      return value;
    }

    case 'string': {
      if (typeof value !== 'string') {
        throw invalid();
      }
      const trimmed = value.trim();
      if (
        trimmed.length < definition.minLength ||
        trimmed.length > definition.maxLength
      ) {
        throw invalid();
      }
      return trimmed;
    }

    case 'enum': {
      if (typeof value !== 'string') {
        throw invalid();
      }
      const normalized = value.trim().toUpperCase();
      if (!definition.options.includes(normalized)) {
        throw invalid();
      }
      return normalized;
    }
  }
}

/** Stable, label-free registry projection for GET /rentals/categories. */
export function rentalCategoriesView(now: Date = new Date()) {
  return {
    pricingRules: {
      DAY: { ...RENTAL_PRICING_RULES.DAY },
      WEEK: { ...RENTAL_PRICING_RULES.WEEK },
      MONTH: { ...RENTAL_PRICING_RULES.MONTH },
    },
    categories: RENTAL_CATEGORIES.map((code) => {
      const definition = RENTAL_CATEGORY_REGISTRY[code];

      return {
        code,
        subtypes: definition.subtypes.map((subtype) => ({
          code: subtype,
          pricingUnits: [...allowedPricingUnits(code, subtype)],
        })),
        billingEveryUnits: {
          DAY: [...RENTAL_PRICING_RULES.DAY.billingEveryUnits],
          WEEK: [...RENTAL_PRICING_RULES.WEEK.billingEveryUnits],
          MONTH: [...definition.monthBillingEveryUnits],
        },
        propertyColumns: { ...definition.columns },
        optionalRoomsSubtypes: [...(definition.optionalRoomsSubtypes ?? [])],
        attributes: definition.attributes.map((attribute) => ({
          ...attribute,
          ...('max' in attribute
            ? { max: resolveAttributeMax(attribute.max, now) }
            : {}),
          ...(attribute.subtypes ? { subtypes: [...attribute.subtypes] } : {}),
        })),
      };
    }),
  };
}
