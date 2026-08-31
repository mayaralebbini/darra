import { redirect } from "next/navigation";

import {
  RentalContractDetails,
  RentalContractDetailsErrorState,
  RentalContractDetailsNotFoundState,
  type AdminRentalDetailsData,
} from "@/components/admin/rentals/rental-contract-details";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export default async function RentalContractDetailsPage({
  params,
  searchParams,
}: {
  params: Promise<{
    contractId: string;
  }>;
  searchParams: Promise<{
    returnTo?: string | string[];
  }>;
}) {
  const { contractId } = await params;
  const resolvedSearchParams = await searchParams;

  const returnTo = normalizeReturnTo(resolvedSearchParams.returnTo);
  const accessToken = await requireAdminAccessToken();

  let rental: AdminRentalDetailsData;

  try {
    const response = await adminServerApiRequest<AdminRentalDetailsData>(
      `/admin/rentals/${encodeURIComponent(contractId)}`,
      {
        accessToken,
      },
    );

    rental = response.data;
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }

    if (error instanceof AdminApiError && error.status === 404) {
      return <RentalContractDetailsNotFoundState returnTo={returnTo} />;
    }

    return <RentalContractDetailsErrorState returnTo={returnTo} />;
  }

  return (
    <RentalContractDetails
      key={`${rental.id}:${rental.status}:${rental.latestRevision.id}`}
      rental={rental}
      returnTo={returnTo}
    />
  );
}

function normalizeReturnTo(value: string | string[] | undefined): string {
  const candidate = Array.isArray(value) ? value[0] : value;

  if (
    candidate === ADMIN_ROUTES.rentals ||
    candidate?.startsWith(`${ADMIN_ROUTES.rentals}?`)
  ) {
    return candidate;
  }

  return ADMIN_ROUTES.rentals;
}
