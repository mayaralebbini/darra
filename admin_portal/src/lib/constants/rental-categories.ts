/**
 * Display labels for rental categories, subtypes, pricing units and
 * category attributes. Codes come from the backend registry
 * (`GET /api/rentals/categories`); the admin portal is English-only and
 * keeps its labels in constants, like `admin-messages.ts`.
 */

export const ADMIN_RENTAL_CATEGORIES = [
  "RESIDENTIAL",
  "COMMERCIAL",
  "VEHICLE",
  "MACHINERY",
] as const;

export type AdminRentalCategory = (typeof ADMIN_RENTAL_CATEGORIES)[number];

export type AdminRentalPricingUnit = "DAY" | "WEEK" | "MONTH";

export type AdminRentalAttributeValue = string | number | boolean;

export type AdminRentalAttributes = Record<string, AdminRentalAttributeValue>;

export const RENTAL_CATEGORY_LABELS: Record<AdminRentalCategory, string> = {
  RESIDENTIAL: "Residential",
  COMMERCIAL: "Commercial",
  VEHICLE: "Vehicles",
  MACHINERY: "Machinery & equipment",
};

const SUBTYPE_LABELS: Record<string, string> = {
  APARTMENT: "Apartment",
  STUDIO: "Studio",
  HOUSE: "House",
  VILLA: "Villa",
  CHALET_FARM: "Chalet or farm",
  SHOP: "Shop",
  OFFICE: "Office",
  WAREHOUSE: "Warehouse",
  SHOWROOM: "Showroom",
  CAR: "Car",
  PICKUP_VAN: "Pickup or van",
  EXCAVATOR: "Excavator",
  LOADER: "Loader",
  BULLDOZER: "Bulldozer",
  CRANE: "Crane",
  FORKLIFT: "Forklift",
  GENERATOR: "Generator",
  CONCRETE_MIXER: "Concrete mixer",
  OTHER: "Other",
};

const PRICING_UNIT_LABELS: Record<AdminRentalPricingUnit, string> = {
  DAY: "Daily",
  WEEK: "Weekly",
  MONTH: "Monthly",
};

const PRICE_LABELS: Record<AdminRentalPricingUnit, string> = {
  DAY: "Daily price",
  WEEK: "Weekly price",
  MONTH: "Monthly rent",
};

const PER_UNIT_LABELS: Record<AdminRentalPricingUnit, string> = {
  DAY: "per day",
  WEEK: "per week",
  MONTH: "per month",
};

/** Attribute labels in registry order (unknown keys are shown last). */
const ATTRIBUTE_LABELS: Record<string, string> = {
  maxGuests: "Max guests",
  hasPool: "Pool",
  floorLevel: "Floor",
  frontageWidthM: "Frontage width",
  streetFacing: "Street-facing",
  permittedActivity: "Permitted business activity",
  keyMoneyAmount: "Key money",
  annualIncreasePercent: "Annual rent increase",
  separateMeters: "Separate electricity and water meters",
  signageAllowed: "Signage allowed",
  businessLicenseBy: "Business license handled by",
  make: "Make",
  model: "Model",
  year: "Year",
  plateNumber: "Plate number",
  color: "Color",
  transmission: "Transmission",
  fuelType: "Fuel type",
  seats: "Seats",
  odometerKm: "Odometer at handover",
  includedKmPerDay: "Included km per day",
  extraKmFee: "Extra km fee",
  fuelPolicy: "Fuel policy",
  insuranceType: "Insurance type",
  trafficFinesPaidBy: "Traffic fines paid by",
  minimumDriverAge: "Minimum driver age",
  deliveryIncluded: "Delivery included",
  serialNumber: "Serial or registration number",
  capacityValue: "Capacity",
  capacityUnit: "Capacity unit",
  hourMeterAtHandover: "Hour meter at handover",
  operatorIncluded: "Operator included",
  operatorCostIncluded: "Operator cost included in price",
  operatorDailyCost: "Operator daily cost",
  maxHoursPerDay: "Max working hours per day",
  overtimeRatePerHour: "Overtime rate per hour",
  fuelPaidBy: "Fuel paid by",
  transportIncluded: "Transport to site included",
  maintenanceBy: "Maintenance responsibility",
  damageResponsibilityNote: "Damage responsibility",
  insured: "Insurance included",
};

const OPTION_LABELS: Record<string, string> = {
  GROUND: "Ground",
  MEZZANINE: "Mezzanine",
  BASEMENT: "Basement",
  UPPER: "Upper",
  TENANT: "Tenant",
  RENTER: "Renter",
  OWNER: "Owner",
  AUTOMATIC: "Automatic",
  MANUAL: "Manual",
  PETROL: "Petrol",
  DIESEL: "Diesel",
  HYBRID: "Hybrid",
  ELECTRIC: "Electric",
  SAME_LEVEL: "Return at the same level",
  FULL_TO_FULL: "Full to full",
  THIRD_PARTY: "Third-party",
  COMPREHENSIVE: "Comprehensive",
  TONS: "Tons",
  CUBIC_METERS: "m³",
  KVA: "kVA",
  METERS_REACH: "Meters reach",
};

const MONEY_ATTRIBUTES = new Set([
  "keyMoneyAmount",
  "extraKmFee",
  "operatorDailyCost",
  "overtimeRatePerHour",
]);

const ATTRIBUTE_SUFFIXES: Record<string, string> = {
  frontageWidthM: " m",
  annualIncreasePercent: "%",
  odometerKm: " km",
  includedKmPerDay: " km",
  maxHoursPerDay: " h",
  hourMeterAtHandover: " h",
};

const numberFormatter = new Intl.NumberFormat("en-US", {
  maximumFractionDigits: 2,
});

const moneyFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

export function isAdminRentalCategory(
  value: string | null | undefined,
): value is AdminRentalCategory {
  return (
    value !== null &&
    value !== undefined &&
    (ADMIN_RENTAL_CATEGORIES as readonly string[]).includes(value)
  );
}

export function rentalCategoryLabel(
  category: string | null | undefined,
): string {
  return isAdminRentalCategory(category)
    ? RENTAL_CATEGORY_LABELS[category]
    : RENTAL_CATEGORY_LABELS.RESIDENTIAL;
}

export function rentalSubtypeLabel(subtype: string | null | undefined): string {
  if (!subtype) {
    return "-";
  }

  return SUBTYPE_LABELS[subtype] ?? subtype;
}

export function rentalPricingUnitLabel(unit: AdminRentalPricingUnit): string {
  return PRICING_UNIT_LABELS[unit] ?? unit;
}

export function rentalPriceLabel(unit: AdminRentalPricingUnit): string {
  return PRICE_LABELS[unit] ?? "Price";
}

export function rentalPerUnitLabel(unit: AdminRentalPricingUnit): string {
  return PER_UNIT_LABELS[unit] ?? "";
}

/** Billing description: "Every 3 months", "Every 7 days", "One payment". */
export function rentalBillingLabel(
  unit: AdminRentalPricingUnit,
  everyUnits: number | null,
): string {
  if (everyUnits === null) {
    return "One payment on the start date";
  }

  if (unit === "MONTH") {
    if (everyUnits === 1) {
      return "Every month";
    }

    if (everyUnits === 12) {
      return "Every year";
    }

    return `Every ${everyUnits} months`;
  }

  if (unit === "WEEK") {
    return everyUnits === 1 ? "Every week" : `Every ${everyUnits} weeks`;
  }

  return `Every ${everyUnits} days`;
}

export function rentalAttributeLabel(key: string): string {
  return ATTRIBUTE_LABELS[key] ?? key;
}

export function rentalAttributeValue(
  key: string,
  value: AdminRentalAttributeValue,
): string {
  if (typeof value === "boolean") {
    return value ? "Yes" : "No";
  }

  if (typeof value === "number") {
    if (MONEY_ATTRIBUTES.has(key)) {
      return `JOD ${moneyFormatter.format(value)}`;
    }

    return `${numberFormatter.format(value)}${ATTRIBUTE_SUFFIXES[key] ?? ""}`;
  }

  return OPTION_LABELS[value] ?? value;
}

/** Readable (label, value) rows in registry order. */
export function rentalAttributeRows(
  attributes: AdminRentalAttributes | null | undefined,
): Array<{ key: string; label: string; value: string }> {
  if (!attributes) {
    return [];
  }

  const order = Object.keys(ATTRIBUTE_LABELS);

  return Object.entries(attributes)
    .sort(([left], [right]) => {
      const leftIndex = order.indexOf(left);
      const rightIndex = order.indexOf(right);

      return (
        (leftIndex === -1 ? order.length : leftIndex) -
        (rightIndex === -1 ? order.length : rightIndex)
      );
    })
    .map(([key, value]) => ({
      key,
      label: rentalAttributeLabel(key),
      value: rentalAttributeValue(key, value),
    }));
}
