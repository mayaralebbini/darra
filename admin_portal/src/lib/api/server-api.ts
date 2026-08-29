import { AdminApiError } from "@/lib/api/api-error";
import {
  isApiSuccessEnvelope,
  type ApiSuccessEnvelope,
} from "@/lib/api/api-types";
import { getAdminServerEnv } from "@/lib/config/admin-env";

type AdminApiMethod = "GET" | "POST" | "PATCH" | "DELETE";

export type AdminServerApiOptions = {
  method?: AdminApiMethod;
  accessToken?: string | null;
  body?: unknown;
  headers?: HeadersInit;
  signal?: AbortSignal;
};

export async function adminServerApiRequest<T>(
  path: string,
  options: AdminServerApiOptions = {},
): Promise<ApiSuccessEnvelope<T>> {
  const url = buildApiUrl(path);
  const headers = new Headers(options.headers);

  headers.set("Accept", "application/json");

  if (options.body !== undefined) {
    headers.set("Content-Type", "application/json");
  }

  if (options.accessToken) {
    headers.set("Authorization", `Bearer ${options.accessToken}`);
  }

  let response: Response;

  try {
    response = await fetch(url, {
      method: options.method ?? "GET",
      headers,
      body:
        options.body === undefined ? undefined : JSON.stringify(options.body),
      cache: "no-store",
      signal: options.signal,
    });
  } catch {
    throw AdminApiError.unavailable();
  }

  const payload = await readJsonSafely(response);

  if (!response.ok) {
    throw AdminApiError.fromResponse(response.status, payload);
  }

  if (!isApiSuccessEnvelope<T>(payload)) {
    throw AdminApiError.invalidResponse();
  }

  return payload;
}

function buildApiUrl(path: string): string {
  const normalizedPath = path.trim();

  if (
    normalizedPath.length === 0 ||
    /^https?:\/\//i.test(normalizedPath) ||
    normalizedPath.startsWith("//")
  ) {
    throw new Error("Administration API paths must be relative.");
  }

  const baseUrl = getAdminServerEnv().DARRA_API_BASE_URL.replace(/\/+$/, "");
  const suffix = normalizedPath.startsWith("/")
    ? normalizedPath
    : `/${normalizedPath}`;

  return `${baseUrl}${suffix}`;
}

async function readJsonSafely(response: Response): Promise<unknown> {
  const contentType = response.headers.get("content-type") ?? "";

  if (!contentType.toLowerCase().includes("application/json")) {
    return null;
  }

  try {
    return await response.json();
  } catch {
    return null;
  }
}
