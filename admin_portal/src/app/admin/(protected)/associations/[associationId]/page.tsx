import { redirect } from "next/navigation";

import {
  AssociationDetails,
  AssociationDetailsErrorState,
  AssociationDetailsNotFoundState,
  type AdminAssociationDetailsData,
} from "@/components/admin/associations/association-details";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export default async function AssociationDetailsPage({
  params,
  searchParams,
}: {
  params: Promise<{
    associationId: string;
  }>;
  searchParams: Promise<{
    returnTo?: string | string[];
  }>;
}) {
  const { associationId } = await params;
  const resolvedSearchParams = await searchParams;
  const returnTo = normalizeReturnTo(resolvedSearchParams.returnTo);
  const accessToken = await requireAdminAccessToken();

  let association: AdminAssociationDetailsData;

  try {
    const response =
      await adminServerApiRequest<AdminAssociationDetailsData>(
        `/admin/associations/${encodeURIComponent(associationId)}`,
        {
          accessToken,
        },
      );

    association = response.data;
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }

    if (error instanceof AdminApiError && error.status === 404) {
      return (
        <AssociationDetailsNotFoundState returnTo={returnTo} />
      );
    }

    return <AssociationDetailsErrorState returnTo={returnTo} />;
  }

  return (
    <AssociationDetails
      key={`${association.id}:${association.status}`}
      association={association}
      returnTo={returnTo}
    />
  );
}

function normalizeReturnTo(
  value: string | string[] | undefined,
): string {
  const candidate = Array.isArray(value) ? value[0] : value;

  if (
    candidate === ADMIN_ROUTES.associations ||
    candidate?.startsWith(`${ADMIN_ROUTES.associations}?`)
  ) {
    return candidate;
  }

  return ADMIN_ROUTES.associations;
}
