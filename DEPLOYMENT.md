# Deployment

NEXORA deploys to Vercel with Supabase as the managed backend.

## Prerequisites

- Git repository hosted on GitHub.
- Supabase project (free or paid tier) with the migrations applied.
- Vercel project linked to the repository.

## Steps

### 1. Database

```bash
supabase login
supabase link --project-ref <your-ref>
supabase db push          # apply migrations
# Storage buckets are created by migration or the CLI script
```

### 2. Environment variables

Configure in Vercel (Project → Settings → Environment Variables):

| Name | Environment |
| --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | Preview, Production |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Preview, Production |
| `SUPABASE_SERVICE_ROLE_KEY` | Preview, Production (server only) |
| `NEXT_PUBLIC_APP_URL` | Preview: preview URL; Production: domain |
| `NEXT_PUBLIC_CURRENCY` | Preview, Production |
| `AI_API_KEY` | Preview, Production |
| `PAYMENT_PROVIDER` / `PAYMENT_PUBLIC_KEY` / `PAYMENT_SECRET_KEY` / `PAYMENT_WEBHOOK_SECRET` | Production (test keys in Preview) |

`SUPABASE_SERVICE_ROLE_KEY` is server-only and never exposed to the client.

### 3. Deploy

Push to `main`; Vercel runs `npm run build` and promotes automatically.

```bash
git push origin main
```

### 4. Payment webhooks

Register the app's webhook URL with the provider for `Production`:

```
https://<domain>/api/webhooks/<provider>
```

Set the provider's webhook secret to `PAYMENT_WEBHOOK_SECRET`.

### 5. Post-deploy checks

- `npm run build`, `npm run check`, `npm run test:run` all green.
- Migrations applied; RLS verified (`supabase db check`).
- Health of `/api/health`.
- No debug code, test credentials, or fake production data remain.

## Branching model

- `main` → production.
- Feature branches → Vercel preview deployments.
- Migrations merged to `main` before the code that depends on them.
