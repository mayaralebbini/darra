import "server-only";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";

import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import type { BackendProfileData } from "@/lib/auth/admin-auth.types";
import {
  ADMIN_ACCESS_TOKEN_COOKIE,
  type AdminSessionSnapshot,
} from "@/lib/auth/admin-session.types";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

export async function getAdminAccessToken(): Promise<string | null> {
  const cookieStore = await cookies();
  const accessToken = cookieStore.get(ADMIN_ACCESS_TOKEN_COOKIE)?.value?.trim();

  return accessToken && accessToken.length > 0 ? accessToken : null;
}

export async function requireAdminAccessToken(): Promise<string> {
  const accessToken = await getAdminAccessToken();

  if (accessToken === null) {
    redirect(ADMIN_ROUTES.login);
  }

  return accessToken;
}

export async function getAdminSession(): Promise<AdminSessionSnapshot | null> {
  const accessToken = await getAdminAccessToken();

  if (!accessToken) {
    return null;
  }

  try {
    // The dashboard endpoint is protected by both AccessTokenGuard and
    // AdminAccessGuard, so a successful response proves that the current
    // authenticated account is an ACTIVE ADMIN.
    await adminServerApiRequest<unknown>("/admin/dashboard", {
      accessToken,
    });

    const response = await adminServerApiRequest<BackendProfileData>(
      "/users/me/profile",
      {
        accessToken,
      },
    );

    const user = response.data;

    if (
      user.userId.trim().length === 0 ||
      user.fullName.trim().length === 0
    ) {
      return null;
    }

    return {
      adminUserId: user.userId,
      displayName: user.fullName.trim(),
      role: "ADMIN",
    };
  } catch (error) {
    if (
      error instanceof AdminApiError &&
      (error.status === 401 || error.status === 403 || error.status === 404)
    ) {
      return null;
    }

    throw error;
  }
}

export async function requireAdminSession(): Promise<AdminSessionSnapshot> {
  const session = await getAdminSession();

  if (session === null) {
    redirect(ADMIN_ROUTES.login);
  }

  return session;
}
