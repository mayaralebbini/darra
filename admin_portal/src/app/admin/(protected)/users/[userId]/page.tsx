import { redirect } from "next/navigation";

import {
  UserDetails,
  UserDetailsErrorState,
  UserDetailsNotFoundState,
  type AdminManagedUser,
  type AdminUserSummaryData,
} from "@/components/admin/users/user-details";
import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { requireAdminAccessToken } from "@/lib/auth/admin-session.server";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export default async function UserDetailsPage({
  params,
  searchParams,
}: {
  params: Promise<{
    userId: string;
  }>;
  searchParams: Promise<{
    returnTo?: string | string[];
  }>;
}) {
  const { userId } = await params;
  const resolvedSearchParams = await searchParams;
  const returnTo = normalizeReturnTo(resolvedSearchParams.returnTo);
  const accessToken = await requireAdminAccessToken();

  let user: AdminManagedUser;

  try {
    const response = await adminServerApiRequest<AdminManagedUser>(
      `/admin/users/${encodeURIComponent(userId)}`,
      {
        accessToken,
      },
    );

    user = response.data;
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }

    if (error instanceof AdminApiError && error.status === 404) {
      return <UserDetailsNotFoundState returnTo={returnTo} />;
    }

    return <UserDetailsErrorState returnTo={returnTo} />;
  }

  let summary: AdminUserSummaryData | null = null;
  let summaryRequestFailed = false;

  try {
    const response = await adminServerApiRequest<AdminUserSummaryData>(
      `/admin/users/${encodeURIComponent(userId)}/summary`,
      {
        accessToken,
      },
    );

    summary = response.data;
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403)
    ) {
      redirect(ADMIN_ROUTES.login);
    }

    if (error instanceof AdminApiError && error.status === 404) {
      return <UserDetailsNotFoundState returnTo={returnTo} />;
    }

    summaryRequestFailed = true;
  }

  return (
    <UserDetails
      key={`${user.id}:${user.status}`}
      user={user}
      summary={summary}
      summaryRequestFailed={summaryRequestFailed}
      returnTo={returnTo}
    />
  );
}

function normalizeReturnTo(
  value: string | string[] | undefined,
): string {
  const candidate = Array.isArray(value) ? value[0] : value;

  if (
    candidate === ADMIN_ROUTES.users ||
    candidate?.startsWith(`${ADMIN_ROUTES.users}?`)
  ) {
    return candidate;
  }

  return ADMIN_ROUTES.users;
}