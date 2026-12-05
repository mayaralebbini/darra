-- CreateEnum
CREATE TYPE "RentalCategory" AS ENUM ('RESIDENTIAL', 'COMMERCIAL', 'VEHICLE', 'MACHINERY');

-- CreateEnum
CREATE TYPE "RentalAssetSubtype" AS ENUM ('APARTMENT', 'STUDIO', 'HOUSE', 'VILLA', 'CHALET_FARM', 'SHOP', 'OFFICE', 'WAREHOUSE', 'SHOWROOM', 'CAR', 'PICKUP_VAN', 'EXCAVATOR', 'LOADER', 'BULLDOZER', 'CRANE', 'FORKLIFT', 'GENERATOR', 'CONCRETE_MIXER', 'OTHER');

-- CreateEnum
CREATE TYPE "RentalPricingUnit" AS ENUM ('DAY', 'WEEK', 'MONTH');

-- AlterTable
ALTER TABLE "rental_contract_revisions" ADD COLUMN     "billing_every_units" SMALLINT,
ADD COLUMN     "pricing_unit" "RentalPricingUnit" NOT NULL DEFAULT 'MONTH',
ADD COLUMN     "security_deposit_amount" DECIMAL(12,2) NOT NULL DEFAULT 0,
ADD COLUMN     "unit_price" DECIMAL(12,2),
ALTER COLUMN "monthly_rent" DROP NOT NULL,
ALTER COLUMN "payment_frequency_months" DROP NOT NULL;

-- AlterTable
ALTER TABLE "rental_property_snapshots" ADD COLUMN     "attributes" JSONB NOT NULL DEFAULT '{}',
ADD COLUMN     "category" "RentalCategory" NOT NULL DEFAULT 'RESIDENTIAL',
ADD COLUMN     "subtype" "RentalAssetSubtype",
ALTER COLUMN "type" DROP NOT NULL,
ALTER COLUMN "rooms" DROP NOT NULL,
ALTER COLUMN "bathrooms" DROP NOT NULL,
ALTER COLUMN "approximate_area_sq_m" DROP NOT NULL;

-- AlterTable
ALTER TABLE "rental_tenant_reviews" ADD COLUMN     "driving_license_confirmed_at" TIMESTAMPTZ(3);

-- CreateIndex
CREATE INDEX "rental_property_snapshots_category_idx" ON "rental_property_snapshots"("category");

-- Backfill (data-preserving). Every pre-existing contract is a RESIDENTIAL
-- MONTH contract: its generic pricing mirrors the unchanged legacy monthly
-- columns and its subtype mirrors its legacy property type. Legacy columns
-- are not modified. Rows written later by an older backend build keep the
-- defaults (MONTH / RESIDENTIAL / '{}') and NULL unit_price / subtype,
-- which the application reads as monthly_rent / type.
UPDATE "rental_contract_revisions"
SET "unit_price" = "monthly_rent",
    "billing_every_units" = "payment_frequency_months"
WHERE "unit_price" IS NULL
  AND "monthly_rent" IS NOT NULL;

UPDATE "rental_property_snapshots"
SET "subtype" = ("type"::text)::"RentalAssetSubtype"
WHERE "subtype" IS NULL
  AND "type" IS NOT NULL;
