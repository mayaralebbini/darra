import { Suspense } from "react";
import { redirect } from "next/navigation";

import {
  UsersManagement,
  UsersManagementSkeleton,
  type AdminUsersListData,
  type UsersListFilters,
} from "@/components/admin/users/users-management";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type UsersPageSearchParams = Record<string, string | string[] | undefined>;

type BackendAdminUsersListData = {
  items: Array<{
    id: string;
    fullName: string;
    username: string;
    email: string;
    mobileNumber: string;
    status: "ACTIVE" | "INACTIVE";
    createdAt: string;
  }>;
  totalRegisteredUsers: number;
  pagination: {
    page: number;
    pageSize: number;
    total: number;
    totalPages: number;
  };
};

export default async function UsersManagementPage({
  searchParams,
}: {
  searchParams: Promise<UsersPageSearchParams>;
}) {
  const resolvedSearchParams = await searchParams;
  const filters = normalizeFilters(resolvedSearchParams);
  const suspenseKey = JSON.stringify(filters);

  return (
    <Suspense key={suspenseKey} fallback={<UsersManagementSkeleton />}>
      <UsersManagementContent filters={filters} />
    </Suspense>
  );
}

async function UsersManagementContent({
  filters,
}: {
  filters: UsersListFilters;
}) {
  const accessToken = await requireAdminAccessToken();

  let data: AdminUsersListData | null = null;

  try {
    const response = await adminServerApiRequest<BackendAdminUsersListData>(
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

  return <UsersManagement data={data} filters={filters} />;
}

function normalizeFilters(
  searchParams: UsersPageSearchParams,
): UsersListFilters {
  const search = firstValue(searchParams.search)?.trim() ?? "";
  const rawStatus = firstValue(searchParams.status);

  const status =
    rawStatus === "ACTIVE" || rawStatus === "INACTIVE" ? rawStatus : "ALL";

  const createdFrom = normalizeDate(firstValue(searchParams.createdFrom)) ?? "";

  const createdTo = normalizeDate(firstValue(searchParams.createdTo)) ?? "";

  const rawPage = firstValue(searchParams.page);
  const parsedPage = rawPage ? Number(rawPage) : 1;

  const page = Number.isInteger(parsedPage) && parsedPage >= 1 ? parsedPage : 1;

  return {
    search,
    status,
    createdFrom,
    createdTo,
    page,
  };
}

function buildBackendPath(filters: UsersListFilters): string {
  const params = new URLSearchParams();

  if (filters.search) {
    params.set("search", filters.search);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.createdFrom) {
    params.set("createdFrom", filters.createdFrom);
  }

  if (filters.createdTo) {
    params.set("createdTo", filters.createdTo);
  }

  params.set("page", String(filters.page));
  params.set("pageSize", "6");

  return `/admin/users?${params.toString()}`;
}

function firstValue(value: string | string[] | undefined): string | undefined {
  return Array.isArray(value) ? value[0] : value;
}

function normalizeDate(value: string | undefined): string | undefined {
  if (!value || !/^\d{4}-\d{2}-\d{2}$/.test(value)) {
    return undefined;
  }

  const date = new Date(`${value}T00:00:00.000Z`);

  return !Number.isNaN(date.getTime()) &&
    date.toISOString().slice(0, 10) === value
    ? value
    : undefined;
}
