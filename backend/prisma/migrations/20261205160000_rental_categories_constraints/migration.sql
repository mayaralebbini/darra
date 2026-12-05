-- Rental categories: align the raw CHECK constraints of the initial data
-- model with DAY / WEEK pricing and annual commercial billing. Additive and
-- data-preserving: every existing row satisfies the new constraints (all
-- existing revisions are MONTH with 1/3/6-month billing and end > start).

-- Annual (12-month) billing is allowed for commercial contracts (enforced
-- per category in the application). NULL (DAY / WEEK) still passes.
ALTER TABLE "rental_contract_revisions"
  DROP CONSTRAINT "rental_contract_revisions_frequency_check";

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_frequency_check"
  CHECK ("payment_frequency_months" IN (1, 3, 6, 12));

-- A one-day DAY contract starts and ends on the same date.
ALTER TABLE "rental_contract_revisions"
  DROP CONSTRAINT "rental_contract_revisions_date_range_check";

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_date_range_check"
  CHECK (
    "end_date" > "start_date"
    OR ("pricing_unit" = 'DAY' AND "end_date" = "start_date")
  );

-- Generic pricing columns.
ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_unit_price_positive_check"
  CHECK ("unit_price" IS NULL OR "unit_price" > 0);

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_billing_every_units_check"
  CHECK ("billing_every_units" IS NULL OR "billing_every_units" > 0);

ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_security_deposit_check"
  CHECK ("security_deposit_amount" >= 0);

-- Legacy monthly columns are populated exactly for MONTH pricing, so DAY /
-- WEEK revisions never carry a derived ("fake") monthly amount.
ALTER TABLE "rental_contract_revisions"
  ADD CONSTRAINT "rental_contract_revisions_monthly_columns_check"
  CHECK (
    ("pricing_unit" = 'MONTH'
      AND "monthly_rent" IS NOT NULL
      AND "payment_frequency_months" IS NOT NULL)
    OR ("pricing_unit" <> 'MONTH'
      AND "monthly_rent" IS NULL
      AND "payment_frequency_months" IS NULL)
  );
