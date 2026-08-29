import { cookies } from "next/headers";
import { NextResponse } from "next/server";

import { adminServerApiRequest } from "@/lib/api/server-api";
import {
  ADMIN_ACCESS_TOKEN_COOKIE,
  ADMIN_REFRESH_TOKEN_COOKIE,
} from "@/lib/auth/admin-session.types";

export async function POST() {
  const cookieStore = await cookies();
  const refreshToken = cookieStore.get(ADMIN_REFRESH_TOKEN_COOKIE)?.value;

  if (refreshToken) {
    try {
      await adminServerApiRequest("/auth/logout", {
        method: "POST",
        body: {
          refreshToken,
        },
      });
    } catch {
      // Logout remains locally authoritative even if the backend is unavailable.
    }
  }

  clearAdminCookies(cookieStore);

  return NextResponse.json(
    {
      success: true,
      code: "ADMIN_LOGOUT_SUCCESS",
      message: "You have been signed out of the Administration Portal.",
      data: null,
    },
    {
      status: 200,
      headers: {
        "Cache-Control": "no-store",
      },
    },
  );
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
