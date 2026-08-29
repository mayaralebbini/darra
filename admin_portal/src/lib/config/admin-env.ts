import { z } from "zod";

const adminServerEnvSchema = z.object({
  DARRA_API_BASE_URL: z.string().url().default("http://127.0.0.1:3000/api"),
});

export type AdminServerEnv = z.infer<typeof adminServerEnvSchema>;

let cachedEnv: AdminServerEnv | null = null;

export function getAdminServerEnv(): AdminServerEnv {
  if (cachedEnv !== null) {
    return cachedEnv;
  }

  const parsed = adminServerEnvSchema.safeParse({
    DARRA_API_BASE_URL: process.env.DARRA_API_BASE_URL,
  });

  if (!parsed.success) {
    throw new Error(
      "Invalid Administration Portal server environment configuration.",
    );
  }

  cachedEnv = parsed.data;
  return cachedEnv;
}
