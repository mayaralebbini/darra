import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import { z } from "zod";

import {
  AdminApiError,
  toApiErrorEnvelope,
} from "@/lib/api/api-error";
import { adminServerApiRequest } from "@/lib/api/server-api";
import { ADMIN_ACCESS_TOKEN_COOKIE } from "@/lib/auth/admin-session.types";

const statusSchema = z
  .object({
    status: z.enum(["SUSPENDED", "CANCELLED"]),
  })
  .strict();

type BackendAssociationStatusMutationData = {
  id: string;
  status:
    | "OPEN_FOR_JOINING"
    | "FULL"
    | "READY_TO_START"
    | "ACTIVE"
    | "COMPLETED"
    | "SUSPENDED"
    | "CANCELLED";
  suspendedAt: string | null;
  cancelledAt: string | null;
  actions: {
    canSuspend: boolean;
    canCancel: boolean;
  };
};

export async function PATCH(
  request: Request,
  context: {
    params: Promise<{
      associationId: string;
    }>;
  },
) {
  const cookieStore = await cookies();
  const accessToken = cookieStore.get(ADMIN_ACCESS_TOKEN_COOKIE)?.value;

  if (!accessToken) {
    return NextResponse.json(
      {
        success: false,
        code: "ADMIN_SESSION_REQUIRED",
        message: "Administrator sign in is required.",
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

  let payload: unknown;

  try {
    payload = await request.json();
  } catch {
    return invalidStatusRequest();
  }

  const parsed = statusSchema.safeParse(payload);

  if (!parsed.success) {
    return invalidStatusRequest();
  }

  const { associationId } = await context.params;

  try {
    const response =
      await adminServerApiRequest<BackendAssociationStatusMutationData>(
        `/admin/associations/${encodeURIComponent(
          associationId,
        )}/status`,
        {
          method: "PATCH",
          accessToken,
          body: parsed.data,
        },
      );

    return NextResponse.json(response, {
      status: 200,
      headers: {
        "Cache-Control": "no-store",
      },
    });
  } catch (error) {
    if (error instanceof AdminApiError) {
      return NextResponse.json(toApiErrorEnvelope(error), {
        status: error.status,
        headers: {
          "Cache-Control": "no-store",
        },
      });
    }

    return NextResponse.json(
      {
        success: false,
        code: "ADMIN_ASSOCIATION_STATUS_UPDATE_UNAVAILABLE",
        message: "We could not update this association.",
        errors: [],
      },
      {
        status: 503,
        headers: {
          "Cache-Control": "no-store",
        },
      },
    );
  }
}

function invalidStatusRequest() {
  return NextResponse.json(
    {
      success: false,
      code: "ADMIN_ASSOCIATION_STATUS_INVALID",
      message:
        "Select a valid administrator association status action.",
      errors: [],
    },
    {
      status: 400,
      headers: {
        "Cache-Control": "no-store",
      },
    },
  );
}