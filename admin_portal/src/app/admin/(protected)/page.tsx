import { Suspense } from "react";
import { redirect } from "next/navigation";

import {
  AdminDashboard,
  AdminDashboardErrorState,
  AdminDashboardSkeleton,
  type AdminDashboardData,
  type AssociationStatusKey,
  type DashboardActivityKind,
  type DashboardPaymentStatus,
  type DashboardPeriodSummary,
  type DashboardRentalCategory,
  type DashboardTransactionType,
} from "@/components/admin/dashboard/admin-dashboard";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type BackendAssociationStatus =
  | "OPEN_FOR_JOINING"
  | "FULL"
  | "READY_TO_START"
  | "ACTIVE"
  | "COMPLETED"
  | "SUSPENDED"
  | "CANCELLED";

type BackendDashboardSection =
  | "USERS"
  | "ASSOCIATIONS"
  | "TRANSACTIONS"
  | "TRANSACTION_TRENDS"
  | "RENTALS"
  | "PAYMENTS"
  | "RECENT_ACTIVITY";

type BackendDashboardActivityKind =
  | "USER_REGISTERED"
  | "ASSOCIATION_CREATED"
  | "TRANSACTION"
  | "FAILED_TRANSACTION";

type BackendDashboardActivityTargetType =
  "USER" | "ASSOCIATION" | "TRANSACTION";

type BackendAdminDashboardData = {
  generatedAt: string;
  partial: boolean;
  unavailableSections: BackendDashboardSection[];

  users: {
    total: number;
    active: number;
    inactive: number;
  } | null;

  associations: {
    total: number;
    statuses: Array<{
      status: BackendAssociationStatus;
      count: number;
    }>;
  } | null;

  transactions: {
    total: number;
    completed: number;
    pending: number;
    failed: number;
  } | null;

  transactionTrends: {
    days: Array<{
      date: string;
      completed: number;
      pending: number;
      failed: number;
    }>;
    byType: Array<{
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
    byCategory: Array<{
      category: DashboardRentalCategory;
      total: number;
      inSetup: number;
      active: number;
      ended: number;
    }>;
  } | null;

  payments: {
    total: number;
    statuses: Array<{
      status: DashboardPaymentStatus;
      count: number;
      amount: string;
    }>;
  } | null;

  recentActivity: Array<{
    id: string;
    kind: BackendDashboardActivityKind;
    title: string;
    context: string;
    occurredAt: string;
    target: {
      type: BackendDashboardActivityTargetType;
      id: string;
    };
  }> | null;
};

const associationStatusPresentation: Record<
  BackendAssociationStatus,
  {
    key: AssociationStatusKey;
    label: string;
  }
> = {
  OPEN_FOR_JOINING: {
    key: "open",
    label: "Open for Joining",
  },
  FULL: {
    key: "full",
    label: "Full",
  },
  READY_TO_START: {
    key: "ready",
    label: "Ready to Start",
  },
  ACTIVE: {
    key: "active",
    label: "Active",
  },
  COMPLETED: {
    key: "completed",
    label: "Completed",
  },
  SUSPENDED: {
    key: "suspended",
    label: "Suspended",
  },
  CANCELLED: {
    key: "cancelled",
    label: "Cancelled",
  },
};

export default function AdminDashboardShellPage() {
  return (
    <Suspense fallback={<AdminDashboardSkeleton />}>
      <AdminDashboardContent />
    </Suspense>
  );
}

async function AdminDashboardContent() {
  const accessToken = await requireAdminAccessToken();

  let dashboardData: AdminDashboardData | null = null;

  try {
    const response = await adminServerApiRequest<BackendAdminDashboardData>(
      "/admin/dashboard",
      {
        accessToken,
      },
    );

    dashboardData = mapDashboardData(response.data);
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }
  }

  if (dashboardData === null) {
    return <AdminDashboardErrorState />;
  }

  return <AdminDashboard data={dashboardData} />;
}

function mapDashboardData(
  backendData: BackendAdminDashboardData,
): AdminDashboardData {
  return {
    partial: backendData.partial,
    unavailableSections: backendData.unavailableSections,

    users: backendData.users,

    associations:
      backendData.associations === null
        ? null
        : {
            total: backendData.associations.total,
            statuses: backendData.associations.statuses.map((status) => {
              const presentation = associationStatusPresentation[status.status];

              return {
                key: presentation.key,
                status: status.status,
                label: presentation.label,
                value: status.count,
              };
            }),
          },

    transactions: backendData.transactions,

    // Older backends do not send the chart sections; treat them as unavailable.
    transactionTrends: backendData.transactionTrends?.periods
      ? backendData.transactionTrends
      : null,

    rentals: backendData.rentals ?? null,

    payments: backendData.payments ?? null,

    recentActivity:
      backendData.recentActivity === null
        ? null
        : backendData.recentActivity.map((activity) => ({
            id: activity.id,
            kind: mapActivityKind(activity.kind),
            title: activity.title,
            context: activity.context,
            time: formatActivityTime(
              activity.occurredAt,
              backendData.generatedAt,
            ),
            href: getActivityHref(activity),
          })),
  };
}

function mapActivityKind(
  kind: BackendDashboardActivityKind,
): DashboardActivityKind {
  switch (kind) {
    case "USER_REGISTERED":
      return "user";
    case "ASSOCIATION_CREATED":
      return "association";
    case "FAILED_TRANSACTION":
      return "failed";
    case "TRANSACTION":
      return "transaction";
  }
}

function getActivityHref(
  activity: NonNullable<BackendAdminDashboardData["recentActivity"]>[number],
): string {
  switch (activity.target.type) {
    case "USER":
      return ADMIN_ROUTES.users;

    case "ASSOCIATION":
      return ADMIN_ROUTES.associations;

    case "TRANSACTION":
      return activity.kind === "FAILED_TRANSACTION"
        ? `${ADMIN_ROUTES.transactions}?status=FAILED`
        : ADMIN_ROUTES.transactions;
  }
}

function formatActivityTime(
  occurredAtValue: string,
  generatedAtValue: string,
): string {
  const occurredAt = new Date(occurredAtValue);
  const generatedAt = new Date(generatedAtValue);

  if (
    Number.isNaN(occurredAt.getTime()) ||
    Number.isNaN(generatedAt.getTime())
  ) {
    return "Recently";
  }

  const differenceMs = Math.max(
    0,
    generatedAt.getTime() - occurredAt.getTime(),
  );

  const minuteMs = 60_000;
  const hourMs = 60 * minuteMs;
  const dayMs = 24 * hourMs;

  if (differenceMs < minuteMs) {
    return "Just now";
  }

  if (differenceMs < hourMs) {
    const minutes = Math.floor(differenceMs / minuteMs);
    return `${minutes} min ago`;
  }

  if (differenceMs < dayMs) {
    const hours = Math.floor(differenceMs / hourMs);
    return `${hours} ${hours === 1 ? "hr" : "hrs"} ago`;
  }

  if (differenceMs < 7 * dayMs) {
    const days = Math.floor(differenceMs / dayMs);
    return `${days} ${days === 1 ? "day" : "days"} ago`;
  }

  return new Intl.DateTimeFormat("en-US", {
    month: "short",
    day: "numeric",
    year: "numeric",
  }).format(occurredAt);
}
