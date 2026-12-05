/*
 * DARRA Training Demo Data Seed
 * ---------------------------------
 * Safe scope: local/training PostgreSQL only.
 * The script resets ONLY deterministic DEMO-* records created by this file.
 * It does not truncate tables and does not touch ordinary user-created data.
 *
 * Usage from backend folder:
 *   node scripts/seed-demo-data.js
 */

require('dotenv').config();

const bcrypt = require('bcryptjs');
const { Client } = require('pg');

const DATABASE_URL = process.env.DATABASE_URL;

if (!DATABASE_URL) {
  console.error('DATABASE_URL is not configured.');
  process.exit(1);
}

const PASSWORD = 'DarraDemo2026!';

const ids = {
  users: {
    admin: '10000000-0000-4000-8000-000000000001',
    owner: '10000000-0000-4000-8000-000000000002',
    member: '10000000-0000-4000-8000-000000000003',
    applicant: '10000000-0000-4000-8000-000000000004',
    tenant: '10000000-0000-4000-8000-000000000005',
  },
  associations: {
    public: '20000000-0000-4000-8000-000000000001',
    private: '20000000-0000-4000-8000-000000000002',
  },
  members: {
    publicOwner: '21000000-0000-4000-8000-000000000001',
    publicMember: '21000000-0000-4000-8000-000000000002',
    privateOwner: '21000000-0000-4000-8000-000000000003',
  },
  joinRequest: '24000000-0000-4000-8000-000000000001',
  invitation: '25000000-0000-4000-8000-000000000001',
  joinCode: '26000000-0000-4000-8000-000000000001',
  rentals: {
    active: '30000000-0000-4000-8000-000000000001',
    verification: '30000000-0000-4000-8000-000000000002',
  },
  revisions: {
    active: '31000000-0000-4000-8000-000000000001',
    verification: '31000000-0000-4000-8000-000000000002',
  },
  properties: {
    active: '32000000-0000-4000-8000-000000000001',
    verification: '32000000-0000-4000-8000-000000000002',
  },
  rentalCode: '34000000-0000-4000-8000-000000000001',
  tenantReview: '35000000-0000-4000-8000-000000000001',
  linkRequest: '37000000-0000-4000-8000-000000000001',
  payments: {
    jamPaid: '40000000-0000-4000-8000-000000000001',
    jamDue: '40000000-0000-4000-8000-000000000002',
    rentalPaid: '40000000-0000-4000-8000-000000000003',
    rentalDue: '40000000-0000-4000-8000-000000000004',
  },
  transactions: {
    jamPayout: '41000000-0000-4000-8000-000000000001',
    jamContribution: '41000000-0000-4000-8000-000000000002',
    rentalReceived: '41000000-0000-4000-8000-000000000003',
    rentalPaid: '41000000-0000-4000-8000-000000000004',
  },
  notifications: {
    joinRequest: '50000000-0000-4000-8000-000000000001',
    rentalVerification: '50000000-0000-4000-8000-000000000002',
    invitation: '50000000-0000-4000-8000-000000000003',
    paymentDue: '50000000-0000-4000-8000-000000000004',
    system: '50000000-0000-4000-8000-000000000005',
  },
};

function demoShareId(associationNumber, shareNumber) {
  const suffix = `${associationNumber}${String(shareNumber).padStart(3, '0')}`;
  return `22000000-0000-4000-8000-${suffix.padStart(12, '0')}`;
}

function demoTurnId(associationNumber, turnNumber) {
  const suffix = `${associationNumber}${String(turnNumber).padStart(3, '0')}`;
  return `23000000-0000-4000-8000-${suffix.padStart(12, '0')}`;
}

function demoScheduleId(contractNumber, sequence) {
  const suffix = `${contractNumber}${String(sequence).padStart(3, '0')}`;
  return `33000000-0000-4000-8000-${suffix.padStart(12, '0')}`;
}

function demoTimelineId(sequence) {
  return `42000000-0000-4000-8000-${String(sequence).padStart(12, '0')}`;
}

function isoMonthDate(year, month, day = 1) {
  return `${year}-${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`;
}

async function upsertUser(client, user, passwordHash) {
  await client.query(
    `
      INSERT INTO users (
        id, full_name, username, mobile_number, email,
        password_hash, role, status, created_at, updated_at
      )
      VALUES ($1::uuid, $2, $3, $4, $5, $6, $7, 'ACTIVE', NOW(), NOW())
      ON CONFLICT (id) DO UPDATE SET
        full_name = EXCLUDED.full_name,
        username = EXCLUDED.username,
        mobile_number = EXCLUDED.mobile_number,
        email = EXCLUDED.email,
        password_hash = EXCLUDED.password_hash,
        role = EXCLUDED.role,
        status = 'ACTIVE',
        deactivated_at = NULL,
        updated_at = NOW()
    `,
    [
      user.id,
      user.fullName,
      user.username,
      user.mobileNumber,
      user.email,
      passwordHash,
      user.role,
    ],
  );
}

// ============================================================
// RENTAL CATEGORY DEMO CONTRACTS
// ============================================================
//
// One demo contract per new rental category / pricing unit. All are
// READY_TO_START (approved by the demo tenant, starting in the future), so
// no payments or wallet rows exist for them yet. Schedules follow the same
// rules as RentalContractCalculatorService (inclusive dates, single payment
// for short DAY / WEEK contracts, remainder on the last installment).

const CATEGORY_DEMO_CONTRACTS = [
  {
    n: 3,
    displayId: 'DEMO-RNT-003',
    contractName: 'Downtown Amman Shop',
    category: 'COMMERCIAL',
    subtype: 'SHOP',
    pricingUnit: 'MONTH',
    unitPrice: 600,
    billingEveryUnits: 1,
    startDate: '2027-01-01',
    endDate: '2027-12-31',
    securityDeposit: 600,
    property: {
      name: 'Shop - King Faisal Street',
      governorate: 'Amman',
      cityArea: 'Downtown (Al-Balad)',
      detailedAddress: 'Training address, King Faisal Street, Downtown Amman',
      buildingNumber: '21',
      floorNumber: 'Ground',
      unitNumber: '2',
      areaSqM: 45,
      attributes: {
        floorLevel: 'GROUND',
        frontageWidthM: 4.5,
        streetFacing: true,
        permittedActivity: 'Clothing and accessories retail',
        keyMoneyAmount: 5000,
        annualIncreasePercent: 5,
        separateMeters: true,
        signageAllowed: true,
        businessLicenseBy: 'TENANT',
      },
    },
  },
  {
    n: 4,
    displayId: 'DEMO-RNT-004',
    contractName: 'Abdali Office',
    category: 'COMMERCIAL',
    subtype: 'OFFICE',
    pricingUnit: 'MONTH',
    unitPrice: 850,
    billingEveryUnits: 3,
    startDate: '2027-01-01',
    endDate: '2027-12-31',
    securityDeposit: 850,
    property: {
      name: 'Office - Abdali Boulevard',
      governorate: 'Amman',
      cityArea: 'Al-Abdali',
      detailedAddress: 'Training address, Abdali Boulevard, Amman',
      buildingNumber: '5',
      floorNumber: '7',
      unitNumber: '704',
      areaSqM: 120,
      attributes: {
        floorLevel: 'UPPER',
        streetFacing: false,
        permittedActivity: 'Software consultancy offices',
        annualIncreasePercent: 3,
        separateMeters: true,
        signageAllowed: false,
        businessLicenseBy: 'TENANT',
      },
    },
  },
  {
    n: 5,
    displayId: 'DEMO-RNT-005',
    contractName: 'Sahab Warehouse',
    category: 'COMMERCIAL',
    subtype: 'WAREHOUSE',
    pricingUnit: 'MONTH',
    unitPrice: 1200,
    billingEveryUnits: 12,
    startDate: '2027-01-01',
    endDate: '2028-12-31',
    securityDeposit: 2400,
    property: {
      name: 'Warehouse - Sahab Industrial City',
      governorate: 'Amman',
      cityArea: 'Sahab',
      detailedAddress: 'Training address, King Abdullah II Industrial City, Sahab',
      buildingNumber: '14',
      floorNumber: null,
      unitNumber: null,
      areaSqM: 800,
      attributes: {
        floorLevel: 'GROUND',
        streetFacing: true,
        permittedActivity: 'Storage of packaged food products',
        separateMeters: true,
        signageAllowed: true,
        businessLicenseBy: 'TENANT',
      },
    },
  },
  {
    n: 6,
    displayId: 'DEMO-RNT-006',
    contractName: 'Toyota Corolla - 10 days',
    category: 'VEHICLE',
    subtype: 'CAR',
    pricingUnit: 'DAY',
    unitPrice: 30,
    billingEveryUnits: null,
    startDate: '2026-12-20',
    endDate: '2026-12-29',
    securityDeposit: 200,
    licenseConfirmed: true,
    property: {
      name: 'Toyota Corolla 2022',
      governorate: 'Amman',
      cityArea: 'Khalda',
      detailedAddress: 'Training pickup point, Khalda, Amman',
      attributes: {
        make: 'Toyota',
        model: 'Corolla',
        year: 2022,
        plateNumber: '10-12345',
        color: 'White',
        transmission: 'AUTOMATIC',
        fuelType: 'HYBRID',
        seats: 5,
        odometerKm: 48200,
        includedKmPerDay: 250,
        extraKmFee: 0.1,
        fuelPolicy: 'SAME_LEVEL',
        insuranceType: 'COMPREHENSIVE',
        trafficFinesPaidBy: 'RENTER',
        minimumDriverAge: 21,
        deliveryIncluded: false,
      },
    },
  },
  {
    n: 7,
    displayId: 'DEMO-RNT-007',
    contractName: 'Kia Picanto - weekly',
    category: 'VEHICLE',
    subtype: 'CAR',
    pricingUnit: 'WEEK',
    unitPrice: 140,
    billingEveryUnits: 1,
    startDate: '2027-01-02',
    endDate: '2027-02-26',
    securityDeposit: 150,
    licenseConfirmed: true,
    property: {
      name: 'Kia Picanto 2021',
      governorate: 'Irbid',
      cityArea: 'University Street',
      detailedAddress: 'Training pickup point, University Street, Irbid',
      attributes: {
        make: 'Kia',
        model: 'Picanto',
        year: 2021,
        plateNumber: '22-67890',
        color: 'Red',
        transmission: 'AUTOMATIC',
        fuelType: 'PETROL',
        seats: 4,
        odometerKm: 61500,
        fuelPolicy: 'FULL_TO_FULL',
        insuranceType: 'THIRD_PARTY',
        trafficFinesPaidBy: 'RENTER',
        minimumDriverAge: 23,
        deliveryIncluded: true,
      },
    },
  },
  {
    n: 8,
    displayId: 'DEMO-RNT-008',
    contractName: 'Hyundai excavator with operator',
    category: 'MACHINERY',
    subtype: 'EXCAVATOR',
    pricingUnit: 'WEEK',
    unitPrice: 1400,
    billingEveryUnits: null,
    startDate: '2027-01-10',
    endDate: '2027-01-23',
    securityDeposit: 1000,
    property: {
      name: 'Hyundai R215 Excavator',
      governorate: 'Zarqa',
      cityArea: 'Al-Hashemiya',
      detailedAddress: 'Training work site, Al-Hashemiya, Zarqa',
      attributes: {
        make: 'Hyundai',
        model: 'R215',
        year: 2019,
        serialNumber: 'HYD-R215-0098',
        capacityValue: 21,
        capacityUnit: 'TONS',
        hourMeterAtHandover: 7420,
        operatorIncluded: true,
        operatorCostIncluded: true,
        maxHoursPerDay: 10,
        overtimeRatePerHour: 25,
        fuelPaidBy: 'RENTER',
        transportIncluded: true,
        maintenanceBy: 'OWNER',
        damageResponsibilityNote:
          'Renter covers damage caused by misuse on site; normal wear is on the owner.',
        insured: true,
      },
    },
  },
  {
    n: 9,
    displayId: 'DEMO-RNT-009',
    contractName: '100 kVA generator - monthly',
    category: 'MACHINERY',
    subtype: 'GENERATOR',
    pricingUnit: 'MONTH',
    unitPrice: 900,
    billingEveryUnits: 1,
    startDate: '2027-01-01',
    endDate: '2027-03-31',
    securityDeposit: 500,
    property: {
      name: 'Perkins 100 kVA Generator',
      governorate: 'Balqa',
      cityArea: 'Al-Salt',
      detailedAddress: 'Training work site, Al-Salt, Balqa',
      attributes: {
        make: 'Perkins',
        model: 'P100',
        year: 2020,
        capacityValue: 100,
        capacityUnit: 'KVA',
        hourMeterAtHandover: 3100,
        operatorIncluded: false,
        maxHoursPerDay: 24,
        fuelPaidBy: 'RENTER',
        transportIncluded: true,
        maintenanceBy: 'OWNER',
        insured: false,
      },
    },
  },
  {
    n: 10,
    displayId: 'DEMO-RNT-010',
    contractName: 'Dead Sea chalet - weekend',
    category: 'RESIDENTIAL',
    subtype: 'CHALET_FARM',
    pricingUnit: 'DAY',
    unitPrice: 180,
    billingEveryUnits: null,
    startDate: '2026-12-25',
    endDate: '2026-12-26',
    securityDeposit: 100,
    property: {
      name: 'Chalet - Dead Sea Road',
      governorate: 'Balqa',
      cityArea: 'Dead Sea (Sweimeh)',
      detailedAddress: 'Training address, Dead Sea Road, Sweimeh',
      buildingNumber: null,
      floorNumber: null,
      unitNumber: null,
      rooms: 3,
      bathrooms: 2,
      areaSqM: 250,
      furnished: true,
      attributes: { maxGuests: 15, hasPool: true },
    },
  },
];

function categoryDemoId(prefix, n) {
  return `${prefix}000000-0000-4000-8000-${String(n).padStart(12, '0')}`;
}

function dateOnlyUtc(value) {
  return new Date(`${value}T00:00:00.000Z`);
}

function toIsoDate(date) {
  return date.toISOString().slice(0, 10);
}

function addDays(date, days) {
  return new Date(date.getTime() + days * 86400000);
}

function addMonths(date, months) {
  const next = new Date(date.getTime());
  next.setUTCMonth(next.getUTCMonth() + months);
  return next;
}

function legacyTypeFor(category, subtype) {
  if (category !== 'RESIDENTIAL') return null;
  return ['APARTMENT', 'STUDIO', 'HOUSE', 'VILLA', 'OTHER'].includes(subtype)
    ? subtype
    : 'OTHER';
}

/** Demo schedule (whole months for MONTH; inclusive dates). */
function buildCategoryDemoSchedule(contract) {
  const start = dateOnlyUtc(contract.startDate);
  const end = dateOnlyUtc(contract.endDate);
  const cents = Math.round(contract.unitPrice * 100);
  const items = [];

  if (contract.pricingUnit === 'MONTH') {
    let periodStart = start;
    while (periodStart <= end) {
      let next = addMonths(periodStart, contract.billingEveryUnits);
      let periodEnd = addDays(next, -1);
      if (periodEnd > end) periodEnd = end;
      items.push({ start: periodStart, end: periodEnd, cents: cents * contract.billingEveryUnits });
      periodStart = next;
    }
    return items;
  }

  const totalDays = Math.round((end - start) / 86400000) + 1;
  const dailyCents = contract.pricingUnit === 'DAY' ? cents : cents / 7;
  const totalCents = Math.round(dailyCents * totalDays);

  if (contract.billingEveryUnits === null) {
    return [{ start, end, cents: totalCents }];
  }

  const periodDays =
    contract.pricingUnit === 'WEEK'
      ? contract.billingEveryUnits * 7
      : contract.billingEveryUnits;
  let offset = 0;
  let billed = 0;
  while (offset < totalDays) {
    const days = Math.min(periodDays, totalDays - offset);
    const isLast = offset + days >= totalDays;
    const amount = isLast ? totalCents - billed : Math.round(dailyCents * days);
    items.push({
      start: addDays(start, offset),
      end: addDays(start, offset + days - 1),
      cents: amount,
    });
    billed += amount;
    offset += days;
  }
  return items;
}

async function seedCategoryDemoRentals(client) {
  const contractIds = CATEGORY_DEMO_CONTRACTS.map((c) => categoryDemoId('30', c.n));
  const revisionIds = CATEGORY_DEMO_CONTRACTS.map((c) => categoryDemoId('31', c.n));

  // Reset only these deterministic demo rows.
  await client.query(`DELETE FROM rental_tenant_reviews WHERE revision_id = ANY($1::uuid[])`, [revisionIds]);
  await client.query(`DELETE FROM rental_schedule_items WHERE revision_id = ANY($1::uuid[])`, [revisionIds]);
  await client.query(`DELETE FROM rental_property_snapshots WHERE revision_id = ANY($1::uuid[])`, [revisionIds]);
  await client.query(`DELETE FROM rental_contract_history_events WHERE contract_id = ANY($1::uuid[])`, [contractIds]);
  await client.query(`DELETE FROM rental_contract_revisions WHERE contract_id = ANY($1::uuid[])`, [contractIds]);
  await client.query(`DELETE FROM rental_contracts WHERE id = ANY($1::uuid[])`, [contractIds]);

  for (const contract of CATEGORY_DEMO_CONTRACTS) {
    const contractId = categoryDemoId('30', contract.n);
    const revisionId = categoryDemoId('31', contract.n);
    const schedule = buildCategoryDemoSchedule(contract);
    const isMonth = contract.pricingUnit === 'MONTH';
    const p = contract.property;

    await client.query(
      `
        INSERT INTO rental_contracts (
          id, display_id, landlord_id, tenant_id, status,
          tenant_linked_at, approved_at, ready_to_start_at,
          created_at, updated_at
        ) VALUES (
          $1::uuid, $2, $3::uuid, $4::uuid, 'READY_TO_START',
          NOW() - INTERVAL '4 days', NOW() - INTERVAL '3 days',
          NOW() - INTERVAL '3 days', NOW() - INTERVAL '5 days', NOW()
        )
      `,
      [contractId, contract.displayId, ids.users.owner, ids.users.tenant],
    );

    await client.query(
      `
        INSERT INTO rental_contract_revisions (
          id, contract_id, revision_number, created_by_user_id,
          contract_name, start_date, end_date,
          monthly_rent, payment_frequency_months, scheduled_payment_amount,
          pricing_unit, unit_price, billing_every_units, security_deposit_amount,
          description, terms, notes,
          upfront_received, upfront_amount, upfront_full_months_covered,
          upfront_remainder_amount, first_deduction_date, created_at
        ) VALUES (
          $1::uuid, $2::uuid, 1, $3::uuid,
          $4, $5::date, $6::date,
          $7, $8, $9,
          $10::"RentalPricingUnit", $11, $12, $13,
          $14, 'Training contract only. No legal e-signature or real payment processing.',
          'Demo contract for the rental categories walkthrough.',
          FALSE, 0, 0, 0, $15::date, NOW() - INTERVAL '5 days'
        )
      `,
      [
        revisionId,
        contractId,
        ids.users.owner,
        contract.contractName,
        contract.startDate,
        contract.endDate,
        isMonth ? contract.unitPrice : null,
        isMonth ? contract.billingEveryUnits : null,
        (schedule[0].cents / 100).toFixed(2),
        contract.pricingUnit,
        contract.unitPrice,
        contract.billingEveryUnits,
        contract.securityDeposit,
        `Synthetic ${contract.category.toLowerCase()} rental used only for training.`,
        toIsoDate(schedule[0].start),
      ],
    );

    await client.query(
      `
        INSERT INTO rental_property_snapshots (
          id, revision_id, name, type, category, subtype, attributes,
          governorate, city_area, detailed_address,
          building_number, floor_number, unit_number,
          rooms, bathrooms, approximate_area_sq_m, furnished,
          description, created_at
        ) VALUES (
          $1::uuid, $2::uuid, $3, $4::"RentalPropertyType",
          $5::"RentalCategory", $6::"RentalAssetSubtype", $7::jsonb,
          $8, $9, $10, $11, $12, $13, $14, $15, $16, $17,
          NULL, NOW()
        )
      `,
      [
        categoryDemoId('32', contract.n),
        revisionId,
        p.name,
        legacyTypeFor(contract.category, contract.subtype),
        contract.category,
        contract.subtype,
        JSON.stringify(p.attributes),
        p.governorate,
        p.cityArea,
        p.detailedAddress,
        p.buildingNumber ?? null,
        p.floorNumber ?? null,
        p.unitNumber ?? null,
        p.rooms ?? null,
        p.bathrooms ?? null,
        p.areaSqM ?? null,
        p.furnished === true,
      ],
    );

    for (const [index, item] of schedule.entries()) {
      await client.query(
        `
          INSERT INTO rental_schedule_items (
            id, revision_id, sequence, period_start, period_end,
            scheduled_date, amount, status, created_at, updated_at
          ) VALUES (
            $1::uuid, $2::uuid, $3, $4::date, $5::date,
            $4::date, $6, 'SCHEDULED', NOW(), NOW()
          )
        `,
        [
          demoScheduleId(contract.n, index + 1),
          revisionId,
          index + 1,
          toIsoDate(item.start),
          toIsoDate(item.end),
          (item.cents / 100).toFixed(2),
        ],
      );
    }

    await client.query(
      `
        INSERT INTO rental_tenant_reviews (
          id, revision_id, tenant_id, status, notes, decided_at,
          driving_license_confirmed_at, created_at, updated_at
        ) VALUES (
          $1::uuid, $2::uuid, $3::uuid, 'APPROVED',
          'Approved for the demo scenario.', NOW() - INTERVAL '3 days',
          $4::timestamptz, NOW() - INTERVAL '4 days', NOW()
        )
      `,
      [
        categoryDemoId('35', contract.n),
        revisionId,
        ids.users.tenant,
        contract.licenseConfirmed ? new Date(Date.now() - 3 * 86400000).toISOString() : null,
      ],
    );

    await client.query(
      `
        INSERT INTO rental_contract_history_events (
          id, contract_id, kind, title, description, revision_number,
          occurred_at, created_at
        ) VALUES
          ($1::uuid, $3::uuid, 'CONTRACT_CREATED', 'Contract created',
           'The demo rental contract was created by the landlord.', 1,
           NOW() - INTERVAL '5 days', NOW() - INTERVAL '5 days'),
          ($2::uuid, $3::uuid, 'TENANT_REVIEW', 'Tenant approved contract',
           'The tenant approved the latest contract revision.', 1,
           NOW() - INTERVAL '3 days', NOW() - INTERVAL '3 days')
      `,
      [categoryDemoId('38', contract.n * 10 + 1), categoryDemoId('38', contract.n * 10 + 2), contractId],
    );
  }
}

async function main() {
  const client = new Client({ connectionString: DATABASE_URL });
  await client.connect();

  const passwordHash = await bcrypt.hash(PASSWORD, 12);

  try {
    await client.query('BEGIN');

    const termsResult = await client.query(`
      SELECT terms_version
      FROM terms_acceptances
      ORDER BY accepted_at DESC
      LIMIT 1
    `);
    const termsVersion = termsResult.rows[0]?.terms_version || '1.0';

    const users = [
      {
        id: ids.users.admin,
        fullName: 'DARRA Demo Administrator',
        username: 'demo_admin',
        mobileNumber: '0799000001',
        email: 'demo.admin@darra.test',
        role: 'ADMIN',
      },
      {
        id: ids.users.owner,
        fullName: 'Ahmad Demo Owner',
        username: 'demo_owner',
        mobileNumber: '0799000002',
        email: 'demo.owner@darra.test',
        role: 'USER',
      },
      {
        id: ids.users.member,
        fullName: 'Lina Demo Member',
        username: 'demo_member',
        mobileNumber: '0799000003',
        email: 'demo.member@darra.test',
        role: 'USER',
      },
      {
        id: ids.users.applicant,
        fullName: 'Omar Demo Applicant',
        username: 'demo_applicant',
        mobileNumber: '0799000004',
        email: 'demo.applicant@darra.test',
        role: 'USER',
      },
      {
        id: ids.users.tenant,
        fullName: 'Sara Demo Tenant',
        username: 'demo_tenant',
        mobileNumber: '0799000005',
        email: 'demo.tenant@darra.test',
        role: 'USER',
      },
    ];

    for (const user of users) {
      await upsertUser(client, user, passwordHash);
    }

    // Reset only deterministic demo sessions and cross-cutting rows.
    await client.query(
      `DELETE FROM auth_sessions WHERE user_id = ANY($1::uuid[])`,
      [[
        ids.users.admin,
        ids.users.owner,
        ids.users.member,
        ids.users.applicant,
        ids.users.tenant,
      ]],
    );

    await client.query(
      `DELETE FROM password_recovery_contexts WHERE user_id = ANY($1::uuid[])`,
      [[
        ids.users.admin,
        ids.users.owner,
        ids.users.member,
        ids.users.applicant,
        ids.users.tenant,
      ]],
    );

    await client.query(
      `DELETE FROM terms_acceptances WHERE user_id = ANY($1::uuid[])`,
      [[
        ids.users.admin,
        ids.users.owner,
        ids.users.member,
        ids.users.applicant,
        ids.users.tenant,
      ]],
    );

    for (let index = 0; index < users.length; index += 1) {
      const user = users[index];
      const termsAcceptanceId = `11000000-0000-4000-8000-${String(index + 1).padStart(12, '0')}`;

      await client.query(
        `
          INSERT INTO terms_acceptances (
            id, user_id, terms_version, source, accepted_at
          )
          VALUES ($1::uuid, $2::uuid, $3, 'REGISTRATION', NOW())
        `,
        [termsAcceptanceId, user.id, termsVersion],
      );

      await client.query(
        `
          INSERT INTO user_settings (
            user_id, in_app_notifications_enabled, created_at, updated_at
          )
          VALUES ($1::uuid, TRUE, NOW(), NOW())
          ON CONFLICT (user_id) DO UPDATE SET
            in_app_notifications_enabled = TRUE,
            updated_at = NOW()
        `,
        [user.id],
      );
    }

    await client.query(
      `DELETE FROM mock_payment_cards WHERE user_id = ANY($1::uuid[])`,
      [[ids.users.owner, ids.users.tenant]],
    );

    await client.query(
      `
        INSERT INTO mock_payment_cards (
          id, user_id, status, last4, expiry_month, expiry_year, created_at
        ) VALUES
          ('60000000-0000-4000-8000-000000000001'::uuid, $1::uuid, 'ACTIVE', '4242', 12, 2030, NOW()),
          ('60000000-0000-4000-8000-000000000002'::uuid, $2::uuid, 'ACTIVE', '1881', 10, 2030, NOW())
      `,
      [ids.users.owner, ids.users.tenant],
    );

    // Remove deterministic demo notifications and wallet rows before domain reset.
    await client.query(
      `DELETE FROM notification_targets WHERE notification_id = ANY($1::uuid[])`,
      [[
        ids.notifications.joinRequest,
        ids.notifications.rentalVerification,
        ids.notifications.invitation,
        ids.notifications.paymentDue,
        ids.notifications.system,
      ]],
    );
    await client.query(
      `DELETE FROM notifications WHERE id = ANY($1::uuid[])`,
      [[
        ids.notifications.joinRequest,
        ids.notifications.rentalVerification,
        ids.notifications.invitation,
        ids.notifications.paymentDue,
        ids.notifications.system,
      ]],
    );

    await client.query(
      `DELETE FROM wallet_transactions WHERE id = ANY($1::uuid[])`,
      [[
        ids.transactions.jamPayout,
        ids.transactions.jamContribution,
        ids.transactions.rentalReceived,
        ids.transactions.rentalPaid,
      ]],
    );
    await client.query(
      `DELETE FROM payment_timeline_events WHERE payment_id = ANY($1::uuid[])`,
      [[
        ids.payments.jamPaid,
        ids.payments.jamDue,
        ids.payments.rentalPaid,
        ids.payments.rentalDue,
      ]],
    );
    await client.query(
      `DELETE FROM payments WHERE id = ANY($1::uuid[])`,
      [[
        ids.payments.jamPaid,
        ids.payments.jamDue,
        ids.payments.rentalPaid,
        ids.payments.rentalDue,
      ]],
    );

    // Reset deterministic demo Association rows.
    await client.query(
      `DELETE FROM association_invitations WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM association_join_requests WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM association_join_codes WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM association_receiving_turns WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM association_shares WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM association_members WHERE association_id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );
    await client.query(
      `DELETE FROM associations WHERE id = ANY($1::uuid[])`,
      [[ids.associations.public, ids.associations.private]],
    );

    await client.query(
      `
        INSERT INTO associations (
          id, display_id, owner_id, name, visibility, status,
          monthly_receiving_amount, monthly_contribution_per_share,
          total_shares, start_date, owner_receiving_turn,
          description, conditions, schedule_version, created_at, updated_at
        ) VALUES
          (
            $1::uuid, 'DEMO-JAM-001', $3::uuid, 'Future Builders Demo',
            'PUBLIC', 'OPEN_FOR_JOINING', 1000.00, 100.00, 10,
            '2026-10-01'::date, 3,
            'Public demo Jam3ete used to explain owner management, members, shares, join requests, invitations and wallet traceability.',
            'Training data only. Members must follow the simulated receiving schedule.',
            1, NOW(), NOW()
          ),
          (
            $2::uuid, 'DEMO-JAM-002', $3::uuid, 'Private Growth Circle Demo',
            'PRIVATE', 'OPEN_FOR_JOINING', 600.00, 100.00, 6,
            '2026-11-01'::date, 2,
            'Private demo Jam3ete used to demonstrate the Join by Code workflow.',
            'Training data only. A valid private code still requires owner approval.',
            1, NOW(), NOW()
          )
      `,
      [ids.associations.public, ids.associations.private, ids.users.owner],
    );

    await client.query(
      `
        INSERT INTO association_members (
          id, association_id, user_id, role, status,
          joined_at, created_at, updated_at
        ) VALUES
          ($1::uuid, $4::uuid, $6::uuid, 'OWNER', 'ACTIVE', NOW(), NOW(), NOW()),
          ($2::uuid, $4::uuid, $7::uuid, 'MEMBER', 'ACTIVE', NOW(), NOW(), NOW()),
          ($3::uuid, $5::uuid, $6::uuid, 'OWNER', 'ACTIVE', NOW(), NOW(), NOW())
      `,
      [
        ids.members.publicOwner,
        ids.members.publicMember,
        ids.members.privateOwner,
        ids.associations.public,
        ids.associations.private,
        ids.users.owner,
        ids.users.member,
      ],
    );

    // Public Jam3ete: 10 shares; owner owns #1, member owns #2.
    for (let share = 1; share <= 10; share += 1) {
      const memberId = share === 1
        ? ids.members.publicOwner
        : share === 2
          ? ids.members.publicMember
          : null;
      const status = memberId ? 'ACTIVE' : 'AVAILABLE';
      await client.query(
        `
          INSERT INTO association_shares (
            id, association_id, member_id, share_number, status,
            assigned_at, created_at, updated_at
          )
          VALUES ($1::uuid, $2::uuid, $3::uuid, $4, $5, $6, NOW(), NOW())
        `,
        [
          demoShareId(1, share),
          ids.associations.public,
          memberId,
          share,
          status,
          memberId ? new Date() : null,
        ],
      );
    }

    // Private Jam3ete: 6 shares; owner owns #1.
    for (let share = 1; share <= 6; share += 1) {
      const memberId = share === 1 ? ids.members.privateOwner : null;
      const status = memberId ? 'ACTIVE' : 'AVAILABLE';
      await client.query(
        `
          INSERT INTO association_shares (
            id, association_id, member_id, share_number, status,
            assigned_at, created_at, updated_at
          )
          VALUES ($1::uuid, $2::uuid, $3::uuid, $4, $5, $6, NOW(), NOW())
        `,
        [
          demoShareId(2, share),
          ids.associations.private,
          memberId,
          share,
          status,
          memberId ? new Date() : null,
        ],
      );
    }

    // Receiving schedules. The owner is deliberately not turn #1.
    const publicDates = [
      '2026-10-01', '2026-11-01', '2026-12-01', '2027-01-01', '2027-02-01',
      '2027-03-01', '2027-04-01', '2027-05-01', '2027-06-01', '2027-07-01',
    ];
    for (let turn = 1; turn <= 10; turn += 1) {
      const shareId = turn === 1
        ? demoShareId(1, 2)
        : turn === 3
          ? demoShareId(1, 1)
          : null;
      await client.query(
        `
          INSERT INTO association_receiving_turns (
            id, association_id, share_id, turn_number, scheduled_date,
            owner_reserved, created_at, updated_at
          )
          VALUES ($1::uuid, $2::uuid, $3::uuid, $4, $5::date, $6, NOW(), NOW())
        `,
        [
          demoTurnId(1, turn),
          ids.associations.public,
          shareId,
          turn,
          publicDates[turn - 1],
          turn === 3,
        ],
      );
    }

    const privateDates = [
      '2026-11-01', '2026-12-01', '2027-01-01',
      '2027-02-01', '2027-03-01', '2027-04-01',
    ];
    for (let turn = 1; turn <= 6; turn += 1) {
      await client.query(
        `
          INSERT INTO association_receiving_turns (
            id, association_id, share_id, turn_number, scheduled_date,
            owner_reserved, created_at, updated_at
          )
          VALUES ($1::uuid, $2::uuid, $3::uuid, $4, $5::date, $6, NOW(), NOW())
        `,
        [
          demoTurnId(2, turn),
          ids.associations.private,
          turn === 2 ? demoShareId(2, 1) : null,
          turn,
          privateDates[turn - 1],
          turn === 2,
        ],
      );
    }

    await client.query(
      `
        INSERT INTO association_join_codes (
          id, association_id, code, expires_at, created_at
        ) VALUES ($1::uuid, $2::uuid, 'DMO123', '2026-12-31T23:59:59Z', NOW())
      `,
      [ids.joinCode, ids.associations.private],
    );

    await client.query(
      `
        INSERT INTO association_join_requests (
          id, association_id, applicant_id, source, requested_shares,
          status, created_at, updated_at
        ) VALUES (
          $1::uuid, $2::uuid, $3::uuid, 'PUBLIC_LISTING', 1,
          'PENDING', NOW() - INTERVAL '25 minutes', NOW()
        )
      `,
      [ids.joinRequest, ids.associations.public, ids.users.applicant],
    );

    await client.query(
      `
        INSERT INTO association_invitations (
          id, association_id, invited_user_id, invited_by_id,
          requested_shares, status, sent_at, expires_at,
          created_at, updated_at
        ) VALUES (
          $1::uuid, $2::uuid, $3::uuid, $4::uuid,
          1, 'PENDING', NOW() - INTERVAL '15 minutes', NOW() + INTERVAL '7 days',
          NOW(), NOW()
        )
      `,
      [ids.invitation, ids.associations.public, ids.users.tenant, ids.users.owner],
    );

    // Reset deterministic demo Rental rows.
    await client.query(
      `DELETE FROM rental_termination_requests WHERE contract_id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );
    await client.query(
      `DELETE FROM rental_tenant_reviews WHERE revision_id = ANY($1::uuid[])`,
      [[ids.revisions.active, ids.revisions.verification]],
    );
    await client.query(
      `DELETE FROM rental_schedule_items WHERE revision_id = ANY($1::uuid[])`,
      [[ids.revisions.active, ids.revisions.verification]],
    );
    await client.query(
      `DELETE FROM rental_property_snapshots WHERE revision_id = ANY($1::uuid[])`,
      [[ids.revisions.active, ids.revisions.verification]],
    );
    await client.query(
      `DELETE FROM rental_link_requests WHERE contract_id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );
    await client.query(
      `DELETE FROM rental_contract_codes WHERE contract_id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );
    await client.query(
      `DELETE FROM rental_contract_history_events WHERE contract_id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );
    await client.query(
      `DELETE FROM rental_contract_revisions WHERE contract_id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );
    await client.query(
      `DELETE FROM rental_contracts WHERE id = ANY($1::uuid[])`,
      [[ids.rentals.active, ids.rentals.verification]],
    );

    await client.query(
      `
        INSERT INTO rental_contracts (
          id, display_id, landlord_id, tenant_id, status,
          tenant_linked_at, approved_at, ready_to_start_at, activated_at,
          created_at, updated_at
        ) VALUES
          (
            $1::uuid, 'DEMO-RNT-001', $3::uuid, $4::uuid, 'ACTIVE',
            NOW() - INTERVAL '45 days', NOW() - INTERVAL '35 days',
            NOW() - INTERVAL '30 days', NOW() - INTERVAL '20 days',
            NOW() - INTERVAL '60 days', NOW()
          ),
          (
            $2::uuid, 'DEMO-RNT-002', $3::uuid, NULL, 'WAITING_FOR_TENANT_VERIFICATION',
            NULL, NULL, NULL, NULL,
            NOW() - INTERVAL '2 days', NOW()
          )
      `,
      [ids.rentals.active, ids.rentals.verification, ids.users.owner, ids.users.tenant],
    );

    await client.query(
      `
        INSERT INTO rental_contract_revisions (
          id, contract_id, revision_number, created_by_user_id,
          contract_name, start_date, end_date,
          monthly_rent, payment_frequency_months, scheduled_payment_amount,
          description, terms, notes,
          upfront_received, upfront_amount, upfront_full_months_covered,
          upfront_remainder_amount, first_deduction_date, created_at
        ) VALUES
          (
            $1::uuid, $3::uuid, 1, $5::uuid,
            'Demo Apartment Rental', '2026-09-01'::date, '2027-08-31'::date,
            450.00, 1, 450.00,
            'Synthetic active rental contract for the trainer demonstration.',
            'Training contract only. No legal e-signature or real payment processing.',
            'Demo contract prepared for runtime verification.',
            FALSE, 0, 0, 0, '2026-09-05'::date,
            NOW() - INTERVAL '60 days'
          ),
          (
            $2::uuid, $4::uuid, 1, $5::uuid,
            'Pending Tenant Verification Demo', '2026-10-01'::date, '2027-09-30'::date,
            325.00, 1, 325.00,
            'Synthetic contract waiting for landlord verification of the requesting tenant.',
            'Training contract only.',
            'Use this record to explain the contract-code verification workflow.',
            FALSE, 0, 0, 0, '2026-10-05'::date,
            NOW() - INTERVAL '2 days'
          )
      `,
      [ids.revisions.active, ids.revisions.verification, ids.rentals.active, ids.rentals.verification, ids.users.owner],
    );

    await client.query(
      `
        INSERT INTO rental_property_snapshots (
          id, revision_id, name, type, governorate, city_area,
          detailed_address, building_number, floor_number, unit_number,
          rooms, bathrooms, approximate_area_sq_m, furnished,
          description, created_at
        ) VALUES
          (
            $1::uuid, $3::uuid, 'Demo Apartment - Abdoun', 'APARTMENT',
            'Amman', 'Abdoun', 'Training address, Abdoun, Amman',
            '12', '3', '7', 3, 2, 135.00, TRUE,
            'Synthetic furnished apartment used only for training.', NOW()
          ),
          (
            $2::uuid, $4::uuid, 'Demo Studio - Shmeisani', 'STUDIO',
            'Amman', 'Shmeisani', 'Training address, Shmeisani, Amman',
            '8', '2', '4', 1, 1, 65.00, FALSE,
            'Synthetic studio used for tenant verification demonstration.', NOW()
          )
      `,
      [ids.properties.active, ids.properties.verification, ids.revisions.active, ids.revisions.verification],
    );

    const activeSchedule = [
      { seq: 1, start: '2026-09-01', end: '2026-09-30', due: '2026-09-05', status: 'PAID' },
      { seq: 2, start: '2026-10-01', end: '2026-10-31', due: '2026-10-05', status: 'SCHEDULED' },
      { seq: 3, start: '2026-11-01', end: '2026-11-30', due: '2026-11-05', status: 'SCHEDULED' },
    ];
    for (const row of activeSchedule) {
      await client.query(
        `
          INSERT INTO rental_schedule_items (
            id, revision_id, sequence, period_start, period_end,
            scheduled_date, amount, status, created_at, updated_at
          ) VALUES (
            $1::uuid, $2::uuid, $3, $4::date, $5::date,
            $6::date, 450.00, $7, NOW(), NOW()
          )
        `,
        [demoScheduleId(1, row.seq), ids.revisions.active, row.seq, row.start, row.end, row.due, row.status],
      );
    }

    await client.query(
      `
        INSERT INTO rental_tenant_reviews (
          id, revision_id, tenant_id, status, notes,
          decided_at, created_at, updated_at
        ) VALUES (
          $1::uuid, $2::uuid, $3::uuid, 'APPROVED',
          'Approved for the demo scenario.', NOW() - INTERVAL '35 days',
          NOW() - INTERVAL '36 days', NOW()
        )
      `,
      [ids.tenantReview, ids.revisions.active, ids.users.tenant],
    );

    await client.query(
      `
        INSERT INTO rental_contract_codes (
          id, contract_id, code, available, created_at
        ) VALUES ($1::uuid, $2::uuid, 'RNT123', TRUE, NOW() - INTERVAL '2 days')
      `,
      [ids.rentalCode, ids.rentals.verification],
    );

    await client.query(
      `
        INSERT INTO rental_link_requests (
          id, contract_id, contract_code_id, requester_user_id,
          status, requested_at, created_at, updated_at
        ) VALUES (
          $1::uuid, $2::uuid, $3::uuid, $4::uuid,
          'PENDING', NOW() - INTERVAL '30 minutes', NOW(), NOW()
        )
      `,
      [ids.linkRequest, ids.rentals.verification, ids.rentalCode, ids.users.applicant],
    );

    await client.query(
      `
        INSERT INTO rental_contract_history_events (
          id, contract_id, kind, title, description, revision_number,
          occurred_at, created_at
        ) VALUES
          (
            '38000000-0000-4000-8000-000000000001'::uuid,
            $1::uuid, 'CONTRACT_CREATED', 'Contract created',
            'The demo rental contract was created by the landlord.', 1,
            NOW() - INTERVAL '60 days', NOW() - INTERVAL '60 days'
          ),
          (
            '38000000-0000-4000-8000-000000000002'::uuid,
            $1::uuid, 'TENANT_REVIEW', 'Tenant approved contract',
            'The tenant approved the latest contract revision.', 1,
            NOW() - INTERVAL '35 days', NOW() - INTERVAL '35 days'
          ),
          (
            '38000000-0000-4000-8000-000000000003'::uuid,
            $1::uuid, 'STATUS_CHANGE', 'Contract activated',
            'The contract became active in the training workflow.', 1,
            NOW() - INTERVAL '20 days', NOW() - INTERVAL '20 days'
          )
      `,
      [ids.rentals.active],
    );

    await seedCategoryDemoRentals(client);

    // Payments and wallet activity.
    await client.query(
      `
        INSERT INTO payments (
          id, user_id, rental_schedule_item_id, payment_number,
          source_module, source_object_id, source_display_name,
          amount, currency_code, status, due_date,
          rental_period_start, rental_period_end,
          jam3ete_cycle_number, jam3ete_share_number,
          paid_at, created_at, updated_at
        ) VALUES
          (
            $1::uuid, $5::uuid, NULL, 'DEMO-PAY-JAM-001',
            'JAM3ETE', $6::uuid, 'Future Builders Demo',
            100.00, 'JOD', 'PAID', CURRENT_DATE - 10,
            NULL, NULL, 1, 1,
            NOW() - INTERVAL '10 days', NOW() - INTERVAL '11 days', NOW()
          ),
          (
            $2::uuid, $5::uuid, NULL, 'DEMO-PAY-JAM-002',
            'JAM3ETE', $6::uuid, 'Future Builders Demo',
            100.00, 'JOD', 'DUE', CURRENT_DATE,
            NULL, NULL, 2, 1,
            NULL, NOW() - INTERVAL '1 day', NOW()
          ),
          (
            $3::uuid, $7::uuid, $8::uuid, 'DEMO-PAY-RNT-001',
            'RENTALS', $9::uuid, 'Demo Apartment Rental',
            450.00, 'JOD', 'PAID', '2026-09-05'::date,
            '2026-09-01'::date, '2026-09-30'::date, NULL, NULL,
            NOW() - INTERVAL '2 days', NOW() - INTERVAL '3 days', NOW()
          ),
          (
            $4::uuid, $7::uuid, $10::uuid, 'DEMO-PAY-RNT-002',
            'RENTALS', $9::uuid, 'Demo Apartment Rental',
            450.00, 'JOD', 'SCHEDULED', '2026-10-05'::date,
            '2026-10-01'::date, '2026-10-31'::date, NULL, NULL,
            NULL, NOW(), NOW()
          )
      `,
      [
        ids.payments.jamPaid,
        ids.payments.jamDue,
        ids.payments.rentalPaid,
        ids.payments.rentalDue,
        ids.users.owner,
        ids.associations.public,
        ids.users.tenant,
        demoScheduleId(1, 1),
        ids.rentals.active,
        demoScheduleId(1, 2),
      ],
    );

    const timelineRows = [
      [demoTimelineId(1), ids.payments.jamPaid, 'DUE', "NOW() - INTERVAL '11 days'"],
      [demoTimelineId(2), ids.payments.jamPaid, 'PAID', "NOW() - INTERVAL '10 days'"],
      [demoTimelineId(3), ids.payments.jamDue, 'DUE', 'NOW()'],
      [demoTimelineId(4), ids.payments.rentalPaid, 'DUE', "NOW() - INTERVAL '3 days'"],
      [demoTimelineId(5), ids.payments.rentalPaid, 'PAID', "NOW() - INTERVAL '2 days'"],
      [demoTimelineId(6), ids.payments.rentalDue, 'SCHEDULED', 'NOW()'],
    ];
    for (const [id, paymentId, status, occurredAtExpression] of timelineRows) {
      await client.query(
        `
          INSERT INTO payment_timeline_events (id, payment_id, status, occurred_at)
          VALUES ($1::uuid, $2::uuid, $3, ${occurredAtExpression})
        `,
        [id, paymentId, status],
      );
    }

    await client.query(
      `
        INSERT INTO wallet_transactions (
          id, user_id, payment_id, type, status, title,
          source_object_id, source_display_name, amount, currency_code,
          occurred_at, created_at, updated_at
        ) VALUES
          (
            $1::uuid, $5::uuid, NULL, 'JAM3ETE_PAYOUT', 'COMPLETED',
            'Jam3ete payout received', $7::uuid, 'Future Builders Demo',
            1000.00, 'JOD', NOW() - INTERVAL '12 days', NOW(), NOW()
          ),
          (
            $2::uuid, $5::uuid, $8::uuid, 'JAM3ETE_CONTRIBUTION', 'COMPLETED',
            'Jam3ete contribution paid', $7::uuid, 'Future Builders Demo',
            100.00, 'JOD', NOW() - INTERVAL '10 days', NOW(), NOW()
          ),
          (
            $3::uuid, $5::uuid, NULL, 'RENTAL_RECEIVED', 'COMPLETED',
            'Rental payment received', $9::uuid, 'Demo Apartment Rental',
            450.00, 'JOD', NOW() - INTERVAL '2 days', NOW(), NOW()
          ),
          (
            $4::uuid, $6::uuid, $10::uuid, 'RENTAL_PAID', 'COMPLETED',
            'Rental payment completed', $9::uuid, 'Demo Apartment Rental',
            450.00, 'JOD', NOW() - INTERVAL '2 days', NOW(), NOW()
          )
      `,
      [
        ids.transactions.jamPayout,
        ids.transactions.jamContribution,
        ids.transactions.rentalReceived,
        ids.transactions.rentalPaid,
        ids.users.owner,
        ids.users.tenant,
        ids.associations.public,
        ids.payments.jamPaid,
        ids.rentals.active,
        ids.payments.rentalPaid,
      ],
    );

    // Notifications with deep-linkable targets.
    await client.query(
      `
        INSERT INTO notifications (
          id, user_id, module, type, title, message,
          read_at, created_at, updated_at
        ) VALUES
          (
            $1::uuid, $6::uuid, 'JAM3ETE', 'ASSOCIATION_JOIN_REQUEST',
            'New Jam3ete join request',
            'Omar Demo Applicant requested 1 share in Future Builders Demo.',
            NULL, NOW() - INTERVAL '25 minutes', NOW()
          ),
          (
            $2::uuid, $6::uuid, 'RENTALS', 'RENTAL_TENANT_VERIFICATION',
            'Tenant verification requested',
            'A tenant requested access to Pending Tenant Verification Demo.',
            NULL, NOW() - INTERVAL '30 minutes', NOW()
          ),
          (
            $3::uuid, $7::uuid, 'JAM3ETE', 'ASSOCIATION_INVITATION',
            'Jam3ete invitation',
            'You were invited to Future Builders Demo for 1 share.',
            NULL, NOW() - INTERVAL '15 minutes', NOW()
          ),
          (
            $4::uuid, $7::uuid, 'WALLET', 'PAYMENT_DUE',
            'Upcoming rental payment',
            'Your next simulated rental payment is scheduled for 450.00 JOD.',
            NULL, NOW() - INTERVAL '5 minutes', NOW()
          ),
          (
            $5::uuid, $6::uuid, 'SYSTEM', 'SYSTEM_UPDATE',
            'DARRA demo data ready',
            'Training demo records were prepared successfully.',
            NOW(), NOW() - INTERVAL '1 minute', NOW()
          )
      `,
      [
        ids.notifications.joinRequest,
        ids.notifications.rentalVerification,
        ids.notifications.invitation,
        ids.notifications.paymentDue,
        ids.notifications.system,
        ids.users.owner,
        ids.users.tenant,
      ],
    );

    await client.query(
      `
        INSERT INTO notification_targets (
          notification_id, type, association_id, association_join_request_id,
          rental_contract_id, rental_verification_request_id,
          rental_termination_request_id, payment_id, transaction_id
        ) VALUES
          (
            $1::uuid, 'ASSOCIATION_JOIN_REQUEST', $5::uuid, $6::uuid,
            NULL, NULL, NULL, NULL, NULL
          ),
          (
            $2::uuid, 'RENTAL_VERIFICATION_REQUEST', NULL, NULL,
            $7::uuid, $8::uuid, NULL, NULL, NULL
          ),
          (
            $3::uuid, 'ASSOCIATION_INVITATIONS', $5::uuid, NULL,
            NULL, NULL, NULL, NULL, NULL
          ),
          (
            $4::uuid, 'PAYMENT_DETAILS', NULL, NULL,
            NULL, NULL, NULL, $9::uuid, NULL
          )
      `,
      [
        ids.notifications.joinRequest,
        ids.notifications.rentalVerification,
        ids.notifications.invitation,
        ids.notifications.paymentDue,
        ids.associations.public,
        ids.joinRequest,
        ids.rentals.verification,
        ids.linkRequest,
        ids.payments.rentalDue,
      ],
    );

    await client.query('COMMIT');

    console.log('\nDARRA demo data seeded successfully.');
    console.log(`Terms version: ${termsVersion}`);
    console.log(`Shared password: ${PASSWORD}`);
    console.table(users.map((user) => ({
      role: user.role,
      name: user.fullName,
      email: user.email,
      username: user.username,
      mobile: user.mobileNumber,
    })));
    console.log('Jam3ete demo IDs: DEMO-JAM-001 (public), DEMO-JAM-002 (private)');
    console.log('Private Jam3ete join code: DMO123');
    console.log('Rental demo IDs: DEMO-RNT-001 (active), DEMO-RNT-002 (verification pending)');
    console.log('Rental category demo IDs: DEMO-RNT-003 to DEMO-RNT-010 (shop, office, warehouse, cars, excavator, generator, chalet)');
    console.log('Pending rental contract code: RNT123');
    console.log('\nThe seed resets only deterministic demo rows and leaves ordinary project data untouched.\n');
  } catch (error) {
    await client.query('ROLLBACK');
    console.error('\nDemo seed failed. Transaction rolled back.');
    console.error(error);
    process.exitCode = 1;
  } finally {
    await client.end();
  }
}

main();
