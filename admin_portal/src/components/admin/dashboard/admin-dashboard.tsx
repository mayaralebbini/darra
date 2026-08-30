import Link from "next/link";
import {
  AlertCircle,
  ArrowLeftRight,
  ArrowRight,
  Network,
  UserPlus,
  Users,
  type LucideIcon,
} from "lucide-react";

import { DashboardRefreshAction } from "@/components/admin/dashboard/dashboard-refresh-action";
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
  "USERS" | "ASSOCIATIONS" | "TRANSACTIONS" | "RECENT_ACTIVITY";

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
};

const statusStyles: Record<
  AssociationStatusKey,
  { dot: string; segment: string }
> = {
  open: { dot: "bg-[#85a8a4]", segment: "bg-[#85a8a4]" },
  full: { dot: "bg-[#688884]", segment: "bg-[#688884]" },
  ready: { dot: "bg-[#a4b5b2]", segment: "bg-[#a4b5b2]" },
  active: { dot: "bg-[#38524f]", segment: "bg-[#38524f]" },
  completed: { dot: "bg-[#bec8c5]", segment: "bg-[#bec8c5]" },
  suspended: { dot: "bg-[#b4a78e]", segment: "bg-[#b4a78e]" },
  cancelled: { dot: "bg-[#998a88]", segment: "bg-[#998a88]" },
};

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
}: MetricCardProps) {
  return (
    <article className="relative flex min-h-[188px] flex-col overflow-hidden rounded-[12px] border border-[#d9dfdc] bg-white p-4 shadow-[0_8px_24px_rgba(16,24,32,0.045)] sm:p-[18px]">
      <span
        className={`absolute left-[18px] top-0 h-px w-8 ${
          warning ? "bg-[#9b705c]" : "bg-[#6f8987]"
        }`}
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
        className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4"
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
        />
      </section>

      <AssociationStatusPanel associations={data.associations} />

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

      <div
        className="mt-5 flex h-2 overflow-hidden rounded-full bg-[#edf0ef]"
        role="img"
        aria-label={associations.statuses
          .map((status) => `${status.label}: ${status.value}`)
          .join(", ")}
      >
        {associations.statuses.map((status, index) => (
          <span
            key={status.key}
            className={`${statusStyles[status.key].segment} ${
              index > 0 ? "border-l-2 border-white" : ""
            }`}
            style={{ flexBasis: 0, flexGrow: status.value }}
            aria-hidden="true"
          />
        ))}
      </div>

      <dl className="mt-4 grid gap-x-5 sm:grid-cols-2 lg:grid-cols-4">
        {associations.statuses.map((status) => (
          <div
            key={status.key}
            className="flex min-h-11 items-center justify-between gap-4 border-b border-[#e5e9e7] py-2"
          >
            <dt className="flex items-center gap-2 text-[9px] text-[#657278]">
              <span
                className={`size-1.5 shrink-0 rounded-[2px] ${statusStyles[status.key].dot}`}
                aria-hidden="true"
              />
              {status.label}
            </dt>
            <dd className="text-[9px] font-semibold text-[#26343d]">
              {formatNumber(status.value)}
            </dd>
          </div>
        ))}
      </dl>
    </section>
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

      <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">
        {Array.from({ length: 4 }).map((_, index) => (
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
