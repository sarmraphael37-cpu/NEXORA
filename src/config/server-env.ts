import "server-only";
import { z } from "zod";
import { env } from "@/config/env";

/**
 * Server-only environment variables.
 *
 * This module must NEVER be imported from a client component. The
 * `server-only` package produces a build-time error if it is, and all
 * secrets here are required to remain on the server.
 */
const serverEnvSchema = z.object({
  SUPABASE_SERVICE_ROLE_KEY: z.string().min(1),
  AI_API_KEY: z.string().optional().default(""),
  PAYMENT_PUBLIC_KEY: z.string().optional().default(""),
  PAYMENT_SECRET_KEY: z.string().optional().default(""),
});

export type ServerEnv = z.infer<typeof serverEnvSchema>;

function parseServerEnv(): ServerEnv {
  const merged = { ...process.env, ...env };
  const parsed = serverEnvSchema.safeParse(merged);
  if (!parsed.success) {
    const issues = parsed.error.issues
      .map((issue) => `  - ${issue.path.join(".")}: ${issue.message}`)
      .join("\n");
    throw new Error(
      `Invalid server environment variables. Check your .env.local file.\n${issues}`
    );
  }
  return parsed.data;
}

export const serverEnv = parseServerEnv();

export const hasAiKey = () => Boolean(serverEnv.AI_API_KEY);
export const hasPaymentProvider = () =>
  Boolean(serverEnv.PAYMENT_PUBLIC_KEY) && Boolean(serverEnv.PAYMENT_SECRET_KEY);
