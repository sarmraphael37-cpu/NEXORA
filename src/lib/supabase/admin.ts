import "server-only";
import { createClient } from "@supabase/supabase-js";
import { env } from "@/config/env";
import { serverEnv } from "@/config/server-env";

/**
 * Privileged Supabase client using the service role key.
 *
 * SECURITY: This client bypasses Row Level Security. It MUST only be used
 * inside secure server-side code after authorization has been enforced
 * explicitly. It must never be shipped to the browser or used to serve
 * data directly to users without an ownership check.
 */
export function createAdminClient() {
  if (!env.NEXT_PUBLIC_SUPABASE_URL || !serverEnv.SUPABASE_SERVICE_ROLE_KEY) {
    throw new Error(
      "Supabase is not configured for server access. Set NEXT_PUBLIC_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in your environment."
    );
  }

  return createClient(env.NEXT_PUBLIC_SUPABASE_URL, serverEnv.SUPABASE_SERVICE_ROLE_KEY, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
      detectSessionInUrl: false,
    },
  });
}

export type AdminClient = ReturnType<typeof createAdminClient>;
