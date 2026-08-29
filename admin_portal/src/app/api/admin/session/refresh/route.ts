import { cookies } from "next/headers";
import { NextResponse } from "next/server";

import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import type { BackendRefreshData } from "@/lib/auth/admin-auth.types";
import {
  ADMIN_ACCESS_TOKEN_COOKIE,
  ADMIN_REFRESH_TOKEN_COOKIE,
} from "@/lib/auth/admin-session.types";

export async function POST() {
  const cookieStore = await cookies();
  const refreshToken = cookieStore.get(ADMIN_REFRESH_TOKEN_COOKIE)?.value;

  if (!refreshToken) {
    clearAdminCookies(cookieStore);

    return NextResponse.json(
      {
        success: false,
        code: "ADMIN_SESSION_EXPIRED",
        message: "Your session has expired. Please sign in again.",
        errors: [],
      },
      {
        status: 401,
        headers: {
          "Cache-Control": "no-store",
        },
      },
    );
  }

  try {
    const response = await adminServerApiRequest<BackendRefreshData>(
      "/auth/refresh",
      {
        method: "POST",
        body: {
          refreshToken,
        },
      },
    );

    const cookieOptions = {
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax" as const,
      path: "/",
    };

    cookieStore.set(
      ADMIN_ACCESS_TOKEN_COOKIE,
      response.data.tokens.accessToken,
      cookieOptions,
    );

    cookieStore.set(
      ADMIN_REFRESH_TOKEN_COOKIE,
      response.data.tokens.refreshToken,
      cookieOptions,
    );

    return NextResponse.json(
      {
        success: true,
        code: "ADMIN_SESSION_REFRESHED",
        message: "Administrator session refreshed.",
        data: null,
      },
      {
        status: 200,
        headers: {
          "Cache-Control": "no-store",
        },
      },
    );
  } catch (error) {
    clearAdminCookies(cookieStore);

    const status =
      error instanceof AdminApiError &&
      (error.status === 400 || error.status === 401)
        ? 401
        : 503;

    return NextResponse.json(
      {
        success: false,
        code:
          status === 401
            ? "ADMIN_SESSION_EXPIRED"
            : "ADMIN_SESSION_REFRESH_UNAVAILABLE",
        message:
          status === 401
            ? "Your session has expired. Please sign in again."
            : "We could not refresh the administrator session.",
        errors: [],
      },
      {
        status,
        headers: {
          "Cache-Control": "no-store",
        },
      },
    );
  }
}

function clearAdminCookies(cookieStore: Awaited<ReturnType<typeof cookies>>) {
  const expired = {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax" as const,
    path: "/",
    expires: new Date(0),
  };

  cookieStore.set(ADMIN_ACCESS_TOKEN_COOKIE, "", expired);
  cookieStore.set(ADMIN_REFRESH_TOKEN_COOKIE, "", expired);
}
