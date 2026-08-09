import { z } from "zod";

/**
 * Public environment variables.
 *
 * Only variables prefixed with NEXT_PUBLIC_ are safe to reference from
 * client components — everything else is stripped from the browser bundle.
 * Non-public values are resolved in `@/config/server-env` (server only).
 */

/**
 * Treat empty strings from `.env` files as "not provided" so that defaults
 * apply instead of failing URL/format validators.
 */
function optionalString<T extends z.ZodTypeAny>(schema: T) {
  return z.preprocess(
    (value) =>
      typeof value === "string" && value.trim() === "" ? undefined : value,
    schema.optional()
  );
}

const publicEnvSchema = z.object({
  NEXT_PUBLIC_SUPABASE_URL: optionalString(
    z.string().url("NEXT_PUBLIC_SUPABASE_URL must be a valid URL")
  ).default(""),
  NEXT_PUBLIC_SUPABASE_ANON_KEY: optionalString(z.string().min(1)).default(""),
  NEXT_PUBLIC_APP_URL: optionalString(
    z.string().url("NEXT_PUBLIC_APP_URL must be a valid URL")
  ).default("http://localhost:3000"),
  NEXT_PUBLIC_CURRENCY: optionalString(z.string().min(1)).default("XAF"),
  NEXT_PUBLIC_CURRENCY_LOCALE: optionalString(z.string().min(2)).default("en"),
  NEXT_PUBLIC_DEFAULT_STOREFRONT: optionalString(
    z.enum(["customer", "seller", "admin"])
  ).default("customer"),
  NODE_ENV: optionalString(
    z.enum(["development", "test", "production"])
  ).default("development"),
});

export type PublicEnv = z.infer<typeof publicEnvSchema>;

function parsePublicEnv(): PublicEnv {
  const parsed = publicEnvSchema.safeParse(process.env);
  if (!parsed.success) {
    const issues = parsed.error.issues
      .map((issue) => `  - ${issue.path.join(".")}: ${issue.message}`)
      .join("\n");
    throw new Error(
      `Invalid public environment variables. Check your .env.local file.\n${issues}`
    );
  }
  return parsed.data;
}

export const env = parsePublicEnv();

export const isProduction = env.NODE_ENV === "production";
export const isDevelopment = env.NODE_ENV === "development";
export const isTest = env.NODE_ENV === "test";
