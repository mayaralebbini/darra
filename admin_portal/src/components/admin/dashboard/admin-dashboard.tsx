import Link from "next/link";
import type { ReactNode } from "react";
import {
  AlertCircle,
  ArrowLeftRight,
  ArrowRight,
  KeyRound,
  Network,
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

type MetricCardProps = {
  title: string;
  value: number | null;
  icon: LucideIcon;
  details: ReadonlyArray<{
    label: string;
    value?: number;
  }>;
  href: string;
  actionLabel: string;
  warning?: boolean;
  unavailable?: boolean;
  accent?: MetricAccent;
};

type MetricAccent = {
  line: string;
  iconBackground: string;
  iconInk: string;
  dot: string;
};

const metricAccents = {
  users: {
    line: DASHBOARD_CHART_COLORS.blue,
    iconBackground: "#eaf0f7",
    iconInk: "#2f5a8a",
    dot: DASHBOARD_CHART_COLORS.blue,
  },
  associations: {
    line: DASHBOARD_CHART_COLORS.green,
    iconBackground: "#e6f3ef",
    iconInk: "#24785f",
    dot: DASHBOARD_CHART_COLORS.green,
  },
  rentals: {
    line: DASHBOARD_CHART_COLORS.sand,
    iconBackground: "#f8f0dc",
    iconInk: "#94701c",
    dot: DASHBOARD_CHART_COLORS.sand,
  },
  transactions: {
    line: DASHBOARD_CHART_COLORS.violet,
    iconBackground: "#f0ecf6",
    iconInk: "#6c5191",
    dot: DASHBOARD_CHART_COLORS.violet,
  },
  failed: {
    line: DASHBOARD_CHART_COLORS.red,
    iconBackground: "#f8e9e5",
    iconInk: "#a2422f",
    dot: DASHBOARD_CHART_COLORS.red,
  },
} satisfies Record<string, MetricAccent>;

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

const amountFormatter = new Intl.NumberFormat("en-US", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});

function formatAmount(value: string): string {
  const amount = Number(value);

  return Number.isFinite(amount)
    ? `${amountFormatter.format(amount)} JOD`
    : "—";
}

const activityIcons: Record<DashboardActivityKind, LucideIcon> = {
  user: UserPlus,
  association: Network,
  transaction: ArrowLeftRight,
  failed: AlertCircle,
};

function formatNumber(value: number): string {
  return new Intl.NumberFormat("en-US").format(value);
}

function MetricCard({
  title,
  value,
  icon: Icon,
  details,
  href,
  actionLabel,
  warning = false,
  unavailable = false,
  accent,
}: MetricCardProps) {
  return (
    <article className="relative flex min-h-[188px] flex-col overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white p-4 shadow-[0_8px_24px_rgba(16,24,32,0.045)] sm:p-[18px]">
      <span
        className={`absolute left-[18px] top-0 h-[3px] w-10 rounded-b-full ${
          warning ? "bg-[#9b705c]" : "bg-[#6f8987]"
        }`}
        style={accent ? { backgroundColor: accent.line } : undefined}
        aria-hidden="true"
      />

      <div className="flex items-start justify-between gap-3">
        <p className="pt-1 text-[11px] font-medium text-[#536167]">{title}</p>
        <span
          className={`flex size-9 shrink-0 items-center justify-center rounded-[9px] ${
            warning
              ? "bg-[#f2ece9] text-[#8a6d61]"
              : "bg-[#eef2f0] text-[#41534f]"
          }`}
          style={
            accent
              ? {
                  backgroundColor: accent.iconBackground,
                  color: accent.iconInk,
                }
              : undefined
          }
        >
          <Icon aria-hidden="true" className="size-[18px] stroke-[1.65]" />
        </span>
      </div>

      <p className="mt-3 text-[30px] font-semibold leading-none tracking-[-0.035em] text-[#101820]">
        {value === null ? "—" : formatNumber(value)}
      </p>

      <div className="mt-3 flex min-h-4 flex-wrap items-center gap-x-3 gap-y-1.5">
        {details.map((detail) => (
          <span
            key={detail.label}
            className="inline-flex items-center gap-1.5 text-[9px] text-[#6e7b80]"
          >
            <span
              className={`size-1.5 rounded-full ${
                warning ? "bg-[#a27b6a]" : "bg-[#78918e]"
              }`}
              style={accent ? { backgroundColor: accent.dot } : undefined}
              aria-hidden="true"
            />
            {detail.value === undefined
              ? detail.label
              : `${formatNumber(detail.value)} ${detail.label}`}
          </span>
        ))}
      </div>

      <div className="mt-auto border-t border-[#e5e9e7] pt-3.5">
        {unavailable ? (
          <span className="inline-flex w-full items-center justify-between gap-3 text-[9px] font-medium text-[#7b878b]">
            <span>Temporarily unavailable</span>
          </span>
        ) : (
          <Link
            href={href}
            className="group inline-flex w-full items-center justify-between gap-3 text-[9px] font-medium text-[#35454b] transition hover:text-[#101820] focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-[#6f8987]"
          >
            <span>{actionLabel}</span>
            <ArrowRight
              aria-hidden="true"
              className="size-3.5 stroke-[1.7] transition group-hover:translate-x-0.5"
            />
          </Link>
        )}
      </div>
    </article>
  );
}

type PanelHeadingProps = {
  title: string;
  description: string;
};

function PanelHeading({ title, description }: PanelHeadingProps) {
  return (
    <div className="flex items-start justify-between gap-4 border-b border-[#e5e9e7] px-5 py-[18px]">
      <div>
        <h2 className="text-[13px] font-semibold text-[#101820]">{title}</h2>
        <p className="mt-1 text-[9px] leading-4 text-[#758287]">
          {description}
        </p>
      </div>
    </div>
  );
}

export function AdminDashboard({ data }: { data: AdminDashboardData }) {
  const activeAssociations =
    data.associations?.statuses.find((status) => status.key === "active")
      ?.value ?? 0;

  const readyAssociations =
    data.associations?.statuses.find((status) => status.key === "ready")
      ?.value ?? 0;

  const failedTransactionRate =
    data.transactions === null
      ? null
      : data.transactions.total > 0
        ? (data.transactions.failed / data.transactions.total) * 100
        : 0;

  return (
    <div className="space-y-4">
      <DashboardHeader />

      {data.partial ? (
        <DashboardPartialNotice
          unavailableSections={data.unavailableSections}
        />
      ) : null}

      <section
        className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-5"
        aria-label="Administration totals"
      >
        <MetricCard
          title="Total Users"
          value={data.users?.total ?? null}
          icon={Users}
          details={
            data.users
              ? [
                  { label: "Active", value: data.users.active },
                  { label: "Inactive", value: data.users.inactive },
                ]
              : [{ label: "Unavailable" }]
          }
          href={ADMIN_ROUTES.users}
          actionLabel="Manage users"
          unavailable={data.users === null}
          accent={metricAccents.users}
        />

        <MetricCard
          title="Associations"
          value={data.associations?.total ?? null}
          icon={Network}
          details={
            data.associations
              ? [
                  { label: "Active", value: activeAssociations },
                  { label: "Ready", value: readyAssociations },
                ]
              : [{ label: "Unavailable" }]
          }
          href={ADMIN_ROUTES.associations}
          actionLabel="Review associations"
          unavailable={data.associations === null}
          accent={metricAccents.associations}
        />

        <MetricCard
          title="Rental Contracts"
          value={data.rentals?.total ?? null}
          icon={KeyRound}
          details={
            data.rentals
              ? [
                  { label: "Active", value: data.rentals.active },
                  { label: "In setup", value: data.rentals.inSetup },
                ]
              : [{ label: "Unavailable" }]
          }
          href={ADMIN_ROUTES.rentals}
          actionLabel="Review rentals"
          unavailable={data.rentals === null}
          accent={metricAccents.rentals}
        />

        <MetricCard
          title="Mock Transactions"
          value={data.transactions?.total ?? null}
          icon={ArrowLeftRight}
          details={
            data.transactions
              ? [
                  {
                    label: "Completed",
                    value: data.transactions.completed,
                  },
                  { label: "Pending", value: data.transactions.pending },
                ]
              : [{ label: "Unavailable" }]
          }
          href={ADMIN_ROUTES.transactions}
          actionLabel="View simulated activity"
          unavailable={data.transactions === null}
          accent={metricAccents.transactions}
        />

        <MetricCard
          title="Failed Transactions"
          value={data.transactions?.failed ?? null}
          icon={AlertCircle}
          details={
            failedTransactionRate === null
              ? [{ label: "Unavailable" }]
              : [
                  {
                    label: `${failedTransactionRate.toFixed(1)}% of simulated activity`,
                  },
                ]
          }
          href={`${ADMIN_ROUTES.transactions}?status=FAILED`}
          actionLabel="Review failed transactions"
          warning
          unavailable={data.transactions === null}
          accent={metricAccents.failed}
        />
      </section>

      <div className="grid gap-4 xl:grid-cols-[minmax(0,1.6fr)_minmax(280px,1fr)]">
        <AssociationStatusPanel associations={data.associations} />
        <UsersPanel users={data.users} />
      </div>

      <TransactionsTrendPanel transactionTrends={data.transactionTrends} />

      <div className="grid gap-4 lg:grid-cols-2 2xl:grid-cols-3">
        <RentalsPanel rentals={data.rentals} />
        <TransactionTypesPanel transactionTrends={data.transactionTrends} />
        <PaymentsPanel payments={data.payments} />
      </div>

      <div className="grid gap-4 xl:grid-cols-[minmax(0,2.25fr)_minmax(250px,1fr)]">
        <RecentActivityPanel recentActivity={data.recentActivity} />
        <QuickLinksPanel />
      </div>
    </div>
  );
}

function DashboardHeader() {
  return (
    <header className="flex flex-col justify-between gap-5 pb-2 sm:flex-row sm:items-end">
      <div className="min-w-0">
        <h1 className="text-[34px] font-semibold leading-none tracking-[-0.04em] text-[#101820] sm:text-[40px]">
          Dashboard
        </h1>
        <p className="mt-3 max-w-3xl text-[12px] leading-5 text-[#657278]">
          Monitor users, associations, and simulated transaction activity across
          the DARRA administration workspace.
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
      className="flex items-start gap-3 rounded-[10px] border border-[#e2d7cf] bg-[#faf7f4] px-4 py-3 text-[#66564e]"
      role="status"
    >
      <AlertCircle
        aria-hidden="true"
        className="mt-0.5 size-4 shrink-0 stroke-[1.7]"
      />
      <div>
        <p className="text-[11px] font-semibold">
          Some dashboard totals are unavailable.
        </p>
        <p className="mt-1 text-[9px] leading-4 text-[#81726a]">
          {unavailableText.length > 0
            ? `Unavailable sections: ${unavailableText}. Refresh to try again.`
            : "Refresh to try loading the unavailable information again."}
        </p>
      </div>
    </div>
  );
}

function AssociationStatusPanel({
  associations,
}: {
  associations: AdminDashboardData["associations"];
}) {
  if (associations === null) {
    return (
      <section className="rounded-[12px] border border-[#d9dfdc] bg-white px-5 py-5 shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
        <div className="flex items-start justify-between gap-5">
          <div>
            <h2 className="text-[13px] font-semibold text-[#101820]">
              Association Status Overview
            </h2>
            <p className="mt-1 text-[9px] leading-4 text-[#758287]">
              Current operational distribution across all associations.
            </p>
          </div>
        </div>

        <div className="mt-5 rounded-[9px] border border-dashed border-[#d9dfdc] bg-[#fafbf9] px-4 py-8 text-center">
          <p className="text-[10px] font-medium text-[#536167]">
            Association totals are temporarily unavailable.
          </p>
          <p className="mt-1 text-[9px] text-[#849095]">
            Use Refresh to try again.
          </p>
        </div>
      </section>
    );
  }

  return (
    <section className="rounded-[12px] border border-[#d9dfdc] bg-white px-5 py-5 shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
      <div className="flex items-start justify-between gap-5">
        <div>
          <h2 className="text-[13px] font-semibold text-[#101820]">
            Association Status Overview
          </h2>
          <p className="mt-1 text-[9px] leading-4 text-[#758287]">
            Current operational distribution across all associations.
          </p>
        </div>

        <div className="flex shrink-0 items-baseline gap-2">
          <strong className="text-lg font-semibold tracking-[-0.03em] text-[#101820]">
            {formatNumber(associations.total)}
          </strong>
          <span className="text-[9px] text-[#758287]">Total</span>
        </div>
      </div>

      <div className="mt-5 grid items-center gap-6 md:grid-cols-[200px_minmax(0,1fr)]">
        <DonutChart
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

        <ul className="grid gap-x-5 sm:grid-cols-2">
          {associations.statuses.map((status) => (
            <li key={status.key} className="border-b border-[#e5e9e7]">
              <Link
                href={`${ADMIN_ROUTES.associations}?status=${encodeURIComponent(status.status)}`}
                className="group flex min-h-10 items-center justify-between gap-4 py-2 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
              >
                <span className="flex items-center gap-2 text-[9px] text-[#657278] group-hover:text-[#26343d]">
                  <span
                    className="size-2 shrink-0 rounded-[2px]"
                    style={{
                      backgroundColor: associationStatusColors[status.key],
                    }}
                    aria-hidden="true"
                  />
                  {status.label}
                </span>
                <span className="text-[9px] font-semibold text-[#26343d]">
                  {formatNumber(status.value)}
                  <span className="ml-1.5 font-normal text-[#8a9498]">
                    {associations.total > 0
                      ? `${Math.round((status.value / associations.total) * 100)}%`
                      : "0%"}
                  </span>
                </span>
              </Link>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}

function ChartPanel({
  title,
  description,
  aside,
  children,
}: {
  title: string;
  description: string;
  aside?: ReactNode;
  children: ReactNode;
}) {
  return (
    <section className="flex flex-col rounded-[12px] border border-[#d9dfdc] bg-white px-5 py-5 shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
      <div className="flex items-start justify-between gap-5">
        <div>
          <h2 className="text-[13px] font-semibold text-[#101820]">{title}</h2>
          <p className="mt-1 text-[9px] leading-4 text-[#758287]">
            {description}
          </p>
        </div>
        {aside}
      </div>

      <div className="mt-5 flex-1">{children}</div>
    </section>
  );
}

function PanelUnavailable({ subject }: { subject: string }) {
  return (
    <div className="rounded-[9px] border border-dashed border-[#d9dfdc] bg-[#fafbf9] px-4 py-8 text-center">
      <p className="text-[10px] font-medium text-[#536167]">
        {subject} are temporarily unavailable.
      </p>
      <p className="mt-1 text-[9px] text-[#849095]">
        Use Refresh to try again.
      </p>
    </div>
  );
}

function PanelTotal({ value, label }: { value: number; label: string }) {
  return (
    <div className="flex shrink-0 items-baseline gap-2">
      <strong className="text-lg font-semibold tracking-[-0.03em] text-[#101820]">
        {formatNumber(value)}
      </strong>
      <span className="text-[9px] text-[#758287]">{label}</span>
    </div>
  );
}

function UsersPanel({ users }: { users: AdminDashboardData["users"] }) {
  return (
    <ChartPanel
      title="User Accounts"
      description="Active and inactive customer accounts."
    >
      {users === null ? (
        <PanelUnavailable subject="User totals" />
      ) : (
        <div className="flex flex-col items-center gap-4">
          <DonutChart
            size={168}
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
        </div>
      )}
    </ChartPanel>
  );
}

function TransactionsTrendPanel({
  transactionTrends,
}: {
  transactionTrends: AdminDashboardData["transactionTrends"];
}) {
  return (
    <ChartPanel
      title="Simulated Transactions · Last 30 Days"
      description="Daily wallet transactions by status (Amman time). Click a day to open its transactions."
    >
      {transactionTrends === null ? (
        <PanelUnavailable subject="Transaction charts" />
      ) : (
        <TransactionsTrendChart
          days={transactionTrends.days}
          transactionsHref={ADMIN_ROUTES.transactions}
        />
      )}
    </ChartPanel>
  );
}

function RentalsPanel({ rentals }: { rentals: AdminDashboardData["rentals"] }) {
  return (
    <ChartPanel
      title="Rentals by Category"
      description="Contracts per category, split by lifecycle stage."
      aside={
        rentals === null ? undefined : (
          <PanelTotal value={rentals.total} label="Total" />
        )
      }
    >
      {rentals === null ? (
        <PanelUnavailable subject="Rental totals" />
      ) : (
        <>
          <ChartLegend
            className="mb-3"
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
    </ChartPanel>
  );
}

function TransactionTypesPanel({
  transactionTrends,
}: {
  transactionTrends: AdminDashboardData["transactionTrends"];
}) {
  return (
    <ChartPanel
      title="Transactions by Type"
      description="All simulated wallet transactions, with total amounts."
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
    </ChartPanel>
  );
}

function PaymentsPanel({
  payments,
}: {
  payments: AdminDashboardData["payments"];
}) {
  return (
    <ChartPanel
      title="Payment Status"
      description="Scheduled rental and Jam3ete payments by status."
      aside={
        payments === null ? undefined : (
          <PanelTotal value={payments.total} label="Payments" />
        )
      }
    >
      {payments === null ? (
        <PanelUnavailable subject="Payment totals" />
      ) : (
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
          }))}
        />
      )}
    </ChartPanel>
  );
}

function RecentActivityPanel({
  recentActivity,
}: {
  recentActivity: AdminDashboardData["recentActivity"];
}) {
  return (
    <section className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
      <PanelHeading
        title="Recent Activity"
        description="Latest administrative events across the portal."
      />

      {recentActivity === null ? (
        <div className="px-5 py-8 text-center">
          <p className="text-[10px] font-medium text-[#536167]">
            Recent activity is temporarily unavailable.
          </p>
          <p className="mt-1 text-[9px] text-[#849095]">
            Use Refresh to try again.
          </p>
        </div>
      ) : recentActivity.length === 0 ? (
        <div className="px-5 py-8 text-center">
          <p className="text-[10px] font-medium text-[#536167]">
            No recent activity yet.
          </p>
          <p className="mt-1 text-[9px] text-[#849095]">
            New user, association, and simulated transaction activity will
            appear here.
          </p>
        </div>
      ) : (
        <div className="px-5">
          {recentActivity.map((activity) => {
            const Icon = activityIcons[activity.kind];
            const warning = activity.kind === "failed";

            return (
              <Link
                key={activity.id}
                href={activity.href}
                className="group grid min-h-[66px] grid-cols-[36px_minmax(0,1fr)_auto] items-center gap-3 border-b border-[#e5e9e7] py-2.5 last:border-b-0 focus-visible:outline-2 focus-visible:outline-offset-[-2px] focus-visible:outline-[#6f8987] sm:grid-cols-[36px_minmax(0,1fr)_auto_16px]"
              >
                <span
                  className={`flex size-9 items-center justify-center rounded-[9px] ${
                    warning
                      ? "bg-[#f2ece9] text-[#8a6d61]"
                      : "bg-[#eef2f0] text-[#41534f]"
                  }`}
                >
                  <Icon
                    aria-hidden="true"
                    className="size-[17px] stroke-[1.65]"
                  />
                </span>

                <span className="min-w-0">
                  <strong className="block truncate text-[10px] font-semibold text-[#26343d]">
                    {activity.title}
                  </strong>
                  <small className="mt-1 block truncate text-[9px] text-[#758287]">
                    {activity.context}
                  </small>
                </span>

                <time className="text-[9px] text-[#8a9498]">
                  {activity.time}
                </time>

                <ArrowRight
                  aria-hidden="true"
                  className="hidden size-3.5 stroke-[1.7] text-[#78918e] transition group-hover:translate-x-0.5 sm:block"
                />
              </Link>
            );
          })}
        </div>
      )}
    </section>
  );
}

function QuickLinksPanel() {
  return (
    <aside className="overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white shadow-[0_8px_24px_rgba(16,24,32,0.04)]">
      <PanelHeading
        title="Quick Links"
        description="Common administration areas."
      />

      <nav className="grid gap-2 p-5" aria-label="Dashboard quick links">
        {[
          {
            label: "Manage Users",
            description: "View and manage accounts",
            href: ADMIN_ROUTES.users,
            icon: Users,
          },
          {
            label: "Review Associations",
            description: "Monitor lifecycle status",
            href: ADMIN_ROUTES.associations,
            icon: Network,
          },
          {
            label: "Review Rentals",
            description: "Contracts across all categories",
            href: ADMIN_ROUTES.rentals,
            icon: KeyRound,
          },
          {
            label: "View Mock Transactions",
            description: "Review simulated activity",
            href: ADMIN_ROUTES.transactions,
            icon: ArrowLeftRight,
          },
        ].map((link) => {
          const Icon = link.icon;

          return (
            <Link
              key={link.href}
              href={link.href}
              className="group grid min-h-[58px] grid-cols-[34px_minmax(0,1fr)_14px] items-center gap-3 rounded-[9px] border border-[#e1e6e3] px-3 py-2.5 transition hover:border-[#ccd5d1] hover:bg-[#f8f9f7] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[#6f8987]"
            >
              <span className="flex size-[34px] items-center justify-center rounded-[8px] bg-[#eef2f0] text-[#41534f]">
                <Icon
                  aria-hidden="true"
                  className="size-[17px] stroke-[1.65]"
                />
              </span>

              <span className="min-w-0">
                <strong className="block truncate text-[10px] font-semibold text-[#26343d]">
                  {link.label}
                </strong>
                <small className="mt-1 block truncate text-[8px] text-[#849095]">
                  {link.description}
                </small>
              </span>

              <ArrowRight
                aria-hidden="true"
                className="size-3.5 stroke-[1.7] text-[#78918e] transition group-hover:translate-x-0.5"
              />
            </Link>
          );
        })}
      </nav>
    </aside>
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
    <div className="animate-pulse space-y-4" aria-label="Loading dashboard">
      <header className="flex flex-col justify-between gap-5 pb-2 sm:flex-row sm:items-end">
        <div>
          <div className="h-10 w-48 rounded-md bg-[#e6eae8]" />
          <div className="mt-3 h-4 w-[min(620px,75vw)] rounded bg-[#edf0ef]" />
        </div>
        <div className="h-10 w-24 rounded-[9px] bg-[#e6eae8]" />
      </header>

      <section className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3 2xl:grid-cols-5">
        {Array.from({ length: 5 }).map((_, index) => (
          <div
            key={index}
            className="min-h-[188px] rounded-[12px] border border-[#e1e6e3] bg-white p-[18px]"
          >
            <div className="flex justify-between">
              <div className="h-3 w-24 rounded bg-[#e6eae8]" />
              <div className="size-9 rounded-[9px] bg-[#edf0ef]" />
            </div>
            <div className="mt-4 h-8 w-20 rounded bg-[#e6eae8]" />
            <div className="mt-4 h-3 w-28 rounded bg-[#edf0ef]" />
            <div className="mt-8 h-px bg-[#edf0ef]" />
            <div className="mt-4 h-3 w-32 rounded bg-[#edf0ef]" />
          </div>
        ))}
      </section>

      <section className="min-h-[170px] rounded-[12px] border border-[#e1e6e3] bg-white p-5">
        <div className="h-3 w-44 rounded bg-[#e6eae8]" />
        <div className="mt-3 h-3 w-72 max-w-full rounded bg-[#edf0ef]" />
        <div className="mt-7 h-2 rounded-full bg-[#edf0ef]" />
        <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          {Array.from({ length: 7 }).map((_, index) => (
            <div key={index} className="h-7 rounded bg-[#f0f2f1]" />
          ))}
        </div>
      </section>

      <div className="grid gap-4 xl:grid-cols-[minmax(0,2.25fr)_minmax(250px,1fr)]">
        <section className="min-h-[290px] rounded-[12px] border border-[#e1e6e3] bg-white p-5">
          <div className="h-3 w-32 rounded bg-[#e6eae8]" />
          <div className="mt-6 space-y-4">
            {Array.from({ length: 4 }).map((_, index) => (
              <div key={index} className="h-12 rounded bg-[#f0f2f1]" />
            ))}
          </div>
        </section>

        <aside className="min-h-[290px] rounded-[12px] border border-[#e1e6e3] bg-white p-5">
          <div className="h-3 w-24 rounded bg-[#e6eae8]" />
          <div className="mt-6 space-y-3">
            {Array.from({ length: 3 }).map((_, index) => (
              <div key={index} className="h-[58px] rounded bg-[#f0f2f1]" />
            ))}
          </div>
        </aside>
      </div>
    </div>
  );
}
