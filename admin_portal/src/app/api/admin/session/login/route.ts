import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { z } from "zod";

import { AdminApiError } from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import type {
  AdminLoginResult,
  BackendLoginData,
} from "@/lib/auth/admin-auth.types";
import {
  ADMIN_ACCESS_TOKEN_COOKIE,
  ADMIN_REFRESH_TOKEN_COOKIE,
} from "@/lib/auth/admin-session.types";
import { ADMIN_MESSAGES } from "@/lib/constants/admin-messages";
import { ADMIN_ROUTES } from "@/lib/navigation/admin-routes";

const adminLoginSchema = z
  .object({
    identifier: z.string().trim().min(1).max(254),
    password: z.string().min(1).max(256),
  })
  .strict();

export async function POST(request: Request) {
  let payload: unknown;

  try {
    payload = await request.json();
  } catch {
    return jsonError(
      "INVALID_ADMIN_LOGIN",
      "Enter your administrator identifier and password.",
      400,
    );
  }

  const parsed = adminLoginSchema.safeParse(payload);

  if (!parsed.success) {
    return jsonError(
      "INVALID_ADMIN_LOGIN",
      "Enter your administrator identifier and password.",
      400,
    );
  }

  try {
    const response = await adminServerApiRequest<BackendLoginData>(
      "/auth/login",
      {
        method: "POST",
        body: {
          identifier: parsed.data.identifier,
          password: parsed.data.password,
          rememberMe: false,
        },
      },
    );

    const login = response.data;

    if (login.user.status !== "ACTIVE") {
      await revokeBackendSession(login.tokens.refreshToken);

      return jsonError(
        "ADMIN_ACCOUNT_INACTIVE",
        ADMIN_MESSAGES.inactiveAdmin,
        403,
      );
    }

    if (login.user.role !== "ADMIN") {
      await revokeBackendSession(login.tokens.refreshToken);

      return jsonError(
        "ADMIN_ROLE_REQUIRED",
        ADMIN_MESSAGES.unauthorizedRole,
        403,
      );
    }

    const cookieStore = await cookies();
    const cookieOptions = {
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax" as const,
      path: "/",
    };

    cookieStore.set(
      ADMIN_ACCESS_TOKEN_COOKIE,
      login.tokens.accessToken,
      cookieOptions,
    );

    cookieStore.set(
      ADMIN_REFRESH_TOKEN_COOKIE,
      login.tokens.refreshToken,
      cookieOptions,
    );

    const body: AdminLoginResult = {
      success: true,
      redirectTo: ADMIN_ROUTES.dashboard,
    };

    return NextResponse.json(body, {
      status: 200,
      headers: {
        "Cache-Control": "no-store",
      },
    });
  } catch (error) {
    if (error instanceof AdminApiError) {
      if (error.code === "INVALID_CREDENTIALS" || error.status === 401) {
        return jsonError(
          "INVALID_ADMIN_CREDENTIALS",
          ADMIN_MESSAGES.invalidCredentials,
          401,
        );
      }

      if (error.code === "ACCOUNT_INACTIVE") {
        return jsonError(
          "ADMIN_ACCOUNT_INACTIVE",
          ADMIN_MESSAGES.inactiveAdmin,
          403,
        );
      }
    }

    return jsonError(
      "ADMIN_LOGIN_UNAVAILABLE",
      ADMIN_MESSAGES.generalLoadError,
      503,
    );
  }
}

async function revokeBackendSession(refreshToken: string): Promise<void> {
  try {
    await adminServerApiRequest("/auth/logout", {
      method: "POST",
      body: {
        refreshToken,
      },
    });
  } catch {
    // Best effort only. No unauthorized portal session is stored locally.
  }
}

function jsonError(
  code: Exclude<AdminLoginResult, { success: true }>["code"],
  message: string,
  status: number,
) {
  const body: AdminLoginResult = {
    success: false,
    code,
    message,
  };

  return NextResponse.json(body, {
    status,
    headers: {
      "Cache-Control": "no-store",
    },
  });
}
