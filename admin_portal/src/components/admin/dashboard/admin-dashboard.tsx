import Link from "next/link";
import type { ReactNode } from "react";
import {
  Activity,
  AlertCircle,
  ArrowDownRight,
  ArrowLeftRight,
  ArrowRight,
  ArrowUpRight,
  CreditCard,
  KeyRound,
  Minus,
  Network,
  TrendingUp,
  UserPlus,
  Users,
  type LucideIcon,
} from "lucide-react";

import {
  DASHBOARD_CHART_COLORS,
  RENTAL_STAGE_SERIES,
} from "@/components/admin/dashboard/dashboard-chart-theme";
import {
  ChartLegend,
  ColumnBarChart,
  DonutChart,
  HorizontalBarChart,
  RentalsByCategoryChart,
  TransactionsTrendChart,
} from "@/components/admin/dashboard/dashboard-charts";
import { DashboardRefreshAction } from "@/components/admin/dashboard/dashboard-refresh-action";
import { RENTAL_CATEGORY_LABELS } from "@/lib/constants/rental-categories";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export type AssociationStatusKey =
  | "open"
  | "full"
  | "ready"
  | "active"
  | "completed"
  | "suspended"
  | "cancelled";

export type DashboardActivityKind =
  "user" | "association" | "transaction" | "failed";

export type AdminDashboardSection =
  | "USERS"
  | "ASSOCIATIONS"
  | "TRANSACTIONS"
  | "TRANSACTION_TRENDS"
  | "RENTALS"
  | "PAYMENTS"
  | "RECENT_ACTIVITY";

export type DashboardTransactionType =
  "RENTAL_RECEIVED" | "RENTAL_PAID" | "JAM3ETE_PAYOUT" | "JAM3ETE_CONTRIBUTION";

export type DashboardRentalCategory =
  "RESIDENTIAL" | "COMMERCIAL" | "VEHICLE" | "MACHINERY";

export type DashboardPaymentStatus =
  | "SCHEDULED"
  | "DUE"
  | "PROCESSING"
  | "PAID"
  | "RETRYING"
  | "OVERDUE"
  | "FAILED";

export type DashboardPeriodSummary = {
  transactions: number;
  failedTransactions: number;
  completedAmount: string;
  newUsers: number;
  newRentals: number;
};

export type AdminDashboardData = {
  partial: boolean;
  unavailableSections: ReadonlyArray<AdminDashboardSection>;

  users: {
    total: number;
    active: number;
    inactive: number;
  } | null;

  associations: {
    total: number;
    statuses: ReadonlyArray<{
      key: AssociationStatusKey;
      status: string;
      label: string;
      value: number;
    }>;
  } | null;

  transactions: {
    total: number;
    completed: number;
    pending: number;
    failed: number;
  } | null;

  transactionTrends: {
    days: ReadonlyArray<{
      date: string;
      completed: number;
      pending: number;
      failed: number;
    }>;
    byType: ReadonlyArray<{
      type: DashboardTransactionType;
      count: number;
      amount: string;
    }>;
    periods: {
      current: DashboardPeriodSummary;
      previous: DashboardPeriodSummary;
    };
  } | null;

  rentals: {
    total: number;
    inSetup: number;
    active: number;
    ended: number;
    byCategory: ReadonlyArray<{
      category: DashboardRentalCategory;
      total: number;
      inSetup: number;
      active: number;
      ended: number;
    }>;
  } | null;

  payments: {
    total: number;
    statuses: ReadonlyArray<{
      status: DashboardPaymentStatus;
      count: number;
      amount: string;
    }>;
  } | null;

  recentActivity: ReadonlyArray<{
    id: string;
    kind: DashboardActivityKind;
    title: string;
    context: string;
    time: string;
    href: string;
  }> | null;
};

/* ------------------------------------------------------------------ */
/* Presentation constants                                              */
/* ------------------------------------------------------------------ */

type Tone = {
  accent: string;
  tint: string;
  ink: string;
};

const tones = {
  blue: {
    accent: DASHBOARD_CHART_COLORS.blue,
    tint: "#eaf0f7",
    ink: "#2f5a8a",
  },
  green: {
    accent: DASHBOARD_CHART_COLORS.green,
    tint: "#e6f3ef",
    ink: "#24785f",
  },
  sand: {
    accent: DASHBOARD_CHART_COLORS.sand,
    tint: "#f8f0dc",
    ink: "#8a6818",
  },
  violet: {
    accent: DASHBOARD_CHART_COLORS.violet,
    tint: "#f0ecf6",
    ink: "#6c5191",
  },
  red: { accent: DASHBOARD_CHART_COLORS.red, tint: "#f8e9e5", ink: "#a2422f" },
  sage: { accent: "#6f8987", tint: "#eef2f0", ink: "#41534f" },
} satisfies Record<string, Tone>;

// Fixed colour per association status, ordered so neighbouring donut
// slices stay distinguishable (validated for colour-blind readers).
const associationStatusColors: Record<AssociationStatusKey, string> = {
  open: DASHBOARD_CHART_COLORS.blue,
  full: DASHBOARD_CHART_COLORS.sand,
  ready: DASHBOARD_CHART_COLORS.violet,
  active: DASHBOARD_CHART_COLORS.green,
  completed: DASHBOARD_CHART_COLORS.gray,
  suspended: DASHBOARD_CHART_COLORS.clay,
  cancelled: DASHBOARD_CHART_COLORS.slate,
};

const transactionTypePresentation: Record<
  DashboardTransactionType,
  { label: string; color: string; href: string }
> = {
  RENTAL_RECEIVED: {
    label: "Rental received",
    color: DASHBOARD_CHART_COLORS.blue,
    href: `${ADMIN_ROUTES.transactions}?module=RENTALS&direction=CREDIT`,
  },
  RENTAL_PAID: {
    label: "Rental paid",
    color: DASHBOARD_CHART_COLORS.sand,
    href: `${ADMIN_ROUTES.transactions}?module=RENTALS&direction=DEBIT`,
  },
  JAM3ETE_PAYOUT: {
    label: "Jam3ete payout",
    color: DASHBOARD_CHART_COLORS.green,
    href: `${ADMIN_ROUTES.transactions}?module=JAM3ETE&direction=CREDIT`,
  },
  JAM3ETE_CONTRIBUTION: {
    label: "Jam3ete contribution",
    color: DASHBOARD_CHART_COLORS.violet,
    href: `${ADMIN_ROUTES.transactions}?module=JAM3ETE&direction=DEBIT`,
  },
};

const paymentStatusPresentation: Record<
  DashboardPaymentStatus,
  { label: string; color: string }
> = {
  SCHEDULED: { label: "Scheduled", color: DASHBOARD_CHART_COLORS.blue },
  DUE: { label: "Due", color: DASHBOARD_CHART_COLORS.sand },
  PROCESSING: { label: "Processing", color: DASHBOARD_CHART_COLORS.violet },
  PAID: { label: "Paid", color: DASHBOARD_CHART_COLORS.green },
  RETRYING: { label: "Retrying", color: DASHBOARD_CHART_COLORS.gray },
  OVERDUE: { label: "Overdue", color: DASHBOARD_CHART_COLORS.clay },
  FAILED: { label: "Failed", color: DASHBOARD_CHART_COLORS.red },
};

const activityIcons: Record<DashboardActivityKind, LucideIcon> = {
  user: UserPlus,
  association: Network,
  transaction: ArrowLeftRight,
  failed: AlertCircle,
};

/* ------------------------------------------------------------------ */
/* Formatting and insight helpers                                      */
/* ------------------------------------------------------------------ */

const numberFormatter = new Intl.NumberFormat("en-US");

const compactAmountFormatter = new Intl.NumberFormat("en-US", {
  notation: "compact",
  maximumFractionDigits: 1,
});

const amountFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

function formatNumber(value: number): string {
  return numberFormatter.format(value);
}

function toAmount(value: string): number {
  const amount = Number(value);

  return Number.isFinite(amount) ? amount : 0;
}

function formatAmount(value: string | number): string {
  const amount = typeof value === "number" ? value : toAmount(value);

  return `${amountFormatter.format(amount)} JOD`;
}

function formatCompactAmount(value: number): string {
  return `${value >= 10_000 ? compactAmountFormatter.format(value) : amountFormatter.format(value)} JOD`;
}

function percentOf(part: number, total: number): number | null {
  return total > 0 ? (part / total) * 100 : null;
}

function formatPercent(value: number | null): string {
  if (value === null) {
    return "—";
  }

  return `${value > 0 && value < 10 ? value.toFixed(1) : Math.round(value)}%`;
}

type Delta = {
  text: string;
  direction: "up" | "down" | "flat";
  // Whether this change is good news for the business.
  sentiment: "good" | "bad" | "neutral";
  title: string;
};

/** Relative change of a count between the last 30 days and the 30 before. */
function countDelta(
  current: number,
  previous: number,
  higherIsBetter = true,
): Delta {
  if (current === previous) {
    return {
      text: "0%",
      direction: "flat",
      sentiment: "neutral",
      title: "Same as the previous 30 days",
    };
  }

  const direction = current > previous ? "up" : "down";
  const good = (direction === "up") === higherIsBetter;
  const text =
    previous === 0
      ? `+${formatNumber(current)}`
      : `${Math.round(Math.abs(((current - previous) / previous) * 100))}%`;

  return {
    text,
    direction,
    sentiment: good ? "good" : "bad",
    title: `${formatNumber(current)} in the last 30 days vs ${formatNumber(previous)} in the 30 days before`,
  };
}

/** Change of a rate in percentage points. */
function rateDelta(
  current: number | null,
  previous: number | null,
  higherIsBetter: boolean,
): Delta | null {
  if (current === null || previous === null) {
    return null;
  }

  const difference = current - previous;

  if (Math.abs(difference) < 0.05) {
    return {
      text: "0 pts",
      direction: "flat",
      sentiment: "neutral",
      title: "Same rate as the previous 30 days",
    };
  }

  const direction = difference > 0 ? "up" : "down";
  const good = (direction === "up") === higherIsBetter;

  return {
    text: `${Math.abs(difference).toFixed(1)} pts`,
    direction,
    sentiment: good ? "good" : "bad",
    title: `${formatPercent(current)} in the last 30 days vs ${formatPercent(previous)} before`,
  };
}

function DeltaChip({ delta }: { delta: Delta | null }) {
  if (delta === null) {
    return null;
  }

  const Icon =
    delta.direction === "up"
      ? ArrowUpRight
      : delta.direction === "down"
        ? ArrowDownRight
        : Minus;

  const palette =
    delta.sentiment === "good"
      ? "bg-[#e6f3ef] text-[#1f6f57]"
      : delta.sentiment === "bad"
        ? "bg-[#f8e9e5] text-[#9a3f2c]"
        : "bg-[#eef1f0] text-[#5d6a70]";

  return (
    <span
      className={`inline-flex items-center gap-0.5 rounded-full px-1.5 py-0.5 text-[9px] font-semibold ${palette}`}
      title={delta.title}
    >
      <Icon aria-hidden="true" className="size-3 stroke-[2]" />
      {delta.text}
      <span className="sr-only"> vs previous 30 days</span>
    </span>
  );
}

/* ------------------------------------------------------------------ */
/* Building blocks                                                     */
/* ------------------------------------------------------------------ */

type MetricCardProps = {
  title: string;
  value: string;
  icon: LucideIcon;
  tone: Tone;
  href: string;
  delta?: Delta | null;
  insight: ReactNode;
  unavailable?: boolean;
};

function MetricCard({
  title,
  value,
  icon: Icon,
  tone,
  href,
  delta = null,
  insight,
  unavailable = false,
}: MetricCardProps) {
  return (
    <Link
      href={href}
      className="group relative flex min-h-[104px] flex-col overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white px-4 pb-3 pt-3.5 shadow-[0_8px_24px_rgba(16,24,32,0.045)] transition hover:border-[#c8d1cd] hover:shadow-[0_10px_28px_rgba(16,24,32,0.08)] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
    >
      <span
        className="absolute inset-x-0 top-0 h-[3px]"
        style={{ backgroundColor: tone.accent }}
        aria-hidden="true"
      />

      <div className="flex items-center justify-between gap-3">
        <p className="text-[11px] font-medium text-[#536167]">{title}</p>
        <span
          className="flex size-7 shrink-0 items-center justify-center rounded-[8px]"
          style={{ backgroundColor: tone.tint, color: tone.ink }}
        >
          <Icon aria-hidden="true" className="size-[15px] stroke-[1.75]" />
        </span>
      </div>

      <div className="mt-1.5 flex items-baseline gap-2">
        <p className="text-[26px] font-semibold leading-none tracking-[-0.035em] text-[#101820]">
          {unavailable ? "—" : value}
        </p>
        {unavailable ? null : <DeltaChip delta={delta} />}
      </div>

      <p className="mt-auto truncate pt-2 text-[9px] text-[#6e7b80]">
        {unavailable ? "Temporarily unavailable" : insight}
      </p>

      <ArrowRight
        aria-hidden="true"
        className="absolute bottom-3 right-3 size-3 stroke-[1.8] text-[#9aa7ab] opacity-0 transition group-hover:translate-x-0.5 group-hover:opacity-100"
      />
    </Link>
  );
}

function Panel({
  title,
  description,
  icon: Icon,
  tone,
  aside,
  className = "",
  children,
}: {
  title: string;
  description: string;
  icon: LucideIcon;
  tone: Tone;
  aside?: ReactNode;
  className?: string;
  children: ReactNode;
}) {
  return (
    <section
      className={`flex min-w-0 flex-col rounded-[12px] border border-[#d9dfdc] bg-white p-4 shadow-[0_8px_24px_rgba(16,24,32,0.04)] ${className}`}
    >
      <div className="flex items-start justify-between gap-3">
        <div className="flex min-w-0 items-start gap-2.5">
          <span
            className="mt-0.5 flex size-7 shrink-0 items-center justify-center rounded-[8px]"
            style={{ backgroundColor: tone.tint, color: tone.ink }}
          >
            <Icon aria-hidden="true" className="size-[15px] stroke-[1.75]" />
          </span>
          <div className="min-w-0">
            <h2 className="truncate text-[12px] font-semibold text-[#101820]">
              {title}
            </h2>
            <p className="mt-0.5 truncate text-[9px] text-[#758287]">
              {description}
            </p>
          </div>
        </div>
        {aside}
      </div>

      <div className="mt-3 flex-1">{children}</div>
    </section>
  );
}

/** A small headline reading shown in a panel's top-right corner. */
function Reading({
  value,
  label,
  delta = null,
}: {
  value: string;
  label: string;
  delta?: Delta | null;
}) {
  return (
    <div className="shrink-0 text-right">
      <div className="flex items-center justify-end gap-1.5">
        <DeltaChip delta={delta} />
        <strong className="text-[15px] font-semibold leading-none tracking-[-0.02em] text-[#101820]">
          {value}
        </strong>
      </div>
      <p className="mt-1 text-[8.5px] text-[#758287]">{label}</p>
    </div>
  );
}

function PanelUnavailable({ subject }: { subject: string }) {
  return (
    <div className="flex h-full min-h-[172px] flex-col items-center justify-center rounded-[9px] border border-dashed border-[#d9dfdc] bg-[#fafbf9] px-4 text-center">
      <p className="text-[10px] font-medium text-[#536167]">
        {subject} are temporarily unavailable.
      </p>
      <p className="mt-1 text-[9px] text-[#849095]">
        Use Refresh to try again.
      </p>
    </div>
  );
}

/* ------------------------------------------------------------------ */
/* Dashboard                                                           */
/* ------------------------------------------------------------------ */

export function AdminDashboard({ data }: { data: AdminDashboardData }) {
  const statusCount = (key: AssociationStatusKey) =>
    data.associations?.statuses.find((status) => status.key === key)?.value ??
    0;

  const current = data.transactionTrends?.periods.current ?? null;
  const previous = data.transactionTrends?.periods.previous ?? null;

  const failureRate =
    data.transactions === null
      ? null
      : percentOf(data.transactions.failed, data.transactions.total);

  const currentFailureRate =
    current === null
      ? null
      : percentOf(current.failedTransactions, current.transactions);

  const previousFailureRate =
    previous === null
      ? null
      : percentOf(previous.failedTransactions, previous.transactions);

  const associationActiveShare =
    data.associations === null
      ? null
      : percentOf(statusCount("active"), data.associations.total);

  const rentalActiveShare =
    data.rentals === null
      ? null
      : percentOf(data.rentals.active, data.rentals.total);

  return (
    <div className="space-y-3">
      <DashboardHeader />

      {data.partial ? (
        <DashboardPartialNotice
          unavailableSections={data.unavailableSections}
        />
      ) : null}

      <section
        className="grid grid-cols-2 gap-3 md:grid-cols-3 xl:grid-cols-5"
        aria-label="Key readings"
      >
        <MetricCard
          title="Users"
          value={formatNumber(data.users?.total ?? 0)}
          icon={Users}
          tone={tones.blue}
          href={ADMIN_ROUTES.users}
          unavailable={data.users === null}
          delta={
            current && previous
              ? countDelta(current.newUsers, previous.newUsers)
              : null
          }
          insight={
            current
              ? `${formatNumber(current.newUsers)} new in 30 days · ${formatPercent(
                  percentOf(data.users?.active ?? 0, data.users?.total ?? 0),
                )} active`
              : `${formatNumber(data.users?.active ?? 0)} active`
          }
        />

        <MetricCard
          title="Associations"
          value={formatNumber(data.associations?.total ?? 0)}
          icon={Network}
          tone={tones.green}
          href={ADMIN_ROUTES.associations}
          unavailable={data.associations === null}
          insight={`${formatPercent(associationActiveShare)} active · ${formatNumber(
            statusCount("open"),
          )} open for joining`}
        />

        <MetricCard
          title="Rental Contracts"
          value={formatNumber(data.rentals?.total ?? 0)}
          icon={KeyRound}
          tone={tones.sand}
          href={ADMIN_ROUTES.rentals}
          unavailable={data.rentals === null}
          delta={
            current && previous
              ? countDelta(current.newRentals, previous.newRentals)
              : null
          }
          insight={`${formatPercent(rentalActiveShare)} active · ${formatNumber(
            data.rentals?.inSetup ?? 0,
          )} in setup`}
        />

        <MetricCard
          title="Completed Volume · 30d"
          value={
            current
              ? formatCompactAmount(toAmount(current.completedAmount))
              : "—"
          }
          icon={TrendingUp}
          tone={tones.violet}
          href={ADMIN_ROUTES.transactions}
          unavailable={current === null}
          delta={
            current && previous
              ? countDelta(
                  Math.round(toAmount(current.completedAmount)),
                  Math.round(toAmount(previous.completedAmount)),
                )
              : null
          }
          insight={
            current
              ? `${formatNumber(current.transactions)} transactions in 30 days`
              : ""
          }
        />

        <MetricCard
          title="Failure Rate"
          value={formatPercent(failureRate)}
          icon={AlertCircle}
          tone={tones.red}
          href={`${ADMIN_ROUTES.transactions}?status=FAILED`}
          unavailable={data.transactions === null}
          delta={rateDelta(currentFailureRate, previousFailureRate, false)}
          insight={`${formatNumber(data.transactions?.failed ?? 0)} of ${formatNumber(
            data.transactions?.total ?? 0,
          )} simulated transactions failed`}
        />
      </section>

      <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-4">
        <TransactionsTrendPanel
          transactionTrends={data.transactionTrends}
          className="md:col-span-2"
        />
        <AssociationStatusPanel associations={data.associations} />
        <UsersPanel users={data.users} current={current} />

        <RentalsPanel rentals={data.rentals} />
        <TransactionTypesPanel transactionTrends={data.transactionTrends} />
        <PaymentsPanel payments={data.payments} />
        <RecentActivityPanel recentActivity={data.recentActivity} />
      </div>
    </div>
  );
}

function DashboardHeader() {
  return (
    <header className="flex flex-col justify-between gap-3 pb-1 sm:flex-row sm:items-center">
      <div className="min-w-0">
        <h1 className="text-[28px] font-semibold leading-none tracking-[-0.04em] text-[#101820]">
          Dashboard
        </h1>
        <p className="mt-1.5 text-[11px] text-[#657278]">
          Key readings across users, associations, rentals and simulated
          payments. Arrows compare the last 30 days with the 30 days before.
        </p>
      </div>

      <DashboardRefreshAction />
    </header>
  );
}

function DashboardPartialNotice({
  unavailableSections,
}: {
  unavailableSections: ReadonlyArray<AdminDashboardSection>;
}) {
  const sectionLabels: Record<AdminDashboardSection, string> = {
    USERS: "users",
    ASSOCIATIONS: "associations",
    TRANSACTIONS: "transactions",
    TRANSACTION_TRENDS: "transaction charts",
    RENTALS: "rentals",
    PAYMENTS: "payments",
    RECENT_ACTIVITY: "recent activity",
  };

  const unavailableText = unavailableSections
    .map((section) => sectionLabels[section])
    .join(", ");

  return (
    <div
      className="flex items-start gap-3 rounded-[10px] border border-[#e2d7cf] bg-[#faf7f4] px-4 py-2.5 text-[#66564e]"
      role="status"
    >
      <AlertCircle
        aria-hidden="true"
        className="mt-0.5 size-4 shrink-0 stroke-[1.7]"
      />
      <p className="text-[10px]">
        <strong className="font-semibold">
          Some dashboard readings are unavailable.
        </strong>{" "}
        {unavailableText.length > 0
          ? `Unavailable: ${unavailableText}. Refresh to try again.`
          : "Refresh to try again."}
      </p>
    </div>
  );
}

function TransactionsTrendPanel({
  transactionTrends,
  className,
}: {
  transactionTrends: AdminDashboardData["transactionTrends"];
  className?: string;
}) {
  const current = transactionTrends?.periods.current;
  const previous = transactionTrends?.periods.previous;

  return (
    <Panel
      title="Simulated Transactions · Last 30 Days"
      description="Daily wallet transactions by status. Click a day to open it."
      icon={Activity}
      tone={tones.violet}
      className={className}
      aside={
        current && previous ? (
          <Reading
            value={formatNumber(current.transactions)}
            label="transactions in 30 days"
            delta={countDelta(current.transactions, previous.transactions)}
          />
        ) : undefined
      }
    >
      {transactionTrends === null ? (
        <PanelUnavailable subject="Transaction charts" />
      ) : (
        <TransactionsTrendChart
          days={transactionTrends.days}
          transactionsHref={ADMIN_ROUTES.transactions}
        />
      )}
    </Panel>
  );
}

function AssociationStatusPanel({
  associations,
}: {
  associations: AdminDashboardData["associations"];
}) {
  const active =
    associations?.statuses.find((status) => status.key === "active")?.value ??
    0;

  return (
    <Panel
      title="Association Status"
      description="Lifecycle of every association."
      icon={Network}
      tone={tones.green}
      aside={
        associations ? (
          <Reading
            value={formatPercent(percentOf(active, associations.total))}
            label="running now"
          />
        ) : undefined
      }
    >
      {associations === null ? (
        <PanelUnavailable subject="Association totals" />
      ) : (
        <div className="flex h-full flex-col items-center justify-between gap-3">
          <DonutChart
            size={128}
            centerLabel="Associations"
            ariaLabel={`Associations by status: ${associations.statuses
              .map((status) => `${status.label} ${status.value}`)
              .join(", ")}.`}
            slices={associations.statuses.map((status) => ({
              key: status.key,
              label: status.label,
              value: status.value,
              color: associationStatusColors[status.key],
              href: `${ADMIN_ROUTES.associations}?status=${encodeURIComponent(status.status)}`,
            }))}
          />

          <ul className="grid w-full grid-cols-2 gap-x-3 gap-y-1">
            {associations.statuses.map((status) => (
              <li key={status.key}>
                <Link
                  href={`${ADMIN_ROUTES.associations}?status=${encodeURIComponent(status.status)}`}
                  className="flex items-center justify-between gap-2 rounded-[5px] px-1 py-0.5 text-[9px] text-[#657278] transition hover:bg-[#f3f5f4] hover:text-[#26343d]"
                >
                  <span className="flex min-w-0 items-center gap-1.5">
                    <span
                      className="size-2 shrink-0 rounded-[2px]"
                      style={{
                        backgroundColor: associationStatusColors[status.key],
                      }}
                      aria-hidden="true"
                    />
                    <span className="truncate">{status.label}</span>
                  </span>
                  <strong className="font-semibold text-[#26343d]">
                    {formatNumber(status.value)}
                  </strong>
                </Link>
              </li>
            ))}
          </ul>
        </div>
      )}
    </Panel>
  );
}

function UsersPanel({
  users,
  current,
}: {
  users: AdminDashboardData["users"];
  current: DashboardPeriodSummary | null;
}) {
  return (
    <Panel
      title="User Accounts"
      description="Customer accounts by status."
      icon={Users}
      tone={tones.blue}
      aside={
        current ? (
          <Reading
            value={`+${formatNumber(current.newUsers)}`}
            label="joined in 30 days"
          />
        ) : undefined
      }
    >
      {users === null ? (
        <PanelUnavailable subject="User totals" />
      ) : (
        <div className="flex h-full flex-col items-center justify-between gap-3">
          <DonutChart
            size={128}
            centerLabel="Users"
            ariaLabel={`Users: ${users.active} active, ${users.inactive} inactive.`}
            slices={[
              {
                key: "active",
                label: "Active",
                value: users.active,
                color: DASHBOARD_CHART_COLORS.green,
                href: `${ADMIN_ROUTES.users}?status=ACTIVE`,
              },
              {
                key: "inactive",
                label: "Inactive",
                value: users.inactive,
                color: DASHBOARD_CHART_COLORS.mist,
                href: `${ADMIN_ROUTES.users}?status=INACTIVE`,
              },
            ]}
          />
          <div className="w-full space-y-1.5">
            <ChartLegend
              className="justify-center"
              items={[
                {
                  key: "active",
                  label: "Active",
                  color: DASHBOARD_CHART_COLORS.green,
                  value: users.active,
                },
                {
                  key: "inactive",
                  label: "Inactive",
                  color: DASHBOARD_CHART_COLORS.mist,
                  value: users.inactive,
                },
              ]}
            />
            <p className="text-center text-[9px] text-[#758287]">
              {formatPercent(percentOf(users.active, users.total))} of accounts
              are active
            </p>
          </div>
        </div>
      )}
    </Panel>
  );
}

function RentalsPanel({ rentals }: { rentals: AdminDashboardData["rentals"] }) {
  const top =
    rentals === null
      ? null
      : [...rentals.byCategory].sort((a, b) => b.total - a.total)[0];

  return (
    <Panel
      title="Rentals by Category"
      description="Contracts per category and lifecycle stage."
      icon={KeyRound}
      tone={tones.sand}
      aside={
        rentals && top && top.total > 0 ? (
          <Reading
            value={formatPercent(percentOf(top.total, rentals.total))}
            label={`${RENTAL_CATEGORY_LABELS[top.category].replace(" & equipment", "")} share`}
          />
        ) : undefined
      }
    >
      {rentals === null ? (
        <PanelUnavailable subject="Rental totals" />
      ) : (
        <>
          <ChartLegend
            className="mb-2"
            items={RENTAL_STAGE_SERIES.map((series) => ({
              key: series.key,
              label: series.label,
              color: series.color,
              value: rentals[series.key],
            }))}
          />
          <RentalsByCategoryChart
            categories={rentals.byCategory.map((item) => ({
              key: item.category,
              label: RENTAL_CATEGORY_LABELS[item.category].replace(
                " & equipment",
                "",
              ),
              inSetup: item.inSetup,
              active: item.active,
              ended: item.ended,
              href: `${ADMIN_ROUTES.rentals}?category=${item.category}`,
            }))}
          />
        </>
      )}
    </Panel>
  );
}

function TransactionTypesPanel({
  transactionTrends,
}: {
  transactionTrends: AdminDashboardData["transactionTrends"];
}) {
  const rentalVolume =
    transactionTrends?.byType
      .filter((item) => item.type === "RENTAL_PAID")
      .reduce((sum, item) => sum + toAmount(item.amount), 0) ?? 0;

  const jam3eteVolume =
    transactionTrends?.byType
      .filter((item) => item.type === "JAM3ETE_CONTRIBUTION")
      .reduce((sum, item) => sum + toAmount(item.amount), 0) ?? 0;

  return (
    <Panel
      title="Money Movement by Type"
      description="All simulated transactions. Hover for amounts."
      icon={ArrowLeftRight}
      tone={tones.blue}
      aside={
        transactionTrends ? (
          <Reading
            value={formatCompactAmount(rentalVolume + jam3eteVolume)}
            label="paid in (rent + contributions)"
          />
        ) : undefined
      }
    >
      {transactionTrends === null ? (
        <PanelUnavailable subject="Transaction charts" />
      ) : (
        <HorizontalBarChart
          valueLabel="Transactions"
          emptyMessage="No simulated transactions yet."
          ariaLabel={`Transactions by type: ${transactionTrends.byType
            .map(
              (item) =>
                `${transactionTypePresentation[item.type].label} ${item.count}`,
            )
            .join(", ")}.`}
          items={transactionTrends.byType.map((item) => ({
            key: item.type,
            label: transactionTypePresentation[item.type].label,
            value: item.count,
            color: transactionTypePresentation[item.type].color,
            detail: formatAmount(item.amount),
            href: transactionTypePresentation[item.type].href,
          }))}
        />
      )}
    </Panel>
  );
}

function PaymentsPanel({
  payments,
}: {
  payments: AdminDashboardData["payments"];
}) {
  const find = (status: DashboardPaymentStatus) =>
    payments?.statuses.find((item) => item.status === status);

  const paid = find("PAID")?.count ?? 0;
  const overdue = find("OVERDUE");
  const failed = find("FAILED")?.count ?? 0;

  // Of the payments that have reached their outcome (paid, overdue or
  // failed), how many were actually collected.
  const collectionRate = percentOf(paid, paid + (overdue?.count ?? 0) + failed);

  return (
    <Panel
      title="Payment Collection"
      description="Scheduled rent and Jam3ete payments by status."
      icon={CreditCard}
      tone={tones.green}
      aside={
        payments ? (
          <Reading
            value={formatPercent(collectionRate)}
            label="collection rate"
          />
        ) : undefined
      }
    >
      {payments === null ? (
        <PanelUnavailable subject="Payment totals" />
      ) : (
        <>
          <p className="mb-2 flex flex-wrap gap-x-3 gap-y-1 text-[9px] text-[#657278]">
            <span>
              Overdue{" "}
              <strong className="font-semibold text-[#9a3f2c]">
                {formatAmount(overdue?.amount ?? "0")}
              </strong>
            </span>
            <span>
              Paid{" "}
              <strong className="font-semibold text-[#1f6f57]">
                {formatAmount(find("PAID")?.amount ?? "0")}
              </strong>
            </span>
          </p>
          <ColumnBarChart
            valueLabel="Payments"
            emptyMessage="No payments scheduled yet."
            ariaLabel={`Payments by status: ${payments.statuses
              .map(
                (item) =>
                  `${paymentStatusPresentation[item.status].label} ${item.count}`,
              )
              .join(", ")}.`}
            items={payments.statuses.map((item) => ({
              key: item.status,
              label: paymentStatusPresentation[item.status].label,
              value: item.count,
              color: paymentStatusPresentation[item.status].color,
              detail: formatAmount(item.amount),
            }))}
          />
        </>
      )}
    </Panel>
  );
}

function RecentActivityPanel({
  recentActivity,
}: {
  recentActivity: AdminDashboardData["recentActivity"];
}) {
  return (
    <Panel
      title="Recent Activity"
      description="Latest events across the portal."
      icon={Activity}
      tone={tones.sage}
    >
      {recentActivity === null ? (
        <PanelUnavailable subject="Recent events" />
      ) : recentActivity.length === 0 ? (
        <div className="flex min-h-[172px] items-center justify-center text-center text-[10px] text-[#536167]">
          No recent activity yet.
        </div>
      ) : (
        <ul>
          {recentActivity.map((activity) => {
            const Icon = activityIcons[activity.kind];
            const warning = activity.kind === "failed";

            return (
              <li
                key={activity.id}
                className="border-b border-[#eef1ef] last:border-b-0"
              >
                <Link
                  href={activity.href}
                  className="group grid min-h-[48px] grid-cols-[28px_minmax(0,1fr)_auto] items-center gap-2.5 py-1.5 focus-visible:outline-2 focus-visible:outline-offset-[-2px] focus-visible:outline-[#6f8987]"
                >
                  <span
                    className="flex size-7 items-center justify-center rounded-[8px]"
                    style={{
                      backgroundColor: warning
                        ? tones.red.tint
                        : tones.sage.tint,
                      color: warning ? tones.red.ink : tones.sage.ink,
                    }}
                  >
                    <Icon
                      aria-hidden="true"
                      className="size-[14px] stroke-[1.75]"
                    />
                  </span>

                  <span className="min-w-0">
                    <strong className="block truncate text-[10px] font-semibold text-[#26343d] group-hover:text-[#101820]">
                      {activity.title}
                    </strong>
                    <small className="block truncate text-[8.5px] text-[#758287]">
                      {activity.context}
                    </small>
                  </span>

                  <time className="whitespace-nowrap text-[8.5px] text-[#8a9498]">
                    {activity.time}
                  </time>
                </Link>
              </li>
            );
          })}
        </ul>
      )}
    </Panel>
  );
}

export function AdminDashboardErrorState() {
  return (
    <div className="space-y-4">
      <DashboardHeader />

      <section
        className="rounded-[12px] border border-[#e2d7cf] bg-white px-5 py-10 text-center shadow-[0_8px_24px_rgba(16,24,32,0.04)]"
        role="alert"
      >
        <span className="mx-auto flex size-10 items-center justify-center rounded-[10px] bg-[#f2ece9] text-[#8a6d61]">
          <AlertCircle
            aria-hidden="true"
            className="size-[19px] stroke-[1.7]"
          />
        </span>

        <h2 className="mt-4 text-[14px] font-semibold text-[#101820]">
          Dashboard unavailable
        </h2>
        <p className="mx-auto mt-2 max-w-lg text-[10px] leading-5 text-[#758287]">
          We could not load the administration dashboard.
        </p>
        <p className="mt-1 text-[9px] text-[#8a9498]">
          Use Refresh to try again.
        </p>
      </section>
    </div>
  );
}

export function AdminDashboardSkeleton() {
  return (
    <div className="animate-pulse space-y-3" aria-label="Loading dashboard">
      <header className="flex flex-col justify-between gap-3 pb-1 sm:flex-row sm:items-center">
        <div>
          <div className="h-7 w-40 rounded-md bg-[#e6eae8]" />
          <div className="mt-2 h-3 w-[min(520px,70vw)] rounded bg-[#edf0ef]" />
        </div>
        <div className="h-10 w-24 rounded-[9px] bg-[#e6eae8]" />
      </header>

      <section className="grid grid-cols-2 gap-3 md:grid-cols-3 xl:grid-cols-5">
        {Array.from({ length: 5 }).map((_, index) => (
          <div
            key={index}
            className="min-h-[104px] rounded-[12px] border border-[#e1e6e3] bg-white p-4"
          >
            <div className="h-3 w-20 rounded bg-[#e6eae8]" />
            <div className="mt-3 h-6 w-16 rounded bg-[#e6eae8]" />
            <div className="mt-4 h-2.5 w-28 rounded bg-[#edf0ef]" />
          </div>
        ))}
      </section>

      <div className="grid gap-3 md:grid-cols-2 xl:grid-cols-4">
        {Array.from({ length: 7 }).map((_, index) => (
          <div
            key={index}
            className={`min-h-[250px] rounded-[12px] border border-[#e1e6e3] bg-white p-4 ${
              index === 0 ? "md:col-span-2" : ""
            }`}
          >
            <div className="h-3 w-32 rounded bg-[#e6eae8]" />
            <div className="mt-2 h-2.5 w-44 max-w-full rounded bg-[#edf0ef]" />
            <div className="mt-5 h-[172px] rounded-[9px] bg-[#f0f2f1]" />
          </div>
        ))}
      </div>
    </div>
  );
}
