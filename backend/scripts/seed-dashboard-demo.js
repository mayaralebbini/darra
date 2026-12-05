/*
 * DARRA admin dashboard demo data (LOCAL ONLY)
 * --------------------------------------------
 * Fills the admin dashboard charts with realistic simulated activity:
 *   - ~10 extra demo customer accounts spread over the last 60 days
 *   - wallet transactions over the last 60 days (all types and statuses)
 *   - payments in every status (paid, overdue, failed, due, ...)
 *
 * Safe to re-run: it deletes and re-creates ONLY its own rows, which use
 * fixed id prefixes (43…/44…/45…). It never truncates tables and never
 * touches sessions, so nobody gets logged out.
 *
 * Requires the base demo data (node scripts/seed-demo-data.js) first.
 * Refuses to run against anything but a localhost database.
 *
 * Usage from the backend folder:
 *   node scripts/seed-dashboard-demo.js
 */

require('dotenv').config();

const bcrypt = require('bcryptjs');
const { Client } = require('pg');

const DATABASE_URL = process.env.DATABASE_URL;

if (!DATABASE_URL) {
  console.error('DATABASE_URL is not configured.');
  process.exit(1);
}

const LOCAL_HOSTS = new Set(['localhost', '127.0.0.1', '::1', '[::1]']);

let databaseHost;
try {
  databaseHost = new URL(DATABASE_URL).hostname;
} catch {
  console.error('DATABASE_URL is not a valid URL.');
  process.exit(1);
}

if (!LOCAL_HOSTS.has(databaseHost)) {
  console.error(
    `Refusing to seed dashboard demo data: database host "${databaseHost}" is not local.`,
  );
  process.exit(1);
}

const PAYMENT_PREFIX = '43000000-0000-4000-8000-';
const TRANSACTION_PREFIX = '44000000-0000-4000-8000-';
const USER_PREFIX = '45000000-0000-4000-8000-';

const base = {
  owner: '10000000-0000-4000-8000-000000000002',
  member: '10000000-0000-4000-8000-000000000003',
  applicant: '10000000-0000-4000-8000-000000000004',
  tenant: '10000000-0000-4000-8000-000000000005',
  association: '20000000-0000-4000-8000-000000000001',
  rental: '30000000-0000-4000-8000-000000000001',
};

function prefixedId(prefix, n) {
  return `${prefix}${String(n).padStart(12, '0')}`;
}

// Deterministic pseudo-random numbers so every run produces the same data.
let seed = 20261205;
function random() {
  seed = (seed * 1664525 + 1013904223) % 4294967296;
  return seed / 4294967296;
}
function between(min, max) {
  return min + random() * (max - min);
}
function pick(weighted) {
  const total = weighted.reduce((sum, [, weight]) => sum + weight, 0);
  let roll = random() * total;
  for (const [value, weight] of weighted) {
    roll -= weight;
    if (roll <= 0) return value;
  }
  return weighted[weighted.length - 1][0];
}
function money(min, max, step = 5) {
  return (Math.round(between(min, max) / step) * step).toFixed(2);
}

const TRANSACTION_TYPES = {
  RENTAL_PAID: {
    title: { COMPLETED: 'Rental payment completed', PENDING: 'Rental payment pending', FAILED: 'Rental payment failed' },
    users: [base.tenant, base.member],
    source: [base.rental, 'Demo Apartment Rental'],
    amount: () => money(250, 650, 25),
  },
  RENTAL_RECEIVED: {
    title: { COMPLETED: 'Rental payment received', PENDING: 'Rental payment incoming', FAILED: 'Rental payment not received' },
    users: [base.owner],
    source: [base.rental, 'Demo Apartment Rental'],
    amount: () => money(250, 650, 25),
  },
  JAM3ETE_CONTRIBUTION: {
    title: { COMPLETED: 'Jam3ete contribution paid', PENDING: 'Jam3ete contribution pending', FAILED: 'Jam3ete contribution failed' },
    users: [base.owner, base.member, base.applicant],
    source: [base.association, 'Future Builders Demo'],
    amount: () => money(50, 200, 10),
  },
  JAM3ETE_PAYOUT: {
    title: { COMPLETED: 'Jam3ete payout received', PENDING: 'Jam3ete payout pending', FAILED: 'Jam3ete payout failed' },
    users: [base.owner, base.member],
    source: [base.association, 'Future Builders Demo'],
    amount: () => money(600, 1500, 50),
  },
};

function buildTransactions() {
  const rows = [];
  let n = 1;

  for (let daysAgo = 59; daysAgo >= 0; daysAgo -= 1) {
    // Activity grows over time so the "vs previous 30 days" arrows move.
    const busy = daysAgo < 30 ? 1.35 : 1;
    const count = Math.round(between(0, 4.5) * busy);

    for (let i = 0; i < count; i += 1) {
      const type = pick([
        ['JAM3ETE_CONTRIBUTION', 5],
        ['RENTAL_PAID', 3],
        ['RENTAL_RECEIVED', 3],
        ['JAM3ETE_PAYOUT', 1],
      ]);
      const status = pick([
        ['COMPLETED', 82],
        ['PENDING', daysAgo < 4 ? 14 : 5],
        ['FAILED', daysAgo < 30 ? 6 : 10],
      ]);
      const config = TRANSACTION_TYPES[type];
      const userId = config.users[Math.floor(random() * config.users.length)];
      const minutes = Math.floor(between(8 * 60, 21 * 60));

      rows.push({
        id: prefixedId(TRANSACTION_PREFIX, n),
        userId,
        type,
        status,
        title: config.title[status],
        sourceObjectId: config.source[0],
        sourceDisplayName: config.source[1],
        amount: config.amount(),
        daysAgo,
        minutes,
      });
      n += 1;
    }
  }

  return rows;
}

function buildPayments() {
  const plan = [
    ['PAID', 18],
    ['OVERDUE', 4],
    ['FAILED', 2],
    ['RETRYING', 1],
    ['PROCESSING', 1],
    ['DUE', 3],
    ['SCHEDULED', 6],
  ];
  const rows = [];
  let n = 1;

  for (const [status, count] of plan) {
    for (let i = 0; i < count; i += 1) {
      const rental = random() < 0.5;
      const dueOffset =
        status === 'SCHEDULED'
          ? Math.floor(between(5, 40))
          : status === 'DUE'
            ? 0
            : status === 'PROCESSING' || status === 'RETRYING'
              ? -Math.floor(between(0, 3))
              : -Math.floor(between(2, 58));

      rows.push({
        id: prefixedId(PAYMENT_PREFIX, n),
        number: `DEMO-DASH-PAY-${String(n).padStart(3, '0')}`,
        userId: rental ? base.tenant : [base.owner, base.member][n % 2],
        module: rental ? 'RENTALS' : 'JAM3ETE',
        sourceObjectId: rental ? base.rental : base.association,
        sourceDisplayName: rental ? 'Demo Apartment Rental' : 'Future Builders Demo',
        amount: rental ? money(300, 600, 25) : money(50, 200, 10),
        status,
        dueOffset,
        // Jam3ete obligations are unique per cycle/share: use a range the
        // base seed never uses.
        cycle: rental ? null : 100 + n,
        share: rental ? null : 1,
      });
      n += 1;
    }
  }

  return rows;
}

function buildUsers() {
  const names = [
    'Yousef Haddad', 'Rania Khalil', 'Tareq Mansour', 'Dana Saleh',
    'Khaled Nasser', 'Noor Odeh', 'Hala Barakat', 'Fadi Qasem',
    'Maya Shami', 'Zaid Amer',
  ];
  // Six joined in the last 30 days, four in the 30 days before.
  const daysAgo = [3, 7, 11, 16, 22, 27, 34, 41, 48, 55];

  return names.map((fullName, index) => {
    const n = index + 1;
    const padded = String(n).padStart(2, '0');
    return {
      id: prefixedId(USER_PREFIX, n),
      fullName,
      username: `demo_dash_${padded}`,
      mobileNumber: `07990010${padded}`,
      email: `dash.user${padded}@darra.test`,
      status: n === 8 || n === 10 ? 'INACTIVE' : 'ACTIVE',
      daysAgo: daysAgo[index],
    };
  });
}

async function main() {
  const client = new Client({ connectionString: DATABASE_URL });
  await client.connect();

  try {
    const baseUsers = await client.query(
      `SELECT COUNT(*)::int AS count FROM users WHERE id = ANY($1::uuid[])`,
      [[base.owner, base.member, base.applicant, base.tenant]],
    );
    const baseSources = await client.query(
      `SELECT
         (SELECT COUNT(*) FROM associations WHERE id = $1::uuid)::int AS associations,
         (SELECT COUNT(*) FROM rental_contracts WHERE id = $2::uuid)::int AS rentals`,
      [base.association, base.rental],
    );

    if (
      baseUsers.rows[0].count !== 4 ||
      baseSources.rows[0].associations !== 1 ||
      baseSources.rows[0].rentals !== 1
    ) {
      console.error(
        'Base demo data is missing. Run `node scripts/seed-demo-data.js` first.',
      );
      process.exitCode = 1;
      return;
    }

    const passwordHash = await bcrypt.hash(`dash-demo-${Date.now()}`, 10);
    const transactions = buildTransactions();
    const payments = buildPayments();
    const users = buildUsers();

    await client.query('BEGIN');

    // Remove only this script's rows from a previous run.
    await client.query(
      `DELETE FROM wallet_transactions WHERE id::text LIKE $1`,
      [`${TRANSACTION_PREFIX}%`],
    );
    await client.query(
      `DELETE FROM payment_timeline_events WHERE payment_id::text LIKE $1`,
      [`${PAYMENT_PREFIX}%`],
    );
    await client.query(`DELETE FROM payments WHERE id::text LIKE $1`, [
      `${PAYMENT_PREFIX}%`,
    ]);

    for (const user of users) {
      await client.query(
        `
          INSERT INTO users (
            id, full_name, username, mobile_number, email,
            password_hash, role, status, deactivated_at, created_at, updated_at
          )
          VALUES (
            $1::uuid, $2, $3, $4, $5, $6, 'USER', $7::"UserStatus",
            CASE WHEN $7 = 'INACTIVE' THEN NOW() ELSE NULL END,
            NOW() - ($8::int * INTERVAL '1 day'), NOW()
          )
          ON CONFLICT (id) DO UPDATE SET
            full_name = EXCLUDED.full_name,
            status = EXCLUDED.status,
            deactivated_at = EXCLUDED.deactivated_at,
            created_at = EXCLUDED.created_at,
            updated_at = NOW()
        `,
        [
          user.id,
          user.fullName,
          user.username,
          user.mobileNumber,
          user.email,
          passwordHash,
          user.status,
          user.daysAgo,
        ],
      );
    }

    for (const payment of payments) {
      await client.query(
        `
          INSERT INTO payments (
            id, user_id, rental_schedule_item_id, payment_number,
            source_module, source_object_id, source_display_name,
            amount, currency_code, status, due_date,
            jam3ete_cycle_number, jam3ete_share_number,
            rental_period_start, rental_period_end,
            paid_at, created_at, updated_at
          ) VALUES (
            $1::uuid, $2::uuid, NULL, $3,
            $4::"FinancialSourceModule", $5::uuid, $6,
            $7::numeric, 'JOD', $8::"PaymentStatus", CURRENT_DATE + $9::int,
            $10::int, $11::int,
            CASE WHEN $4 = 'RENTALS' THEN CURRENT_DATE + $9::int ELSE NULL END,
            CASE WHEN $4 = 'RENTALS' THEN CURRENT_DATE + $9::int + 29 ELSE NULL END,
            CASE WHEN $8 = 'PAID' THEN NOW() + ($9::int * INTERVAL '1 day') ELSE NULL END,
            NOW() + (LEAST($9::int, 0) - 5) * INTERVAL '1 day', NOW()
          )
        `,
        [
          payment.id,
          payment.userId,
          payment.number,
          payment.module,
          payment.sourceObjectId,
          payment.sourceDisplayName,
          payment.amount,
          payment.status,
          payment.dueOffset,
          payment.cycle,
          payment.share,
        ],
      );
    }

    for (const tx of transactions) {
      await client.query(
        `
          INSERT INTO wallet_transactions (
            id, user_id, payment_id, type, status, title,
            source_object_id, source_display_name, amount, currency_code,
            occurred_at, created_at, updated_at
          ) VALUES (
            $1::uuid, $2::uuid, NULL,
            $3::"WalletTransactionType", $4::"WalletTransactionStatus", $5,
            $6::uuid, $7, $8::numeric, 'JOD',
            date_trunc('day', NOW()) - ($9::int * INTERVAL '1 day')
              + ($10::int * INTERVAL '1 minute'),
            NOW(), NOW()
          )
        `,
        [
          tx.id,
          tx.userId,
          tx.type,
          tx.status,
          tx.title,
          tx.sourceObjectId,
          tx.sourceDisplayName,
          tx.amount,
          tx.daysAgo,
          tx.minutes,
        ],
      );
    }

    await client.query('COMMIT');

    const byStatus = transactions.reduce((acc, tx) => {
      acc[tx.status] = (acc[tx.status] ?? 0) + 1;
      return acc;
    }, {});

    console.log(
      `Dashboard demo data ready on ${databaseHost}: ${users.length} users, ` +
        `${transactions.length} transactions (${JSON.stringify(byStatus)}), ` +
        `${payments.length} payments.`,
    );
  } catch (error) {
    await client.query('ROLLBACK').catch(() => undefined);
    console.error('Dashboard demo seed failed:', error.message);
    process.exitCode = 1;
  } finally {
    await client.end();
  }
}

main();
