import { Suspense } from "react";
import { redirect } from "next/navigation";

import {
  RentalContractsManagement,
  RentalContractsManagementSkeleton,
  type AdminRentalPropertyType,
  type AdminRentalStatus,
  type AdminRentalsListData,
  type RentalCategoryFilter,
  type RentalsListFilters,
} from "@/components/admin/rentals/rental-contracts-management";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { isAdminRentalCategory } from "@/lib/constants/rental-categories";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type RentalsPageSearchParams = Record<string, string | string[] | undefined>;

const rentalStatuses: readonly AdminRentalStatus[] = [
  "DRAFT",
  "WAITING_FOR_TENANT_VERIFICATION",
  "TENANT_VERIFICATION_REJECTED",
  "WAITING_FOR_TENANT_REVIEW",
  "RETURNED_WITH_NOTES",
  "APPROVED",
  "READY_TO_START",
  "ACTIVE",
  "EXPIRED",
  "TERMINATION_REQUESTED",
  "TERMINATION_REJECTED",
  "TERMINATED",
  "CANCELLED",
];

const rentalPropertyTypes: readonly AdminRentalPropertyType[] = [
  "APARTMENT",
  "STUDIO",
  "HOUSE",
  "VILLA",
  "OTHER",
];

export default async function RentalContractsManagementPage({
  searchParams,
}: {
  searchParams: Promise<RentalsPageSearchParams>;
}) {
  const resolvedSearchParams = await searchParams;
  const filters = normalizeFilters(resolvedSearchParams);
  const suspenseKey = JSON.stringify(filters);

  return (
    <Suspense
      key={suspenseKey}
      fallback={<RentalContractsManagementSkeleton />}
    >
      <RentalContractsManagementContent filters={filters} />
    </Suspense>
  );
}

async function RentalContractsManagementContent({
  filters,
}: {
  filters: RentalsListFilters;
}) {
  const accessToken = await requireAdminAccessToken();

  let data: AdminRentalsListData | null = null;

  try {
    const response = await adminServerApiRequest<AdminRentalsListData>(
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

  return <RentalContractsManagement data={data} filters={filters} />;
}

function normalizeFilters(
  searchParams: RentalsPageSearchParams,
): RentalsListFilters {
  const search = firstValue(searchParams.search)?.trim() ?? "";

  const rawStatus = firstValue(searchParams.status);
  const status = isRentalStatus(rawStatus) ? rawStatus : "ALL";

  const rawCategory = firstValue(searchParams.category);
  const category: RentalCategoryFilter = isAdminRentalCategory(rawCategory)
    ? rawCategory
    : "ALL";

  const rawPropertyType = firstValue(searchParams.propertyType);
  const propertyType = isRentalPropertyType(rawPropertyType)
    ? rawPropertyType
    : "ALL";

  const startFrom = normalizeDate(firstValue(searchParams.startFrom)) ?? "";

  const startTo = normalizeDate(firstValue(searchParams.startTo)) ?? "";

  const rawPage = firstValue(searchParams.page);
  const parsedPage = rawPage ? Number(rawPage) : 1;

  const page = Number.isInteger(parsedPage) && parsedPage >= 1 ? parsedPage : 1;

  return {
    search,
    status,
    category,
    propertyType,
    startFrom,
    startTo,
    page,
  };
}

function buildBackendPath(filters: RentalsListFilters): string {
  const params = new URLSearchParams();

  if (filters.search) {
    params.set("search", filters.search);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.category !== "ALL") {
    params.set("category", filters.category);
  }

  if (filters.propertyType !== "ALL") {
    params.set("propertyType", filters.propertyType);
  }

  if (filters.startFrom) {
    params.set("startFrom", filters.startFrom);
  }

  if (filters.startTo) {
    params.set("startTo", filters.startTo);
  }

  params.set("page", String(filters.page));
  params.set("pageSize", "6");

  return `/admin/rentals?${params.toString()}`;
}

function isRentalStatus(value: string | undefined): value is AdminRentalStatus {
  return (
    value !== undefined && rentalStatuses.includes(value as AdminRentalStatus)
  );
}

function isRentalPropertyType(
  value: string | undefined,
): value is AdminRentalPropertyType {
  return (
    value !== undefined &&
    rentalPropertyTypes.includes(value as AdminRentalPropertyType)
  );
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
