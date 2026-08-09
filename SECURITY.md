# Security

Security is enforced at every layer. This document records the model.

## Secrets

- **Never committed.** `.env.local` and all `.env.*.local` are gitignored;
  only `.env.example` (with empty placeholders) is tracked.
- **Never shipped to the browser.** Only `NEXT_PUBLIC_*` variables reach the
  client. `SUPABASE_SERVICE_ROLE_KEY`, `AI_API_KEY`, `PAYMENT_SECRET_KEY`, and
  `PAYMENT_WEBHOOK_SECRET` are server-only and guarded with the `server-only`
  package.
- Zod validation fails fast at startup if required variables are missing.

## Authentication

- Supabase Auth handles credentials, email verification, password reset, and
  session cookies.
- Sessions are HttpOnly cookies managed by `@supabase/ssr`; server components
  and server actions use the request-scoped session (`lib/supabase/server.ts`).

## Authorization (defense in depth)

1. **Frontend guards** — role-based routing for UX.
2. **Server-side authorization** — Server Actions and Route Handlers always
   re-check the session, the role, and resource ownership.
3. **Row Level Security** — PostgreSQL enforces per-row access:
   - users see only their own profiles, addresses, carts, wishlists, orders,
     reviews, notifications, AI conversations, and support tickets;
   - sellers see only their store's products, orders, inventory, and payouts;
   - admin actions are role-scoped; sensitive actions write audit logs.

## Money & payment integrity

- Prices and totals are recomputed server-side; client-submitted prices are
  never trusted.
- An order is marked paid **only** after a verified provider webhook.
- Webhooks are signature-verified; callbacks are idempotent (unique provider
  reference prevents duplicate transactions/orders).

## Input validation & rate limiting

- Zod schemas validate every critical input: types, required fields, prices,
  quantities, IDs, permissions, and state transitions.
- Sensitive endpoints implement rate limiting to slow credential stuffing,
  coupon abuse, and public API abuse.

## Web security defaults

- Security headers set in `next.config.ts`: `X-Content-Type-Options`,
  `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy`, and
  HSTS.
- Remote image domains are allowlisted (`images.remotePatterns`).
- Storage uploads validate file type, size, and ownership; buckets are not
  publicly writable.
- Errors shown to users are sanitized via `AppError`; technical details are
  logged server-side only.

## Auditing

Sensitive admin actions (approve/reject/suspend, moderation, payouts) create
`audit_logs` entries recording actor, action, entity, and metadata.
