# Environment Variables

All configuration is read from environment variables. Copy `.env.example` to
`.env.local` and fill in values for local development.

## Rules

- `.env.local` is gitignored and must never be committed.
- Only variables prefixed `NEXT_PUBLIC_` are inlined into the browser bundle.
- All other variables are **server-only** and become empty strings if
  referenced from client code.
- Secrets are validated with Zod at startup (`src/config/env.ts` and
  `src/config/server-env.ts`).

## Variables

| Variable | Scope | Required | Description |
| --- | --- | --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | public | yes | Supabase project URL (e.g. `https://abcd.supabase.co`) |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | public | yes | Supabase anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | server | yes | Service role key — **never exposed to the browser** |
| `NEXT_PUBLIC_APP_URL` | public | yes | Canonical site URL |
| `NEXT_PUBLIC_CURRENCY` | public | yes | ISO 4217 currency code (default `XAF`) |
| `NEXT_PUBLIC_CURRENCY_LOCALE` | public | no | Locale for currency formatting (default `en`) |
| `NEXT_PUBLIC_DEFAULT_STOREFRONT` | public | no | Default area: `customer` \| `seller` \| `admin` |
| `AI_API_KEY` | server | for AI | Key for the AI provider |
| `PAYMENT_PROVIDER` | server | for payments | Provider id (`flutterwave` / `stripe`) |
| `PAYMENT_PUBLIC_KEY` | server | for payments | Provider public key |
| `PAYMENT_SECRET_KEY` | server | for payments | Provider secret key |
| `PAYMENT_WEBHOOK_SECRET` | server | for payments | Secret for webhook signature verification |

## Deployment environments

- **Development:** `.env.local`
- **Preview/Production:** Vercel project environment variables
  (`vercel env add` or the dashboard). Vercel can pull them from a linked
  Supabase project.

## Referencing secrets

Secret values are read only in server modules (Server Actions, Route
Handlers, Server Components, `src/lib/supabase/admin.ts`). Never pass a secret
to a client component prop or an inline `src/lib/*` module imported by a
`"use client"` file. Importing `server-only` modules from the client causes a
build-time error.
