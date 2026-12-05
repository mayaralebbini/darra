import {
  RENTAL_CATEGORY_REGISTRY,
  RentalAttributes,
  RentalCategoryCode,
  RentalPricingUnitCode,
  RentalSubtypeCode,
  allowedBillingEveryUnits,
  effectiveSubtype,
  isRentalCategory,
  isRentalPricingUnit,
} from './rental-category.registry';

/**
 * Read-side helpers shared by every rental reader (home, details, edit,
 * tenant review, admin). They dual-read revisions written before rental
 * categories existed (NULL unit_price / billing_every_units / subtype) and
 * apply integrity rules per pricing unit, so a DAY / WEEK contract is never
 * rejected by checks that only make sense for monthly contracts.
 */

type DecimalLike = { toString(): string } | null;

export interface RevisionPricingSource {
  monthlyRent: DecimalLike;
  paymentFrequencyMonths: number | null;
  scheduledPaymentAmount: DecimalLike;
  pricingUnit: string;
  unitPrice: DecimalLike;
  billingEveryUnits: number | null;
  securityDepositAmount: DecimalLike;
}

export interface ResolvedRevisionPricing {
  pricingUnit: RentalPricingUnitCode;
  unitPrice: number;
  billingEveryUnits: number | null;
  /** Legacy fields: populated for MONTH only, null for DAY / WEEK. */
  monthlyRent: number | null;
  paymentFrequencyMonths: number | null;
  scheduledPaymentAmount: number;
  securityDepositAmount: number;
}

export interface PropertySnapshotSource {
  type: string | null;
  category: string;
  subtype: string | null;
  attributes: unknown;
  rooms: number | null;
  bathrooms: number | null;
  approximateAreaSqM: DecimalLike;
}

export interface ResolvedPropertyAsset {
  category: RentalCategoryCode;
  subtype: RentalSubtypeCode;
  attributes: RentalAttributes;
}

export function decimalToNumber(value: DecimalLike): number | null {
  if (value === null) {
    return null;
  }

  const parsed = Number(value.toString());

  return Number.isFinite(parsed) ? parsed : Number.NaN;
}

function cents(value: number): number {
  return Math.round(value * 100);
}

/** Returns null when the persisted pricing is inconsistent. */
export function resolveRevisionPricing(
  revision: RevisionPricingSource,
  category: RentalCategoryCode,
): ResolvedRevisionPricing | null {
  if (!isRentalPricingUnit(revision.pricingUnit)) {
    return null;
  }

  const pricingUnit = revision.pricingUnit;
  const scheduledPaymentAmount = decimalToNumber(
    revision.scheduledPaymentAmount,
  );
  const securityDepositAmount =
    decimalToNumber(revision.securityDepositAmount) ?? 0;

  if (
    scheduledPaymentAmount === null ||
    !Number.isFinite(scheduledPaymentAmount) ||
    scheduledPaymentAmount <= 0 ||
    !Number.isFinite(securityDepositAmount) ||
    securityDepositAmount < 0
  ) {
    return null;
  }

  if (pricingUnit === 'MONTH') {
    const monthlyRent =
      decimalToNumber(revision.monthlyRent) ??
      decimalToNumber(revision.unitPrice);
    const frequency =
      revision.paymentFrequencyMonths ?? revision.billingEveryUnits;
    const unitPrice = decimalToNumber(revision.unitPrice) ?? monthlyRent;

    if (
      monthlyRent === null ||
      unitPrice === null ||
      frequency === null ||
      !Number.isFinite(monthlyRent) ||
      monthlyRent <= 0 ||
      cents(unitPrice) !== cents(monthlyRent) ||
      (revision.billingEveryUnits !== null &&
        revision.billingEveryUnits !== frequency) ||
      !allowedBillingEveryUnits(category, 'MONTH').includes(frequency) ||
      cents(monthlyRent * frequency) !== cents(scheduledPaymentAmount)
    ) {
      return null;
    }

    return {
      pricingUnit,
      unitPrice: monthlyRent,
      billingEveryUnits: frequency,
      monthlyRent,
      paymentFrequencyMonths: frequency,
      scheduledPaymentAmount,
      securityDepositAmount,
    };
  }

  const unitPrice = decimalToNumber(revision.unitPrice);

  if (
    unitPrice === null ||
    !Number.isFinite(unitPrice) ||
    unitPrice <= 0 ||
    revision.monthlyRent !== null ||
    revision.paymentFrequencyMonths !== null ||
    (revision.billingEveryUnits !== null &&
      !allowedBillingEveryUnits(category, pricingUnit).includes(
        revision.billingEveryUnits,
      ))
  ) {
    return null;
  }

  return {
    pricingUnit,
    unitPrice,
    billingEveryUnits: revision.billingEveryUnits,
    monthlyRent: null,
    paymentFrequencyMonths: null,
    scheduledPaymentAmount,
    securityDepositAmount,
  };
}

/**
 * Whether persisted schedule amounts are consistent with the pricing unit:
 * MONTH installments all equal the regular amount; DAY / WEEK installments
 * equal it except the last one, which may be smaller (leftover days).
 */
export function scheduleAmountsAreConsistent(
  pricing: ResolvedRevisionPricing,
  amounts: number[],
): boolean {
  const regular = cents(pricing.scheduledPaymentAmount);

  return amounts.every((amount, index) => {
    if (!Number.isFinite(amount) || amount <= 0) {
      return false;
    }

    const value = cents(amount);

    if (pricing.pricingUnit === 'MONTH' || index < amounts.length - 1) {
      return value === regular;
    }

    return value <= regular;
  });
}

/** Returns null when the persisted asset information is inconsistent. */
export function resolvePropertyAsset(
  snapshot: PropertySnapshotSource,
): ResolvedPropertyAsset | null {
  if (!isRentalCategory(snapshot.category)) {
    return null;
  }

  const category = snapshot.category;
  const subtype = effectiveSubtype(snapshot);
  const definition = RENTAL_CATEGORY_REGISTRY[category];

  if (subtype === null || !definition.subtypes.includes(subtype)) {
    return null;
  }

  if (
    category === 'RESIDENTIAL' ? snapshot.type === null : snapshot.type !== null
  ) {
    return null;
  }

  const attributes = snapshot.attributes;

  if (
    typeof attributes !== 'object' ||
    attributes === null ||
    Array.isArray(attributes)
  ) {
    return null;
  }

  return {
    category,
    subtype,
    attributes: attributes as RentalAttributes,
  };
}

/**
 * Category-aware check of the shared property columns. `minimumRooms` keeps
 * each reader's existing residential rule (details: > 0, others: >= 0).
 */
export function propertyColumnsAreConsistent(
  snapshot: PropertySnapshotSource,
  asset: ResolvedPropertyAsset,
  minimumRooms: 0 | 1,
): boolean {
  const definition = RENTAL_CATEGORY_REGISTRY[asset.category];
  const area = decimalToNumber(snapshot.approximateAreaSqM);

  if (definition.columns.areaSqM) {
    if (area === null || !Number.isFinite(area) || area <= 0) {
      return false;
    }
  } else if (area !== null) {
    return false;
  }

  if (definition.columns.residentialLayout) {
    const optional = (definition.optionalRoomsSubtypes ?? []).includes(
      asset.subtype,
    );

    for (const value of [snapshot.rooms, snapshot.bathrooms]) {
      if (value === null) {
        if (!optional) {
          return false;
        }
        continue;
      }

      if (!Number.isInteger(value) || value < minimumRooms) {
        return false;
      }
    }
  } else if (snapshot.rooms !== null || snapshot.bathrooms !== null) {
    return false;
  }

  return true;
}

/** Response fields added for rental categories (stable, codes only). */
export function categoryResponseFields(
  asset: ResolvedPropertyAsset,
  pricing: ResolvedRevisionPricing,
) {
  return {
    category: asset.category,
    subtype: asset.subtype,
    pricingUnit: pricing.pricingUnit,
    unitPrice: pricing.unitPrice,
    billingEveryUnits: pricing.billingEveryUnits,
    securityDepositAmount: pricing.securityDepositAmount,
  };
}
