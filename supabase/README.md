# Supabase

This directory holds the database migrations, seed data, and storage
configuration for the NEXORA marketplace.

```
supabase/
├── migrations/       # SQL migrations (applied in filename order)
├── seed/             # Development seed scripts
└── config.toml       # Local Supabase configuration (if used)
```

## Migrations

Migrations live in `migrations/` and are named
`<timestamp>_<description>.sql` (e.g. `20240101000000_create_profiles.sql`).

Apply against your Supabase project using the Supabase CLI:

```bash
supabase link --project-ref <your-project-ref>
supabase db push
```

Local development:

```bash
supabase start
supabase db reset
```

## Security

- Row Level Security is enabled on every user-sensitive table.
- Only `auth.uid()` based policies are used at the database level.
- Privileged operations that require elevation live in secure server-side
  code and never in the browser.

Phase B (Database and Supabase) populates this directory.
