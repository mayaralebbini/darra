import { Suspense } from "react";
import { redirect } from "next/navigation";

import {
  MockTransactions,
  MockTransactionsSkeleton,
  type AdminTransactionsListData,
  type TransactionsListFilters,
} from "@/components/admin/transactions/mock-transactions";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

type TransactionsPageSearchParams = Record<
  string,
  string | string[] | undefined
>;

export default async function MockTransactionsPage({
  searchParams,
}: {
  searchParams: Promise<TransactionsPageSearchParams>;
}) {
  const resolvedSearchParams = await searchParams;
  const filters = normalizeFilters(resolvedSearchParams);
  const suspenseKey = JSON.stringify(filters);

  return (
    <Suspense
      key={suspenseKey}
      fallback={<MockTransactionsSkeleton />}
    >
      <MockTransactionsContent filters={filters} />
    </Suspense>
  );
}

async function MockTransactionsContent({
  filters,
}: {
  filters: TransactionsListFilters;
}) {
  const accessToken = await requireAdminAccessToken();

  let data: AdminTransactionsListData | null = null;

  try {
    const response =
      await adminServerApiRequest<AdminTransactionsListData>(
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
    <MockTransactions
      data={data}
      filters={filters}
    />
  );
}

function normalizeFilters(
  searchParams: TransactionsPageSearchParams,
): TransactionsListFilters {
  const transactionId =
    firstValue(searchParams.transactionId)?.trim() ?? "";

  const explicitUser =
    firstValue(searchParams.user)?.trim() ?? "";

  const linkedUserId =
    normalizeUuid(firstValue(searchParams.userId)) ?? "";

  const user = explicitUser || linkedUserId;

  const rawModule = firstValue(searchParams.module);
const moduleFilter =
  rawModule === "JAM3ETE" || rawModule === "RENTALS"
    ? rawModule
    : "ALL";
  const rawDirection = firstValue(searchParams.direction);
  const direction =
    rawDirection === "CREDIT" || rawDirection === "DEBIT"
      ? rawDirection
      : "ALL";

  const rawStatus = firstValue(searchParams.status);
  const status =
    rawStatus === "COMPLETED" ||
    rawStatus === "PENDING" ||
    rawStatus === "FAILED"
      ? rawStatus
      : "ALL";

  const from = normalizeDate(firstValue(searchParams.from)) ?? "";
  const to = normalizeDate(firstValue(searchParams.to)) ?? "";

  const sourceObjectId =
    normalizeUuid(firstValue(searchParams.sourceObjectId)) ??
    normalizeUuid(firstValue(searchParams.associationId)) ??
    "";

  const rawPage = firstValue(searchParams.page);
  const parsedPage = rawPage ? Number(rawPage) : 1;
  const page =
    Number.isInteger(parsedPage) && parsedPage >= 1
      ? parsedPage
      : 1;

      return {
        transactionId,
        user,
        module: moduleFilter,
        direction,
        status,
        from,
        to,
        sourceObjectId,
        page,
      };
}

function buildBackendPath(
  filters: TransactionsListFilters,
): string {
  const params = new URLSearchParams();

  if (filters.transactionId) {
    params.set("transactionId", filters.transactionId);
  }

  if (filters.user) {
    params.set("user", filters.user);
  }

  if (filters.module !== "ALL") {
    params.set("module", filters.module);
  }

  if (filters.direction !== "ALL") {
    params.set("direction", filters.direction);
  }

  if (filters.status !== "ALL") {
    params.set("status", filters.status);
  }

  if (filters.from) {
    params.set("from", filters.from);
  }

  if (filters.to) {
    params.set("to", filters.to);
  }

  if (filters.sourceObjectId) {
    params.set("sourceObjectId", filters.sourceObjectId);
  }

  params.set("page", String(filters.page));
  params.set("pageSize", "6");

  return `/admin/transactions?${params.toString()}`;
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

function normalizeUuid(
  value: string | undefined,
): string | undefined {
  if (
    !value ||
    !/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
      value,
    )
  ) {
    return undefined;
  }

  return value;
}
