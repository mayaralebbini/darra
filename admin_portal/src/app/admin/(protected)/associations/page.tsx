import { Suspense } from "react";
import { redirect } from "next/navigation";

import {
  AssociationsManagement,
  AssociationsManagementSkeleton,
  type AdminAssociationsListData,
  type AssociationsListFilters,
} from "@/components/admin/associations/associations-management";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type AssociationsPageSearchParams = Record<
  string,
  string | string[] | undefined
>;

type BackendAdminAssociationsListData = AdminAssociationsListData;

export default async function AssociationsManagementPage({
  searchParams,
}: {
  searchParams: Promise<AssociationsPageSearchParams>;
}) {
  const resolvedSearchParams = await searchParams;
  const filters = normalizeFilters(resolvedSearchParams);
  const suspenseKey = JSON.stringify(filters);

  return (
    <Suspense
      key={suspenseKey}
      fallback={<AssociationsManagementSkeleton />}
    >
      <AssociationsManagementContent filters={filters} />
    </Suspense>
  );
}

async function AssociationsManagementContent({
  filters,
}: {
  filters: AssociationsListFilters;
}) {
  const accessToken = await requireAdminAccessToken();

  let data: AdminAssociationsListData | null = null;

  try {
    const response =
      await adminServerApiRequest<BackendAdminAssociationsListData>(
        buildBackendPath(filters),
        {
          accessToken,
        },
      );

    data = response.data;
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }
  }

  return (
    <AssociationsManagement
      data={data}
      filters={filters}
    />
  );
}

function normalizeFilters(
  searchParams: AssociationsPageSearchParams,
): AssociationsListFilters {
  const search = firstValue(searchParams.search)?.trim() ?? "";

  const rawVisibility = firstValue(searchParams.visibility);
  const visibility =
    rawVisibility === "PUBLIC" || rawVisibility === "PRIVATE"
      ? rawVisibility
      : "ALL";

  const rawStatus = firstValue(searchParams.status);
  const status = isAssociationStatus(rawStatus)
    ? rawStatus
    : "ALL";

  const startFrom =
    normalizeDate(firstValue(searchParams.startFrom)) ?? "";
  const startTo =
    normalizeDate(firstValue(searchParams.startTo)) ?? "";

  const rawPage = firstValue(searchParams.page);
  const parsedPage = rawPage ? Number(rawPage) : 1;
  const page =
    Number.isInteger(parsedPage) && parsedPage >= 1
      ? parsedPage
      : 1;

  return {
    search,
    visibility,
    status,
    startFrom,
    startTo,
    page,
  };
}

function buildBackendPath(
  filters: AssociationsListFilters,
): string {
  const params = new URLSearchParams();

  if (filters.search) {
    params.set("search", filters.search);
  }

  if (filters.visibility !== "ALL") {
    params.set("visibility", filters.visibility);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.startFrom) {
    params.set("startFrom", filters.startFrom);
  }

  if (filters.startTo) {
    params.set("startTo", filters.startTo);
  }

  params.set("page", String(filters.page));
  params.set("pageSize", "6");

  return `/admin/associations?${params.toString()}`;
}

function isAssociationStatus(
  value: string | undefined,
): value is Exclude<AssociationsListFilters["status"], "ALL"> {
  return (
    value === "OPEN_FOR_JOINING" ||
    value === "FULL" ||
    value === "READY_TO_START" ||
    value === "ACTIVE" ||
    value === "COMPLETED" ||
    value === "SUSPENDED" ||
    value === "CANCELLED"
  );
}

function firstValue(
  value: string | string[] | undefined,
): string | undefined {
  return Array.isArray(value) ? value[0] : value;
}

function normalizeDate(
  value: string | undefined,
): string | undefined {
  if (!value || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return undefined;
  }

  const date = new Date(`${value}T00:00:00.000Z`);

  return !Number.isNaN(date.getTime()) &&
    date.toISOString().slice(0, 10) === value
    ? value
    : undefined;
}

